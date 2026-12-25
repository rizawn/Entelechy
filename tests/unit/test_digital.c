/* Unit tests for genesis/digital.h: every truth table, every transition, and the ways it can go wrong. */
#include <string.h>
#include <time.h>

#include "check.h"
#include "genesis/digital.h"

enum { L = DIG_L, H = DIG_H, X = DIG_X, Z = DIG_Z };

static dig_gate g[DIG_MAX_GATES];
static int32_t pins[DIG_MAX_PINS], used;
static uint8_t st[DIG_MAX_GATES], in[DIG_MAX_NETS], net[DIG_MAX_NETS];
static dig_circuit c;
static dig_result r;

static void fresh(int32_t nets)
{
    c = (dig_circuit){g, pins, 0, 0, nets};
    used = 0;
    memset(st, DIG_NEW, sizeof st);
    memset(in, DIG_Z, sizeof in);
}

/* A gate with up to four inputs, -1 for none. */
static void gate(int32_t kind, int32_t out, int32_t a, int32_t b, int32_t d, int32_t e)
{
    const int32_t from[4] = {a, b, d, e};
    dig_gate *x = &g[c.gate_count++];
    *x = (dig_gate){kind, used, 0, out, 10};
    for (int i = 0; i < 4 && from[i] >= 0; ++i) {
        pins[used++] = from[i];
        ++x->count;
    }
    c.pin_count = used;
}

static dig_status run(void) { return dig_run(&c, st, in, 1000000, 100000, net, &r); }

/* 0 low, 1 high, 2 unknown: the answer that is right whatever the unknown inputs are, else unknown. */
static int expected(int kind, const int *v, int n)
{
    int seen = 0;
    for (int m = 0; m < 1 << n; ++m) {
        int ones = 0, fits = 1;
        for (int i = 0; i < n; ++i) {
            const int bit = m >> i & 1;
            fits &= v[i] == X || v[i] == bit;
            ones += bit;
        }
        if (fits) {
            const int all = ones == n, any = ones > 0, odd = ones & 1;
            const int y[8] = {any, !any, all, any, !all, !any, odd, !odd};
            seen |= 1 << y[kind];
        }
    }
    return seen == 1 ? L : seen == 2 ? H : X;
}

static void test_truth_tables(void)
{
    int rows = 0;
    for (int kind = DIG_BUF; kind <= DIG_XNOR; ++kind) {
        for (int n = kind <= DIG_NOT ? 1 : 2; n <= (kind <= DIG_NOT ? 1 : 4); ++n) {
            int total = 1;
            for (int i = 0; i < n; ++i) {
                total *= 3;
            }
            for (int m = 0; m < total; ++m) {
                int v[4], x = m;
                fresh(5);
                gate(kind, 4, 0, n > 1 ? 1 : -1, n > 2 ? 2 : -1, n > 3 ? 3 : -1);
                for (int i = 0; i < n; ++i, x /= 3) {
                    v[i] = x % 3;
                    in[i] = (uint8_t)(v[i] == X && m & 1 ? Z : v[i]); /* loose counts as unknown */
                }
                CHECK(run() == DIG_OK && net[4] == expected(kind, v, n));
                ++rows;
            }
        }
    }
    printf("rows of truth tables: %d\n", rows);
    /* eight inputs, all 256 rows */
    for (int kind = DIG_AND; kind <= DIG_XNOR; ++kind) {
        fresh(9);
        g[0] = (dig_gate){kind, 0, 8, 8, 5};
        c.gate_count = 1;
        c.pin_count = 8;
        for (int i = 0; i < 8; ++i) {
            pins[i] = i;
        }
        for (int m = 0; m < 256; ++m) {
            int v[8];
            for (int i = 0; i < 8; ++i) {
                in[i] = (uint8_t)(v[i] = m >> i & 1);
            }
            CHECK(run() == DIG_OK && net[8] == expected(kind, v, 8));
        }
    }
}

static void test_buses(void)
{
    /* two drivers on one line */
    fresh(5);
    gate(DIG_TRI, 4, 0, 1, -1, -1);
    gate(DIG_TRI, 4, 2, 3, -1, -1);
    for (int m = 0; m < 16; ++m) {
        for (int i = 0; i < 4; ++i) {
            in[i] = (uint8_t)(m >> i & 1);
        }
        const int a = in[1], b = in[3];
        CHECK(run() == DIG_OK);
        CHECK(net[4] == (a && b ? (in[0] == in[2] ? in[0] : X) : a ? in[0] : b ? in[2] : Z));
        CHECK(r.conflicts == (a && b && in[0] != in[2]));
    }
    /* a choice between two, also while the choice is not known */
    fresh(4);
    gate(DIG_MUX, 3, 0, 1, 2, -1);
    for (int m = 0; m < 27; ++m) {
        in[0] = (uint8_t)(m % 3);
        in[1] = (uint8_t)(m / 3 % 3);
        in[2] = (uint8_t)(m / 9);
        CHECK(run() == DIG_OK && net[3] == (in[2] == L ? in[0] : in[2] == H ? in[1] : in[0] == in[1] ? in[0] : X));
    }
}

