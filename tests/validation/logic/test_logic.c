/*
 * test_logic.c - exhaustive truth-table test for logic.h (VAL-A, Atlas).
 *
 * 26 explicit cases: six binary gates x 4 input pairs + NOT x 2 inputs.
 * Expected values are written out literally (not computed with C operators),
 * so the test does not depend on the logic it checks.
 *
 * No assert(): mismatches are counted and reported through the exit code,
 * so the result is the same with or without -DNDEBUG.
 *
 * Exit codes: 0 = all 26 cases match, 1 = at least one mismatch,
 *             2 = internal self-check failed (case table size).
 */
#include <stdbool.h>
#include <stddef.h>
#include <stdio.h>

#include "logic.h"

typedef enum { G_AND, G_OR, G_XOR, G_NAND, G_NOR, G_XNOR, G_NOT } gate_id;

typedef struct {
    gate_id gate;
    const char *name;
    bool a;
    bool b;        /* ignored for NOT */
    bool expected;
} logic_case;

#define T true
#define F false

/* clang-format off */
static const logic_case CASES[] = {
    /* AND:  a b | y */
    { G_AND,  "AND",  F, F, F }, { G_AND,  "AND",  F, T, F },
    { G_AND,  "AND",  T, F, F }, { G_AND,  "AND",  T, T, T },
    /* OR */
    { G_OR,   "OR",   F, F, F }, { G_OR,   "OR",   F, T, T },
    { G_OR,   "OR",   T, F, T }, { G_OR,   "OR",   T, T, T },
    /* XOR */
    { G_XOR,  "XOR",  F, F, F }, { G_XOR,  "XOR",  F, T, T },
    { G_XOR,  "XOR",  T, F, T }, { G_XOR,  "XOR",  T, T, F },
    /* NAND */
    { G_NAND, "NAND", F, F, T }, { G_NAND, "NAND", F, T, T },
    { G_NAND, "NAND", T, F, T }, { G_NAND, "NAND", T, T, F },
    /* NOR */
    { G_NOR,  "NOR",  F, F, T }, { G_NOR,  "NOR",  F, T, F },
    { G_NOR,  "NOR",  T, F, F }, { G_NOR,  "NOR",  T, T, F },
    /* XNOR */
    { G_XNOR, "XNOR", F, F, T }, { G_XNOR, "XNOR", F, T, F },
    { G_XNOR, "XNOR", T, F, F }, { G_XNOR, "XNOR", T, T, T },
    /* NOT (unary) */
    { G_NOT,  "NOT",  F, F, T }, { G_NOT,  "NOT",  T, F, F },
};
/* clang-format on */

#define EXPECTED_CASES 26u
#define CASE_COUNT (sizeof CASES / sizeof CASES[0])

_Static_assert(sizeof CASES / sizeof CASES[0] == EXPECTED_CASES,
               "truth table must contain exactly 26 cases");

static bool eval(const logic_case *c)
{
    switch (c->gate) {
    case G_AND:  return logic_and(c->a, c->b);
    case G_OR:   return logic_or(c->a, c->b);
    case G_XOR:  return logic_xor(c->a, c->b);
    case G_NAND: return logic_nand(c->a, c->b);
    case G_NOR:  return logic_nor(c->a, c->b);
    case G_XNOR: return logic_xnor(c->a, c->b);
    case G_NOT:  return logic_not(c->a);
    }
    return !c->expected; /* unreachable for valid gate_id: forces a mismatch */
}

int main(void)
{
    unsigned passed = 0u;
    unsigned failed = 0u;

    /* Runtime guard in addition to the compile-time one. */
    if (CASE_COUNT != EXPECTED_CASES) {
        fprintf(stderr, "SELF-CHECK FAIL: %zu cases, expected %u\n",
                (size_t)CASE_COUNT, EXPECTED_CASES);
        return 2;
    }

    for (size_t i = 0; i < CASE_COUNT; ++i) {
        const logic_case *c = &CASES[i];
        const bool got = eval(c);
        const bool ok = (got == c->expected);

        if (c->gate == G_NOT) {
            printf("[%02zu] %-4s a=%d     -> got=%d expected=%d  %s\n", i + 1,
                   c->name, (int)c->a, (int)got, (int)c->expected,
                   ok ? "PASS" : "FAIL");
        } else {
            printf("[%02zu] %-4s a=%d b=%d -> got=%d expected=%d  %s\n", i + 1,
                   c->name, (int)c->a, (int)c->b, (int)got, (int)c->expected,
                   ok ? "PASS" : "FAIL");
        }
        if (ok) { ++passed; } else { ++failed; }
    }

    printf("SUMMARY: %u/%u passed, %u failed\n", passed,
           (unsigned)CASE_COUNT, failed);
    return failed == 0u ? 0 : 1;
}
