# Blueprints: what is built of what

Written by `entelechy/tests/gitbook.gd` from the library of the game. Do not edit by hand.

An arrow leads from a blueprint to the ones its drawing uses, at any depth and with the usual settings. No arrow leads back: the rules of the desk refuse circles.

```mermaid
graph LR
  BP002 --> BP001
  BP003 --> BP001
  BP003 --> BP002
  BP004 --> BP002
  BP004 --> BP001
  BP005 --> BP001
  BP006 --> BP005
  BP006 --> BP003
  BP007 --> BP006
  BP007 --> BP004
  BP008 --> BP002
  BP008 --> BP003
  BP008 --> BP005
  BP008 --> BP004
  BP009 --> BP002
  BP009 --> BP001
  BP010 --> BP002
  BP010 --> BP003
  BP011 --> BP002
  BP011 --> BP001
  BP012 --> BP002
  BP012 --> BP003
  BP012 --> BP004
  BP012 --> BP011
  BP013 --> BP009
  BP013 --> BP012
  BP014 --> BP006
  BP014 --> BP012
  BP015 --> BP014
  BP018 --> BP003
  BP018 --> BP002
  BP018 --> BP004
  BP018 --> BP011
  BP019 --> BP013
  BP019 --> BP004
  BP019 --> BP003
  BP019 --> BP002
  BP021 --> BP002
  BP021 --> BP003
  BP022 --> BP003
  BP023 --> BP003
  BP023 --> BP002
  BP023 --> BP004
  BP023 --> BP011
  BP024 --> BP002
  BP024 --> BP003
  BP024 --> BP018
  BP024 --> BP020
  BP025 --> BP018
  BP025 --> BP003
  BP025 --> BP002
  BP025 --> BP004
  BP025 --> BP020
  BP026 --> BP018
  BP026 --> BP003
  BP026 --> BP002
  BP026 --> BP004
  BP026 --> BP011
  BP026 --> BP020
  BP027 --> BP018
  BP027 --> BP003
  BP027 --> BP002
  BP027 --> BP004
  BP027 --> BP020
  BP028 --> BP002
  BP028 --> BP003
  BP028 --> BP004
  BP029 --> BP003
  BP029 --> BP010
  BP029 --> BP004
  BP029 --> BP002
  BP030 --> BP004
  BP030 --> BP014
  BP030 --> BP008
  BP030 --> BP002
  BP030 --> BP011
  BP030 --> BP003
```

| Blueprint | Directly | At any depth |
|---|---|---|
| BP-001 | components only | - |
| BP-002 | BP-001 | BP-001 |
| BP-003 | BP-001, BP-002 | BP-001, BP-002 |
| BP-004 | BP-002, BP-001 | BP-002, BP-001 |
| BP-005 | BP-001 | BP-001 |
| BP-006 | BP-005, BP-003 | BP-005, BP-001, BP-003, BP-002 |
| BP-007 | BP-006, BP-004 | BP-006, BP-005, BP-001, BP-003, BP-002, BP-004 |
| BP-008 | BP-002, BP-003, BP-005, BP-004 | BP-002, BP-003, BP-005, BP-004 |
| BP-009 | BP-002, BP-001 | BP-002, BP-001 |
| BP-010 | BP-002, BP-003 | BP-002, BP-001, BP-003 |
| BP-011 | BP-002, BP-001 | BP-002, BP-001 |
| BP-012 | BP-002, BP-003, BP-004, BP-011 | BP-002, BP-001, BP-003, BP-004, BP-011 |
| BP-013 | BP-009, BP-012 | BP-009, BP-012 |
| BP-014 | BP-006, BP-012 | BP-006, BP-005, BP-003, BP-012 |
| BP-015 | BP-014 | BP-014, BP-006, BP-005, BP-003, BP-012 |
| BP-016 | components only | - |
| BP-017 | components only | - |
| BP-018 | BP-003, BP-002, BP-004, BP-011 | BP-003, BP-002, BP-004, BP-011, BP-001 |
| BP-019 | BP-013, BP-004, BP-003, BP-002 | BP-013, BP-004, BP-003, BP-002 |
| BP-020 | components only | - |
| BP-021 | BP-002, BP-003 | BP-002, BP-003 |
| BP-022 | BP-003 | BP-003 |
| BP-023 | BP-003, BP-002, BP-004, BP-011 | BP-003, BP-002, BP-004, BP-011, BP-001 |
| BP-024 | BP-002, BP-003, BP-018, BP-020 | BP-002, BP-003, BP-018, BP-004, BP-011, BP-001, BP-020 |
| BP-025 | BP-018, BP-003, BP-002, BP-004, BP-020 | BP-018, BP-003, BP-002, BP-004, BP-011, BP-001, BP-020 |
| BP-026 | BP-018, BP-003, BP-002, BP-004, BP-011, BP-020 | BP-018, BP-003, BP-002, BP-004, BP-011, BP-001, BP-020 |
| BP-027 | BP-018, BP-003, BP-002, BP-004, BP-020 | BP-018, BP-003, BP-002, BP-004, BP-011, BP-001, BP-020 |
| BP-028 | BP-002, BP-003, BP-004 | BP-002, BP-003, BP-004 |
| BP-029 | BP-003, BP-010, BP-004, BP-002 | BP-003, BP-010, BP-002, BP-004 |
| BP-030 | BP-004, BP-014, BP-008, BP-002, BP-011, BP-003 | BP-004, BP-014, BP-008, BP-002, BP-011, BP-001, BP-003 |
