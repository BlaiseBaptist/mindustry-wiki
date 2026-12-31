# Tools for the designs without a trail (computed, not proved)

- `one.txt`: the 64 views with the outlet only at an underflow gate, one inlet an item. `gates.txt`: the 472 before that.
- `sim2/world.patch`: one tick opened up (`open_tick`, `visit`, `close_tick`, `calm`), for explore/sim2/src/world.rs of t3/finish-bend-proof da5e351.
- `early/`: goes beside that copy (Cargo.toml says `../explore/sim2`). `early`: when a print leaks. `fixed`: **every** order of the updates, as sets of states,
  with one order for the whole run; `flood`: a new order each tick. `twin PRINTS N`: when the 192 of twin/ leak, over random orders.
- `bench/`: how fast the kernel is, some 6,000 small updates a second.
- `rcases.py`, `times.py`, `trace.py`, `view.py` hold paths of the machine they ran on (/opt/gate).

## Found
- All orders of the updates, one design each, at the best rates tried: 1,700 visits for two gates with an overflow gate over the link, 204,000 for a view of C, 1.04 million for a
  router with coal and an underflow gate with sand. At the end of each search every order had coal or sand on the outlet belt.
- There are steady states without a leak at rates such as 9.2 sand and 4.6 coal, so at such rates nothing in the long run refutes them. What does is the start, or full supply:
  the gate over the link never refuses for long, so 11 sand a second come in, and 5 silicon a second at one plain belt use 10.

../twin/: `classes.py` sorts the 928 designs of claude/bend2-cheap 8589b2c (CHEAP=.../explore/cheap, `all.txt` is its list), `prints.py` writes the 192 as JSON, `leaks.txt` is the result of `twin`.
