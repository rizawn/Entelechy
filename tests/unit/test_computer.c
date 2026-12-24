/* Unit tests for genesis/computer.h: every instruction, the flags at their borders, and whole programs. */
#include <string.h>
#include <time.h>

#include "check.h"
#include "genesis/computer.h"

static e8 m;
static uint8_t tested[256];

/* Fits memory, burns a program and pulls reset. */
static void burn(const uint8_t *code, size_t n)
{
    memset(&m, 0, sizeof m);
    m.rom_size = E8_ROM;
    m.ram_size = 256;
    memcpy(m.rom, code, n);
    e8_reset(&m);
}
#define BURN(...)                                  \
    do {                                           \
        static const uint8_t code_[] = {__VA_ARGS__}; \
        burn(code_, sizeof code_);                 \
    } while (0)

static int32_t step(void)
{
    tested[m.rom[m.pc & 0x7FF]] = 1;
    return e8_step(&m);
}

static void test_moves(void)
{
    /* code, a, b, x before; a, b, x, flags after; clocks */
    static const struct { uint8_t code, a, b, x, a2, b2, x2, f; int clocks; } T[] = {
        {0x20, 7, 1, 2, 7, 7, 2, 0, 2},      {0x21, 7, 0, 2, 0, 0, 2, E8_Z, 2},     {0x22, 7, 1, 2, 7, 1, 7, 0, 2},
        {0x23, 7, 1, 200, 200, 1, 200, E8_N, 2}, {0x24, 7, 1, 255, 7, 1, 0, E8_Z, 2}, {0x25, 7, 1, 0, 7, 1, 255, E8_N, 2},
        {0x26, 127, 1, 2, 128, 1, 2, E8_N, 2}, {0x27, 1, 1, 2, 0, 1, 2, E8_Z, 2},   {0x50, 0x0F, 1, 2, 0xF0, 1, 2, E8_N, 2},
        {0x51, 0x81, 1, 2, 2, 1, 2, E8_C, 2}, {0x52, 1, 1, 2, 0, 1, 2, E8_Z | E8_C, 2}, {0x53, 0x81, 1, 2, 2, 1, 2, E8_C, 2},
        {0x54, 1, 1, 2, 0, 1, 2, E8_Z | E8_C, 2}, {0x00, 7, 1, 2, 7, 1, 2, 0, 2},
    };
    for (size_t i = 0; i < sizeof T / sizeof *T; ++i) {
        burn(&T[i].code, 1);
        m.a = T[i].a;
        m.b = T[i].b;
        m.x = T[i].x;
        const int32_t n = step();
        CHECK(n == T[i].clocks && m.a == T[i].a2 && m.b == T[i].b2 && m.x == T[i].x2 && m.flags == T[i].f && m.pc == 1 && m.ir == T[i].code);
    }
    /* turning with the carry */
    BURN(0x53, 0x54);
    m.a = 0x40;
    m.flags = E8_C;
    step();
    CHECK(m.a == 0x81 && m.flags == E8_N);
    m.flags = E8_C;
    step();
    CHECK(m.a == 0xC0 && m.flags == (E8_N | E8_C));
}

