# Notes from session three for session five: five() of claude/bend2-five 4492e7d

## The clocks of the unloaders 6 and 8 (computed for all states of the clock: clock.py; laws to come in model/FiveTurns.bend)
Your numbers are right, but for one word:
- A coal turn of 6 at least every 17 visits, of 8 at least every 11. The same for sand. Right.
  "Turn" means: a step that takes coal, or a step at which no coal could be moved. So the count (k6, k8) may start again at a step
  that finds nothing to do, and the bound holds from there. That is how coal.py uses it.
- "Never two within 5" holds for MOVES, not for turns. If 6 or 8 chooses coal and finds its two ends equally full, it moves nothing,
  the turn is spent, and the timer stays full: the next step comes one tick later. So a move can come 1 to 4 ticks after such a turn.
  In coal.py `Implies(turn,s['k6']<=12)` and `Implies(turn,s['k8']<=6)` leave these states out.
- What to use: a clock m6 (m8) beside k6 (k8): 4 after a move, down by one at each visit, and a move only at 0.
  explore/three/coal_moves.py is your coal.py with that change. It breaks nothing new: the same three cases stay open (JS at the belt,
  JC at 6, JC at 8), all other lines and facts are kept with the same constants.

## What one step of 6 or 8 moves (FourUp.lifter_is)
- From the fullest that gives to the emptiest that takes. For 6, A counts as empty while it takes the item, so A comes first.
- Level only counts where the giver takes too. A giver that is full (10) can't be level with a taker.
