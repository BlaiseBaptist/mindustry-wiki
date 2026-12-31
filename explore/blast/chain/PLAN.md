# The 4x3 keeps up: the invariant (law Runs of model/BlastChainBest.bend)

P the pyratite mixer, B the blast mixer. The request asks N units of work a tick, a step of a mixer is D >= N units, a craft 80 steps.
All in units; divide by D to read them as ticks.

- V_X: work asked so far minus steps X made. r_X: steps left of its craft at least (PyraClock.Left). Z_X = V_X + D (80 - r_X).
  Z rises N a tick and falls 80 D when a craft ends, whether or not a craft had a step too many (Float).
- Each raw line i: lead, sand (2 a craft, worth u = 40 D each), coal, spore pod (1, u = 80 D). s in the mixer, b on its belt, l waiting outside,
  g what the inlet owes (under one item), w the visits until the belt takes another item (at most 35).
  - W_i: Z <= K_i + u (s + b + l + g).
  - F_i: l = 0, or s >= 10 (refused), or Z + D w <= K_i + C_i + u (s + b), with C_i = u + 35 D.
  - Idle for want of i: V <= K_i + C_i + u (need - 1 + 4). So K_i = T - that. Then F_i comes back after a refusal, and W_i holds when l = 5.
- Tops: V_P <= T_P, V_B <= T_B = T_P + 82 D or so.
- The link: n_X steps so far, p_X = prog(n_X) and crafts k_X = made(n_X), the same function for both. k_P = k_B + y_P + p_B
  (pyratite in P, in B). B lacks pyratite: then y_P = p_B = 0, so n_P <= n_B + 81. P is full: y_P = 10, p_B >= 9, so n_P >= n_B + 1400.
- y_P >= 1 only while p_B = 10, or p_B = 9 and r_B >= 73 + ticks to the next dump (every 5 ticks).
- B holds no blast compound between ticks: it goes through the sorter into the sink at once. So sold = k_B.
