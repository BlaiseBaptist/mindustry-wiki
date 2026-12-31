# Sand of six(): lines instead of one V. Two forms failed. Computed, nothing here is proved in Bend.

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

This is a failure of the lines, not of the print. The attacker (lag.cpp, from the empty print, about 260 million ticks for each LC) finds
at q = 10 never more than lag = S + 200 - 412 at LC 550 (- 296 at LC 700). The Z3 example is about 500 above that.
Most lag found: 701 at LC 550, 716 at LC 700. For coal (lag-coal.cpp) waits only at lag <= 541.

## Useful whatever comes next
- Balance, kept by every visit, no lag needed (bal.py): y_x + (1 if x still has to work this tick) - y_z + clock <= 70
  for (x,z) = (c,f), (a,b), (b,a), (a,d), (b,d). 60 fails.
- Reason for the gap: top, C and AC let the lag climb from 550 to over 1000 while nearly everything is full. In the model lag grows
  only when supply comes, and that supply goes to Q and on to D, E, F. The lines don't use this.

## Not tried
Form 3: own constants for the full state, and a line for E, D, F that counts the supply that came since the last wait.
