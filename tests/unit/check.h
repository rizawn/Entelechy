/* Shared by the unit tests of the electronics. */
#ifndef ENTELECHY_CHECK_H
#define ENTELECHY_CHECK_H

#include <math.h>
#include <stdio.h>

static unsigned g_checks = 0, g_failed = 0;
#define CHECK(cond)                                                    \
    do {                                                               \
        ++g_checks;                                                    \
        if (!(cond)) {                                                 \
            ++g_failed;                                                \
            printf("FAIL %s:%d: %s\n", __FILE__, __LINE__, #cond);     \
        }                                                              \
    } while (0)
#define NEAR(a, b, eps)                                                                                              \
    do {                                                                                                             \
        const double x_ = (a), y_ = (b);                                                                             \
        ++g_checks;                                                                                                  \
        if (!(fabs(x_ - y_) <= (eps))) {                                                                             \
            ++g_failed;                                                                                              \
            printf("FAIL %s:%d: %s = %.9g, expected %.9g within %g\n", __FILE__, __LINE__, #a, x_, y_, (double)(eps)); \
        }                                                                                                            \
    } while (0)
#define DONE(name) (printf("%s SUMMARY: %u checks, %u failed\n", name, g_checks, g_failed), g_failed ? 1 : 0)

#endif
