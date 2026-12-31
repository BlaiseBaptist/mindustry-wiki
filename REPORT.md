NOT FINISHED: best_low without an open argument and best_to_six are written and pass the quick check (--check-only); the real verdicts are still running. In best_to_six only StripBuilt and CrossedBuilt are open.

Branch claude/bend2-final46. The laws are in model/Final46.bend.
"Passes the test" below means LastAnyBuild.BuiltRule: the official law, Rule.works, in every order
of the print's tiles, its inlets and its outlets. It is the one test for all of 0 to 6.

## Laws (quick check only until the verdicts below are in)

- best_to_six(strip, crossed, w, c, s, ...): for every w with 0 < w <= 6, coal c >= w and sand s >= 2w,
  the print RuleAnswers.design_for(w) (4x2, 2x6, 6x3, 6x4 of 8, 12, 18, 24 tiles; one copy) passes the
  test, and no print in any number of copies that passes it scores lower, or the same with fewer copies.
  Open arguments, no others: strip : LastColumnsBuilt.StripBuilt, crossed : LastColumnsBuilt.CrossedBuilt.
- best_low: the same for 0 < w <= 9/2 with nothing open. The argument own is gone.
- best_6x4: the same for 9/2 < w <= 6, with strip and crossed open.
- Final46Low.low_rule, one_rule, two_rule, three_rule: the 4x2, 2x6 and 6x3 pass the test, also in n
  copies that together make enough.
- CoalSure.sound: a print that passes Auto.ok keeps up in every building order, not only the file's.
- SandSure.sound: the same for a print whose sand inlet is listed first, by the check SandSure.ok.
- SandRule.coal_rule, sand_rule: from there to Rule.works_in in every building order, for any print with
  one coal and one sand inlet.

best_loose and Final46Low.Loose are gone: the weaker test isn't needed now.

## Which condition fixes the first inlet (your question 2a)

- Auto.ok can't pass for the turned print, with any certificate. AutoPorts.ports_ok wants the inlets to be
  exactly [coal, sand], and KeepUp.two_fed, AutoFed, AutoDay and AutoRide then fill coal first
  (tests/model/sand_first.bend, auto_refuses).
- It can be stated for either order: nothing in the invariant depends on which is first. The Sand* files
  are the same chain with sand first, written by explore/final46/make_sand.py from the Auto* files.
- In the turned 2x6 and 6x3 the two belts outside get each other's numbers. The 4x2 keeps its own.
- The 6x4 doesn't pass this check, in file order either, so it keeps its own proof (SwapFourRule).

## Memory

Being measured. Bend is a Bun program: with BUN_JSC_forceRAMSize=3000000000 set, BuiltBig peaked at 4.4 GB
instead of 5.3 GB, with the same verdict.

## Missing

StripBuilt and CrossedBuilt. Once proved, put them into best_6x4 and best_to_six.

## Copied

- t3/finish-bend-proof 68cb5682 is merged. The Swap* files are from bend2-rename 6a175954.
- What LastColumnsBuilt needs: unchanged from bend2-columns 9c906525 (LastStrip, no LastStripTrail).

## Checks

Real verdicts seen on the final text so far, ALL PROOFS CHECK: SandPrints, SandPorts. Running: Final46 and
all other new files. Quick checks passed: all new files and tests/model/sand_first; tests/model/final46 not yet.
Nothing in this report rests on a computer search or a simulator run.
