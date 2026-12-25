/* emachine.c - see genesis/emachine.h for units and the model. Pure C17. */
#include "genesis/emachine.h"

#include <math.h>

static int bad(double x, double lo, double hi) { return !(x >= lo && x <= hi); }

int emach_step(emach *m)
{
    if (m->kind < EMACH_DC_MOTOR || m->kind > EMACH_ALTERNATOR || bad(m->volts, 1.0, 1e6) || bad(m->watts, 0.1, 1e7) ||
        bad(m->omega0, 0.1, 1e4) || bad(m->eff, 0.1, 0.99) || bad(m->v, -1e7, 1e7) || bad(m->hz, 0.0, 1e4) ||
        bad(m->omega, -1e6, 1e6)) {
        return 0;
    }
    m->r = m->x = m->e = m->xm = m->t0 = m->k = m->made_hz = 0.0;
    if (m->kind == EMACH_DC_MOTOR) {
        /* rated: a share eff of the volts is back force, the rest falls in the winding */
        const double amps = m->watts / (m->eff * m->volts);
        const double c = m->eff * m->volts / m->omega0;
        m->r = (1.0 - m->eff) * m->volts / amps;
        m->e = c * m->omega;
        m->t0 = c * m->v / m->r;
        m->k = c * c / m->r;
    } else if (m->kind == EMACH_INDUCTION) {
        const double f = fmax(m->hz, 1.0) / EMACH_HZ;
        const double field = m->omega0 * f; /* rad/s */
        const double x0 = m->volts * m->volts / (2.0 * EMACH_BREAKDOWN * m->watts);
        const double r2 = EMACH_SLIP * x0;
        const double s = fmax(1.0 - fabs(m->omega) / field, 1e-4);
        const double drop = r2 / s, x = x0 * f, z2 = drop * drop + x * x;
        const double t = m->v * m->v * drop / z2 / field;
        /* steep and falling near the field's speed, taken flat where the torque still rises */
        const double slope = m->v * m->v * r2 * (r2 * r2 - x * x * s * s) / (field * field * (r2 * r2 + x * x * s * s) * (r2 * r2 + x * x * s * s));
        m->r = drop;
        m->x = x;
        m->xm = m->volts * m->volts / (EMACH_MAGNET * m->watts) * f;
        m->k = fmax(slope, 0.0);
        m->t0 = t + m->k * fabs(m->omega);
    } else {
        const double amps = m->watts / m->volts, share = m->omega / m->omega0;
        m->r = (1.0 - m->eff) * m->volts / amps;
        m->e = m->volts * (2.0 - m->eff) * share; /* rated volts at the posts under rated load */
        if (m->kind == EMACH_ALTERNATOR) {
            m->made_hz = EMACH_HZ * fabs(share);
            m->x = EMACH_XS * m->volts / amps * fabs(share);
            m->e = m->volts * sqrt((2.0 - m->eff) * (2.0 - m->eff) + EMACH_XS * EMACH_XS) * fabs(share);
        }
    }
    return 1;
}
