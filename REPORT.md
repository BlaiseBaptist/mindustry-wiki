NOT FINISHED: the tools, lists and PROVED.md are there; the kernel check of all files together is not done.

# Keeping it all checked, and readable (branch claude/bend2-ci)

## Done
- `tests/general-proofs.mjs`: checks only what changed, several files at once within a memory limit, list of failures, `--full` and `--joint`. The record is tested with spoilt copies (`tests/proof-cache.test.mjs`, 13 of 13; 7 of 7 with the real bend on an earlier text of the helper).
- `explore/ci/unneeded.md`: 11 of 151 files under model/ are needed by no main law, with who imports them. `unneeded-all.md`: the same for all branches together; many of those are unfinished work, not dead files.
- `explore/ci/PROVED.md` with a picture made from the imports (`graph.mjs`, `gather.mjs`). A draft until the checks below are in.
- `explore/ci/SLOW.md`: why files are slow. `explore/ci/kernel`: bend's kernel over 4 threads, proved in Lean to pass exactly what bend's own passes. `explore/ci/faster`: trial copies, laws word for word the same.

## Not checked yet
- No complete run over all files. The first joint run was killed partway.

## Verdicts seen with bend's own kernel (ALL PROOFS CHECK)
model/Rate, model/Arith, model/Law; model/RuleNamed, model/RuleCertain3 (this branch's); explore/ci/faster/RowPick, RuleCertain, RuleNamed, RuleCertain3 (which covers RuleBest).

From claude/bend2-core4 4b4cc28: model/RuleClosed (the main result, with its 161 files), model/RuleLeak, model/RuleCertain5.

## What I was doing, and the next step
A queue of checks was running (`explore/ci/scratch/measure.sh`, `after.sh`, `third.sh`), results in `explore/ci/scratch/*.txt`. Next: finish that queue; put the verdicts in CHECKED.md and PROVED.md; run `node explore/ci/gather.mjs build/all`, then `node tests/general-proofs.mjs --root build/all --joint` alone on the machine; write explore/ci/verify.txt; make the final call.
