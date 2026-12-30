# What was checked again for PROVED.md

Not finished. Only a file listed here with ALL PROOFS CHECK was seen to pass `bend FILE --verdict` in this session.

- model/Rate.bend, model/Arith.bend, model/Law.bend: ALL PROOFS CHECK
- explore/ci/faster/RowPick.bend, RuleCertain.bend, RuleNamed.bend, RuleCertain3.bend: ALL PROOFS CHECK (each covers all it imports, so RuleCertain3 covers RuleBest.bend)
- model/RuleNamed.bend (the best print up to 3 a second): ALL PROOFS CHECK
- model/RuleCertain3.bend as on this branch (the 6x3 for 3 to 4.5 a second, with the open arguments it has here): ALL PROOFS CHECK

From claude/bend2-core4 4b4cc28, all their imports as on that branch:

- model/RuleClosed.bend (the main result, with everything it uses: 161 files): ALL PROOFS CHECK, 317 s, 11.3 GB
- model/RuleLeak.bend, model/RuleCertain5.bend: ALL PROOFS CHECK

Still to come: all branches together. The first run of all files together was killed partway and gives no result.
