# Which number of copies wins

`./rebuild.sh` reads all claude/bend-* branches and writes `table.txt` and `results/`. `COPIES.md` has the proofs for all K.

| File | |
|---|---|
| `bound/NEED.md` | why the limit holds for k x 1.5 silicon/s made by any number of smelters |
| `limits.txt` | lower limits for single k; `src/limit.rs` has the formulas for every k |
| `bound/` | the linear program of claude/bend-window2 with shared inlets (rule R2), its certificates and checker; make.py needs scipy |
| `evidence.txt` | which print files count, by git blob. New files are reported, not used, until they are listed |
| `table.txt` | built: k, L(k), A(k), cost, print |
| `results/winners.txt` | the winner for every K, and which B(k) would change it |
| `results/single.txt` | how small one print for K must be, against known copies and for certain |
| `results/mixed.txt`, `exact-multiples.txt` | the two other readings: prints of different sizes; no spare smelter |
| `results/suppose.txt` | A(9) = 50, 52, 54; strips of 5.4 to 6.5 tiles a smelter; a limit of 5 |

`copies win --set 11=66,12=72 --low 9=45 --strip 13=600 --upto 60` tries other values. `cargo test --release` compares with
a brute force (tests/brute.rs): every (c, k) and every value of every open area on 6,000 random tables.
