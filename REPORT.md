INTERIM - work in progress (branch claude/bend-compose2)
# Compose, continued
Started from t3/bend-laws-snapshot with claude/bend-compose's model/Compose.bend and
tests/model/compose.bend brought in. Re-checked here: both print `ALL PROOFS CHECK`.
What they prove: a print and its two sides add up at every tick while `fair_tick` holds.
That condition fails on every real row at tick 59 (idle belts fall asleep), so it can't
give a row theorem. In progress: a many-group version, each group compared with its own
small machine and its own order only, then the row of 7x2 pairs for any timing.
