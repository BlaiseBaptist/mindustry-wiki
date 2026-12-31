# Sand of six(): lines instead of one V. Three forms failed. Computed, nothing here is proved in Bend.

model.py: every visit of the sand half as Z3 rules, after explore/seven/sand/model.py of claude/bend2-seven dec9f5b.
lfp.py: the least constants for a set of lines. Z3 finds visits that break a line, the constants are raised, until nothing breaks (FIXED).
sets*.py: the lines. check.py: a separate Z3 check of form 2. many.sh: several runs. lag.cpp, lag-coal.cpp: attackers.
Run: MOD=sets5 MORE=e TOP=5000 SET="LC=550 cj=59 xj=0 s=9 we=2 bf=1" python3 lfp.py A
Lag in smelter ticks. LC: a smelter may stop for coal while lag <= LC. S: sand held by the six. y: sand held by one.

## Form 1 (sets.py): one state, one line per set of smelters. FAILED
No fixed point under 1400, whatever LC is. Why: no line says that D, E, F are full while Q is blocked, so the lag may grow there.

## Form 2 (sets2.py, sets5.py): open or full, as in FiveSand. FAILED
Lines: top (lag <= constant), N and A (lag <= S + 20 q + ...), O (only while not full: lag <= S + what Q gives in two visits),
source lines for D, E, F while full, and lag - sum of y + clocks <= K for {A}, {A,B}, {C}, {A,C}, {A,B,C}, {E}.
- What was seven's open part HOLDS here: D and F >= 145 less the clocks, E >= 156, while full. No visit breaks them.
- If N 6, A 30, O 32 are taken as given, the other lines are FIXED: top 1075, A 1029, AB 918, C 1009, AC 963, ABC 852, E 1055.
  These are the least constants for these weights, so ABC can't be under 852.
- With those constants exactly one visit breaks N, A or O: O's visit while Q is blocked, when supply is thrown away. Z3's example:
  a, b, c = 0 (c has just started), d 7, e 8, f 7, q 10, lag 671. ABC allows it; A is then broken, as the lag grows and S doesn't.
  A is safe only with ABC <= 700 (720 still breaks). So 852 against 700 is the gap. (results/check.txt)
- Then N, A, O and top push each other up without end: over 5000 with no cap. (results/form2-no-cap.txt)
- Tried against it: line J (what a, b, c hold plus d, e, f cut at full). It isn't kept: steps of S and T back into D or F break it.
  Also other clock weights, all 64 sets, and weighted lines (sets7.py): at best top 1063 and ABC 840. Not enough.

## Form 3 (sets13.py, first version sets8.py): own constants for the full state, and lag counted against what Q hands over. FAILED
- Open lines: as form 2, and each of D, E, F in the set also counts a third of what O and Q hold, with the place in Q's round.
- Full lines ('!'): own constants, and no credit for what Q holds. When the state turns full, O says lag <= S + 72; from there lag - S
  grows by what is owed less what Q hands over. That is the count since the state changed, written without a new variable.
- The facts below are added as lines. They hold, but change little: the top doesn't move, ABC goes from 840 to 837.
- With N 6, A 30, O 32 taken as given all the others are FIXED: top 1092, E 947, ABD 725, CF 840, full ABC 869, full ABCDEF 298.
  N and O are then kept. A is not: 53 instead of 30. (results/form3-given.txt)
- check.py's counterpart check3.py: exactly one visit breaks one line, again O's visit while Q is blocked. Example: A, B 0, C 3 (just
  started), D 10, E 8, F 7, Q 10, lag 744. A is safe with full ABC at 700, not at 720; the form can't get under 869.
- With nothing given, all constants pass 5000. (results/form3-free.txt)
- Why: a full line for A, B, C rises while an unloader has nothing to move or moves between A and B, and then only the top line stops
  it. The top stays near 1090, because a smelter that waits one tick with nearly everything full is always allowed one more.
