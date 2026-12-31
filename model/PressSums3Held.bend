import Base
import ./PressSift.bend as S
import ./PressSums3.bend as U
import ./Timing.bend as T

# The bounds of PressSums3 through the steps of the things that move the graphite of press B and C.
# Written by explore/graphite/proof/sums3.py: a script found the certificates, the kernel checks them.

def held_tick_proofs() -> +List<S.Cert>:
  [S.Open{0n, S.Next{S.Sum{[1n, 1n]}, S.Last{}}},
    S.Open{1n, S.Next{S.Sum{[1n, 1n]}, S.Last{}}},
    S.Open{2n, S.Next{S.Sum{[1n, 1n]}, S.Last{}}},
    S.Open{3n, S.Next{S.Sum{[1n, 1n]}, S.Last{}}},
    S.Open{4n, S.Next{S.Sum{[1n, 1n]}, S.Last{}}},
    S.Open{5n, S.Next{S.Sum{[1n, 1n]}, S.Last{}}},
    S.Open{6n, S.Next{S.Sum{[1n, 1n]}, S.Last{}}},
    S.Open{7n, S.Next{S.Sum{[1n, 1n]}, S.Last{}}},
    S.Sum{[1n]},
    S.Sum{[1n]},
    S.Sum{[1n]},
    S.Sum{[1n]},
    S.Open{12n, S.Next{S.Sum{[1n, 1n]}, S.Next{S.Sum{[1n, 0n, 1n]}, S.Last{}}}},
    S.Open{13n, S.Next{S.Sum{[1n, 1n]}, S.Next{S.Sum{[1n, 0n, 1n]}, S.Next{S.Sum{[1n, 0n, 0n, 1n]}, S.Last{}}}}}]

def held_tick(+mb: Nat, +mc: Nat, +wb: Nat, +wc: Nat, +w: Nat, +u: Nat, +s: Nat,
  +h: U.Held(mb, mc, wb, wc, w, u, s, 0n, 0n, 0n, 0n)) ->
    U.Held(mb, mc, wb, wc, w, u, s, 1n, 1n, 1n, 1n):
  S.keeps(U.held_bounds(), held_tick_proofs(),
     U.held_bounds(),
    [T.V{0n}, T.V{1n}, T.V{2n}, T.V{3n}, T.V{4n}, T.V{5n}, T.V{6n}, T.K{0n}, T.K{0n}, T.K{0n}, T.K{0n}, T.V{0n}, T.V{1n}, T.V{2n}, T.V{3n}, T.V{4n}, T.V{5n}, T.V{6n}],
    [T.V{0n}, T.V{1n}, T.V{2n}, T.V{3n}, T.V{4n}, T.V{5n}, T.V{6n}, T.K{1n}, T.K{1n}, T.K{1n}, T.K{1n}],
    [mb, mc, wb, wc, w, u, s], {==},
    h)

def held_b_rests_proofs() -> +List<S.Cert>:
  [S.Open{0n, S.Next{S.Sum{[1n, 1n]}, S.Last{}}},
    S.Open{1n, S.Next{S.Sum{[1n, 1n]}, S.Last{}}},
    S.Open{2n, S.Next{S.Sum{[1n, 1n]}, S.Last{}}},
    S.Open{3n, S.Next{S.Sum{[1n, 1n]}, S.Last{}}},
    S.Open{4n, S.Next{S.Sum{[1n, 1n]}, S.Last{}}},
    S.Open{5n, S.Next{S.Sum{[1n, 1n]}, S.Last{}}},
    S.Open{6n, S.Next{S.Sum{[1n, 1n]}, S.Last{}}},
    S.Open{7n, S.Next{S.Sum{[1n, 1n]}, S.Last{}}},
    S.Sum{[1n]},
    S.Open{9n, S.Next{S.Sum{[1n, 1n]}, S.Last{}}},
    S.Open{10n, S.Next{S.Sum{[1n, 1n]}, S.Last{}}},
    S.Open{11n, S.Next{S.Sum{[1n, 1n]}, S.Last{}}},
    S.Open{12n, S.Next{S.Sum{[1n, 1n]}, S.Next{S.Sum{[1n, 0n, 1n]}, S.Last{}}}},
    S.Open{13n, S.Next{S.Sum{[1n, 1n]}, S.Next{S.Sum{[1n, 0n, 1n]}, S.Next{S.Sum{[1n, 0n, 0n, 1n]}, S.Last{}}}}}]

def held_b_rests(+mb: Nat, +mc: Nat, +wb: Nat, +wc: Nat, +w: Nat, +u: Nat, +s: Nat, +fc: Nat, +f6: Nat, +f8: Nat,
  +h: U.Held(mb, mc, wb, wc, w, u, s, 1n, fc, f6, f8)) ->
    U.Held(mb, mc, wb, wc, w, u, s, 0n, fc, f6, f8):
  S.keeps(U.held_bounds(), held_b_rests_proofs(),
     U.held_bounds(),
    [T.V{0n}, T.V{1n}, T.V{2n}, T.V{3n}, T.V{4n}, T.V{5n}, T.V{6n}, T.K{1n}, T.V{7n}, T.V{8n}, T.V{9n}, T.V{0n}, T.V{1n}, T.V{2n}, T.V{3n}, T.V{4n}, T.V{5n}, T.V{6n}, T.V{7n}, T.V{8n}, T.V{9n}],
    [T.V{0n}, T.V{1n}, T.V{2n}, T.V{3n}, T.V{4n}, T.V{5n}, T.V{6n}, T.K{0n}, T.V{7n}, T.V{8n}, T.V{9n}],
    [mb, mc, wb, wc, w, u, s, fc, f6, f8], {==},
    h)

def held_b_works_proofs() -> +List<S.Cert>:
  [S.Open{2n, S.Next{S.Sum{[1n, 1n]}, S.Last{}}},
    S.Open{3n, S.Next{S.Sum{[1n, 1n]}, S.Last{}}},
    S.Open{4n, S.Next{S.Open{1n, S.Next{S.Sum{[1n, 0n, 1n]}, S.Next{S.Sum{[1n, 1n, 1n]}, S.Last{}}}}, S.Last{}}},
    S.Open{5n, S.Next{S.Sum{[1n, 1n]}, S.Last{}}},
    S.Open{6n, S.Next{S.Sum{[1n, 1n]}, S.Last{}}},
    S.Open{7n, S.Next{S.Sum{[1n, 1n]}, S.Last{}}},
    S.Open{8n, S.Next{S.Sum{[1n, 1n]}, S.Last{}}},
    S.Open{9n, S.Next{S.Sum{[1n, 1n]}, S.Last{}}},
    S.Sum{[1n]},
    S.Open{11n, S.Next{S.Sum{[1n, 1n]}, S.Last{}}},
    S.Open{12n, S.Next{S.Sum{[1n, 1n]}, S.Last{}}},
    S.Open{13n, S.Next{S.Sum{[1n, 1n]}, S.Last{}}},
    S.Open{0n, S.Next{S.Open{14n, S.Next{S.Sum{[1n, 0n, 1n]}, S.Next{S.Sum{[1n, 1n, 0n, 1n]}, S.Last{}}}}, S.Last{}}},
    S.Open{0n, S.Next{S.Open{15n, S.Next{S.Sum{[1n, 0n, 1n]}, S.Next{S.Sum{[1n, 0n, 0n, 1n]}, S.Next{S.Sum{[1n, 1n, 0n, 0n, 1n]}, S.Last{}}}}}, S.Last{}}}]