static void clock_up(int32_t n)
{
    in[n] = L;
    run();
    in[n] = H;
    run();
}

static void test_memories(void)
{
    /* set, reset, keep; both at once is unknown */
    fresh(3);
    gate(DIG_SR, 2, 0, 1, -1, -1);
    in[0] = in[1] = L;
    run();
    CHECK(net[2] == X); /* nobody ever told it */
    in[0] = H;
    run();
    CHECK(net[2] == H);
    in[0] = L;
    run();
    CHECK(net[2] == H);
    in[1] = H;
    run();
    CHECK(net[2] == L);
    in[1] = L;
    run();
    CHECK(net[2] == L);
    in[0] = in[1] = H;
    run();
    CHECK(net[2] == X);
    /* a latch follows while it is open */
    fresh(3);
    gate(DIG_LATCH, 2, 0, 1, -1, -1);
    in[1] = H;
    in[0] = H;
    run();
    CHECK(net[2] == H);
    in[0] = L;
    run();
    CHECK(net[2] == L);
    in[1] = L;
    run();
    in[0] = H;
    run();
    CHECK(net[2] == L);
    /* a flip-flop only looks when the clock rises */
    fresh(4);
    gate(DIG_DFF, 3, 0, 1, 2, -1);
    in[2] = L;
    in[0] = H;
    clock_up(1);
    CHECK(net[3] == H);
    in[0] = L;
    run();
    CHECK(net[3] == H);
    in[1] = L;
    run();
    CHECK(net[3] == H);
    in[1] = H;
    run();
    CHECK(net[3] == L);
    in[0] = H;
    clock_up(1);
    in[2] = H;
    run();
    CHECK(net[3] == L); /* reset at once, without a clock */
    clock_up(1);
    CHECK(net[3] == L);
    in[2] = Z; /* loose reset: what it holds is not certain any more, unless it is low anyway */
    run();
    CHECK(net[3] == L);
    clock_up(1);
    CHECK(net[3] == X);
    /* JK: all four rows from both states */
    for (int m = 0; m < 8; ++m) {
        fresh(5);
        gate(DIG_JK, 4, 0, 1, 2, 3);
        const int j = m & 1, k = m >> 1 & 1, q = m >> 2;
        in[3] = L;
        in[0] = (uint8_t)q;
        in[1] = (uint8_t)!q;
        clock_up(2);
        CHECK(net[4] == q);
        in[0] = (uint8_t)j;
        in[1] = (uint8_t)k;
        clock_up(2);
        CHECK(net[4] == (j && k ? !q : j ? 1 : k ? 0 : q));
    }
    /* T */
    fresh(4);
    gate(DIG_TFF, 3, 0, 1, 2, -1);
    in[2] = H;
    in[0] = H;
    run();
    in[2] = L;
    for (int i = 1; i < 6; ++i) {
        clock_up(1);
        CHECK(net[3] == (i & 1));
    }
    in[0] = L;
    clock_up(1);
    CHECK(net[3] == H);
}

/* Adds bit by bit: half adders and an OR for each. a at 0.., b at n.., carry in 2n, sum from 2n+1. */
static int32_t adder(int32_t n)
{
    int32_t carry = 2 * n, next = 3 * n + 1;
    for (int32_t i = 0; i < n; ++i) {
        const int32_t x = next++, y = next++, z = next++, out = next++;
        gate(DIG_XOR, x, i, n + i, -1, -1);
        gate(DIG_AND, y, i, n + i, -1, -1);
        gate(DIG_XOR, 2 * n + 1 + i, x, carry, -1, -1);
        gate(DIG_AND, z, x, carry, -1, -1);
        gate(DIG_OR, out, y, z, -1, -1);
        carry = out;
    }
    return carry;
}

static void test_circuits(void)
{
    fresh(64);
    const int32_t carry = adder(4);
    for (int m = 0; m < 512; ++m) {
        for (int i = 0; i < 9; ++i) {
            in[i] = (uint8_t)(m >> i & 1);
        }
        CHECK(run() == DIG_OK);
        int sum = net[carry] << 4;
        for (int i = 0; i < 4; ++i) {
            sum |= net[9 + i] << i;
        }
        CHECK(sum == (m & 15) + (m >> 4 & 15) + (m >> 8));
    }
    /* counter of 8 bits that turns over: all bits on one clock */
    fresh(64);
    int32_t all = 10;
    gate(DIG_ONE, all, -1, -1, -1, -1);
    for (int32_t i = 0; i < 8; ++i) {
        gate(DIG_TFF, 20 + i, all, 0, 1, -1);
        gate(DIG_AND, 40 + i, all, 20 + i, -1, -1);
        all = 40 + i;
    }
    in[1] = H;
    in[0] = L;
    run();
    in[1] = L;
    for (int i = 1; i < 520; ++i) {
        clock_up(0);
        int v = 0;
        for (int k = 0; k < 8; ++k) {
            v |= net[20 + k] << k;
        }
        CHECK(v == (i & 255));
    }
    /* shift register: a bit moves one place for each clock, not through all of them at once */
    fresh(16);
    for (int32_t i = 0; i < 4; ++i) {
        gate(DIG_DFF, 3 + i, i ? 2 + i : 0, 1, 2, -1);
    }
    in[2] = H;
    run();
    in[2] = L;
    in[0] = H;
    clock_up(1);
    in[0] = L;
    for (int i = 0; i < 4; ++i) {
        for (int k = 0; k < 4; ++k) {
            CHECK(net[3 + k] == (k == i));
        }
        clock_up(1);
    }
    /* a latch made of two NAND gates behaves like the one that is built in */
    fresh(4);
    gate(DIG_NAND, 2, 0, 3, -1, -1);
    gate(DIG_NAND, 3, 1, 2, -1, -1);
    in[0] = L;
    in[1] = H;
    CHECK(run() == DIG_OK && net[2] == H && net[3] == L);
    in[0] = H;
    CHECK(run() == DIG_OK && net[2] == H);
    in[1] = L;
    CHECK(run() == DIG_OK && net[2] == L);
    in[1] = H;
    CHECK(run() == DIG_OK && net[2] == L && net[3] == H);
}

