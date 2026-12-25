/* Unit tests for genesis/board.h: chips that live on real volts. */
#include <string.h>
#include <time.h>

#include "check.h"
#include "genesis/board.h"

static ana_part p[ANA_MAX_PARTS];
static brd_chip h[BRD_MAX_CHIPS];
static brd_pin pin[BRD_MAX_PINS];
static brd_clock ck[BRD_MAX_CLOCKS];
static dig_gate g[256];
static int32_t gp[1024];
static brd_circuit c;
static ana_state sp[ANA_MAX_PARTS];
static double sv[ANA_MAX_NODES], phase[BRD_MAX_CLOCKS], debt[BRD_MAX_CHIPS], took[BRD_MAX_CHIPS];
static uint8_t sg[256], sl[BRD_MAX_PINS];
static brd_state s = {sp, sv, sg, sl, phase, debt, 0.0};
static brd_part f[ANA_MAX_PARTS];
static brd_result r;
static double trace[20000];

static void fresh(int32_t nodes)
{
    memset(&c, 0, sizeof c);
    c.parts = p;
    c.chips = h;
    c.pins = pin;
    c.clocks = ck;
    c.logic.gates = g;
    c.logic.pins = gp;
    c.nodes = nodes;
}

static int32_t part(int32_t kind, int32_t a, int32_t b, double x, double y)
{
    p[c.part_count] = (ana_part){kind, {a, b, 0, 0, 0}, {x, y, 0, 0, 0}};
    return c.part_count++;
}

/* A chip with one gate: inputs at nodes a and b (-1: none), output at o. */
static void chip(int32_t kind, int32_t a, int32_t b, int32_t o, double low, double high)
{
    brd_chip *x = &h[c.chip_count++];
    const int32_t n = c.logic.nets;
    *x = (brd_chip){1, 0, c.pin_count, b < 0 ? 1 : 2, 0, 1, c.logic.gate_count, 1, 3.0, 50.0, 1e-5, 1e-9};
    pin[c.pin_count++] = (brd_pin){a, n, low, high, low < high};
    if (b >= 0) {
        pin[c.pin_count++] = (brd_pin){b, n + 1, low, high, low < high};
    }
    x->out = c.pin_count;
    pin[c.pin_count++] = (brd_pin){o, n + 2, 0.0, 1.0, 0};
    g[c.logic.gate_count++] = (dig_gate){kind, c.logic.pin_count, b < 0 ? 1 : 2, n + 2, 10};
    gp[c.logic.pin_count++] = n;
    if (b >= 0) {
        gp[c.logic.pin_count++] = n + 1;
    }
    c.logic.nets += 3;
}

static brd_status go(double seconds) { return brd_run(&c, &s, seconds, 100000, f, took, NULL, 0, NULL, 0, &r); }

static void test_one_gate(void)
{
    /* 5 V; an inverter; its input on a switch: 10 kohm up, closed contact down */
    fresh(4);
    part(ANA_SOURCE, 1, 0, 5.0, 0.05);
    part(ANA_RESISTOR, 1, 2, 1e4, 0);
    const int32_t contact = part(ANA_RESISTOR, 2, 0, 1e9, 0);
    const int32_t led = part(ANA_RESISTOR, 3, 0, 1000.0, 0);
    chip(DIG_NOT, 2, -1, 3, 0.3, 0.7);
    pin[0].hold = 0;
    brd_new(&c, &s);
    CHECK(go(0.1) == BRD_OK);
    NEAR(sv[3], 0.0, 1e-3);
    p[contact].p[0] = 0.01;
    CHECK(go(0.1) == BRD_OK);
    NEAR(sv[3], 5.0 * 1000.0 / 1050.0, 0.01); /* 50 ohm inside: an output sags under load */
    CHECK(r.switched == 1);
    NEAR(took[0] + f[led].joules, -f[0].joules - f[1].joules - f[contact].joules, 1e-6); /* all of it out of the supply */
    /* nobody holds the input: unknown, and the output says so */
    p[1].p[0] = p[contact].p[0] = 1e12;
    CHECK(go(0.1) == BRD_OK);
    CHECK(sl[0] == DIG_X && sl[1] == DIG_X);
    /* too little supply: it lets go of everything */
    p[1].p[0] = 1e4;
    p[0].p[0] = 2.0;
    CHECK(go(0.1) == BRD_OK);
    CHECK(sl[1] == DIG_Z);
    NEAR(sv[3], 0.0, 1e-3);
}