def held_b_works(+mb: Nat, +mc: Nat, +wb: Nat, +wc: Nat, +w: Nat, +u: Nat, +s: Nat, +fc: Nat, +f6: Nat, +f8: Nat, +w2: Nat,
  +h: U.Held(mb, mc, wb, wc, w, u, s, 1n, fc, f6, f8), 
  +h0: T.Le(wb, 1n+w2), 
  +h1: S.Yes(Nat.is_le(w2, 0n) || (Nat.is_le(1n+w2, wb) || False{}))) ->
    U.Held(mb, mc, w2, wc, w, u, s, 0n, fc, f6, f8):
  S.keeps(U.held_bounds(), held_b_works_proofs(),
    [T.Claim{T.V{13n}, T.Plus{T.K{1n}, T.V{21n}}}] <> [T.Claim{T.V{21n}, T.K{0n}}, T.Claim{T.Plus{T.K{1n}, T.V{21n}}, T.V{13n}}] <> U.held_bounds(),
    [T.V{0n}, T.V{1n}, T.V{2n}, T.V{3n}, T.V{4n}, T.V{5n}, T.V{6n}, T.K{1n}, T.V{7n}, T.V{8n}, T.V{9n}, T.V{0n}, T.V{1n}, T.V{2n}, T.V{3n}, T.V{4n}, T.V{5n}, T.V{6n}, T.V{7n}, T.V{8n}, T.V{9n}, T.V{10n}],
    [T.V{0n}, T.V{1n}, T.V{10n}, T.V{3n}, T.V{4n}, T.V{5n}, T.V{6n}, T.K{0n}, T.V{7n}, T.V{8n}, T.V{9n}],
    [mb, mc, wb, wc, w, u, s, fc, f6, f8, w2], {==},
    (U.sure(Nat.is_le(wb, 1n+w2), h0), (h1, h)))

def held_b_makes_proofs() -> +List<S.Cert>:
  [S.Open{3n, S.Next{S.Open{7n, S.Next{S.Open{10n, S.Next{S.Open{12n, S.Next{S.Sum{[1n, 0n, 0n, 0n, 1n]}, S.Next{S.Sum{[1n, 2n, 12n, 1n, 40n]}, S.Last{}}}}, S.Last{}}}, S.Last{}}}, S.Last{}}},
    S.Open{1n, S.Next{S.Sum{[1n, 1n]}, S.Last{}}},
    S.Sum{[1n]},
    S.Open{3n, S.Next{S.Sum{[1n, 1n]}, S.Last{}}},
    S.Open{4n, S.Next{S.Sum{[1n, 1n]}, S.Last{}}},
    S.Open{5n, S.Next{S.Sum{[1n, 1n]}, S.Last{}}},
    S.Open{6n, S.Next{S.Sum{[1n, 1n]}, S.Last{}}},
    S.Open{7n, S.Next{S.Sum{[1n, 1n]}, S.Last{}}},
    S.Sum{[1n]},
    S.Open{9n, S.Next{S.Sum{[1n, 1n]}, S.Last{}}},
    S.Open{10n, S.Next{S.Sum{[1n, 1n]}, S.Last{}}},
    S.Open{11n, S.Next{S.Sum{[1n, 1n]}, S.Last{}}},
    S.Open{6n, S.Next{S.Open{9n, S.Next{S.Open{12n, S.Next{S.Sum{[40n, 1n, 2n, 0n, 1n]}, S.Next{S.Sum{[1n, 0n, 0n, 0n, 1n]}, S.Last{}}}}, S.Last{}}}, S.Last{}}},
    S.Open{4n, S.Next{S.Open{9n, S.Next{S.Open{13n, S.Next{S.Sum{[40n, 1n, 2n, 0n, 0n, 1n]}, S.Next{S.Sum{[1n, 0n, 0n, 0n, 1n]}, S.Next{S.Sum{[1n, 0n, 0n, 0n, 0n, 1n]}, S.Last{}}}}}, S.Last{}}}, S.Last{}}}]

def held_b_makes(+mb: Nat, +mc: Nat, +wc: Nat, +w: Nat, +u: Nat, +s: Nat, +fc: Nat, +f6: Nat, +f8: Nat,
  +h: U.Held(mb, mc, 0n, wc, w, u, s, 1n, fc, f6, f8)) ->
    U.Held(1n+mb, mc, 40n, wc, w, u, s, 0n, fc, f6, f8):
  S.keeps(U.held_bounds(), held_b_makes_proofs(),
     U.held_bounds(),
    [T.V{0n}, T.V{1n}, T.K{0n}, T.V{2n}, T.V{3n}, T.V{4n}, T.V{5n}, T.K{1n}, T.V{6n}, T.V{7n}, T.V{8n}, T.V{0n}, T.V{1n}, T.V{2n}, T.V{3n}, T.V{4n}, T.V{5n}, T.V{6n}, T.V{7n}, T.V{8n}],
    [T.Plus{T.K{1n}, T.V{0n}}, T.V{1n}, T.K{40n}, T.V{2n}, T.V{3n}, T.V{4n}, T.V{5n}, T.K{0n}, T.V{6n}, T.V{7n}, T.V{8n}],
    [mb, mc, wc, w, u, s, fc, f6, f8], {==},
    h)

def held_b_gives_proofs() -> +List<S.Cert>:
  [S.Open{0n, S.Next{S.Sum{[1n, 1n]}, S.Last{}}},
    S.Open{1n, S.Next{S.Sum{[1n, 1n]}, S.Last{}}},
    S.Sum{[1n]},
    S.Open{3n, S.Next{S.Sum{[1n, 1n]}, S.Last{}}},
    S.Open{4n, S.Next{S.Sum{[1n, 1n]}, S.Last{}}},
    S.Open{5n, S.Next{S.Sum{[1n, 1n]}, S.Last{}}},
    S.Open{6n, S.Next{S.Sum{[1n, 1n]}, S.Last{}}},
    S.Open{7n, S.Next{S.Sum{[1n, 1n]}, S.Last{}}},
    S.Sum{[1n]},
    S.Open{9n, S.Next{S.Sum{[1n, 1n]}, S.Last{}}},
    S.Open{10n, S.Next{S.Sum{[1n, 1n]}, S.Last{}}},
    S.Open{11n, S.Next{S.Sum{[1n, 1n]}, S.Last{}}},
    S.Open{12n, S.Next{S.Sum{[1n, 1n]}, S.Next{S.Sum{[1n, 0n, 1n]}, S.Last{}}}},
    S.Open{13n, S.Next{S.Sum{[1n, 1n]}, S.Next{S.Sum{[1n, 0n, 1n]}, S.Next{S.Sum{[1n, 0n, 0n, 1n]}, S.Last{}}}}}]

