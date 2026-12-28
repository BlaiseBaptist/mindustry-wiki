# Which number of copies wins

`./rebuild.sh` reads all claude/bend-* branches and writes `table.txt` and `results/`. `COPIES.md` has the proofs for all rates.
A request is a rate w in silicon/s; every table is in spans "above | up to" of w.

| File | |
|---|---|
| `table.txt` | built: known prints (tiles, rates served, cost) and limits (a print for more than this rate has at least so many tiles) |
| `evidence.txt` | which print files count, by git blob. New files are reported, not used, until they are listed |
| `limits.txt` | limits of the other branches' searches that hold at every rate of their step; `src/limit.rs` has the formulas |
| `bound/` | the linear program behind one formula, its certificate and checker; `NEED.md`: why the limits are for a rate |
| `results/winners.txt` | the winner for every w up to 60, and what would change it; `winners-unconfirmed.txt` with the unconfirmed prints, to 120 |
| `results/winners-accepted.txt` | the same with only the prints that passed every test (evidence.txt) |
| `results/unconfirmed.txt` | only what those prints change |
| `results/single.txt` | how small one print must be, against known copies and for certain |
| `results/mixed.txt` | the other reading: prints of different sizes |
| `results/suppose.txt` | other areas for k = 9; families of 5.4 to 6.5 tiles a smelter; a limit of 5 |
| `results/rates.txt` | `rates` (src/bin/rates.rs): which rates each print serves, at every supply P11 allows, in sim2 with Nominal timing |
| `results/supply-range.txt` | `supply-range.sh`: sim2 drift (Float timing) at full request and 30 supplies |

`copies win --print 7.95=32,16.5=66 --low 12=48 --strip 13=600 --upto 120` tries other values. `cargo test --release` compares with
a brute force (tests/brute.rs): every request, every number of copies and every value of every open area on 3,000 random tables.
