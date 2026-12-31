# What makes the big proof files slow, and what to do about it

`bend FILE --verdict` does three things: it checks FILE and everything it imports, translates all of it, and gives that to the kernel, which checks every definition again. Nothing is kept for the next file. Checked one by one, the files of the shared branch come to 432 MB of source for 13 MB of different text, so each line is checked 33 times on average.

Four causes, the first of them a surprise.

The files in `faster/` are trial copies. `same.mjs` shows that their laws are word for word those of the originals. All passed `--verdict` (RuleBest as an import of RuleCertain3).

What the remedies below gain for a whole `--verdict` (one run each):

| file | as it is | faster copy | copy and 4 threads |
| --- | --- | --- | --- |
| RuleNamed | 133 s, 8.4 GB | 105 s, 5.8 GB | |
| RuleCertain3 (its older text) | 235 s, 8.8 GB | 171 s, 5.6 GB | 127 s, 5.4 GB |
| RuleClosed (bend2-core4) | 317 s, 11.3 GB | 283 s, 9.4 GB | |

For RuleClosed the copies were put in place of the originals in all branches together, and RuleStep and RuleCertain3 to 5 were pointed at RuleBest and RowPick (`faster/renew.mjs` does that for the files as they are now); nothing else had to change, and it passed. What is left on top there is real work: SharedSize.shared_five 7 s, Flow.spare_5_shut 5 s, RuleTop.picked_file 5 s (cause 1 again), Tight.tight_5 4 s.

## 1. Arguments that are functions, at a large value

Slow: RuleCertain, RuleNamed, RuleCertain3 and everything above them.

The translator looks through the whole type of each argument that is itself a function ("for all designs, …"), and does so with all values filled in. In RuleCertain the request is `F.ask(a, p, c, s)`, whose written-out type is huge. 37% of the time went into writing types out as text, and the texts are kept, which is what takes the gigabytes. A definition that returns such a type pays too.

**Remedy:** prove the lemma once for a variable `q`, and fill `F.ask(a, p, c, s)` in only at the very end, where all other arguments are plain values. `faster/RuleCertain.bend` and `faster/RuleNamed.bend` do so. The whole verdict on RuleNamed takes 105 s and 5.8 GB, against 133 s and 8.4 GB for the original (one run each).

## 2. Leaves that are plain computation

Slow: Edges, FloorSmall, Four*, SharedSize, Flow.

These hold many small `{==}` proofs, each of which makes the kernel run the game or go through every way to fill a box. Edges has 53 of them, each 40 ticks of the game, 2 seconds in bend and 6 to 13 in the kernel. The work is real; no other wording of the proof saves it. But the pieces don't depend on each other.

**Remedy:** the kernel in `kernel/`. It is bend's own with one change: the definitions are shared out over 4 threads. Lean proves (`Book.check_parts_ok`) that it passes a file exactly when bend's own kernel does. On 40 spoilt books both passed or refused the same ones.

| kernel only, seconds | bend's own | 4 threads |
| --- | ---: | ---: |
| FloorSmall | 123 | 51 |
| tests/model/edges | 343 | 161 |
| RuleNamed | 49 | 21 |

(One run each, with small jobs beside them.)

    BENDTT=$(node explore/ci/kernel/make.mjs) npm run test:proofs

The record of passes holds the kernel's hash, so a pass from one kernel never counts for the other. Bend's own kernel stays the one whose verdict counts.

## 3. Many files over the same base

**Remedy:** `npm run test:proofs` now skips what hasn't changed. After a change to a file near the ground, `-- --full --joint` checks files together, so that what they share is checked once in each group. Such a pass is noted as "together with others", since a file could lean on one of its companions.

## 4. A big import for a small lemma

RuleStep and RuleCertain3, 4 and 5 use only general facts from RuleNamed (what "best" means and a few lemmas), but RuleNamed brings the runs of the 4x2 and 2x6 with it: TwoRuns, FourRuns, RowRuns, OneAny and TwoAny, 1.8 MB.

**Remedy:** `faster/RuleBest.bend` holds those facts alone, and `faster/RowPick.bend` the ones about the table's rows from Certain, both word for word. KB of source checked with each file:

| file | before | after |
| --- | ---: | ---: |
| RuleStep | 6797 | 5041 |
| RuleCertain3 | 9704 | 7947 |
| RuleCertain4 | 11395 | 9639 |
| RuleCertain5 | 8460 | 6703 |

RuleClosed gains nothing from it, since it does need the 4x2 and 2x6.

## Not worth it

- Telling bend to use less memory (`BUN_JSC_forceRAMSize`): a third less memory, twice the time.
- Splitting files by hand: each part would check the shared base again.