def held_b_gives(+mb: Nat, +mc: Nat, +wc: Nat, +w: Nat, +u: Nat, +s: Nat, +fc: Nat, +f6: Nat, +f8: Nat,
  +h: U.Held(mb, mc, 0n, wc, w, u, s, 1n, fc, f6, f8)) ->
    U.Held(mb, mc, 40n, wc, w, u, s, 0n, fc, f6, f8):
  S.keeps(U.held_bounds(), held_b_gives_proofs(),
     U.held_bounds(),
    [T.V{0n}, T.V{1n}, T.K{0n}, T.V{2n}, T.V{3n}, T.V{4n}, T.V{5n}, T.K{1n}, T.V{6n}, T.V{7n}, T.V{8n}, T.V{0n}, T.V{1n}, T.V{2n}, T.V{3n}, T.V{4n}, T.V{5n}, T.V{6n}, T.V{7n}, T.V{8n}],
    [T.V{0n}, T.V{1n}, T.K{40n}, T.V{2n}, T.V{3n}, T.V{4n}, T.V{5n}, T.K{0n}, T.V{6n}, T.V{7n}, T.V{8n}],
    [mb, mc, wc, w, u, s, fc, f6, f8], {==},
    h)

def held_b_hands_proofs() -> +List<S.Cert>:
  [S.Open{0n, S.Next{S.Sum{[1n, 1n]}, S.Last{}}},
    S.Open{1n, S.Next{S.Sum{[1n, 1n]}, S.Last{}}},
    S.Open{2n, S.Next{S.Sum{[1n, 1n]}, S.Last{}}},
    S.Open{3n, S.Next{S.Sum{[1n, 1n]}, S.Last{}}},
    S.Open{4n, S.Next{S.Sum{[1n, 1n]}, S.Last{}}},
    S.Open{5n, S.Next{S.Sum{[1n, 1n]}, S.Last{}}},
    S.Open{6n, S.Next{S.Sum{[1n, 1n]}, S.Last{}}},
    S.Open{7n, S.Next{S.Sum{[1n, 1n]}, S.Last{}}},
    S.Open{8n, S.Next{S.Sum{[1n, 1n]}, S.Last{}}},
    S.Open{9n, S.Next{S.Sum{[1n, 1n]}, S.Last{}}},
    S.Open{10n, S.Next{S.Sum{[1n, 1n]}, S.Last{}}},
    S.Open{11n, S.Next{S.Sum{[1n, 1n]}, S.Last{}}},
    S.Open{12n, S.Next{S.Sum{[1n, 1n]}, S.Next{S.Sum{[1n, 0n, 1n]}, S.Last{}}}},
    S.Open{13n, S.Next{S.Sum{[1n, 1n]}, S.Next{S.Sum{[1n, 0n, 1n]}, S.Next{S.Sum{[1n, 0n, 0n, 1n]}, S.Last{}}}}}]

def held_b_hands(+mb: Nat, +mc: Nat, +wb: Nat, +wc: Nat, +w: Nat, +u: Nat, +s: Nat, +fb: Nat, +fc: Nat, +f6: Nat, +f8: Nat,
  +h: U.Held(1n+mb, mc, wb, wc, w, u, s, fb, fc, f6, f8)) ->
    U.Held(mb, mc, wb, wc, w, u, s, fb, fc, f6, f8):
  S.keeps(U.held_bounds(), held_b_hands_proofs(),
     U.held_bounds(),
    [T.Plus{T.K{1n}, T.V{0n}}, T.V{1n}, T.V{2n}, T.V{3n}, T.V{4n}, T.V{5n}, T.V{6n}, T.V{7n}, T.V{8n}, T.V{9n}, T.V{10n}, T.V{0n}, T.V{1n}, T.V{2n}, T.V{3n}, T.V{4n}, T.V{5n}, T.V{6n}, T.V{7n}, T.V{8n}, T.V{9n}, T.V{10n}],
    [T.V{0n}, T.V{1n}, T.V{2n}, T.V{3n}, T.V{4n}, T.V{5n}, T.V{6n}, T.V{7n}, T.V{8n}, T.V{9n}, T.V{10n}],
    [mb, mc, wb, wc, w, u, s, fb, fc, f6, f8], {==},
    h)

def held_b_sells_proofs() -> +List<S.Cert>:
  [S.Open{0n, S.Next{S.Sum{[1n, 1n]}, S.Last{}}},
    S.Open{1n, S.Next{S.Sum{[1n, 1n]}, S.Last{}}},
    S.Open{2n, S.Next{S.Sum{[1n, 1n]}, S.Last{}}},
    S.Open{3n, S.Next{S.Sum{[1n, 1n]}, S.Last{}}},
    S.Sum{[1n]},
    S.Sum{[1n]},
    S.Sum{[1n]},
    S.Sum{[1n]},
    S.Open{8n, S.Next{S.Sum{[1n, 1n]}, S.Last{}}},
    S.Open{9n, S.Next{S.Sum{[1n, 1n]}, S.Last{}}},
    S.Sum{[1n]},
    S.Open{11n, S.Next{S.Sum{[1n, 1n]}, S.Last{}}},
    S.Open{7n, S.Next{S.Open{12n, S.Next{S.Sum{[1n, 0n, 1n]}, S.Next{S.Sum{[1n, 12n, 0n, 1n]}, S.Last{}}}}, S.Last{}}},
    S.Open{7n, S.Next{S.Open{12n, S.Next{S.Sum{[1n, 0n, 1n]}, S.Next{S.Sum{[1n, 12n, 0n, 0n, 1n]}, S.Last{}}}}, S.Last{}}}]

