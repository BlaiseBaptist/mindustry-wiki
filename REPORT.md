INTERIM: calm. decide and decide_job are proved, with no third answer; B.calm for placed designs and part of the fuel limits still open.

`$BEND model/Calm.bend --verdict` printed `ALL PROOFS CHECK`.

- `decide(+q, +d, +n) -> B.runs(q, d, n) | (B.runs(q, d, n) -> Empty)`: proved, every design.
- `decide_job(+j, +q, +n) -> B.serves(j, q, n) | (B.serves(j, q, n) -> Empty)`: proved, every B.Job.
- `step_ok`, `init_ok`: every number and list of a state stays bounded: proved.
- `run_enough`: B.run never runs out of its 4 updates per block: proved.