static void test_memory(void)
{
    BURN(0x10, 0x5A, 0x18, 0x10, 0x08, 0x13, 0x33, 0x1A, 0x11, 0x08, 0x15, 0x02, 0x1B, 0x12, 0x08, 0x19, 0x10, 0x08, /* store all ways */
         0x10, 0x00, 0x11, 0x11, 0x08, 0x12, 0x10, 0x08, 0x14, 0x10, 0x08, 0x16, 0x11, 0x08);
    CHECK(step() == 3 && m.a == 0x5A && m.flags == 0);
    CHECK(step() == 5 && m.ram[0x10] == 0x5A && m.mar == 0x810);
    step();
    CHECK(step() == 5 && m.ram[0x11] == 0x33);
    CHECK(step() == 3 && m.x == 2);
    CHECK(step() == 5 && m.ram[0x12] == 2);
    CHECK(step() == 5 && m.ram[0x12] == 0x5A); /* 810 + X */
    step();
    CHECK(m.a == 0 && m.flags == E8_Z);
    CHECK(step() == 5 && m.a == 0x33);
    CHECK(step() == 5 && m.a == 0x5A);
    CHECK(step() == 5 && m.b == 0x5A);
    CHECK(step() == 5 && m.x == 0x33);
    /* stack: grows down from the end of what is fitted */
    BURN(0x28, 0x2A, 0x29, 0x2B, 0x29);
    m.a = 1;
    m.x = 0x80;
    CHECK(step() == 3 && step() == 3 && m.sp == 0x8FE && m.ram[255] == 1 && m.ram[254] == 0x80);
    step();
    CHECK(m.a == 0x80 && m.flags == E8_N);
    step();
    CHECK(m.x == 1 && m.sp == 0x900);
    step();
    CHECK(m.stop == E8_STACK); /* nothing left to take */
    /* where nothing is fitted, and where nothing may be written */
    BURN(0x11, 0x00, 0x09);
    step();
    CHECK(m.stop == E8_NO_MEMORY && m.pc == 0 && m.mar == 0x900);
    CHECK(e8_step(&m) == 0);
    BURN(0x18, 0x00, 0x01);
    step();
    CHECK(m.stop == E8_ROM_WRITE && m.rom[0x100] == 0);
    BURN(0x18, 0xFF, 0x0F);
    step();
    CHECK(m.stop == E8_NO_MEMORY);
    BURN(0x60, 0x00, 0x04);
    m.rom_size = 512;
    step();
    step();
    CHECK(m.stop == E8_NO_MEMORY && m.pc == 0x400);
    BURN(0x28);
    m.ram_size = 0;
    e8_reset(&m);
    step();
    CHECK(m.stop == E8_STACK); /* no memory, no stack */
}

static void test_reckoning(void)
{
    /* the eight that reckon, all four ways, on every pair of values that matters */
    static const uint8_t V[] = {0, 1, 2, 0x0F, 0x55, 0x7F, 0x80, 0x81, 0xAA, 0xFE, 0xFF};
    for (int what = 0; what < 8; ++what) {
        for (int how = 0; how < 4; ++how) {
            for (size_t i = 0; i < sizeof V; ++i) {
                for (size_t k = 0; k < sizeof V; ++k) {
                    for (int c = 0; c < 2; ++c) {
                        const uint8_t code = (uint8_t)(0x30 + 4 * what + how), y = V[k];
                        const uint8_t bytes[3] = {code, how == 0 ? y : 0x20, 0x08};
                        burn(bytes, 3);
                        m.a = V[i];
                        m.b = how == 2 ? y : 0x77;
                        m.x = 3;
                        m.ram[0x20] = how == 1 ? y : 0x66;
                        m.ram[0x23] = how == 3 ? y : 0x44;
                        m.flags = c ? E8_C : 0;
                        const int sum[8] = {V[i] + y, V[i] + y + c, V[i] - y, V[i] - y - c, V[i] & y, V[i] | y, V[i] ^ y, V[i] - y};
                        const int full = sum[what];
                        const uint8_t low = (uint8_t)full;
                        const int carry = what < 4 || what == 7 ? full > 255 || full < 0 : c; /* AND, OR, XOR leave it alone */
                        const int32_t n = step();
                        CHECK(m.a == (what == 7 ? V[i] : low));
                        CHECK(m.flags == ((low ? 0 : E8_Z) | (low & 128 ? E8_N : 0) | (carry ? E8_C : 0)));
                        CHECK(n == (how == 0 ? 3 : how == 2 ? 2 : 5));
                    }
                }
            }
        }
    }
    for (int x = 0; x < 256; x += 5) {
        BURN(0x55, 100);
        m.x = (uint8_t)x;
        step();
        CHECK(m.flags == ((x == 100 ? E8_Z : 0) | ((x - 100) & 128 ? E8_N : 0) | (x < 100 ? E8_C : 0)) && m.x == x);
    }
}