static void test_oscillator(void)
{
    /* Schmitt trigger inverter, 10 kohm, 10 uF: thresholds 1/3 and 2/3 give a period of 2 RC ln 2 = 0.1386 s */
    fresh(4);
    part(ANA_SOURCE, 1, 0, 5.0, 0.05);
    part(ANA_CAPACITOR, 2, 0, 1e-5, 0.0);
    part(ANA_RESISTOR, 3, 2, 1e4, 0);
    chip(DIG_NOT, 2, -1, 3, 1.0 / 3.0, 2.0 / 3.0);
    brd_new(&c, &s);
    CHECK(go(0.5) == BRD_OK);
    const int32_t probe = 3;
    const int n = 20000;
    CHECK(brd_run(&c, &s, 4.0, 100000, f, took, &probe, 1, trace, n, &r) == BRD_OK);
    int first = -1, last = -1, ups = 0;
    for (int i = 1; i < n; ++i) {
        if (trace[i - 1] < 2.5 && trace[i] >= 2.5) {
            first = first < 0 ? i : first;
            last = i;
            ++ups;
        }
    }
    CHECK(ups > 20);
    NEAR((last - first) * 4.0 / n / (ups - 1), 0.1386, 0.0045); /* 3 % */
    printf("oscillator: %d solutions for 4 s\n", r.solves);
    CHECK(r.solves < 6000);
    /* cut into slices as the game does it, the frequency stays */
    int edges = 0;
    for (int i = 0; i < 40; ++i) {
        CHECK(go(0.1) == BRD_OK);
        edges += r.switched;
    }
    NEAR(edges, 2.0 * 4.0 / 0.1386, 3.0);
}

/* Two NAND gates that hold each other, switched on with nothing to tell them which way: alike as they are they
   used to change places for ever. */
static void test_latch_at_power_on(void)
{
    fresh(6); /* 0 minus, 1 plus, 2 set, 3 reset, 4 Q, 5 not Q */
    part(ANA_SOURCE, 1, 0, 5.0, 0.05);
    const int32_t set = part(ANA_SOURCE, 2, 0, 5.0, 100.0), reset = part(ANA_SOURCE, 3, 0, 5.0, 100.0);
    chip(DIG_NAND, 2, 5, 4, 0.3, 0.7);
    chip(DIG_NAND, 3, 4, 5, 0.3, 0.7);
    brd_new(&c, &s);
    CHECK(go(0.1) == BRD_OK);
    CHECK((sv[4] > 4.0) != (sv[5] > 4.0));
    CHECK(r.solves < 200);
    for (int k = 0; k < 4; ++k) { /* and does what it is told afterwards */
        const int32_t one = k & 1 ? set : reset;
        p[one].p[0] = 0.0;
        CHECK(go(0.01) == BRD_OK);
        p[one].p[0] = 5.0;
        CHECK(go(0.01) == BRD_OK);
        CHECK((sv[4] > 4.0) == (k & 1) && (sv[5] > 4.0) == !(k & 1));
    }
}

