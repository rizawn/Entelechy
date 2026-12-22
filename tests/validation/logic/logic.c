/*
 * logic.c - pure C17 implementation of logic.h (VAL-F, Forge).
 *
 * Seven combinational gates. No globals, no allocation, no I/O, no
 * dependency beyond <stdbool.h>. Every function is total and returns exactly
 * `true` or `false` (never an integer other than 0/1).
 *
 * Each gate is written from its own definition, not as a negation of another
 * gate, so a defect in one gate cannot silently propagate to its complement.
 */
#include "logic.h"

bool logic_and(bool a, bool b)
{
    return a && b;
}

bool logic_or(bool a, bool b)
{
    return a || b;
}

bool logic_not(bool a)
{
    return !a;
}

bool logic_xor(bool a, bool b)
{
    return (a || b) && !(a && b);
}

bool logic_nand(bool a, bool b)
{
    return !a || !b; /* De Morgan: !(a && b) */
}

bool logic_nor(bool a, bool b)
{
    return !a && !b; /* De Morgan: !(a || b) */
}

bool logic_xnor(bool a, bool b)
{
    return (a && b) || (!a && !b);
}