static void test_jumps(void)
{
    static const uint8_t need[7][2] = {{0, 0}, {E8_Z, 1}, {E8_Z, 0}, {E8_C, 1}, {E8_C, 0}, {E8_N, 1}, {E8_N, 0}};
    for (int k = 0; k < 7; ++k) {
        for (int f = 0; f < 8; ++f) {
            const uint8_t bytes[3] = {(uint8_t)(0x60 + k), 0x34, 0x02};
            burn(bytes, 3);
            m.flags = (uint8_t)f;
            CHECK(step() == 4);
            CHECK(m.pc == (k == 0 || !!(f & need[k][0]) == need[k][1] ? 0x234 : 3) && m.flags == f);
        }
    }
    /* there and back */
    BURN(0x67, 0x05, 0x00, 0x01, 0x00, 0x05);
    CHECK(step() == 6 && m.pc == 5 && m.sp == 0x8FE);
    CHECK(step() == 4 && m.pc == 3 && m.sp == 0x900);
    CHECK(step() == 2 && m.stop == E8_HALTED && m.pc == 4);
    /* RET without a call */
    BURN(0x05);
    step();
    CHECK(m.stop == E8_STACK);
    /* everything that is not an instruction stops it, and says where */
    int unknown = 0;
    for (int code = 0; code < 256; ++code) {
        if (!e8_length((uint8_t)code)) {
            const uint8_t byte = (uint8_t)code;
            burn(&byte, 1);
            e8_step(&m);
            CHECK(m.stop == E8_NO_CODE && m.pc == 0);
            ++unknown;
        }
    }
    printf("instructions: %d\n", 256 - unknown);
}

static void test_ports_and_interrupts(void)
{
    BURN(0x70, 0x03, 0x71, 0x04, 0x70, 0x0F, 0x71, 0x0F, 0x70, 0x0D, 0x70, 0x0C, 0x71, 0x0D, 0x71, 0x0C, 0x70, 0x10);
    m.in[3] = 200;
    m.keys.at[0] = 'k';
    m.keys.count = 1;
    m.hears.at[0] = 9;
    m.hears.at[1] = 8;
    m.hears.count = 2;
    CHECK(step() == 4 && m.a == 200 && m.flags == E8_N);
    CHECK(step() == 4 && m.out[4] == 200);
    step();
    CHECK(m.a == 'k' && m.keys.count == 0);
    step();
    CHECK(m.screen.count == 1 && m.screen.at[0] == 'k');
    step();
    CHECK(m.a == 2);
    step();
    CHECK(m.a == 9 && m.hears.count == 1 && m.hears.at[0] == 8);
    step();
    step();
    CHECK(m.says.count == 1 && m.says.at[0] == 9 && m.to[0] == 9);
    step();
    CHECK(m.stop == E8_NO_MEMORY); /* there is no port 16 */
    /* an interrupt from outside: to 004 and back, flags as before */
    BURN(0x02, 0x60, 0x09, 0x00, /* EI, JMP 9 */
         0x26, 0x71, 0x02, 0x04, 0x00, /* 004: INC, OUT 2, RTI */
         0x55, 0x00, 0x60, 0x09, 0x00); /* 009: CPX #0, JMP 9 */
    step();
    step();
    step();
    CHECK(m.flags == E8_Z);
    m.line = 1;
    CHECK(e8_step(&m) == 5 && m.pc == 4 && !m.ie && m.sp == 0x8FD);
    step();
    step();
    CHECK(step() == 5 && m.pc == 0x0B && m.flags == E8_Z && m.ie && m.out[2] == 1 && m.sp == 0x900);
    /* not when it is not allowed */
    BURN(0x03, 0x00, 0x00);
    m.line = 1;
    step();
    step();
    CHECK(m.pc == 2 && m.line);
    /* the timer: OUT 14 with 5 is one every 0.05 s. WAI sleeps in between */
    BURN(0x60, 0x0A, 0x00, 0x00, /* JMP 10 */
         0x26, 0x71, 0x02, 0x04, 0x00, 0x00, /* 004 */
         0x10, 0x05, 0x71, 0x0E, 0x10, 0x00, 0x02, /* LDA #5, OUT 14, LDA #0, EI */
         0x06, 0x60, 0x11, 0x00); /* 011: WAI, JMP 011 */
    double used = 0.0;
    for (int i = 0; i < 10; ++i) {
        used += e8_run(&m, 1000.0, 0.1, 1e6);
    }
    NEAR(m.out[2], 20.0, 1.0);
    NEAR(used, 1000.0, 6.0);
    NEAR(m.in[E8_TIMER], 100.0, 1.0);
    tested[0x02] = tested[0x03] = tested[0x04] = tested[0x06] = 1;
}

