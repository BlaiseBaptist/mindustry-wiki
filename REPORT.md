PAUSED - search-plane: boxes up to 128 x 128, branch claude/bend-search-plane, folder explore/search-plane (paths below are in it)
Marks: [PROVED] by hand or by drift, [CHECKED] by computer (exact or sampled, as said), [UNFINISHED]. No Bend proof is in this folder.
Was running at the pause (stopped): the search for an outer piece A (11x12) under each of the two 11x11 pieces, best 0.01 from a hit. Next step: that search again (command under Unfinished, 1 or 2 candidates), then drift on the rests.
NOTHING HERE IS "ACCEPTED": no print or piece in this folder has a drift verdict or a run in the real game. All tests are sim2, Float timing, random neighbour orders and unloader starts. "Serves w" below means: tested, not proved.
## Result [CHECKED: prints built, ports, area, cost and seams exact; working only sampled]
- One print for every k = 1..504 and for 204 more k up to 890 (list with box, tiles, cost, ports: family.tsv, 708 rows). Tiles a smelter: 6.00 at k = 20 n up to 240 (12 high) and 40 n up to 480 (24 high), on average 6.08 for k = 100-240 and 6.20 for 241-480; 6.60 at k = 60 n (n = 9..11, 36 high) and 80 n (n = 7..11, 48 high). Per silicon/s: 4.00 and 4.40 tiles. The strip's 6 is matched, not beaten.
- Largest print with 6 a smelter: k = 480, 120x24 = 2880. Largest at 6.6: k = 880, 121x48 = 5808 (1320/s). Largest at all: k = 890, 128x48. k = 880 as two copies of k = 440 would score 6336, so one print is better. Above 890 this family needs copies (1760: 2 x 880 = 13939).
- How a print is made (`plane K OUT.json`; prints k, box, tiles, tiles a smelter, cost, inlets, outlets, seam faults, then writes the print): k = 20 n + r. B (20 smelters, 10x12, ports below) side by side, every second one mirrored; the upper half is the lower one mirrored. The rest R_r stands at the right end. For 3 and 4 layers the outer piece A (11x12) carries the lanes of a B standing on it: phase links of 12 tiles from the edge over A into B's inlets, and from B's outlets over A to A's. k = 20 n + 19 takes one spare smelter (all B).
## Why it works for every size [UNFINISHED as a proof: argued by hand; the seam check is CHECKED]
- What crosses a seam: only power links and, between A and the B on it, phase links that start and end on fixed tiles. Items could cross only smelter-unloader, smelter-phase, unloader-start or end-start (sim2 `accepts`); `seams` found none in all 708 prints (exact, static). So each piece runs as it does alone, in the neighbour order it inherits, and the losses of a print are the sum of its pieces' losses.
- Every inlet but the last coal and the last sand one is full (30/s = all a phase conveyor carries), so all full pieces have a single supply rate, and P11's range concerns only the last piece. Inlets are ceil(k/20) coal and ceil(k/10) sand in all 708 (checked).
- Loss is bounded if the inlets refuse nothing for ever: at exactly the need, each lost craft stays as stock, and stock is bounded.
## Limits [CHECKED: integer count to the end, `edge`]
- Edge tiles for ports, one tile a port, over all 8125 boxes of 2..128 tiles: 128x128 serves at most k = 2540 with 30/s outlets (2253 with 20/s, 1790 with 11.25/s, 2900 with 60/s). Ports are the limit in 1113 boxes, the smallest 99x86, and only below 6.45 tiles a smelter. With R2 (one tile for several ports, 60 items/s a tile) ports never are the limit. The tile limit (3506 at 128x128) uses the lower bound 4.6722 k - 1.2724 of claude/bend-window2, argued there, not proved. The counts are for k smelters at full rate: they hold for w = 1.5 k only. Not redone for w just above 1.5 (k - 1), where ports bind slightly later (inlets by w/30 and w/15, outlets by w/30).
- In this family neither ports nor tiles end it at 890 but reach: a lane costs a tile in the bottom row every 12 tiles. A third layer on one side would need about 12 lanes in the row of an 11-wide A. No print was sought for that, nor for boxes fed from all four sides.
- Whether any print above k = 890, or below 6 a smelter at large k, exists: OPEN.
## Measured [CHECKED] (`lines`, sim2, Float)
- Phase conveyor 30.0/s over 1-10 hops, bridge 11.06, titanium 11.25, plastanium 20.0, junctions 13.3. One phase end hands out up to 60/s, evenly to 2 starts, but 13.3 + 13.3 + 3.3 to 3. Reaching 12 tiles deeper cost 12 tiles for 40 smelters (A 11x12 against B 10x12) = 0.3 each.
## Pieces (modules/) and their exact tests [CHECKED by samples; for ever: UNFINISHED]. "27 supplies": coal from w, sand from 2w, up to full, together and apart
| piece | tiles, cost | tests passed |
|---|---|---|
| B-10x12 (k 20) | 120, 2626 | w = 28.53-30 (5 rates) x 27 supplies x direct + belt, one order each, 600 s: at most 5 items short. Exact supply: direct 3 orders of 10^7 ticks and 9 of 3 10^6, belt 3 of 3 10^6, no supply refused, losses die out |
| A (k 20) | 132, 3055 | alone: exact, direct, 4 orders of 2 10^6 ticks. As last piece at a lower rate: NOT tested |
| B on A (k 40) | - | exact, direct, 4 orders of 2 10^6 ticks; 58.53-60/s x 27 x direct + belt, 600 s: 269 of 270 within 6 items, one 7 short at 60/s |
| R2-R9, R12, R15-R18 | 36-132, 784-3055 | 5 rates over (k-1) 1.5 .. 1.5 k x 27 supplies, direct only, 2 orders, 600 s or 1800 s: at most 8 items short in the second half |
| R1, R10, R11, R13, R14 (trimmed) | 24-96, 319-1983 | after trimming: the same rates and supplies, direct only, 4 orders of 3000 s: at most 32 items short (R10: 8) |
| k = 20 n + 19 | | w = 27.03-28.5 with a trimmed B (2571), not with the B used here; one of 270 runs 7 items short |
R12 settles slowly: at exact supply it lost up to 624 ticks in one tenth of 3 10^6. B, A and R losses at zero slack fade but rarely reach zero.
## Whole prints (prints/) [CHECKED by samples; for ever: UNFINISHED]: sampled at exact supply only, direct, ONE random order each; no belt, no other supply, no drift
- k480-120x24 (3 10^5 ticks), k660-121x36 and k880-121x48 (10^5 ticks): no smelter stands, ticks lost a tenth of the run fall from 126680 to 360 (k 880) and from 48964 to 364 (k 480). At k = 880 a few inlets refused up to 32 items in all. k40-20x12, k80-20x24: 10^6 ticks, likewise. (k40, k80, k480 are the same pieces turned the other way round than what `plane` writes now.) All other rows of family.tsv: built, never run.
- Rates: a print should serve (k-1) 1.5 .. 1.5 k when its last piece does. That was tested on the pieces, not on whole prints.
## Failed or stopped [UNFINISHED: no exclusion]
- 20 smelters in 10x11, 11x10, 12x9, 9x12, 9x13, 13x9, 14x8: annealing only, minutes each, nothing found; no exclusion for any rate. A in 10x12 (would give 6.0 up to k = 960): best 3.5 smelters' supply missing after about 20 minutes. Drift on B: no verdict in 100 s even with --limit 8, --ticks 10^7.
- Drift proved an earlier r = 1 (22 supplies, direct and belt), an earlier r = 2 (22 direct, 16 belt) and an earlier r = 4 (exact, direct) to repeat without pauses, but those pieces did not fit beside B and were replaced: it says nothing about the pieces here.
- No print for 182 k between 505 and 890: the nodes of the rest and its neighbour can't be linked (a layout matter, not a limit).
## [UNFINISHED] Where to pick up
1. Drift at every supply, direct and by belt: `./accept.sh LOG SECONDS piece.alone.json...` (make those with `alone modules/R*.json`); small rests take seconds.
2. 6.33 tiles a smelter in 4 layers (k = 880 in 121x46): candidates/I-11x11-seed81.json and -seed53.json (20 smelters, 121 tiles; 2 orders of 3 10^6 ticks at
   exact supply, losses die out; each missed the quick test narrowly, 10 items short in 900 s) need an A of their own:
   `ABOVE=candidates/I-11x11-seed81.json OUT=DIR OUTLETS=4 COLD=0.015 LIFT=19 pack 11 12 20 3000 61 800000`. At the pause seed 61 stood at 0.00 supply missing with one lane slightly too full, seed 62 (for -seed53) at 0.50 missing.
3. `serves` for A alone at 27-30/s, for B at k = 19, and for each R by belt and longer than 1800 s.
## RULE QUESTIONS
- An outlet here is a phase conveyor of the print linked to one outside ("hands silicon out"), up to 27/s. If an outlet must be a belt (11.25/s), B needs 3 outlets instead of 2 and none of these prints is legal as it stands; the port limit at 128x128 then is 1790 instead of 2540.
- R2: with one tile for several ports the port limit is gone; with one tile a port it is 2540. The prints here never share a tile.
