INTERIM: search-second, small prints for k = 6 (area 26 to 34) and k = 7 (area 30 to 39), by a second program

Program: explore/search-second (Rust). A SAT solver proposes blocks for each tiling, long-run flow cuts reject
whole sets of layouts, and what passes the cuts runs in explore/sim2. The final report will list every assumption.
A box is asked for any request just above (k - 1) x 1.5 silicon a second, with k or more smelters in it.

- FOUND by the search itself: k = 6 in 8x4 = 32 tiles, for requests from 7.55 to at least 7.65/s in one placement
  order of sim2. Its full range in all orders is still to be measured. 8x4 is still being searched.
- k = 6: 13x2, 14x2, 15x2, 16x2, 7x4, 6x5: nothing above 7.5/s, for every rate, by the cuts. 17x2 is running.
- k = 7: 15x2, 16x2, 17x2, 18x2, 8x4, 6x6: nothing above 9/s. 9x4 is done too: 1699 layouts pass the cuts and all fail
  in sim2. 19x2 is running.
- k = 1 to 5: nothing below 8, 12, 18, 24 and 28, also not for the lowest rates that need k smelters.
- Boxes with more than k smelters and a free cell are included and hold nothing.
- F1, F2, F3 are not assumed. A print that breaks each one passes the cuts and runs in sim2 (cargo test).
- My earlier interim reports asked for full speed of all smelters. That excluded too much; this one replaces them.