def held_b_sells(+mb: Nat, +mc: Nat, +wb: Nat, +wc: Nat, +u: Nat, +s: Nat, +fb: Nat, +fc: Nat, +f8: Nat,
  +h: U.Held(1n+mb, mc, wb, wc, 0n, u, s, fb, fc, 1n, f8)) ->
    U.Held(mb, mc, wb, wc, 12n, 6n, 0n, fb, fc, 0n, f8):
  S.keeps(U.held_bounds(), held_b_sells_proofs(),
     U.held_bounds(),
    [T.Plus{T.K{1n}, T.V{0n}}, T.V{1n}, T.V{2n}, T.V{3n}, T.K{0n}, T.V{4n}, T.V{5n}, T.V{6n}, T.V{7n}, T.K{1n}, T.V{8n}, T.V{0n}, T.V{1n}, T.V{2n}, T.V{3n}, T.V{4n}, T.V{5n}, T.V{6n}, T.V{7n}, T.V{8n}],
    [T.V{0n}, T.V{1n}, T.V{2n}, T.V{3n}, T.K{12n}, T.K{6n}, T.K{0n}, T.V{6n}, T.V{7n}, T.K{0n}, T.V{8n}],
    [mb, mc, wb, wc, u, s, fb, fc, f8], {==},
    h)

def held_c_rests_proofs() -> +List<S.Cert>:
  [S.Open{0n, S.Next{S.Sum{[1n, 1n]}, S.Last{}}},
    S.Open{1n, S.Next{S.Sum{[1n, 1n]}, S.Last{}}},
    S.Open{2n, S.Next{S.Sum{[1n, 1n]}, S.Last{}}},
    S.Open{3n, S.Next{S.Sum{[1n, 1n]}, S.Last{}}},
    S.Open{4n, S.Next{S.Sum{[1n, 1n]}, S.Last{}}},
    S.Open{5n, S.Next{S.Sum{[1n, 1n]}, S.Last{}}},
    S.Open{6n, S.Next{S.Sum{[1n, 1n]}, S.Last{}}},
    S.Open{7n, S.Next{S.Sum{[1n, 1n]}, S.Last{}}},
    S.Open{8n, S.Next{S.Sum{[1n, 1n]}, S.Last{}}},
    S.Sum{[1n]},
    S.Open{10n, S.Next{S.Sum{[1n, 1n]}, S.Last{}}},
    S.Open{11n, S.Next{S.Sum{[1n, 1n]}, S.Last{}}},
    S.Open{12n, S.Next{S.Sum{[1n, 1n]}, S.Next{S.Sum{[1n, 0n, 1n]}, S.Last{}}}},
    S.Open{13n, S.Next{S.Sum{[1n, 1n]}, S.Next{S.Sum{[1n, 0n, 1n]}, S.Next{S.Sum{[1n, 0n, 0n, 1n]}, S.Last{}}}}}]

def held_c_rests(+mb: Nat, +mc: Nat, +wb: Nat, +wc: Nat, +w: Nat, +u: Nat, +s: Nat, +fb: Nat, +f6: Nat, +f8: Nat,
  +h: U.Held(mb, mc, wb, wc, w, u, s, fb, 1n, f6, f8)) ->
    U.Held(mb, mc, wb, wc, w, u, s, fb, 0n, f6, f8):
  S.keeps(U.held_bounds(), held_c_rests_proofs(),
     U.held_bounds(),
    [T.V{0n}, T.V{1n}, T.V{2n}, T.V{3n}, T.V{4n}, T.V{5n}, T.V{6n}, T.V{7n}, T.K{1n}, T.V{8n}, T.V{9n}, T.V{0n}, T.V{1n}, T.V{2n}, T.V{3n}, T.V{4n}, T.V{5n}, T.V{6n}, T.V{7n}, T.V{8n}, T.V{9n}],
    [T.V{0n}, T.V{1n}, T.V{2n}, T.V{3n}, T.V{4n}, T.V{5n}, T.V{6n}, T.V{7n}, T.K{0n}, T.V{8n}, T.V{9n}],
    [mb, mc, wb, wc, w, u, s, fb, f6, f8], {==},
    h)

def held_c_works_proofs() -> +List<S.Cert>:
  [S.Open{2n, S.Next{S.Sum{[1n, 1n]}, S.Last{}}},
    S.Open{3n, S.Next{S.Sum{[1n, 1n]}, S.Last{}}},
    S.Open{4n, S.Next{S.Sum{[1n, 1n]}, S.Last{}}},
    S.Open{5n, S.Next{S.Open{1n, S.Next{S.Sum{[1n, 0n, 1n]}, S.Next{S.Sum{[1n, 1n, 1n]}, S.Last{}}}}, S.Last{}}},
    S.Open{6n, S.Next{S.Sum{[1n, 1n]}, S.Last{}}},
    S.Open{7n, S.Next{S.Sum{[1n, 1n]}, S.Last{}}},
    S.Open{8n, S.Next{S.Sum{[1n, 1n]}, S.Last{}}},
    S.Open{9n, S.Next{S.Sum{[1n, 1n]}, S.Last{}}},
    S.Open{10n, S.Next{S.Sum{[1n, 1n]}, S.Last{}}},
    S.Sum{[1n]},
    S.Open{12n, S.Next{S.Sum{[1n, 1n]}, S.Last{}}},
    S.Open{13n, S.Next{S.Sum{[1n, 1n]}, S.Last{}}},
    S.Open{0n, S.Next{S.Open{14n, S.Next{S.Sum{[1n, 0n, 1n]}, S.Next{S.Sum{[1n, 1n, 0n, 1n]}, S.Last{}}}}, S.Last{}}},
    S.Open{0n, S.Next{S.Open{15n, S.Next{S.Sum{[1n, 0n, 1n]}, S.Next{S.Sum{[1n, 0n, 0n, 1n]}, S.Next{S.Sum{[1n, 1n, 0n, 0n, 1n]}, S.Last{}}}}}, S.Last{}}}]

def held_c_works(+mb: Nat, +mc: Nat, +wb: Nat, +wc: Nat, +w: Nat, +u: Nat, +s: Nat, +fb: Nat, +f6: Nat, +f8: Nat, +w2: Nat,
  +h: U.Held(mb, mc, wb, wc, w, u, s, fb, 1n, f6, f8), 
  +h0: T.Le(wc, 1n+w2), 
  +h1: S.Yes(Nat.is_le(w2, 0n) || (Nat.is_le(1n+w2, wc) || False{}))) ->
    U.Held(mb, mc, wb, w2, w, u, s, fb, 0n, f6, f8):
  S.keeps(U.held_bounds(), held_c_works_proofs(),
    [T.Claim{T.V{14n}, T.Plus{T.K{1n}, T.V{21n}}}] <> [T.Claim{T.V{21n}, T.K{0n}}, T.Claim{T.Plus{T.K{1n}, T.V{21n}}, T.V{14n}}] <> U.held_bounds(),
    [T.V{0n}, T.V{1n}, T.V{2n}, T.V{3n}, T.V{4n}, T.V{5n}, T.V{6n}, T.V{7n}, T.K{1n}, T.V{8n}, T.V{9n}, T.V{0n}, T.V{1n}, T.V{2n}, T.V{3n}, T.V{4n}, T.V{5n}, T.V{6n}, T.V{7n}, T.V{8n}, T.V{9n}, T.V{10n}],
    [T.V{0n}, T.V{1n}, T.V{2n}, T.V{10n}, T.V{4n}, T.V{5n}, T.V{6n}, T.V{7n}, T.K{0n}, T.V{8n}, T.V{9n}],
    [mb, mc, wb, wc, w, u, s, fb, f6, f8, w2], {==},
    (U.sure(Nat.is_le(wc, 1n+w2), h0), (h1, h)))

