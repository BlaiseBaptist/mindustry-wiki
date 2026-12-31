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

## For five: a simpler `Fine` is coming (being written, not proved yet; tell me if it doesn't suit you)
You choose one number, `room(x)`, in parts: your c = K - M times m. It may use everything in the Spot. You show about it, with x' the Spot after the visit:
1. `room(x') <= 120 m`, always (at the start too), and
2. for a visit, one of these two:
   - the room moves as your lines say: `room(x') <= room(x)` in every visit, and `room(x') + m <= room(x)` when a smelter stands still that has 2 sand or more;
   - or the lag is low: `lag(x') + room(x') <= (1116 + dd) m`. Then the room may do what it wants (so c can be cut off at 120 m while the lag is low).
3. for a turn: `room(x') + owed <= room(x) + 5 m`, or again the lag is low: `lag(x') + room(x') <= (1116 + dd) m`.
Nothing about n, x6, x8, a, r or FiveSand.Main. lag is three's: it starts at 195 m, so 1116 m there is 921 ticks behind the empty print, plus dd.
Sand is then `Sand(~room, dd, x)`: with FiveSand's c such that n + c covers lag + room. The form with FineAt and MainAt in 2ffb9a9 stays inside my files.

## For three
- `Bounds` says 1230 m. If five needs dd > 0, please let it say `Nat.mul(Nat.add(1230n, dd), m)`; with dd = 0 mine is yours as it stands.
- `Starts` and `Turns` as they are in 2e9e76e suit me.

## What is verified
See the list in the commit messages; a file is only called proved when `--verdict` printed ALL PROOFS CHECK on its final text.
Proved: FiveSand*.bend (numbers), FiveSandGlueClock, FiveSandGlueHeld, FiveSandGlue, FiveSandGlueCook. Checked with --check-only, verdict running:
FiveSandGlueLift, FiveSandGlueLow, FiveSandGlueArms, FiveSandGlueFine, FiveSandGlueVisit, FiveSandGlueBook.
Tools: explore/other/bend/gen.py, prover.py, events.py write such files for other lines, coal too; glue.py, gluez.py, gluev.py, gluew.py write the glue.
