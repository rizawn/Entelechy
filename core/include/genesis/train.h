/*
 * genesis/train.h - Entelechy trains (C17).
 *
 * All cars of a train are one mass on one line. Motors push with push - fall * v, a slope with
 * grade; rolling and brakes only ever hold back. The step is implicit in the motors' fall, and the
 * books are exact: change of m v^2 / 2 = work + grade * moved - heat.
 */
#ifndef GENESIS_TRAIN_H
#define GENESIS_TRAIN_H

#ifdef __cplusplus
extern "C" {
#endif

typedef struct train {
    double mass;       /* kg */
    double v;          /* m/s, signed along the line; in and out */
    double push, fall; /* N of all motors at rest, and N less for each m/s */
    double grade;      /* N along the line */
    double hold;       /* N of rolling and brakes, >= 0 */
    double drive;      /* out: m/s before friction; one motor works (push_i - fall_i * drive) * moved */
    double moved;      /* out: m */
    double work, heat; /* out: J from the motors, J into rails and brakes */
} train;

/* One step of dt seconds. Returns 0 when the input makes no sense. */
int train_step(train *t, double dt);

#ifdef __cplusplus
}
#endif

#endif /* GENESIS_TRAIN_H */