- WHAT IS LEFT IS ONE STATEMENT. If the lag is taken to be at most 800 (N 6, A 30, O 32 as before), every other line is FIXED and N, A
  and O are kept too: full ABC 683. Only the top line itself still grows, by one tick at a time. At 850 A breaks (47).
  (results/form3-lag-capped.txt; from lfp3.py, not checked a second time.) So "the lag never passes 800" would close sand.
  The attacker finds 701 at LC 550.
- A mistake on the way: the first runs assumed an A a little stricter than the line A, so a check seemed to pass. Corrected in sets13.
- Not tried: a real extra variable for the count, other weights than those in sets8 to sets13.

This is a failure of the lines, not of the print. The attacker (lag.cpp, from the empty print, about 260 million ticks for each LC) finds
at q = 10 never more than lag = S + 200 - 412 at LC 550 (- 296 at LC 700). The Z3 examples are about 500 above that.
Most lag found: 701 at LC 550, 716 at LC 700. For coal (lag-coal.cpp) waits only at lag <= 541.

Played from "all full, lag 700 to 1000" with full supply and random order (drain.py, 6 runs each), A is never near: at lag 1000, S stays
about 954 and lag at most S + 20 q + phase - 128. So even a high lag doesn't break the print there; the lines just can't say so.

## Useful whatever comes next
- Balance, kept by every visit, no lag needed (bal.py): y_x + (1 if x still has to work this tick) - y_z + clock <= 70
  for (x,z) = (c,f), (a,b), (b,a), (a,d), (b,d). 60 fails.
- Facts about one state, kept by every visit (facts.py, results/facts.txt). "Empty in a craft": 0 sand, craft begun. "Low": at most 1.
  C and F are never one empty and the other low, both in a craft. F empty in a craft: C holds at most 1. The same for A and B, both ways.
  D empty in a craft: A and B at most 1. A, B, D never all three empty in a craft. F, A, B or D low in a craft: C, B, A or (A and B) at most 2.
  C empty in a craft: F + clock of T <= 8, counting a gift of Q still to come. A and B both 0, one in a craft: the same for D and S.
  These come from the unloader rule alone, so they should hold for any group behind one unloader.
- The balance facts go one way only: D may hold any amount more than A and B. So D 7 with A, B at 0 is allowed.
- Reason for the gap: top, C and AC let the lag climb from 550 to over 1000 while nearly everything is full. In the model lag grows
  only when supply comes, and that supply goes to Q and on to D, E, F. The lines don't use this.

## After form 3: backwards from the broken state. PAUSED, UNFINISHED, all computed
- check5.py, a second program (plain Z3, each visit against each line): with the lag at most 800 all lines are kept, only the top line grows,
  and only by a smelter that lacks sand. At 850, with A fixed at 30, O's visit breaks A.
- back/: undoes visits, in C++ with the rules and lines written again (cross.py: no difference to model.py on 557,000 random visits).
  From "lag passes 800" no chain found is longer than 8 ticks or goes under lag 791. This is a search, not a proof that none is longer.
  In the lowest chains A and B wait with one sand each while S counts down. At 810 to 830 it is C that waits for T.
- So the missing fact is about clocks: lag + the ticks still to be waited <= top (line T, waits() in sets14.py). tchk.py tests it in half a minute.
- CORRECTION: "at 850 they don't hold" was so only because A was fixed at 30. A may be higher. Kept together (lfp3.py only): lag 900 with A 98, O 100;
  lag 950 with A 148, O 150 (both aq=5, sets13). Line T is still broken there by 16 visits, by up to 23 ticks.
- With a bigger reserve for each item in Q (aq=25, lag 1000, A 64, O 70) line T is broken by only 3 visits, by 5, 3 and 1 ticks. But there A
  doesn't keep itself: it comes out 9 higher. Last try (af=4, bp=2 in sets14.py): O is kept (66 of 68), A comes out at 83 instead of 64.
  dbg.py works out the state printed for that raise and gets 58, so the program or its printout has a fault that is not found yet.
  Don't trust the last runs of results/caps-last-runs.txt before that is cleared up.
- Next: find that fault; get A closed with a big reserve; then the 3 visits of line T; then everything once more with check5.py.
