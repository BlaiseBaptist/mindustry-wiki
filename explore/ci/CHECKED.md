# What was checked again for PROVED.md

Only a file listed here with ALL PROOFS CHECK was seen to pass `bend FILE --verdict` in this session.

- model/Rate.bend, model/Arith.bend, model/Law.bend: ALL PROOFS CHECK
- explore/ci/faster/RowPick.bend, RuleCertain.bend, RuleNamed.bend, and RuleCertain3.bend in its older text (the new copies of RuleStep and RuleCertain3 to 5 are still to be checked): ALL PROOFS CHECK (each covers all it imports, so RuleCertain3 covers RuleBest.bend)
- model/RuleNamed.bend (the best print up to 3 a second): ALL PROOFS CHECK
- model/RuleCertain3.bend as it was before the merge (the 6x3 for 3 to 4.5 a second, with the open arguments it has here): ALL PROOFS CHECK

From claude/bend2-core4 4b4cc28, all their imports as on that branch:

- model/RuleClosed.bend (the main result, with everything it uses: 161 files): ALL PROOFS CHECK, 317 s, 11.3 GB
- model/RuleLeak.bend, model/RuleCertain5.bend: ALL PROOFS CHECK

Results still only in branches, in a folder with all branches together (`gather.mjs`), each file by itself with bend's own kernel: ALL PROOFS CHECK

- BuiltSmall, BuiltBig (claude/bend2-audit 44a22b1), PasteLinks (claude/bend2-paste 99a01bc), Cheapest (claude/bend2-cost d2f5864),
  ManyCopies (claude/bend2-designs 6b7ffb8), GenCopies, GenSameBlocks (claude/bend2-recipe 272aa5a), RuleRooms4 (claude/bend2-rest 5d26ba2)

WiringFiles of claude/bend2-wiring dbf8324 failed there: its WiringSix used a law that the shared branch has moved from RuleCertain3 to RuleStep.
The branch has put that right since. WiringFiles and WiringFile4 of 22a1818: ALL PROOFS CHECK.

## The whole shared branch

At 2fedf1b (31 December 2026): all 281 proof files pass with bend's own kernel, none failed. `node tests/general-proofs.mjs --joint` checked them in groups: a new file that imports a group gets one verdict, which covers all of them. So these passes are "together with others", not one by one. Between the first and the last run only the files whose text or imports changed were checked again.

At 4bacee4e, 66 files more: the run is under way.

## Template laws (arguments with ~)

A law with ~ arguments does reach the kernel, also when nothing uses it. Bend 2.0.41 translates it once in its general form, with the ~ arguments as names whose content is hidden, and once more for each use. Seen in the translated text (`bend FILE -o FILE.bendtt`) of small unused and used templates, and in bend's own program (`safe_pass`, `root_emit`). A law that it can't translate isn't left out quietly: the verdict is then "out of scope" with its name, not ALL PROOFS CHECK. AnySupply was compared in full: all 4974 laws and definitions of its files are in the text the kernel gets.
