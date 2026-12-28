o='''
# ---- Rounding keeps an item past any multiple of 64 it has passed ----

def near_keep(+s: U32, +half: U32, +k: Nat, +c: U32, +even: Bool, +ts: M.No(T.tall32(s)), +th: M.No(T.tall32(half)),
  +tp: M.No(T.tall32((half - 1 : U32))), +e2: {U32.not(((half + half : U32) - 1 : U32)) == U32{T.high(32n, k)} : U32},
  +e3: {(c .&. U32{T.high(32n, k)} : U32) == c : U32}, +h: T.Below(c, s)) ->
    T.Below(c, ((s + M.tie(half, even) : U32) .&. U32.not(((half + half : U32) - 1 : U32)) : U32)):
  +t = {M.tie(half, even) : U32}
  %Equal.sym(U32, U32.not(((half + half : U32) - 1 : U32)), U32{T.high(32n, k)}, e2) : T.Below(c, ((s + t : U32) .&. _ : U32))
  +a = {T.mask_mono_val(k, c, (s + t : U32), @lin{vc <= vst ;; vc: T.val(c) ;; vst: T.val((s + t : U32)) ;; vs: T.val(s) ;; vt: T.val(t) ;;
      vc <= vs := T.le_val(c, s, h) ;; vs + vt <= vst := T.add_least(s, t, ts, T.tie_short(even, half, tp, th))}@) :
    T.Le(T.val((c .&. U32{T.high(32n, k)} : U32)), T.val(((s + t : U32) .&. U32{T.high(32n, k)} : U32)))}
  T.val_le(c, ((s + t : U32) .&. U32{T.high(32n, k)} : U32),
    (%e3 : T.Le(T.val(_), T.val(((s + t : U32) .&. U32{T.high(32n, k)} : U32)))
      a))

def wide() -> U32:
  236000000

def wide_over() -> U32:
  50000000
'''
hs=[1,2,4,8,16,32,64,128]
for j,h in enumerate(hs):
    o+=f'''
def wt{j}() -> M.No(T.tall32({h})):
  {{==}}

def wp{j}() -> M.No(T.tall32(({h} - 1 : U32))):
  {{==}}

def wm{j}() -> {{U32.not((({h} + {h} : U32) - 1 : U32)) == U32{{T.high(32n, {j+1}n)}} : U32}}:
  {{==}}

def wc{j}() -> {{(236000000 .&. U32{{T.high(32n, {j+1}n)}} : U32) == 236000000 : U32}}:
  {{==}}

def wn{j}(+s: U32, +ts: M.No(T.tall32(s)), +h: T.Below(236000000, s)) -> T.Below(236000000, M.nearest(s, {h})):
  near_keep(s, {h}, {j+1}n, 236000000, U32.is_zero((s .&. ({h} + {h} : U32) : U32)), ts, wt{j}(), wp{j}(), wm{j}(), wc{j}(), h)
'''
for j in range(7,-1,-1):
    h=hs[j]
    if j==7:
        o+=f'''
def wg7(b: Bool, +s: U32, +ts: M.No(T.tall32(s)), +h: T.Below(236000000, s)) -> T.Below(236000000, M.rounded.go(0n, s, 128, b)):
  wn7(s, ts, h)
'''
    else:
        o+=f'''
def wg{j}(b: Bool, +s: U32, +ts: M.No(T.tall32(s)), +h: T.Below(236000000, s)) -> T.Below(236000000, M.rounded.go({7-j}n, s, {h}, b)):
  match b:
    case True{{}}:
      wn{j}(s, ts, h)
    case False{{}}:
      wg{j+1}(U32.is_lt(s, ({h} * 67108864 : U32)), s, ts, h)
'''
o+='''
def wide_if(b: Bool, +s: U32, +ts: M.No(T.tall32(s)), +h: T.Below(wide(), s)) -> T.Below(wide(), M.rounded.if(s, b)):
  match b:
    case True{}:
      h
    case False{}:
      wg0(U32.is_lt(s, 33554432), s, ts, h)

def wide_round(+s: U32, +ts: M.No(T.tall32(s)), +h: T.Below(wide(), s)) -> T.Below(wide(), M.rounded(s)):
  wide_if(U32.is_lt(s, 16777216), s, ts, h)
'''
open('r.b','w').write(o)
