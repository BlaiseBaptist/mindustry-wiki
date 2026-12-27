INTERIM — mixed coal/sand belts (branch claude/bend-mixed)

Work in progress. So far:
- explore/mixed: a Rust port of model/Machine.bend (Nominal and Float timing),
  generalised to many inlets/outlets/nodes for THE PORT RULES.
- `validate` compares it with Machine.bend line by line (raw state each tick):
  26 runs (13 layouts of tests/model-traces.mjs given as rows, both timings,
  including the four "shared belt" mixed-belt orders): all identical.
- Setup checked: `$BEND model/Runs.bend --verdict` printed ALL PROOFS CHECK.
Next: cycle decisions for mixed-belt layouts; area comparison for k = 1, 2, 3.
