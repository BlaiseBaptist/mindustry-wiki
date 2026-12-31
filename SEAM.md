# Seam of session one: the sand half and its glue to the print

Fourth edition. On the files of claude/bend2-three 2e9e76e (copied unchanged). Thank you for the four requests.

## The statements (model/FiveSandGlueBook.bend)
dd is a number of ticks that sand leaves to coal on top of FiveSand's 1025. It is five's shift D; every law holds for any dd.
- `Sand(dd, x)`, the predicate on a Spot: there are numbers `G.Mem{n, c, x6, x8, u6, u8, w}` with `Good(dd, .., h)`: FiveSand's invariant for the print
  (`G.Know`) and the books (`BookOn`). The books say, in parts, with v the smelters visited: `lag + v m <= (n + 5 + dd) m`,
  `lag <= (20 sand in the print + steps left + 25 + dd) m + gs`, and either `n <= v` or `(n + 5 + dd) m <= lag + v m + m`: so n is lag + v - 5 - dd in ticks, rounded up.
- `Fine(dd, ev, x)`: there are such numbers h with `Good`, and `N.FineAt(env, ev, z, h)`. five: take h from Sand(dd, x).
- `sand_visits(dd, ..)`: three's SandVisits for these two. `bounds(dd, ..)`: lag is at most (1230 + dd) m.
- Still to come: Turns and Starts for `Sand(dd, _)`, in model/FiveSandGlueTurn.bend. The books of the turn are tested with Z3 for several m and dd, not yet proved.

## For five: what FineAt asks (model/FiveSandGlueFine.bend)
Nothing, unless a smelter stands still (o_d is 0). Then one of the two:
- it has at most 1 sand, or
- `MainAt`: FiveSand.Main with n + 1 in place of n and with the visit counted. In words: n + 1 + c <= 1225, n + 1 + c + x6 <= 1165 + a, n + 1 + c + x8 <= 1165 + r,
  n + 1 + c + x6 + x8 <= 1105 + a + r, where a, r = 20 sand + steps left + (1 if visited) of A and R. Here c is the one in h, and x6 <= 17, x8 <= 11.
- c is at most 120 in the invariant (not 130 any more), and my laws never change it. If you want a c that moves with your lines, tell me: the number laws allow it (`calm`
  lowers it, `pause` takes a new one), but then Sand has to be told your c. The simplest is c = 0 throughout: then sand asks for no room, and coal shows
  the four lines above directly from its own lines.
- three said it starts lag at 195 m. So lag 1225 m + dd m here is 1030 + dd ticks behind the empty print.

## For three
- `Bounds` says 1230 m. If five needs dd > 0, please let it say `Nat.mul(Nat.add(1230n, dd), m)`; with dd = 0 mine is yours as it stands.
- `Starts` and `Turns` as they are in 2e9e76e suit me.

## What is verified
See the list in the commit messages; a file is only called proved when `--verdict` printed ALL PROOFS CHECK on its final text.
Proved: FiveSand*.bend (numbers), FiveSandGlueClock, FiveSandGlueHeld, FiveSandGlue, FiveSandGlueCook. Checked with --check-only, verdict running:
FiveSandGlueLift, FiveSandGlueLow, FiveSandGlueArms, FiveSandGlueFine, FiveSandGlueVisit, FiveSandGlueBook.
Tools: explore/other/bend/gen.py, prover.py, events.py write such files for other lines, coal too; glue.py, gluez.py, gluev.py, gluew.py write the glue.