def held_c_makes_proofs() -> +List<S.Cert>:
  [S.Open{0n, S.Next{S.Sum{[1n, 1n]}, S.Last{}}},
    S.Open{2n, S.Next{S.Open{7n, S.Next{S.Open{10n, S.Next{S.Open{12n, S.Next{S.Sum{[1n, 0n, 0n, 0n, 1n]}, S.Next{S.Sum{[1n, 2n, 12n, 1n, 40n]}, S.Last{}}}}, S.Last{}}}, S.Last{}}}, S.Last{}}},
    S.Open{2n, S.Next{S.Sum{[1n, 1n]}, S.Last{}}},
    S.Sum{[1n]},
    S.Open{4n, S.Next{S.Sum{[1n, 1n]}, S.Last{}}},
    S.Open{5n, S.Next{S.Sum{[1n, 1n]}, S.Last{}}},
    S.Open{6n, S.Next{S.Sum{[1n, 1n]}, S.Last{}}},
    S.Open{7n, S.Next{S.Sum{[1n, 1n]}, S.Last{}}},
    S.Open{8n, S.Next{S.Sum{[1n, 1n]}, S.Last{}}},
    S.Sum{[1n]},
    S.Open{10n, S.Next{S.Sum{[1n, 1n]}, S.Last{}}},
    S.Open{11n, S.Next{S.Sum{[1n, 1n]}, S.Last{}}},
    S.Open{6n, S.Next{S.Open{8n, S.Next{S.Open{12n, S.Next{S.Sum{[40n, 1n, 2n, 0n, 1n]}, S.Next{S.Sum{[1n, 0n, 0n, 0n, 1n]}, S.Last{}}}}, S.Last{}}}, S.Last{}}},
    S.Open{4n, S.Next{S.Open{8n, S.Next{S.Open{13n, S.Next{S.Sum{[40n, 1n, 2n, 0n, 0n, 1n]}, S.Next{S.Sum{[1n, 0n, 0n, 0n, 1n]}, S.Next{S.Sum{[1n, 0n, 0n, 0n, 0n, 1n]}, S.Last{}}}}}, S.Last{}}}, S.Last{}}}]

def held_c_makes(+mb: Nat, +mc: Nat, +wb: Nat, +w: Nat, +u: Nat, +s: Nat, +fb: Nat, +f6: Nat, +f8: Nat,
  +h: U.Held(mb, mc, wb, 0n, w, u, s, fb, 1n, f6, f8)) ->
    U.Held(mb, 1n+mc, wb, 40n, w, u, s, fb, 0n, f6, f8):
  S.keeps(U.held_bounds(), held_c_makes_proofs(),
     U.held_bounds(),
    [T.V{0n}, T.V{1n}, T.V{2n}, T.K{0n}, T.V{3n}, T.V{4n}, T.V{5n}, T.V{6n}, T.K{1n}, T.V{7n}, T.V{8n}, T.V{0n}, T.V{1n}, T.V{2n}, T.V{3n}, T.V{4n}, T.V{5n}, T.V{6n}, T.V{7n}, T.V{8n}],
    [T.V{0n}, T.Plus{T.K{1n}, T.V{1n}}, T.V{2n}, T.K{40n}, T.V{3n}, T.V{4n}, T.V{5n}, T.V{6n}, T.K{0n}, T.V{7n}, T.V{8n}],
    [mb, mc, wb, w, u, s, fb, f6, f8], {==},
    h)

def held_c_gives_proofs() -> +List<S.Cert>:
  [S.Open{0n, S.Next{S.Sum{[1n, 1n]}, S.Last{}}},
    S.Open{1n, S.Next{S.Sum{[1n, 1n]}, S.Last{}}},
    S.Open{2n, S.Next{S.Sum{[1n, 1n]}, S.Last{}}},
    S.Sum{[1n]},
    S.Open{4n, S.Next{S.Sum{[1n, 1n]}, S.Last{}}},
    S.Open{5n, S.Next{S.Sum{[1n, 1n]}, S.Last{}}},
    S.Open{6n, S.Next{S.Sum{[1n, 1n]}, S.Last{}}},
    S.Open{7n, S.Next{S.Sum{[1n, 1n]}, S.Last{}}},
    S.Open{8n, S.Next{S.Sum{[1n, 1n]}, S.Last{}}},
    S.Sum{[1n]},
    S.Open{10n, S.Next{S.Sum{[1n, 1n]}, S.Last{}}},
    S.Open{11n, S.Next{S.Sum{[1n, 1n]}, S.Last{}}},
    S.Open{12n, S.Next{S.Sum{[1n, 1n]}, S.Next{S.Sum{[1n, 0n, 1n]}, S.Last{}}}},
    S.Open{13n, S.Next{S.Sum{[1n, 1n]}, S.Next{S.Sum{[1n, 0n, 1n]}, S.Next{S.Sum{[1n, 0n, 0n, 1n]}, S.Last{}}}}}]

def held_c_gives(+mb: Nat, +mc: Nat, +wb: Nat, +w: Nat, +u: Nat, +s: Nat, +fb: Nat, +f6: Nat, +f8: Nat,
  +h: U.Held(mb, mc, wb, 0n, w, u, s, fb, 1n, f6, f8)) ->
    U.Held(mb, mc, wb, 40n, w, u, s, fb, 0n, f6, f8):
  S.keeps(U.held_bounds(), held_c_gives_proofs(),
     U.held_bounds(),
    [T.V{0n}, T.V{1n}, T.V{2n}, T.K{0n}, T.V{3n}, T.V{4n}, T.V{5n}, T.V{6n}, T.K{1n}, T.V{7n}, T.V{8n}, T.V{0n}, T.V{1n}, T.V{2n}, T.V{3n}, T.V{4n}, T.V{5n}, T.V{6n}, T.V{7n}, T.V{8n}],
    [T.V{0n}, T.V{1n}, T.V{2n}, T.K{40n}, T.V{3n}, T.V{4n}, T.V{5n}, T.V{6n}, T.K{0n}, T.V{7n}, T.V{8n}],
    [mb, mc, wb, w, u, s, fb, f6, f8], {==},
    h)

