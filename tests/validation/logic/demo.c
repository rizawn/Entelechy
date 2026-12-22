/*
 * demo.c - Terminal visualization of the seven Entelechy logic gates.
 * Task: VAL-P (Prism). Validation-only; not production code.
 * Uses only the public API in logic.h. Pure C17, no platform APIs.
 *
 * Usage: demo            plain ASCII output
 *        demo --color    ANSI colored lamps (ON green, OFF dim)
 */
#include <stdbool.h>
#include <stdio.h>
#include <string.h>

#include "logic.h"

typedef bool (*binary_gate_fn)(bool, bool);

typedef struct {
    const char *name;
    const char *symbol;
    binary_gate_fn fn;
} binary_gate;

static bool use_color = false;

static const char *lamp(bool v)
{
    if (use_color) {
        return v ? "\x1b[1;32m[#] ON \x1b[0m" : "\x1b[2m[ ] OFF\x1b[0m";
    }
    return v ? "[#] ON " : "[ ] OFF";
}

static void print_binary(const binary_gate *g)
{
    printf("\n  %s  (Q = A %s B)\n", g->name, g->symbol);
    printf("        +-----+\n");
    printf("   A ---|     |\n");
    printf("        | %-4s|--- Q\n", g->name);
    printf("   B ---|     |\n");
    printf("        +-----+\n");
    printf("   +---+---+---------+\n");
    printf("   | A | B |    Q    |\n");
    printf("   +---+---+---------+\n");
    for (int a = 0; a <= 1; ++a) {
        for (int b = 0; b <= 1; ++b) {
            bool q = g->fn(a != 0, b != 0);
            printf("   | %d | %d | %s |\n", a, b, lamp(q));
        }
    }
    printf("   +---+---+---------+\n");
}

static void print_not(void)
{
    printf("\n  NOT  (Q = !A)\n");
    printf("        +-----+\n");
    printf("   A ---| NOT |o-- Q\n");
    printf("        +-----+\n");
    printf("   +---+---------+\n");
    printf("   | A |    Q    |\n");
    printf("   +---+---------+\n");
    for (int a = 0; a <= 1; ++a) {
        printf("   | %d | %s |\n", a, lamp(logic_not(a != 0)));
    }
    printf("   +---+---------+\n");
}

int main(int argc, char **argv)
{
    for (int i = 1; i < argc; ++i) {
        if (strcmp(argv[i], "--color") == 0) {
            use_color = true;
        }
    }

    static const binary_gate gates[] = {
        {"AND",  "AND",  logic_and},
        {"OR",   "OR",   logic_or},
        {"XOR",  "XOR",  logic_xor},
        {"NAND", "NAND", logic_nand},
        {"NOR",  "NOR",  logic_nor},
        {"XNOR", "XNOR", logic_xnor},
    };
    const int gate_count = (int)(sizeof gates / sizeof gates[0]);

    printf("ENTELECHY LOGIC GATES - terminal demo (VAL-P, Prism)\n");
    printf("====================================================\n");

    print_not();
    for (int i = 0; i < gate_count; ++i) {
        print_binary(&gates[i]);
    }

    printf("\nShown: %d gates (1 unary + %d binary), %d rows total.\n",
           gate_count + 1, gate_count, 2 + gate_count * 4);
    return 0;
}
