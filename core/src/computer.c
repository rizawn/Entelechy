/* computer.c - see genesis/computer.h. Pure C17.
 *
 * 00 NOP   01 HLT   02 EI   03 DI   04 RTI   05 RET   06 WAI
 * 10 LDA # 11 LDA a 12 LDA a,X   13 LDB # 14 LDB a   15 LDX # 16 LDX a
 * 18 STA a 19 STA a,X   1A STB a   1B STX a
 * 20 TAB 21 TBA 22 TAX 23 TXA 24 INX 25 DEX 26 INC 27 DEC 28 PSH 29 PUL 2A PSX 2B PLX
 * 30 ADD 34 ADC 38 SUB 3C SBC 40 AND 44 OR 48 XOR 4C CMP, each +0 number, +1 address, +2 B, +3 address,X
 * 50 NOT 51 SHL 52 SHR 53 ROL 54 ROR 55 CPX #
 * 60 JMP 61 JZ 62 JNZ 63 JC 64 JNC 65 JN 66 JNN 67 JSR
 * 70 IN p  71 OUT p
 * An interrupt puts PC and the flags on the stack and goes on at address 004.
 */
#include "genesis/computer.h"

#include <string.h>

#define TOP 0xFFF
#define DATA 0x800
#define VECTOR 4

static const uint8_t LENGTH[256] = {
    [0x00] = 1, 1, 1, 1, 1, 1, 1,
    [0x10] = 2, 3, 3, 2, 3, 2, 3, [0x18] = 3, 3, 3, 3,
    [0x20] = 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1,
    [0x30] = 2, 3, 1, 3, 2, 3, 1, 3, 2, 3, 1, 3, 2, 3, 1, 3, /* 30 to 3F */
    [0x40] = 2, 3, 1, 3, 2, 3, 1, 3, 2, 3, 1, 3, 2, 3, 1, 3, /* 40 to 4F */
    [0x50] = 1, 1, 1, 1, 1, 2,
    [0x60] = 3, 3, 3, 3, 3, 3, 3, 3,
    [0x70] = 2, 2,
};

int32_t e8_length(uint8_t code) { return LENGTH[code]; }

static void put(e8_queue *q, uint8_t x)
{
    if (q->count < E8_QUEUE) {
        q->at[q->count++] = x;
    }
}

static uint8_t take(e8_queue *q)
{
    if (q->count < 1) {
        return 0;
    }
    const uint8_t x = q->at[0];
    memmove(q->at, q->at + 1, (size_t)--q->count);
    return x;
}

void e8_reset(e8 *m)
{
    memset(m->ram, 0, sizeof m->ram);
    m->a = m->b = m->x = m->flags = m->ir = 0;
    m->pc = m->mar = 0;
    m->sp = (uint16_t)(DATA + m->ram_size); /* one above the first place */
    m->ie = m->waits = m->line = 0;
    m->stop = E8_RUNS;
    memset(m->in, 0, sizeof m->in);
    memset(m->out, 0, sizeof m->out);
    m->keys.count = m->screen.count = m->hears.count = m->says.count = 0;
    m->owed = m->tick = 0.0;
    m->since = 0;
    m->cycles = m->count = 0.0;
}

static uint8_t load(e8 *m, uint16_t at)
{
    m->mar = at &= TOP;
    if (at < DATA ? at < m->rom_size : at - DATA < m->ram_size) {
        return at < DATA ? m->rom[at] : m->ram[at - DATA];
    }
    m->stop = E8_NO_MEMORY;
    return 0xFF;
}

static void store(e8 *m, uint16_t at, uint8_t x)
{
    m->mar = at &= TOP;
    if (at < DATA) {
        m->stop = E8_ROM_WRITE;
    } else if (at - DATA < m->ram_size) {
        m->ram[at - DATA] = x;
    } else {
        m->stop = E8_NO_MEMORY;
    }
}

static void lay(e8 *m, uint8_t x)
{
    if (m->sp <= DATA) {
        m->stop = E8_STACK;
        return;
    }
    store(m, --m->sp, x);
}

static uint8_t lift(e8 *m)
{
    if (m->sp >= DATA + m->ram_size) {
        m->stop = E8_STACK;
        return 0xFF;
    }
    return load(m, m->sp++);
}