def held_c_hands_proofs() -> +List<S.Cert>:
  [S.Open{0n, S.Next{S.Sum{[1n, 1n]}, S.Last{}}},
    S.Open{1n, S.Next{S.Sum{[1n, 1n]}, S.Last{}}},
    S.Open{2n, S.Next{S.Sum{[1n, 1n]}, S.Last{}}},
    S.Open{3n, S.Next{S.Sum{[1n, 1n]}, S.Last{}}},
    S.Open{4n, S.Next{S.Sum{[1n, 1n]}, S.Last{}}},
    S.Open{5n, S.Next{S.Sum{[1n, 1n]}, S.Last{}}},
    S.Open{6n, S.Next{S.Sum{[1n, 1n]}, S.Last{}}},
    S.Open{7n, S.Next{S.Sum{[1n, 1n]}, S.Last{}}},
    S.Open{8n, S.Next{S.Sum{[1n, 1n]}, S.Last{}}},
    S.Open{9n, S.Next{S.Sum{[1n, 1n]}, S.Last{}}},
    S.Open{10n, S.Next{S.Sum{[1n, 1n]}, S.Last{}}},
    S.Open{11n, S.Next{S.Sum{[1n, 1n]}, S.Last{}}},
    S.Open{12n, S.Next{S.Sum{[1n, 1n]}, S.Next{S.Sum{[1n, 0n, 1n]}, S.Last{}}}},
    S.Open{13n, S.Next{S.Sum{[1n, 1n]}, S.Next{S.Sum{[1n, 0n, 1n]}, S.Next{S.Sum{[1n, 0n, 0n, 1n]}, S.Last{}}}}}]

def held_c_hands(+mb: Nat, +mc: Nat, +wb: Nat, +wc: Nat, +w: Nat, +u: Nat, +s: Nat, +fb: Nat, +fc: Nat, +f6: Nat, +f8: Nat,
  +h: U.Held(mb, 1n+mc, wb, wc, w, u, s, fb, fc, f6, f8)) ->
    U.Held(mb, mc, wb, wc, w, u, s, fb, fc, f6, f8):
  S.keeps(U.held_bounds(), held_c_hands_proofs(),
     U.held_bounds(),
    [T.V{0n}, T.Plus{T.K{1n}, T.V{1n}}, T.V{2n}, T.V{3n}, T.V{4n}, T.V{5n}, T.V{6n}, T.V{7n}, T.V{8n}, T.V{9n}, T.V{10n}, T.V{0n}, T.V{1n}, T.V{2n}, T.V{3n}, T.V{4n}, T.V{5n}, T.V{6n}, T.V{7n}, T.V{8n}, T.V{9n}, T.V{10n}],
    [T.V{0n}, T.V{1n}, T.V{2n}, T.V{3n}, T.V{4n}, T.V{5n}, T.V{6n}, T.V{7n}, T.V{8n}, T.V{9n}, T.V{10n}],
    [mb, mc, wb, wc, w, u, s, fb, fc, f6, f8], {==},
    h)

def held_c_sells_proofs() -> +List<S.Cert>:
  [S.Open{0n, S.Next{S.Sum{[1n, 1n]}, S.Last{}}},
    S.Open{1n, S.Next{S.Sum{[1n, 1n]}, S.Last{}}},
    S.Open{2n, S.Next{S.Sum{[1n, 1n]}, S.Last{}}},
    S.Open{3n, S.Next{S.Sum{[1n, 1n]}, S.Last{}}},
    S.Sum{[1n]},
    S.Sum{[1n]},
    S.Sum{[1n]},
    S.Sum{[1n]},
    S.Open{8n, S.Next{S.Sum{[1n, 1n]}, S.Last{}}},
    S.Open{9n, S.Next{S.Sum{[1n, 1n]}, S.Last{}}},
    S.Sum{[1n]},
    S.Open{11n, S.Next{S.Sum{[1n, 1n]}, S.Last{}}},
    S.Open{7n, S.Next{S.Open{12n, S.Next{S.Sum{[1n, 0n, 1n]}, S.Next{S.Sum{[1n, 12n, 0n, 1n]}, S.Last{}}}}, S.Last{}}},
    S.Open{7n, S.Next{S.Open{12n, S.Next{S.Sum{[1n, 0n, 1n]}, S.Next{S.Sum{[1n, 12n, 0n, 0n, 1n]}, S.Last{}}}}, S.Last{}}}]

def held_c_sells(+mb: Nat, +mc: Nat, +wb: Nat, +wc: Nat, +u: Nat, +s: Nat, +fb: Nat, +fc: Nat, +f8: Nat,
  +h: U.Held(mb, 1n+mc, wb, wc, 0n, u, s, fb, fc, 1n, f8)) ->
    U.Held(mb, mc, wb, wc, 12n, 6n, 0n, fb, fc, 0n, f8):
  S.keeps(U.held_bounds(), held_c_sells_proofs(),
     U.held_bounds(),
    [T.V{0n}, T.Plus{T.K{1n}, T.V{1n}}, T.V{2n}, T.V{3n}, T.K{0n}, T.V{4n}, T.V{5n}, T.V{6n}, T.V{7n}, T.K{1n}, T.V{8n}, T.V{0n}, T.V{1n}, T.V{2n}, T.V{3n}, T.V{4n}, T.V{5n}, T.V{6n}, T.V{7n}, T.V{8n}],
    [T.V{0n}, T.V{1n}, T.V{2n}, T.V{3n}, T.K{12n}, T.K{6n}, T.K{0n}, T.V{6n}, T.V{7n}, T.K{0n}, T.V{8n}],
    [mb, mc, wb, wc, u, s, fb, fc, f8], {==},
    h)

def held_waits_proofs() -> +List<S.Cert>:
  [S.Open{1n, S.Next{S.Sum{[1n, 1n]}, S.Last{}}},
    S.Open{2n, S.Next{S.Sum{[1n, 1n]}, S.Last{}}},
    S.Open{3n, S.Next{S.Sum{[1n, 1n]}, S.Last{}}},
    S.Open{4n, S.Next{S.Sum{[1n, 1n]}, S.Last{}}},
    S.Open{5n, S.Next{S.Sum{[1n, 1n]}, S.Last{}}},
    S.Open{0n, S.Next{S.Sum{[1n, 1n]}, S.Last{}}},
    S.Open{7n, S.Next{S.Sum{[1n, 1n]}, S.Last{}}},
    S.Open{8n, S.Next{S.Sum{[1n, 1n]}, S.Last{}}},
    S.Open{9n, S.Next{S.Sum{[1n, 1n]}, S.Last{}}},
    S.Open{10n, S.Next{S.Sum{[1n, 1n]}, S.Last{}}},
    S.Sum{[1n]},
    S.Open{12n, S.Next{S.Sum{[1n, 1n]}, S.Last{}}},
    S.Open{13n, S.Next{S.Sum{[1n, 1n]}, S.Next{S.Sum{[1n, 0n, 1n]}, S.Last{}}}},
    S.Open{14n, S.Next{S.Sum{[1n, 1n]}, S.Next{S.Sum{[1n, 0n, 1n]}, S.Next{S.Sum{[1n, 0n, 0n, 1n]}, S.Last{}}}}}]