static void test_programs(void)
{
    /* 200 + 100 with the carry in a second byte */
    BURN(0x10, 200, 0x30, 100, 0x18, 0x00, 0x08, 0x10, 0, 0x34, 0, 0x18, 0x01, 0x08, 0x01);
    e8_run(&m, 1000.0, 1.0, 1e6);
    CHECK(m.stop == E8_HALTED && m.ram[0] == 44 && m.ram[1] == 1);
    /* counts from 0 to 9 and writes the figures */
    BURN(0x10, 0x30, 0x71, 0x0F, 0x26, 0x4C, 0x3A, 0x62, 0x02, 0x00, 0x01);
    e8_run(&m, 1000.0, 1.0, 1e6);
    CHECK(m.stop == E8_HALTED && m.screen.count == 10 && !memcmp(m.screen.at, "0123456789", 10));
    CHECK(m.count == 1 + 10 * 4 + 1);
    /* 13 * 11 by adding, with a call: B is added X times */
    BURN(0x13, 13, 0x15, 11, 0x67, 0x0B, 0x00, 0x18, 0x05, 0x08, 0x01, /* 00B: */ 0x10, 0, 0x32, 0x25, 0x62, 0x0D, 0x00, 0x05);
    e8_run(&m, 1000.0, 1.0, 1e6);
    CHECK(m.stop == E8_HALTED && m.ram[5] == 143);
    /* fills a table and adds it up: 1 + 2 + ... + 16 = 136 */
    BURN(0x15, 0, 0x23, 0x26, 0x19, 0x40, 0x08, 0x24, 0x55, 16, 0x62, 0x02, 0x00,
         0x15, 0, 0x10, 0, 0x33, 0x40, 0x08, 0x24, 0x18, 0x00, 0x08, 0x55, 16, 0x62, 0x11, 0x00, 0x01);
    e8_run(&m, 1000.0, 1.0, 1e6);
    CHECK(m.stop == E8_HALTED && m.ram[0] == 136 && m.ram[0x40] == 1 && m.ram[0x4F] == 16);
    /* never ends: bounded by its clock, and by the budget */
    BURN(0x60, 0x00, 0x00);
    NEAR(e8_run(&m, 1000.0, 1.0, 1e6), 1000.0, 4.0);
    NEAR(e8_run(&m, 1e6, 1.0, 500.0), 500.0, 4.0);
    NEAR(e8_run(&m, 1000.0, 0.1, 1e6), 100.0, 5.0); /* what was not given is not made up for */
    CHECK(e8_run(&m, 0.0, 1.0, 1e6) == 0.0);
    /* reset clears the memory for data and keeps the program */
    m.ram[3] = 9;
    m.a = 9;
    e8_reset(&m);
    CHECK(m.ram[3] == 0 && m.a == 0 && m.rom[0] == 0x60 && m.sp == 0x900);
    const clock_t t0 = clock();
    const double n = e8_run(&m, 1e7, 1.0, 1e7);
    printf("%.0f clocks in %.1f ms\n", n, 1000.0 * (double)(clock() - t0) / CLOCKS_PER_SEC);
}

int main(void)
{
    test_moves();
    test_memory();
    test_reckoning();
    test_jumps();
    test_ports_and_interrupts();
    test_programs();
    tested[0x01] = tested[0x05] = 1;
    for (int i = 0; i < 256; ++i) {
        if (e8_length((uint8_t)i) && !tested[i]) {
            printf("not tested: %02X\n", i);
            CHECK(!"an instruction without a test");
        }
    }
    return DONE("test_computer");
}