static uint8_t mark(e8 *m, uint8_t x)
{
    m->flags = (uint8_t)((m->flags & E8_C) | (x ? 0 : E8_Z) | (x & 128 ? E8_N : 0));
    return x;
}

static void carry(e8 *m, int yes) { m->flags = (uint8_t)((m->flags & ~E8_C) | (yes ? E8_C : 0)); }

static void reckon(e8 *m, int what, uint8_t y)
{
    const int c = what & 1 && what < 4 && m->flags & E8_C ? 1 : 0; /* ADC and SBC */
    int x = m->a;
    switch (what) {
    case 0:
    case 1:
        x += y + c;
        carry(m, x > 255);
        break;
    case 2:
    case 3:
    case 7:
        x -= y + c;
        carry(m, x < 0);
        break;
    case 4: x &= y; break;
    case 5: x |= y; break;
    default: x ^= y; break;
    }
    mark(m, (uint8_t)x);
    if (what != 7) {
        m->a = (uint8_t)x;
    }
}

static uint8_t input(e8 *m, uint8_t port)
{
    switch (port) {
    case E8_LINK: return take(&m->hears);
    case E8_LINK_STATE: return (uint8_t)m->hears.count;
    case E8_TIMER: return m->in[E8_TIMER];
    case E8_CONSOLE: return take(&m->keys);
    default: return m->in[port];
    }
}

static void output(e8 *m, uint8_t port, uint8_t x)
{
    m->out[port] = x;
    if (port == E8_CONSOLE) {
        put(&m->screen, x);
    } else if (port == E8_LINK) {
        if (m->says.count < E8_QUEUE) {
            m->to[m->says.count] = m->out[E8_LINK_STATE];
        }
        put(&m->says, x);
    } else if (port == E8_TIMER) {
        m->since = 0;
    }
}

