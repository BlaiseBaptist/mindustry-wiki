# The coal of two(): work in progress, nothing here is proved

What is needed: no smelter lacks coal once the lag is above 1400. The sand half (../sand) then holds for any coal stalls (check.py with LC=1400: 0 of 136 open;
at 1440 its line S3 breaks). In return sand may stop any smelter at any time while the lag is at most 1630.

The model (coal.py): coal comes in at the gate, C first, then A and B by turns; U and V bring one coal at least every 11 visits, from the fullest to the emptiest.
Coal waits outside only while C, A and B are full, at most five.

- attack.cpp, a hostile search from the empty print: the largest lag at which someone lacks coal is 784, for full and for lower rates. A search can miss worse runs.
- coal.py, straight lines for groups of smelters: the lines for the big groups close (A, C, D, F at 740 + 4 times their stock), those for one or two smelters don't:
  each step to a smaller group costs one coal at the weight of the line, and the sum passes 1400.
- starve.cpp, exact: if C always has coal, A, D and F lose at most 711 more of lag until they never lack coal again (two of them 222, one 70).
- levels.cpp: the largest lag for each state of A, D, F, C and U's clock, with a safe guess for what V does. Must run to its end (tens of minutes) to count.
  Its first version ran out of time and showed 905. That number means nothing.
- balance.py, the balance facts of claude/bend2-six 2b4ef52 for coal: no bound. D can stay full, stopped for sand, while the others drain faster
  than U can take from D. For six they hold because of how its smelters are fed.
- levels.cpp, run to its end (results/): `./levels 5 2900`: with one of A, D, F empty the lag is at most 1361; `./levels 4 2900`: 1379. Both under 1400.
  Rate 7 (full) was stopped unfinished at the pause, 6 and 3 were not run in this version. Computed, and only as good as the program's assumptions:
  it takes as given lag <= y_a+y_d+y_f+y_c + 1200 and lag <= 4 (same sum) + 197 (`up`), and lag <= S when V takes from C. These need their own check.
  B, E and G are not covered.
