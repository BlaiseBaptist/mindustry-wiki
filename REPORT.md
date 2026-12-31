FINISHED: the law for 4.5 to 6 silicon a second is proved with only StripBuilt and CrossedBuilt open.

Branch claude/bend2-final46, from t3/finish-bend-proof 4c045fc3. The laws are in model/Final46.bend.
"Passes the test" below means LastAnyBuild.BuiltRule: the official law, Rule.works, in every order
of the print's tiles, its inlets and its outlets.

## Proved

- Final46.best_6x4: for every w with 9/2 < w <= 6, coal c >= w and sand s >= 2w, one 6x4
  (RuleCertain4.six_by_four(w), 24 tiles) passes the test, and no print in any number of copies that
  passes it scores lower, or the same with fewer copies.
  Open arguments, no others: strip : LastColumnsBuilt.StripBuilt and crossed : LastColumnsBuilt.CrossedBuilt.
  Flow.Last isn't used.
- Final46.best_low: for 0 < w <= 9/2 the 4x2, 2x6 or 6x3 (RuleAnswers.design_for(w)) is the best among
  prints that pass the test, if it passes itself. That "if" is the argument own.
- Final46.best_loose: the same range and prints with nothing open, for a weaker test they do pass
  (Final46Low.Loose): BuiltUp.works_built, so every building order, those of the belts outside the ports
  too, with tiles and outlets listed in any order. The two inlets stay in the order of the file.
- SwapFourBuilt.six_rule and four_rule: the 6x4 passes the test, in one copy at 9/2 < w <= 6, and in n
  copies that together make enough. Nothing open. This was open point d of bend2-rename.
- Final46Size.from_built and floor_built: the size limit for rivals. A copy that has to make more than
  4.5 a second and works in every order covers at least 24 tiles, if SmallBuilt holds. That covers four
  smelters shared among several copies as well.
- For any print with at most one node and no plastanium conveyor (SwapOrders.any_names): if it meets
  Rule.works in every building order, it still does with its tiles and outlets listed in any order.

New files: Final46, Final46Size, Final46Small, Final46Low, SwapSure, SwapRule (written by
explore/final46/make_rule.py from SwapOuter and SwapOutlet), SwapTurn, SwapFourRule, SwapOrders,
SwapFourBuilt, tests/model/final46.bend.

## Missing

- StripBuilt and CrossedBuilt. Once they are proved, put them into best_6x4 and nothing is left open there.
- Whether the 4x2, 2x6 and 6x3 pass the full test. The order of the two inlets stands in the way. In the
  4x2 both inlet belts can be asleep, and with the other inlet first the machine differs after 122 ticks
  (tests/model/rename_ports.bend). For the 2x6 and 6x3 that hasn't been looked at. No case is known in
  which one of the three fails. As asked, left alone.

## Copied

- The 18 Swap* files that t3 lacked, three tests and explore/rename: unchanged from bend2-rename 6a175954.
- What LastColumnsBuilt needs: from bend2-columns 597fa135 by explore/final46/copy.py. One thing had to
  change: t3 and bend2-columns each have a LastTrail.bend, two different files. The one of bend2-columns
  is here as LastStripTrail.bend, and its eight users import it under that name; nothing else in them is
  changed. Whoever brings bend2-columns into t3 meets the same clash. No file of t3 is changed.

## Checks

Real verdicts seen on the final text, each ALL PROOFS CHECK: Final46 (13 min, 13 GB), Final46Size,
Final46Small, Final46Low, SwapSure, SwapRule, SwapTurn, SwapFourRule, SwapOrders, SwapFourBuilt,
LastColumnsBuilt, tests/model/final46. The copied files were checked as imports of these, not one by one.
Nothing in this report rests on a computer search or a simulator run.