def held_waits(+mb: Nat, +mc: Nat, +wb: Nat, +wc: Nat, +w: Nat, +u: Nat, +s: Nat, +fb: Nat, +fc: Nat, +f8: Nat,
  +h: U.Held(mb, mc, wb, wc, w, 1n+u, s, fb, fc, 1n, f8), 
  +h0: T.Le(1n, u)) ->
    U.Held(mb, mc, wb, wc, w, u, s, fb, fc, 0n, f8):
  S.keeps(U.held_bounds(), held_waits_proofs(),
    [T.Claim{T.K{1n}, T.V{16n}}] <> U.held_bounds(),
    [T.V{0n}, T.V{1n}, T.V{2n}, T.V{3n}, T.V{4n}, T.Plus{T.K{1n}, T.V{5n}}, T.V{6n}, T.V{7n}, T.V{8n}, T.K{1n}, T.V{9n}, T.V{0n}, T.V{1n}, T.V{2n}, T.V{3n}, T.V{4n}, T.V{5n}, T.V{6n}, T.V{7n}, T.V{8n}, T.V{9n}],
    [T.V{0n}, T.V{1n}, T.V{2n}, T.V{3n}, T.V{4n}, T.V{5n}, T.V{6n}, T.V{7n}, T.V{8n}, T.K{0n}, T.V{9n}],
    [mb, mc, wb, wc, w, u, s, fb, fc, f8], {==},
    (U.sure(Nat.is_le(1n, u), h0), h))

def held_none_proofs() -> +List<S.Cert>:
  [S.Open{2n, S.Next{S.Sum{[1n, 1n]}, S.Last{}}},
    S.Open{3n, S.Next{S.Sum{[1n, 1n]}, S.Last{}}},
    S.Open{4n, S.Next{S.Sum{[1n, 1n]}, S.Last{}}},
    S.Open{5n, S.Next{S.Sum{[1n, 1n]}, S.Last{}}},
    S.Open{6n, S.Next{S.Sum{[1n, 1n]}, S.Last{}}},
    S.Sum{[1n]},
    S.Sum{[1n]},
    S.Open{9n, S.Next{S.Sum{[1n, 1n]}, S.Last{}}},
    S.Open{10n, S.Next{S.Sum{[1n, 1n]}, S.Last{}}},
    S.Open{11n, S.Next{S.Sum{[1n, 1n]}, S.Last{}}},
    S.Sum{[1n]},
    S.Open{13n, S.Next{S.Sum{[1n, 1n]}, S.Last{}}},
    S.Open{13n, S.Next{S.Open{1n, S.Next{S.Open{15n, S.Next{S.Sum{[1n, 0n, 0n, 1n]}, S.Next{S.Sum{[1n, 1n]}, S.Next{S.Sum{[1n, 2n, 2n, 0n, 1n]}, S.Last{}}}}}, S.Next{S.Open{0n, S.Next{S.Open{15n, S.Next{S.Sum{[1n, 0n, 0n, 0n, 1n]}, S.Next{S.Sum{[1n, 1n]}, S.Next{S.Sum{[1n, 2n, 0n, 2n, 0n, 1n]}, S.Last{}}}}}, S.Next{S.Sum{[1n, 1n, 0n, 1n]}, S.Last{}}}}, S.Last{}}}}, S.Last{}}},
    S.Open{15n, S.Next{S.Sum{[1n, 1n]}, S.Next{S.Sum{[1n, 0n, 1n]}, S.Next{S.Sum{[1n, 0n, 0n, 1n]}, S.Last{}}}}}]

def held_none(+mb: Nat, +mc: Nat, +wb: Nat, +wc: Nat, +w: Nat, +u: Nat, +s: Nat, +fb: Nat, +fc: Nat, +f8: Nat,
  +h: U.Held(mb, mc, wb, wc, w, u, s, fb, fc, 1n, f8), 
  +h0: S.Yes(Nat.is_le(1n, w) || (Nat.is_le(mb, 0n) || False{})), 
  +h1: S.Yes(Nat.is_le(1n, w) || (Nat.is_le(mc, 0n) || False{}))) ->
    U.Held(mb, mc, wb, wc, w, 1n, s, fb, fc, 0n, f8):
  S.keeps(U.held_bounds(), held_none_proofs(),
    [T.Claim{T.K{1n}, T.V{15n}}, T.Claim{T.V{11n}, T.K{0n}}] <> [T.Claim{T.K{1n}, T.V{15n}}, T.Claim{T.V{12n}, T.K{0n}}] <> U.held_bounds(),
    [T.V{0n}, T.V{1n}, T.V{2n}, T.V{3n}, T.V{4n}, T.V{5n}, T.V{6n}, T.V{7n}, T.V{8n}, T.K{1n}, T.V{9n}, T.V{0n}, T.V{1n}, T.V{2n}, T.V{3n}, T.V{4n}, T.V{5n}, T.V{6n}, T.V{7n}, T.V{8n}, T.V{9n}],
    [T.V{0n}, T.V{1n}, T.V{2n}, T.V{3n}, T.V{4n}, T.K{1n}, T.V{6n}, T.V{7n}, T.V{8n}, T.K{0n}, T.V{9n}],
    [mb, mc, wb, wc, w, u, s, fb, fc, f8], {==},
    (h0, (h1, h)))

