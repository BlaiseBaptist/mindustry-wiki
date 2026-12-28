FINISHED: session "final", branch claude/bend-rate (on top of claude/bend-final, with the snapshot at b1cb308 merged)

One top theorem for every silicon request, for designs and blueprint files. Table rows now have a largest rate, copies follow from the
rate, and the open size limits are about the request itself. Changed: model/Top, Final, Files, Table and their tests; tests/model/idle.bend is new.
F = Final, W = Files, X = Table, Y = Yield, L = Law. F.loose(q, d, n) is L.works(q, d, n). ONE UNIT = 0.15 silicon a second, a tenth of a
smelter: F.units(q) is what q wants, rounded up; F.needed(q) = ceil(units / 10) (`F.needed_units`).
## The main theorem (model/Top.bend)
    law top:        for +q: R.Request, run: Run(q), rooms: Rooms(q).                      F.Verdict(F.loose, q)
    law top_files:  for +m: W.Measure, and the same.                                      W.Verdict(m, F.loose, q)
    law sure:       for +q, +want: Y.Wants(q), fit: Supply.Fits(q), run: Run(q), rooms: Rooms(q).  F.Certain(F.loose, q)
    law sure_files: the same with m, W.Certain.     law plain, plain_files: top and top_files without `rooms`
`top` is Certain (no design in any number of copies has a lower score, or the same with fewer copies), Unserved (nothing serves q) or
Blank (q asks nothing), for EVERY q, not only up to ten smelters. `plain` gives Gap (with a lower limit on all rivals) where a Room is open.
## Its open arguments: all of them
1. Run(q) = Y.Wants(q) -> Supply.Fits(q) -> X.Runs(pick(q), q): Law.runs and Law.keeps of the one print picked for q, in the copies used.
   Places 1 to 10 are the full prints, 11 is k6_8x4 (32 tiles, 53 units = 7.95 a second, cost 497). That it runs is only tested, by
   session small; without that `top` says nothing for the q where it is picked (51 to 53, 101 to 106, ... units).
2. Rooms(q) = @k -> open(q, k) -> F.Room(F.loose, q, plan(q), 1 + k): what serves THIS q in 1 + k copies does not beat plan(q), the area
   and copies of the pick. open(q, k): the proved limit for the share in 1 + k copies does not settle it. No Room is proved here from 3
   smelters on. Areas that suffice, by units (tests/model/top.bend `asks_U`, kernel), a x c = "a tiles in c copies":
       units  1..20   30     40     50     51..53   54..60   70     80     90            100            106
       pick   8, 12   18x1   24x1   28x1   32x1     35x1     40x1   45x1   X.area_at(9)  60x1           32x2
       Rooms  none    18x1   24x1   28x1   32x1     35x1     40x1   45x1   the same      60x1, 25x2     77x1, 32x2
   Between the columns the pick is that of the next one up. Two copies are open from 91 units on, and more later; those Rooms are less likely to hold.
   WRONG by tests: the Room for 90 units with 54 tiles (10x5 of 50 tiles, claude/bend-tricks). When the row at 9 changes the Room asks for
   the new area with no other edit. Nothing here shows that any Room is true.
## How to give a Room
`room_of(q, n, a, {==}, big)` with big: F.Area(F.loose, q, n, a), "what serves q in n copies covers a tiles". For many q at once:
`From(u, a)`: what makes a share of u units or more covers a tiles; `area_from` turns it into Area for each q with ceil(units(q) / n) >= u.
So From(54, 35) and From(51, 32) are separate, and both can be true.
## How to change the table (model/Table.bend)
A better full print: change its definition only (the rows for 3 and 4, cost 185 and 277, came in that way). A print with a largest rate of
its own: a new place after 11, with its units in units_at and prints, smelters in smelters_at, and Core as in core_11. Round units down.
Core leaves out Apart: k6_8x4 has its coal inlet and an outlet on one block, so it fails X.ports_apart (which only `F.spread` uses).
## Proved in Bend, no assumption
- n copies of a print of u units make what q wants from n = ceil(units(q) / u) on (`X.copies_enough`, `X.legal`); the pick is the best row by
  score, each in its own least n (`F.best_known`). One share of n is ceil(units(q) / n) units (`F.share_units`).
- `F.floor_rooms`: with the Rooms nothing beats the plan. No search over K or n is needed.
- One and two smelters: `rooms_one`, `rooms_two` prove the Rooms, so they are Certain from Run alone.
- Yield, Thrift, and the limit `F.tight_size` (4j+2+ceil((j+1)/14), 7 raised to 8 and 11 to 12) for the j smelters a share needs.
- Legality, area, cost, powered smelters and file of each print, k6_8x4 included.
- Gone: Top's Room(j, a) for all requests that need j smelters; F.prints (now X.prints), F.best_table (F.best takes the rows), F/W.best_one,
  best_two and W.certain_for (use Top). Y.Enough became X.Covers in X.legal; X.served and X.serves are for F.loose only.
## Tests in tests/model/idle.bend and top.bend (proved unless said)
- Filed prints k = 1 to 5 with idle powered smelters beside them (powered, area): one: 2, 12; 3, 16; 4, 24; 5, 32; 6, 36. As many as found
  below 60 tiles: 12, 56; 12, 56; 9, 54; 11, 56; 10, 52. Each is legal, its share needs k, and its area is at least X.area_at(k).
  `beside_stands`: tiles beside any design never make it smaller. This shows the Rooms survive these designs, NOT that they are true.
- The form that counted powered smelters is refuted for 3 (idle_two: 3 powered, 16 tiles), 6 (k6_8x4: 32) and 10 (52 tiles).
- The form of claude/bend-final is false for 6 smelters and 35 tiles if k6_8x4 works (`every_against`).
- Pick, limit and Rooms for 1 to 300 units: Top's functions run compiled agree with a separate brute force in exact fractions.
## Without any Room (`plain`), full requests: smelters: lower limit..score
3: 15..18, 4: 19..24, 5: 23..28, 6: 27..35, 7: 31..40, 8: 35..45, 9: 39..54, 10: 43..60 (kernel). 5.1 to 5.3: 27..32. 10.6: 47..76.8.
## Verdicts seen (`--verdict`, ALL PROOFS CHECK for each)
model: Top 56 s, Final 17 s, Files 21 s, Table 43 s; tests/model: top 64 s, idle 77 s, final 88 s, files 80 s, table 77 s, table_swap
75 s. At most 5.5 GB each (tests/model/law.bend, which they import, has grown). Everything else in the snapshot is merged as it is and was
not rechecked. No @unsafe, holes or assumed lemmas. The kernel has no fuel for a whole verdict of a concrete request.