static void test_clock_and_counter(void)
{
    /* a clock of 20 Hz and a chip with a divider by two */
    fresh(4);
    part(ANA_SOURCE, 1, 0, 5.0, 0.05);
    part(ANA_RESISTOR, 3, 0, 1e4, 0);
    h[0] = (brd_chip){1, 0, 0, 0, 0, 1, 0, 0, 3.0, 50.0, 1e-5, 1e-9};
    pin[0] = (brd_pin){2, 0, 0, 1, 0};
    h[1] = (brd_chip){1, 0, 1, 1, 2, 1, 0, 3, 3.0, 50.0, 1e-5, 1e-9};
    pin[1] = (brd_pin){2, 1, 0.3, 0.7, 0};
    pin[2] = (brd_pin){3, 2, 0, 1, 0};
    c.chip_count = 2;
    c.pin_count = 3;
    ck[0] = (brd_clock){0, 0, 20.0};
    c.clock_count = 1;
    c.logic.nets = 5;
    g[0] = (dig_gate){DIG_DFF, 0, 2, 2, 10}; /* D is its own inverse: needs a start, from a net that is not known */
    gp[0] = 3;
    gp[1] = 1;
    g[1] = (dig_gate){DIG_NOT, 2, 1, 3, 10};
    gp[2] = 2;
    g[2] = (dig_gate){DIG_ZERO, 3, 0, 4, 10};
    c.logic.gate_count = 3;
    c.logic.pin_count = 3;
    brd_new(&c, &s);
    CHECK(go(1.0) == BRD_OK);
    CHECK(sl[2] == DIG_X); /* never reset, never known */
    sg[0] = DIG_L | DIG_L << 2 | DIG_X << 4; /* as after a reset */
    CHECK(go(1.0) == BRD_OK);
    CHECK(sl[2] != DIG_X);
    NEAR(r.switched, 60.0, 2.0); /* 40 edges of the clock, 20 of the divider */
    /* no supply, no clock */
    p[0].p[0] = 0.0;
    CHECK(go(1.0) == BRD_OK && r.switched <= 2);
    CHECK(go(1.0) == BRD_OK && r.switched == 0);
}

/* A transformer's 12 V at 50 Hz, a bridge, 1000 uF, a regulator for 5 V and a load of 50 ohm. */
static void test_power_supply(void)
{
    const int32_t nodes[2] = {3, 5};
    static double y[4000];
    fresh(6);
    part(ANA_SOURCE, 1, 2, 0.0, 0.5);
    p[0].p[3] = 16.97;
    p[0].p[4] = 50.0;
    static const int32_t d[4][2] = {{1, 3}, {2, 3}, {4, 1}, {4, 2}};
    for (int i = 0; i < 4; ++i) {
        p[c.part_count++] = (ana_part){ANA_DIODE, {d[i][0], d[i][1], 0, 0, 0}, {1e-9, 1.8, 0.05, 0.0, 0.0}};
    }
    part(ANA_CAPACITOR, 3, 4, 1e-3, 0.05);
    p[c.part_count++] = (ana_part){ANA_REGULATOR, {3, 4, 5, 0, 0}, {5.0, 1.5, 0.05, 1.0, 0.005}};
    const int32_t load = part(ANA_RESISTOR, 5, 4, 50.0, 0);
    brd_new(&c, &s);
    for (int i = 0; i < 5; ++i) {
        CHECK(go(0.1) == BRD_OK);
    }
    CHECK(brd_run(&c, &s, 0.1, 100000, f, took, nodes, 2, y, 2000, &r) == BRD_OK);
    double low = 1e9, high = -1e9;
    for (int i = 0; i < 2000; ++i) {
        low = fmin(low, y[2 * i] - sv[4]);
        high = fmax(high, y[2 * i] - sv[4]);
    }
    NEAR(f[load].volts, 5.0, 0.02);
    NEAR(f[load].rms, 5.0, 0.02);
    NEAR(f[0].rms, 12.0, 0.4);
    double sum = 0.0;
    for (int i = 0; i < c.part_count; ++i) {
        sum += f[i].joules;
    }
    NEAR(sum, 0.0, 1e-6);                             /* nothing out of nowhere */
    CHECK(f[load].joules < -0.6 * f[0].joules);       /* most of it burns in the regulator and diodes */
    printf("power supply: %d solutions for 0.1 s at 50 Hz\n", r.solves);
    CHECK(r.solves < 900);
    /* a square wave of 10 Hz: as long up as down */
    fresh(2);
    part(ANA_SOURCE, 1, 0, 1.0, 1.0);
    p[0].p[3] = 2.0;
    p[0].p[4] = -10.0;
    part(ANA_RESISTOR, 1, 0, 1e6, 0.0);
    brd_new(&c, &s);
    CHECK(go(1.0) == BRD_OK);
    NEAR(f[1].volts, 1.0, 1e-3);
    NEAR(f[1].rms, sqrt(5.0), 1e-3);
    CHECK(r.solves < 200);
}

