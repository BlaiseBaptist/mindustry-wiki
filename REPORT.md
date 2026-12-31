PAUSED on 31 December 2026, in the middle of a standing job; this branch has the shared branch up to be03dd5e.
- Proved: all 417 proof files of the shared branch at 4c045fc3 pass bend's own kernel, in groups, with the eight faster files in place (RowPick, RuleBest, RuleCertain, RuleNamed, RuleStep, RuleCertain3 to 5; laws the same word for word). They can be taken over.
- Not checked yet: 235 of the 784 files after the merge of be03dd5e. That run was stopped before any group had finished.
- Not checked yet: every branch on top of the shared one. The first round hit its two-hour limit; BRANCHES.md lists only the clashes so far (other, graphite, largenode, core).
- PROVED.md is written up to be03dd5e; its rows "only on a branch" rest on that session's own check.
- Next: `node tests/general-proofs.mjs --joint --jobs 2`, then `git fetch` and `TZ=UTC node explore/ci/branches.mjs`; write what has to change in branch-notes.json, then CHECKED.md. Passes are kept in build/proofs, if the machine still has it.

The first task, finished before that:

FINISHED: the check, the lists and PROVED.md are done, and all 347 proof files of the shared branch at 4bacee4e pass bend's own kernel.

# Keeping it all checked, and readable (branch claude/bend2-ci)

## Done
- **The check.** `tests/general-proofs.mjs` checks only files whose text, imports or tools changed, several at once within a memory limit (`--jobs`, `--memory`), and lists what failed or didn't pass. `--full` checks everything, `--joint` checks files in groups and splits a group that needs too much memory. `tests/proof-cache.test.mjs` spoils copies to see that nothing unchecked passes: 14 of 14 with a stand-in for bend, 7 of 7 with the real one.
- **The page for everybody.** `explore/ci/PROVED.md`, with a picture drawn from the imports by `graph.mjs`. `gather.mjs` puts all branches together in one folder.
- **Files no main law needs.** `explore/ci/unneeded.md`: 12 of 244, with who imports them. Nothing deleted. The main laws are listed in `main-laws.json`.
- **Slow files.** `explore/ci/SLOW.md`; the faster copies now stand in model/, with the same laws word for word; `kernel/` is bend's kernel over 4 threads, proved in Lean to pass exactly what bend's own passes.

## Proved (by the other sessions; I checked the verdicts)
- `RuleClosed.answers_free`: the best silicon print up to 4.5 a second. No open argument.
- `RuleClosed.best_6x4` (4.5 to 6): open argument `last : Flow.Last`. `RuleRooms4.rooms_four` (claude/bend2-rest) shows that `LastSmall.Small`, at most 23 tiles, is enough.
- `RuleClosed.best_7x4` (6 to 7.5): open argument `claim`, that the 7x4 keeps up (`AnyUp` of `FiveBelt.five`).
- The rest, with the names of the files, is in the second table of PROVED.md.
My own new Bend files prove nothing new; they are the faster copies.

## Only computed
Bad supply (`explore/ci/prints/search.txt`): 240 searches on the five prints, lumps and pauses, each inlet by itself, built in the file's, the reversed and six random orders, three rates: no failure. For the 7x4 only 100 of its 6912 free choices a search. The same search at short settings misses the known jam of the ten-smelter print, so this is no proof.

## Verdicts I saw (ALL PROOFS CHECK, bend's own kernel; details in explore/ci/CHECKED.md)
- All 347 proof files of the shared branch at 4bacee4e, in groups (each verdict covers a group of files, not one).
- All eight files of `explore/ci/faster` (`explore/ci/verify.txt`), each by itself.
- From branches, each by itself: BuiltSmall, BuiltBig, PasteLinks, Cheapest, ManyCopies, GenCopies, GenSameBlocks, RuleRooms4, WiringFiles and WiringFile4 (22a1818).

## Good to know
- Template laws (`~`): bend 2.0.41 gives them to the kernel in a general form even when nothing uses them, or refuses the verdict by name. Evidence in CHECKED.md.
- `ChainRule.silicon_best` compares the chain only with itself; don't read it as "best chain print".
- RuleClosed needs 11.3 GB. On 16 GB use `--jobs 1` for it.

## Next
After each merge: `npm run test:proofs -- --joint`, then `node explore/ci/graph.mjs`, and add new main laws to `main-laws.json`.