int32_t e8_step(e8 *m)
{
    if (m->stop != E8_RUNS) {
        return 0;
    }
    if (m->line && (m->ie || m->waits)) {
        m->waits = 0;
        if (m->ie) {
            const uint16_t pc = m->pc;
            m->line = m->ie = 0;
            lay(m, (uint8_t)(pc >> 8));
            lay(m, (uint8_t)pc);
            lay(m, m->flags);
            m->pc = VECTOR;
            m->cycles += 5;
            return 5;
        }
        m->line = 0; /* WAI with interrupts off: it only wakes up */
    }
    if (m->waits) {
        return 1;
    }
    const uint16_t from = m->pc;
    const uint8_t code = load(m, m->pc);
    const int32_t bytes = LENGTH[code];
    uint16_t arg = 0;
    if (m->stop == E8_RUNS && !bytes) {
        m->stop = E8_NO_CODE;
    }
    if (m->stop == E8_RUNS && bytes > 1) {
        arg = load(m, (uint16_t)(from + 1));
        arg = bytes > 2 ? (uint16_t)(arg | load(m, (uint16_t)(from + 2)) << 8) : arg;
    }
    if (m->stop != E8_RUNS) {
        return 1;
    }
    m->ir = code;
    m->pc = (uint16_t)((from + bytes) & TOP);
    int32_t clocks = bytes + 1;
    const uint16_t beyond = (uint16_t)(arg + m->x);
    if (code >= 0x30 && code < 0x50) {
        const int how = code & 3;
        clocks += how & 1;
        const uint8_t y = how == 0 ? (uint8_t)arg : how == 2 ? m->b : load(m, how == 1 ? arg : beyond);
        if (m->stop == E8_RUNS) {
            reckon(m, (code - 0x30) >> 2, y);
        }
    } else if (code >= 0x60 && code < 0x68) {
        const uint8_t f = m->flags;
        const int go[8] = {1, f & E8_Z, !(f & E8_Z), f & E8_C, !(f & E8_C), f & E8_N, !(f & E8_N), 1};
        if (code == 0x67) {
            lay(m, (uint8_t)(m->pc >> 8));
            lay(m, (uint8_t)m->pc);
            clocks += 2;
        }
        if (go[code & 7]) {
            m->pc = arg & TOP;
        }
    } else {
        uint8_t y;
        switch (code) {
        case 0x01: m->stop = E8_HALTED; break;
        case 0x02: m->ie = 1; break;
        case 0x03: m->ie = 0; break;
        case 0x04:
            m->flags = lift(m);
            m->pc = lift(m);
            m->pc = (uint16_t)((m->pc | lift(m) << 8) & TOP);
            m->ie = 1;
            clocks += 3;
            break;
        case 0x05:
            m->pc = lift(m);
            m->pc = (uint16_t)((m->pc | lift(m) << 8) & TOP);
            clocks += 2;
            break;
        case 0x06: m->waits = 1; break;
        case 0x10: m->a = mark(m, (uint8_t)arg); break;
        case 0x11: m->a = mark(m, load(m, arg)); ++clocks; break;
        case 0x12: m->a = mark(m, load(m, beyond)); ++clocks; break;
        case 0x13: m->b = mark(m, (uint8_t)arg); break;
        case 0x14: m->b = mark(m, load(m, arg)); ++clocks; break;
        case 0x15: m->x = mark(m, (uint8_t)arg); break;
        case 0x16: m->x = mark(m, load(m, arg)); ++clocks; break;
        case 0x18: store(m, arg, m->a); ++clocks; break;
        case 0x19: store(m, beyond, m->a); ++clocks; break;
        case 0x1A: store(m, arg, m->b); ++clocks; break;
        case 0x1B: store(m, arg, m->x); ++clocks; break;
        case 0x20: m->b = m->a; break;
        case 0x21: m->a = mark(m, m->b); break;
        case 0x22: m->x = m->a; break;
        case 0x23: m->a = mark(m, m->x); break;
        case 0x24: m->x = mark(m, (uint8_t)(m->x + 1)); break;
        case 0x25: m->x = mark(m, (uint8_t)(m->x - 1)); break;
        case 0x26: m->a = mark(m, (uint8_t)(m->a + 1)); break;
        case 0x27: m->a = mark(m, (uint8_t)(m->a - 1)); break;
        case 0x28: lay(m, m->a); ++clocks; break;
        case 0x29: m->a = mark(m, lift(m)); ++clocks; break;
        case 0x2A: lay(m, m->x); ++clocks; break;
        case 0x2B: m->x = mark(m, lift(m)); ++clocks; break;
        case 0x50: m->a = mark(m, (uint8_t)~m->a); break;
        case 0x51:
        case 0x53:
            y = (uint8_t)(m->a << 1 | (code == 0x53 && m->flags & E8_C ? 1 : 0));
            carry(m, m->a & 128);
            m->a = mark(m, y);
            break;
        case 0x52:
        case 0x54:
            y = (uint8_t)(m->a >> 1 | (code == 0x54 && m->flags & E8_C ? 128 : 0));
            carry(m, m->a & 1);
            m->a = mark(m, y);
            break;
        case 0x55:
            y = m->x;
            carry(m, y < arg);
            mark(m, (uint8_t)(y - arg));
            break;
        case 0x70:
        case 0x71:
            if (arg >= E8_PORTS) {
                m->stop = E8_NO_MEMORY;
            } else if (code == 0x70) {
                m->a = mark(m, input(m, (uint8_t)arg));
            } else {
                output(m, (uint8_t)arg, m->a);
            }
            ++clocks;
            break;
        default: break; /* NOP */
        }
    }
    if (m->stop > E8_HALTED) {
        m->pc = from; /* shows the instruction that went wrong */
    }
    m->cycles += clocks;
    m->count += 1.0;
    return clocks;
}

double e8_run(e8 *m, double hz, double seconds, double most)
{
    if (!(hz >= 1.0 && hz <= 1e7) || !(seconds > 0.0 && seconds <= 10.0) || !(most >= 0.0)) {
        return 0.0;
    }
    double used = 0.0;
    m->owed += hz * seconds;
    m->owed = m->owed > most ? most : m->owed; /* time that was not given is gone, not saved up */
    while (m->owed > 0.0) {
        const int32_t n = m->stop == E8_RUNS ? e8_step(m) : 0;
        if (!n) {
            m->owed = 0.0;
            break;
        }
        m->owed -= n;
        used += n;
        m->tick += n;
        while (m->tick >= hz / 100.0) {
            m->tick -= hz / 100.0;
            ++m->in[E8_TIMER];
            if (m->out[E8_TIMER] && ++m->since >= m->out[E8_TIMER]) {
                m->since = 0;
                m->line = 1;
            }
        }
    }
    return used;
}