def held_coal_proofs() -> +List<S.Cert>:
  [S.Open{2n, S.Next{S.Sum{[1n, 1n]}, S.Last{}}},
    S.Open{3n, S.Next{S.Sum{[1n, 1n]}, S.Last{}}},
    S.Open{4n, S.Next{S.Sum{[1n, 1n]}, S.Last{}}},
    S.Open{5n, S.Next{S.Sum{[1n, 1n]}, S.Last{}}},
    S.Open{6n, S.Next{S.Sum{[1n, 1n]}, S.Last{}}},
    S.Sum{[1n]},
    S.Sum{[1n]},
    S.Sum{[1n]},
    S.Open{10n, S.Next{S.Sum{[1n, 1n]}, S.Last{}}},
    S.Open{11n, S.Next{S.Sum{[1n, 1n]}, S.Last{}}},
    S.Sum{[1n]},
    S.Open{13n, S.Next{S.Sum{[1n, 1n]}, S.Last{}}},
    S.Open{7n, S.Next{S.Open{13n, S.Next{S.Open{14n, S.Next{S.Sum{[1n, 0n, 0n, 1n]}, S.Next{S.Open{15n, S.Next{S.Sum{[1n, 0n, 0n, 0n, 1n]}, S.Next{S.Open{0n, S.Next{S.Sum{[12n, 0n, 1n, 0n, 2n, 0n, 1n]}, S.Next{S.Sum{[1n, 1n]}, S.Next{S.Open{1n, S.Next{S.Sum{[12n, 0n, 0n, 1n, 0n, 2n, 0n, 1n]}, S.Next{S.Sum{[1n, 0n, 1n]}, S.Next{S.Sum{[1n, 1n, 0n, 0n, 0n, 0n, 1n]}, S.Last{}}}}}, S.Last{}}}}}, S.Next{S.Sum{[1n, 0n, 2n, 0n, 0n, 1n]}, S.Last{}}}}}, S.Last{}}}}, S.Last{}}}, S.Last{}}},
    S.Open{15n, S.Next{S.Sum{[1n, 1n]}, S.Next{S.Sum{[1n, 0n, 1n]}, S.Next{S.Sum{[1n, 0n, 0n, 1n]}, S.Last{}}}}}]

def held_coal(+mb: Nat, +mc: Nat, +wb: Nat, +wc: Nat, +w: Nat, +u: Nat, +s: Nat, +fb: Nat, +fc: Nat, +f8: Nat,
  +h: U.Held(mb, mc, wb, wc, w, u, s, fb, fc, 1n, f8), 
  +h0: S.Yes(Nat.is_le(s, 0n) || (Nat.is_le(1n, w) || (Nat.is_le(mb, 0n) || False{}))), 
  +h1: S.Yes(Nat.is_le(s, 0n) || (Nat.is_le(1n, w) || (Nat.is_le(mc, 0n) || False{})))) ->
    U.Held(mb, mc, wb, wc, w, 6n, 1n, fb, fc, 0n, f8):
  S.keeps(U.held_bounds(), held_coal_proofs(),
    [T.Claim{T.V{17n}, T.K{0n}}, T.Claim{T.K{1n}, T.V{15n}}, T.Claim{T.V{11n}, T.K{0n}}] <> [T.Claim{T.V{17n}, T.K{0n}}, T.Claim{T.K{1n}, T.V{15n}}, T.Claim{T.V{12n}, T.K{0n}}] <> U.held_bounds(),
    [T.V{0n}, T.V{1n}, T.V{2n}, T.V{3n}, T.V{4n}, T.V{5n}, T.V{6n}, T.V{7n}, T.V{8n}, T.K{1n}, T.V{9n}, T.V{0n}, T.V{1n}, T.V{2n}, T.V{3n}, T.V{4n}, T.V{5n}, T.V{6n}, T.V{7n}, T.V{8n}, T.V{9n}],
    [T.V{0n}, T.V{1n}, T.V{2n}, T.V{3n}, T.V{4n}, T.K{6n}, T.K{1n}, T.V{7n}, T.V{8n}, T.K{0n}, T.V{9n}],
    [mb, mc, wb, wc, w, u, s, fb, fc, f8], {==},
    (h0, (h1, h)))

def held_belt_proofs() -> +List<S.Cert>:
  [S.Open{2n, S.Next{S.Sum{[1n, 1n]}, S.Last{}}},
    S.Open{3n, S.Next{S.Sum{[1n, 1n]}, S.Last{}}},
    S.Open{4n, S.Next{S.Sum{[1n, 1n]}, S.Last{}}},
    S.Open{5n, S.Next{S.Sum{[1n, 1n]}, S.Last{}}},
    S.Open{6n, S.Next{S.Open{1n, S.Next{S.Sum{[1n, 0n, 1n]}, S.Next{S.Sum{[1n, 1n, 1n]}, S.Last{}}}}, S.Last{}}},
    S.Open{7n, S.Next{S.Sum{[1n, 1n]}, S.Last{}}},
    S.Open{8n, S.Next{S.Sum{[1n, 1n]}, S.Last{}}},
    S.Open{9n, S.Next{S.Sum{[1n, 1n]}, S.Last{}}},
    S.Open{10n, S.Next{S.Sum{[1n, 1n]}, S.Last{}}},
    S.Open{11n, S.Next{S.Sum{[1n, 1n]}, S.Last{}}},
    S.Open{12n, S.Next{S.Sum{[1n, 1n]}, S.Last{}}},
    S.Sum{[1n]},
    S.Open{14n, S.Next{S.Sum{[1n, 1n]}, S.Next{S.Sum{[1n, 0n, 1n]}, S.Last{}}}},
    S.Open{1n, S.Next{S.Sum{[1n, 0n, 1n]}, S.Next{S.Open{15n, S.Next{S.Sum{[1n, 0n, 1n]}, S.Next{S.Sum{[1n, 1n, 0n, 1n]}, S.Next{S.Sum{[1n, 2n, 0n, 0n, 1n]}, S.Last{}}}}}, S.Last{}}}}]

def held_belt(+mb: Nat, +mc: Nat, +wb: Nat, +wc: Nat, +w: Nat, +u: Nat, +s: Nat, +fb: Nat, +fc: Nat, +f6: Nat, +w2: Nat,
  +h: U.Held(mb, mc, wb, wc, w, u, s, fb, fc, f6, 1n), 
  +h0: T.Le(w, 1n+w2), 
  +h1: S.Yes(Nat.is_le(w2, 0n) || (Nat.is_le(1n+w2, w) || False{}))) ->
    U.Held(mb, mc, wb, wc, w2, u, s, fb, fc, f6, 0n):
  S.keeps(U.held_bounds(), held_belt_proofs(),
    [T.Claim{T.V{15n}, T.Plus{T.K{1n}, T.V{21n}}}] <> [T.Claim{T.V{21n}, T.K{0n}}, T.Claim{T.Plus{T.K{1n}, T.V{21n}}, T.V{15n}}] <> U.held_bounds(),
    [T.V{0n}, T.V{1n}, T.V{2n}, T.V{3n}, T.V{4n}, T.V{5n}, T.V{6n}, T.V{7n}, T.V{8n}, T.V{9n}, T.K{1n}, T.V{0n}, T.V{1n}, T.V{2n}, T.V{3n}, T.V{4n}, T.V{5n}, T.V{6n}, T.V{7n}, T.V{8n}, T.V{9n}, T.V{10n}],
    [T.V{0n}, T.V{1n}, T.V{2n}, T.V{3n}, T.V{10n}, T.V{5n}, T.V{6n}, T.V{7n}, T.V{8n}, T.V{9n}, T.K{0n}],
    [mb, mc, wb, wc, w, u, s, fb, fc, f6, w2], {==},
    (U.sure(Nat.is_le(w, 1n+w2), h0), (h1, h)))
