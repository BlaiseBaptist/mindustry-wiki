INTERIM. Session small: 6 smelters in under 35 tiles, 7 in under 40 (branch claude/bend-small).

A PRINT THAT CHANGES THE ANSWER: 32 tiles instead of 35 for requests above 7.5 and up to 7.95 silicon/s.
- explore/small/prints/k6-8x4-partial.json, as a Bend design `k6_8x4` in tests/model/smallsize.bend.
- Why it was missed: every simulation so far asked that ALL smelters run at full speed. The law asks only for the request's rate,
  and a request needs 6 smelters as soon as it is above 5 smelters' worth (7.5/s). This print makes 8.0/s, 5.33 smelters' worth.

      DD P EE N FF     P phase end, sand inlet from north    N node
      DD U EE U FF     U unloader, no item set
      AA s BB CC O     s sorter(silicon)    O overflow gate
      AA v BB CC c     v titanium conveyor, outlet south    c sorter(coal), coal inlet from south, outlet east

- Proved in Bend (kernel, tests/model/smallsize.bend): it is legal (L.legal) for 7.95 silicon, 7.95 coal, 15.9 sand; 32 tiles; 6 powered.
- Tested in the Bend tick model (that file's main): 4770 silicon in 10 minutes at exact supply, 4800 at 11 coal and 30 sand/s, under
  Nominal and Float, no fault. That is one neighbour order.
- Computed (sim2, Nominal, exact repeats, so for ever): all 73,728 neighbour orders and counter starts give 8.0/s at 8 coal, 16 sand.
- Only tested: Float timing, 40 random orders of 2 hours each at 7.95/s: full rate. At exactly 8.0/s a third of the orders gave 7.95.
- Not proved: L.works for it. Not run in the real game.
