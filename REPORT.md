INTERIM (not finished) — branch claude/bend-pattern, explore/pattern (Rust)

Simulator validated: 17/18 game traces match tick for tick (18th = documented "powered by the source").
Best areas found (each run until the whole state repeats: exact silicon = k per 40 ticks, 2 tile orders):
column (2 wide): 7k for even k, 7k+1 for odd k, k <= 36; band6 (height 6) ~7.5k up to k=102;
128x128 frame of edge bands: 226 smelters. Full table: explore/pattern/results/table.txt.
Still running: annealing below these areas for k=5..9, periodic-strip search.