static void test_time_and_trouble(void)
{
    /* delay: the answer comes after 10 ns for each gate, not before */
    fresh(4);
    gate(DIG_NOT, 1, 0, -1, -1, -1);
    gate(DIG_NOT, 2, 1, -1, -1, -1);
    gate(DIG_NOT, 3, 2, -1, -1, -1);
    in[0] = L;
    CHECK(run() == DIG_OK && net[3] == H && r.ns == 30);
    in[0] = H;
    CHECK(dig_run(&c, st, in, 25, 1000, net, &r) == DIG_OK);
    CHECK(net[2] == H && net[3] == H); /* the third has not heard of it yet */
    CHECK(run() == DIG_OK && net[3] == L);
    /* a ring of three never rests: it ends with the time or with the budget, and says which */
    fresh(3);
    gate(DIG_NAND, 0, 2, 3 - 1, -1, -1);
    gate(DIG_NOT, 1, 0, -1, -1, -1);
    gate(DIG_NOT, 2, 1, -1, -1, -1);
    memset(st, DIG_L | DIG_X << 2 | DIG_X << 4, 3);
    st[1] = DIG_H | DIG_X << 2 | DIG_X << 4; /* one change on its way round; with all three low there would be three */
    CHECK(dig_run(&c, st, in, 1000, 1000000, net, &r) == DIG_OK);
    CHECK(r.events > 90 && r.events < 110); /* one change every 10 ns */
    CHECK(dig_run(&c, st, in, 1000000000, 5000, net, &r) == DIG_RESTLESS && r.events >= 5000);
    /* a pulse shorter than the delay does not get through */
    fresh(3);
    gate(DIG_NOT, 1, 0, -1, -1, -1);
    g[0].delay = 3;
    gate(DIG_AND, 2, 0, 1, -1, -1); /* would be high for 3 ns */
    in[0] = L;
    run();
    in[0] = H;
    CHECK(run() == DIG_OK && r.events == 1 && net[2] == L);
    /* what is wrong is refused */
    fresh(2);
    gate(DIG_AND, 1, 0, -1, -1, -1);
    CHECK(run() == DIG_ERR_VALUE);
    fresh(2);
    gate(DIG_NOT, 5, 0, -1, -1, -1);
    CHECK(run() == DIG_ERR_VALUE);
    fresh(2);
    gate(DIG_NOT, 1, 0, -1, -1, -1);
    g[0].delay = 0;
    CHECK(run() == DIG_ERR_VALUE);
    c.gate_count = DIG_MAX_GATES + 1;
    CHECK(run() == DIG_ERR_SIZE);
}

static void test_speed(void)
{
    /* 500 four-bit adders, 10000 gates would not fit: 400 of them, 8000 gates */
    fresh(DIG_MAX_NETS);
    int32_t base = 9;
    for (int k = 0; k < 400; ++k) {
        int32_t carry = 8;
        for (int32_t i = 0; i < 4; ++i) {
            gate(DIG_XOR, base, i, 4 + i, -1, -1);
            gate(DIG_AND, base + 1, i, 4 + i, -1, -1);
            gate(DIG_XOR, base + 2, base, carry, -1, -1);
            gate(DIG_AND, base + 3, base, carry, -1, -1);
            gate(DIG_OR, base + 4, base + 1, base + 3, -1, -1);
            carry = base + 4;
            base += 5;
        }
    }
    const clock_t t0 = clock();
    int64_t events = 0;
    for (int m = 0; m < 100; ++m) {
        for (int i = 0; i < 9; ++i) {
            in[i] = (uint8_t)((m * 37) >> i & 1);
        }
        CHECK(run() == DIG_OK);
        events += r.events;
    }
    const double ms = 1000.0 * (double)(clock() - t0) / CLOCKS_PER_SEC;
    printf("8000 gates, 100 rounds: %.1f ms, %.0f ns an event\n", ms, 1e6 * ms / (double)events);
}

int main(void)
{
    test_truth_tables();
    test_buses();
    test_memories();
    test_circuits();
    test_time_and_trouble();
    test_speed();
    return DONE("test_digital");
}
