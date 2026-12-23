/*
 * genesis/plant.h - Entelechy fluids, fire, steam and pilot direct current (C17).
 *
 * GAME ABSTRACTIONS, not engineering data: pressures are a fill fraction, the energy content of
 * steam is a balance number, nothing here may be used to size real equipment. What is real is the
 * bookkeeping: every call returns where each litre and joule went, and the sums close.
 * Units: litres, joules, watts, metres, volts, amperes. No allocation, no global state.
 */
#ifndef GENESIS_PLANT_H
#define GENESIS_PLANT_H

#include <stdint.h>

#ifdef __cplusplus
extern "C" {
#endif

#define PLANT_DT 0.1 /* fixed step, s */
#define PLANT_MAX_NODES 2048
#define PLANT_MAX_EDGES 4096
#define PLANT_WATER_WEIGHT 9.81 /* N per litre */

#define PLANT_BOILER_WATER_L 20.0
#define PLANT_BOILER_DRY_L 1.0
#define PLANT_BOILER_STEAM_J 80000.0
#define PLANT_BOILER_BURN_W 3200.0
#define PLANT_BOILER_EFF 0.75
#define PLANT_BOILER_LOSS_W 40.0   /* at the boil */
#define PLANT_HEAT_J_L 12000.0     /* cold water to the boil */
#define PLANT_STEAM_J_L 272000.0   /* carried by the steam of one litre */

#define PLANT_FIRE_HEAT_J 200000.0
#define PLANT_FIRE_HOT 0.5 /* fill at which work starts */
#define PLANT_FIRE_BURN_W 4000.0
#define PLANT_FIRE_WORK_W 2400.0
#define PLANT_FIRE_LOSS_W 300.0 /* when full */

typedef enum plant_status {
    PLANT_OK = 0,
    PLANT_ERR_SIZE = -2,
    PLANT_ERR_VALUE = -3,
    PLANT_TWO_SOURCES = -21 /* per node: more than one source on one electrical island */
} plant_status;

/* ---- Flow of one medium between vessels. Level = base + span * amount / cap. --------------- */

typedef struct plant_vessel {
    double cap;    /* 0 = endless (a lake): the level is `base`, it never fills or empties */
    double amount; /* litres of water, or joules of steam */
    double base, span;
    double leak;   /* lost per second when full, in proportion to the fill */
    double leaked; /* out: lost in this step */
} plant_vessel;

typedef enum plant_edge_kind {
    PLANT_PIPE = 0, /* both ways, towards the lower level */
    PLANT_HOSE = 1, /* the same over a crest: above the source level it must stay full of water */
    PLANT_PUMP = 2  /* a to b, `rate` = amount wanted in this step, `max` = highest lift */
} plant_edge_kind;

typedef struct plant_edge {
    int32_t a, b, kind;
    double rate;  /* per second and unit of level difference; 0 = shut */
    double max;   /* per second */
    double crest, volume;
    double fill;  /* in and out: water inside the hose */
    double moved; /* out: a to b, negative the other way */
    double extra; /* out: hose = spilled when air got in, pump = lift in metres */
} plant_edge;

plant_status plant_flow_step(plant_vessel *v, int32_t vessels, plant_edge *e, int32_t edges);

/* ---- Boiler: burnt = change of heat + change of steam + lost. Water boiled off is reported. - */

typedef struct plant_boiler {
    double water, heat, steam, fuel;
    double burnt, lost, boiled; /* out */
} plant_boiler;

plant_status plant_boiler_step(plant_boiler *b, int32_t damper_open, double scale);

/* ---- Kiln or furnace: burnt = change of heat + work + lost. --------------------------------- */

typedef struct plant_fire {
    double fuel, heat;
    double burnt, work, lost; /* out */
} plant_fire;

/* scale: size in small ones, for bigger boilers and furnaces; everything grows with it.
   wants: there is a charge to work on; without one the fire is banked and burns nothing. */
plant_status plant_fire_step(plant_fire *f, int32_t wants, double scale);

/* ---- Direct current: loads are conductances, each edge a pair of wires (out and back). ------ */

typedef struct plant_terminal {
    double load;    /* S */
    double volts;   /* in: > 0 for a source at this voltage; out: voltage found */
    double cap;     /* W a source can give; when the loads want more, the voltage sags */
    double wanted;  /* out, sources: W the island would take at full voltage */
    double given;   /* out, sources: W put in */
    int32_t source; /* in */
    int32_t status; /* out */
} plant_terminal;

typedef struct plant_wire {
    int32_t a, b;
    double ohm;
    double amps; /* out, a to b */
} plant_wire;

plant_status plant_dc_solve(plant_terminal *t, int32_t terminals, plant_wire *w, int32_t wires);

#ifdef __cplusplus
}
#endif

#endif /* GENESIS_PLANT_H */