static void test_transistor_gate(void)
{
    /* NAND of two transistors in a row drives an LED, and a chip reads it */
    fresh(9);
    part(ANA_SOURCE, 1, 0, 5.0, 0.05);
    part(ANA_RESISTOR, 1, 2, 1000.0, 0);
    p[c.part_count++] = (ana_part){ANA_NPN, {3, 2, 4, 0, 0}, {1e-14, 100, 2, 0.5, 0}};
    p[c.part_count++] = (ana_part){ANA_NPN, {5, 4, 0, 0, 0}, {1e-14, 100, 2, 0.5, 0}};
    part(ANA_RESISTOR, 6, 3, 1e4, 0);
    part(ANA_RESISTOR, 7, 5, 1e4, 0);
    const int32_t a = part(ANA_SOURCE, 6, 0, 0.0, 1.0), b = part(ANA_SOURCE, 7, 0, 0.0, 1.0);
    chip(DIG_BUF, 2, -1, 8, 0.3, 0.7);
    pin[0].hold = 0;
    brd_new(&c, &s);
    for (int m = 0; m < 4; ++m) {
        p[a].p[0] = m & 1 ? 5.0 : 0.0;
        p[b].p[0] = m & 2 ? 5.0 : 0.0;
        CHECK(go(0.1) == BRD_OK);
        CHECK(sl[1] == (m == 3 ? DIG_L : DIG_H));
    }
}

static void test_trouble(void)
{
    /* two outputs against each other: neither high nor low, and it costs power */
    fresh(5);
    part(ANA_SOURCE, 1, 0, 5.0, 0.05);
    part(ANA_RESISTOR, 1, 2, 1.0, 0);
    part(ANA_RESISTOR, 3, 0, 1.0, 0);
    chip(DIG_BUF, 2, -1, 4, 0.3, 0.7);
    chip(DIG_BUF, 3, -1, 4, 0.3, 0.7);
    chip(DIG_BUF, 4, -1, 2, 0.3, 0.7); /* reads the quarrel */
    pin[4].hold = 0;
    c.chip_count = 3;
    brd_new(&c, &s);
    CHECK(go(0.1) == BRD_OK);
    NEAR(sv[4], 2.5, 0.05);
    CHECK(sl[4] == DIG_X);
    CHECK(-f[0].amps > 0.045);
    /* an inverter that drives itself: bounded, and told */
    fresh(3);
    part(ANA_SOURCE, 1, 0, 5.0, 0.05);
    chip(DIG_NOT, 2, -1, 2, 0.5, 0.5);
    brd_new(&c, &s);
    sv[1] = 5.0;
    const brd_status x = brd_run(&c, &s, 0.1, 2000, f, took, NULL, 0, NULL, 0, &r);
    CHECK(x == BRD_RESTLESS || x == BRD_BEHIND || x == BRD_OK);
    CHECK(r.solves < 2200);
    /* bad descriptions */
    pin[0].node = 77;
    CHECK(go(0.1) == BRD_ERR_VALUE);
    pin[0].node = 2;
    c.chip_count = BRD_MAX_CHIPS + 1;
    CHECK(go(0.1) == BRD_ERR_SIZE);
    c.chip_count = 1;
    h[0].gate = 5;
    CHECK(go(0.1) == BRD_ERR_VALUE);
}

