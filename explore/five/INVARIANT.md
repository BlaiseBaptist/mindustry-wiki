# The 7x4 (k = 5): towards an invariant

Nothing here is proved. Measured with explore/five/sim (the machine of explore/more/sim; `five PLANTS climb GOAL SEED SECONDS ARG`
climbs on supply, luck, order and timing for the most of a goal). Figures are what climbing found, not bounds.

    y3  7 7 P I O 9 9     smelters 1, 4, 6, 7, 9 by their part numbers; u2, u8 unloaders; P phase conveyor (sand)
    y2  7 7 u8 6 6 9 9    I inverted sorter (silicon), O overflow: coal comes in from the north at O, sand at P
    y1  T 1 1 6 6 4 4     T conveyor (silicon of 1 and 7)
    y0  N 1 1 u2 I 4 4

- Coal enters 6; 9 gets coal only when 6 is full. 1, 4 and 7 live from the unloaders alone: u2 (1, 6, and 4 behind a gate, so
  4 goes first until it is full), u8 (1, 6, 7).
- Sand: P gives to 7 and 9 in turn, to 6 only when 9 is full. 1 and 4 live from the unloaders.
- Silicon never uses u8. It uses u2 at most once for each craft of 1 or 6. So coal waits at most one other turn at u8, and
  one more for each silicon at u2.

## Marks: there is more room than with one mark for both conditions
| | coal | sand |
|---|---|---|
| refused: least held | 1994 | 1247 |
| a smelter idle for want of it: most held | 1725 (9), 834 (1, 4, 6, 7) | 732 (1), 654 (6), 567 (7), 449 (4), 348 (9) |

## The race at the unloaders, for coal
Let c be coal in a smelter, O what waits outside (belt and backlog), y = c6 + O. Seen at most:
y - (c1 + c7) 7, y - (c1 + c7) / 2 10, |c1 - c7| 4, c1 - c6 2, c7 - c6 3, y - c4 9; with O >= 4: 1, 4, 7 lack at most 5 together,
c6 >= 7, c9 >= 9.
Why y - (c1 + c7) / 2 can't drift up: y gains at most 11 / 60 a tick; each unloader takes one from 6 in every second turn, that is
11 / 120 a tick each, less a turn of u2 per silicon; the use of 1 and 7 is 1 / 40 a tick each.