static void test_speed(void)
{
    static const int sizes[3] = {100, 500, 1000};
    for (int k = 0; k < 3; ++k) {
        /* stages of a transistor, two resistors, a capacitor, an LED: five parts for two nodes and a half */
        const int stages = sizes[k] / 5;
        fresh(2 + 2 * stages);
        part(ANA_SOURCE, 1, 0, 9.0, 0.05);
        for (int i = 0; i < stages; ++i) {
            const int32_t b = 2 + 2 * i, col = b + 1;
            part(ANA_RESISTOR, i ? col - 2 : 1, b, 2.2e4, 0);
            part(ANA_RESISTOR, 1, col, 1000.0, 0);
            p[c.part_count++] = (ana_part){ANA_NPN, {b, col, 0, 0, 0}, {1e-14, 100, 2, 0.5, 0}};
            part(ANA_CAPACITOR, col, 0, 1e-6, 0.0);
            p[c.part_count++] = (ana_part){ANA_DIODE, {col, 0, 0, 0, 0}, {1e-18, 2.0, 5.0, 0, 0}};
        }
        brd_new(&c, &s);
        const clock_t t0 = clock();
        const brd_status x = go(0.1);
        const double ms = 1000.0 * (double)(clock() - t0) / CLOCKS_PER_SEC;
        const int32_t begin = r.solves;
        const clock_t t1 = clock();
        CHECK(x == BRD_OK && go(0.1) == BRD_OK);
        printf("%d parts, %d nodes: switching on %.1f ms (%d solutions), then %.2f ms for a tenth of a second (%d)\n", c.part_count, c.nodes, ms,
               begin, 1000.0 * (double)(clock() - t1) / CLOCKS_PER_SEC, r.solves);
    }
}

/* Two transistors that switch each other off through capacitors: the oldest oscillator. */
static void test_multivibrator(void)
{
    /* 1 plus, 2 and 3 collectors, 4 and 5 bases, 0 minus */
    for (int round = 0; round < 3; ++round) {
        const double rb[2] = {round == 1 ? 47000.0 : 100000.0, 100000.0}, cap = round == 2 ? 1e-6 : 1e-5;
        fresh(6);
        part(ANA_SOURCE, 1, 0, 9.0, 0.05);
        part(ANA_RESISTOR, 1, 2, 1000.0, 0.0);
        part(ANA_RESISTOR, 1, 3, 1000.0, 0.0);
        part(ANA_RESISTOR, 1, 4, rb[0], 0.0);
        part(ANA_RESISTOR, 1, 5, rb[1] * 1.03, 0.0);
        part(ANA_CAPACITOR, 2, 5, cap, 0.1);
        part(ANA_CAPACITOR, 3, 4, cap, 0.1);
        p[c.part_count++] = (ana_part){ANA_NPN, {4, 2, 0, 0, 0}, {1e-14, 200.0, 4.0, 0.8, 0.0}};
        p[c.part_count++] = (ana_part){ANA_NPN, {5, 3, 0, 0, 0}, {1e-14, 200.0, 4.0, 0.8, 0.0}};
        brd_new(&c, &s);
        CHECK(go(1.0) == BRD_OK);
        int turns = 0, was = sv[2] > 4.5, high = 0;
        int32_t solves = 0;
        const double each = 0.005 * cap / 1e-5;
        for (int i = 0; i < 2000; ++i) {
            CHECK(go(each) == BRD_OK);
            solves += r.solves;
            const int now = sv[2] > 4.5;
            turns += now && !was;
            high += now;
            was = now;
        }
        const double period = 0.6931 * cap * (rb[0] + rb[1] * 1.03), want = 2000.0 * each / period;
        printf("multivibrator %d: %d turns, expected %.1f, high %.2f of the time, %d solutions\n", round, turns, want, high / 2000.0, solves);
        CHECK(fabs(turns - want) < 0.12 * want + 1.0);
        CHECK(high > 400 && high < 1600);
    }
}

int main(void)
{
    test_one_gate();
    test_oscillator();
    test_latch_at_power_on();
    test_clock_and_counter();
    test_power_supply();
    test_multivibrator();
    test_transistor_gate();
    test_trouble();
    test_speed();
    return DONE("test_board");
}
