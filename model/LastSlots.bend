import Base
import ./Machine.bend as M

# Taking a list apart by a list of slots: each slot takes the first entry that fits it. If that uses up the list, the entries in the
# order of the slots are a rearrangement of it, in the sense of LastAnyBuild.mixed.
# eq and fit: when two entries are the same, and when an entry fits a slot. same, refl: eq says so exactly for equal entries.

def Yes(b: Bool) -> Data:
  M.Yes(b)

# mixed and what it uses are copies of LastAnyBuild's, so that this file is light; LastWritten says that they are the same.
def put(~A: Data, t: A, m: Maybe<&2, +List<A>>) -> Maybe<&2, +List<A>>:
  match m:
    case None{}:
      None{}
    case Some{r}:
      Some{t <> r}

def here(~A: Data, same: Bool, t: A, r: +List<A>, rest: Unit -> Maybe<&2, +List<A>>) -> Maybe<&2, +List<A>>:
  match same:
    case True{}:
      Some{r}
    case False{}:
      put(~A, t, rest(Unit{}))

def without(~A: Data, ~eq: A -> A -> Bool, +t: A, us: +List<A>) -> Maybe<&2, +List<A>>:
  match us:
    case Nil{}:
      None{}
    case Con{+u, +r}:
      here(~A, eq(t, u), u, r, _ => without(~A, ~eq, t, r))

def empty(~A: Data, us: +List<A>) -> Bool:
  match us:
    case Nil{}:
      True{}
    case Con{u, r}:
      False{}

def then(~A: Data, m: Maybe<&2, +List<A>>, f: +List<A> -> Bool) -> Bool:
  match m:
    case None{}:
      False{}
    case Some{r}:
      f(r)

def mixed(~A: Data, ~eq: A -> A -> Bool, ts: +List<A>, +us: +List<A>) -> Bool:
  match ts:
    case Nil{}:
      empty(~A, us)
    case Con{+t, +r}:
      then(~A, without(~A, ~eq, t, us), v => mixed(~A, ~eq, r, v))

type Pull<-A: Data> is Data:
  Pull{u: A, r: +List<A>}

def pulled(~A: Data, t: A, m: Maybe<&2, Pull<A>>) -> Maybe<&2, Pull<A>>:
  match m:
    case None{}:
      None{}
    case Some{Pull{u, r}}:
      Some{Pull{u, t <> r}}

def take.if(~A: Data, now: Bool, +t: A, +r: +List<A>, rest: Unit -> Maybe<&2, Pull<A>>) -> Maybe<&2, Pull<A>>:
  match now:
    case True{}:
      Some{Pull{t, r}}
    case False{}:
      pulled(~A, t, rest(Unit{}))

def take(~A: Data, ~S: Data, ~fit: S -> A -> Bool, +s: S, ts: +List<A>) -> Maybe<&2, Pull<A>>:
  match ts:
    case Nil{}:
      None{}
    case Con{+t, +r}:
      take.if(~A, fit(s, t), t, r, _ => take(~A, ~S, ~fit, s, r))

# ---- What a taken entry is ----

def entry(-A: Data, z: A, m: Maybe<&2, Pull<A>>) -> A:
  match m:
    case None{}:
      z
    case Some{Pull{u, r}}:
      u

def others(-A: Data, m: Maybe<&2, Pull<A>>) -> +List<A>:
  match m:
    case None{}:
      Nil{}
    case Some{Pull{u, r}}:
      r

def is_got(-A: Data, m: Maybe<&2, Pull<A>>) -> Bool:
  match m:
    case None{}:
      False{}
    case Some{p}:
      True{}

# The rest behind an entry that doesn't fit.
def Behind(-A: Data, +t: A, +m: Maybe<&2, Pull<A>>, +u: A, +r: +List<A>) -> Type:
  &w:+List<A> -> M.Both({m == Some{Pull{u, w}} : Maybe<&2, Pull<A>>}, {t <> w == r : +List<A>})

def behind(~A: Data, +t: A, m: Maybe<&2, Pull<A>>, +u: A, +r: +List<A>, +e: {pulled(~A, t, m) == Some{Pull{u, r}} : Maybe<&2, Pull<A>>}) -> Behind(A, t, m, u, r):
  match m:
    case None{}:
      Empty.absurd(Behind(A, t, None{}, u, r), M.clash(Equal.cong(Maybe<&2, Pull<A>>, Bool, z => is_got(A, z), None{}, Some{Pull{u, r}}, e)))
    case Some{Pull{+v, +w}}:
      (w, (Equal.cong(A, Maybe<&2, Pull<A>>, z => Some{Pull{z, w}}, v, u, Equal.cong(Maybe<&2, Pull<A>>, A, z => entry(A, v, z), Some{Pull{v, t <> w}}, Some{Pull{u, r}}, e)),
        Equal.cong(Maybe<&2, Pull<A>>, +List<A>, z => others(A, z), Some{Pull{v, t <> w}}, Some{Pull{u, r}}, e)))

# The taken entry fits.
def took_fits.rest(~A: Data, ~S: Data, ~fit: S -> A -> Bool, +s: S, +t: A, +ts: +List<A>, +u: A, +r: +List<A>, b: Behind(A, t, take(~A, ~S, ~fit, s, ts), u, r),
    more: @+w:+List<A> -> @+m:{take(~A, ~S, ~fit, s, ts) == Some{Pull{u, w}} : Maybe<&2, Pull<A>>} -> Yes(fit(s, u))) -> Yes(fit(s, u)):
  (+w, x) = b
  (+m, l) = x
  more(w, m)

def took_fits.if(~A: Data, ~S: Data, ~fit: S -> A -> Bool, b: Bool, +s: S, +t: A, +ts: +List<A>, +u: A, +r: +List<A>, +eb: {fit(s, t) == b : Bool},
    +e: {take.if(~A, b, t, ts, _ => take(~A, ~S, ~fit, s, ts)) == Some{Pull{u, r}} : Maybe<&2, Pull<A>>}, more: @+w:+List<A> -> @+m:{take(~A, ~S, ~fit, s, ts) == Some{Pull{u, w}} : Maybe<&2, Pull<A>>} -> Yes(fit(s, u))) -> Yes(fit(s, u)):
  match b:
    case True{}:
      %Equal.cong(Maybe<&2, Pull<A>>, A, z => entry(A, t, z), Some{Pull{t, ts}}, Some{Pull{u, r}}, e) : Yes(fit(s, _))
      eb
    case False{}:
      took_fits.rest(~A, ~S, ~fit, s, t, ts, u, r, behind(~A, t, take(~A, ~S, ~fit, s, ts), u, r, e), more)

def took_fits(~A: Data, ~S: Data, ~fit: S -> A -> Bool, +s: S, ts: +List<A>, +u: A, +r: +List<A>, +e: {take(~A, ~S, ~fit, s, ts) == Some{Pull{u, r}} : Maybe<&2, Pull<A>>}) -> Yes(fit(s, u)):
  match ts:
    case Nil{}:
      Empty.absurd(Yes(fit(s, u)), M.clash(Equal.cong(Maybe<&2, Pull<A>>, Bool, z => is_got(A, z), None{}, Some{Pull{u, r}}, e)))
    case Con{+t, +l}:
      took_fits.if(~A, ~S, ~fit, fit(s, t), s, t, l, u, r, {==}, e, +w => +m => took_fits(~A, ~S, ~fit, s, l, u, w, m))

# ---- A rearrangement without the taken entry is one with it ----

# without(t, us) is there and what is left mixes with w.
def Left(~A: Data, ~eq: A -> A -> Bool, +m: Maybe<&2, +List<A>>, +w: +List<A>) -> Type:
  &v:+List<A> -> M.Both({m == Some{v} : Maybe<&2, +List<A>>}, Yes(mixed(~A, ~eq, w, v)))

def left_of(~A: Data, ~eq: A -> A -> Bool, m: Maybe<&2, +List<A>>, +w: +List<A>, +h: Yes(then(~A, m, v => mixed(~A, ~eq, w, v)))) -> Left(~A, ~eq, m, w):
  match m:
    case None{}:
      Empty.absurd(Left(~A, ~eq, None{}, w), M.clash(h))
    case Some{+v}:
      (v, ({==}, h))

# The entry t of the list isn't the taken one, since that one fits and t doesn't.
def mix_past(~A: Data, ~eq: A -> A -> Bool, b: Bool, +t: A, +l: +List<A>, +u: A, +us: +List<A>, +v: +List<A>, +e: {without(~A, ~eq, t, us) == Some{v} : Maybe<&2, +List<A>>},
    no: @+h:Yes(b) -> Empty, +h: Yes(mixed(~A, ~eq, l, u <> v))) -> Yes(then(~A, here(~A, b, u, us, _ => without(~A, ~eq, t, us)), z => mixed(~A, ~eq, l, z))):
  match b:
    case True{}:
      Empty.absurd(Yes(mixed(~A, ~eq, l, us)), no({==}))
    case False{}:
      %Equal.sym(Maybe<&2, +List<A>>, without(~A, ~eq, t, us), Some{v}, e) : Yes(then(~A, put(~A, u, _), z => mixed(~A, ~eq, l, z)))
      h

def unlike(~A: Data, ~S: Data, ~eq: A -> A -> Bool, ~fit: S -> A -> Bool, ~same: @+a:A -> @+b:A -> @+h:Yes(eq(a, b)) -> {a == b : A}, ~refl: @+a:A -> Yes(eq(a, a)), +s: S, +t: A, +u: A, +no: {fit(s, t) == False{} : Bool}, +yes: Yes(fit(s, u)), +h: Yes(eq(t, u))) -> Empty:
  M.clash(Equal.trans(Bool, False{}, fit(s, t), True{}, Equal.sym(Bool, fit(s, t), False{}, no),
    Equal.trans(Bool, fit(s, t), fit(s, u), True{}, Equal.cong(A, Bool, z => fit(s, z), t, u, same(t, u, h)), yes)))

def mix_in.left(~A: Data, ~S: Data, ~eq: A -> A -> Bool, ~fit: S -> A -> Bool, ~same: @+a:A -> @+b:A -> @+h:Yes(eq(a, b)) -> {a == b : A}, ~refl: @+a:A -> Yes(eq(a, a)), +s: S, +t: A, +l: +List<A>, +u: A, +us: +List<A>, +w: +List<A>, +no: {fit(s, t) == False{} : Bool}, +yes: Yes(fit(s, u)),
    x: Left(~A, ~eq, without(~A, ~eq, t, us), w), more: @+v:+List<A> -> @+h:Yes(mixed(~A, ~eq, w, v)) -> Yes(mixed(~A, ~eq, l, u <> v))) -> Yes(mixed(~A, ~eq, t <> l, u <> us)):
  (+v, y) = x
  (+e, +h) = y
  mix_past(~A, ~eq, eq(t, u), t, l, u, us, v, e, +k => unlike(~A, ~S, ~eq, ~fit, ~same, ~refl, s, t, u, no, yes, k), more(v, h))

def mix_in.rest(~A: Data, ~S: Data, ~eq: A -> A -> Bool, ~fit: S -> A -> Bool, ~same: @+a:A -> @+b:A -> @+h:Yes(eq(a, b)) -> {a == b : A}, ~refl: @+a:A -> Yes(eq(a, a)), +s: S, +t: A, +l: +List<A>, +u: A, +r: +List<A>, +us: +List<A>, +no: {fit(s, t) == False{} : Bool}, +yes: Yes(fit(s, u)),
    +h: Yes(mixed(~A, ~eq, r, us)), x: Behind(A, t, take(~A, ~S, ~fit, s, l), u, r),
    more: @+w:+List<A> -> @+m:{take(~A, ~S, ~fit, s, l) == Some{Pull{u, w}} : Maybe<&2, Pull<A>>} -> @+v:+List<A> -> @+k:Yes(mixed(~A, ~eq, w, v)) -> Yes(mixed(~A, ~eq, l, u <> v))) ->
    Yes(mixed(~A, ~eq, t <> l, u <> us)):
  (+w, y) = x
  (+m, +q) = y
  mix_in.left(~A, ~S, ~eq, ~fit, ~same, ~refl, s, t, l, u, us, w, no, yes,
    left_of(~A, ~eq, without(~A, ~eq, t, us), w, {%Equal.sym(+List<A>, t <> w, r, q) : Yes(mixed(~A, ~eq, _, us))
      h : Yes(mixed(~A, ~eq, t <> w, us))}), more(w, m))

def at_front(~A: Data, ~eq: A -> A -> Bool, b: Bool, +t: A, +l: +List<A>, +us: +List<A>, +e: Yes(b), +h: Yes(mixed(~A, ~eq, l, us))) ->
    Yes(then(~A, here(~A, b, t, us, _ => without(~A, ~eq, t, us)), z => mixed(~A, ~eq, l, z))):
  match b:
    case True{}:
      h
    case False{}:
      Empty.absurd(Yes(then(~A, put(~A, t, without(~A, ~eq, t, us)), z => mixed(~A, ~eq, l, z))), M.clash(e))

def mix_first(~A: Data, ~S: Data, ~eq: A -> A -> Bool, ~fit: S -> A -> Bool, ~same: @+a:A -> @+b:A -> @+h:Yes(eq(a, b)) -> {a == b : A}, ~refl: @+a:A -> Yes(eq(a, a)), +t: A, +l: +List<A>, +u: A, +r: +List<A>, +us: +List<A>, +e: {Some{Pull{t, l}} == Some{Pull{u, r}} : Maybe<&2, Pull<A>>},
    +h: Yes(mixed(~A, ~eq, r, us))) -> Yes(mixed(~A, ~eq, t <> l, u <> us)):
  +eu = {Equal.cong(Maybe<&2, Pull<A>>, A, z => entry(A, t, z), Some{Pull{t, l}}, Some{Pull{u, r}}, e) : {t == u : A}}
  +er = {Equal.cong(Maybe<&2, Pull<A>>, +List<A>, z => others(A, z), Some{Pull{t, l}}, Some{Pull{u, r}}, e) : {l == r : +List<A>}}
  %eu : Yes(mixed(~A, ~eq, t <> l, _ <> us))
  at_front(~A, ~eq, eq(t, t), t, l, us, refl(t), {%Equal.sym(+List<A>, l, r, er) : Yes(mixed(~A, ~eq, _, us))
    h : Yes(mixed(~A, ~eq, l, us))})

def mix_in.if(~A: Data, ~S: Data, ~eq: A -> A -> Bool, ~fit: S -> A -> Bool, ~same: @+a:A -> @+b:A -> @+h:Yes(eq(a, b)) -> {a == b : A}, ~refl: @+a:A -> Yes(eq(a, a)), b: Bool, +s: S, +t: A, +l: +List<A>, +u: A, +r: +List<A>, +us: +List<A>, +eb: {fit(s, t) == b : Bool}, +yes: Yes(fit(s, u)),
    +e: {take.if(~A, b, t, l, _ => take(~A, ~S, ~fit, s, l)) == Some{Pull{u, r}} : Maybe<&2, Pull<A>>}, +h: Yes(mixed(~A, ~eq, r, us)),
    more: @+w:+List<A> -> @+m:{take(~A, ~S, ~fit, s, l) == Some{Pull{u, w}} : Maybe<&2, Pull<A>>} -> @+v:+List<A> -> @+k:Yes(mixed(~A, ~eq, w, v)) -> Yes(mixed(~A, ~eq, l, u <> v))) ->
    Yes(mixed(~A, ~eq, t <> l, u <> us)):
  match b:
    case True{}:
      mix_first(~A, ~S, ~eq, ~fit, ~same, ~refl, t, l, u, r, us, e, h)
    case False{}:
      mix_in.rest(~A, ~S, ~eq, ~fit, ~same, ~refl, s, t, l, u, r, us, eb, yes, h, behind(~A, t, take(~A, ~S, ~fit, s, l), u, r, e), more)

def mix_in(~A: Data, ~S: Data, ~eq: A -> A -> Bool, ~fit: S -> A -> Bool, ~same: @+a:A -> @+b:A -> @+h:Yes(eq(a, b)) -> {a == b : A}, ~refl: @+a:A -> Yes(eq(a, a)), +s: S, ts: +List<A>, +u: A, +r: +List<A>, +us: +List<A>,
    +e: {take(~A, ~S, ~fit, s, ts) == Some{Pull{u, r}} : Maybe<&2, Pull<A>>}, +h: Yes(mixed(~A, ~eq, r, us))) -> Yes(mixed(~A, ~eq, ts, u <> us)):
  match ts:
    case Nil{}:
      Empty.absurd(Yes(False{}), M.clash(Equal.cong(Maybe<&2, Pull<A>>, Bool, z => is_got(A, z), None{}, Some{Pull{u, r}}, e)))
    case Con{+t, +l}:
      mix_in.if(~A, ~S, ~eq, ~fit, ~same, ~refl, fit(s, t), s, t, l, u, r, us, {==}, took_fits(~A, ~S, ~fit, s, t <> l, u, r, e), e, h,
        +w => +m => +v => +k => mix_in(~A, ~S, ~eq, ~fit, ~same, ~refl, s, l, u, w, v, m, k))

# ---- Used once ----

def bit_same(+a: Bool, +b: Bool, +h: Yes(Bool.not(Bool.xor(a, b)))) -> {a == b : Bool}:
  match a b:
    case True{} True{}:
      {==}
    case False{} False{}:
      {==}
    case True{} False{}:
      Empty.absurd({True{} == False{} : Bool}, M.clash(h))
    case False{} True{}:
      Empty.absurd({False{} == True{} : Bool}, M.clash(h))

def bit_self(+a: Bool) -> Yes(Bool.not(Bool.xor(a, a))):
  match a:
    case True{}:
      {==}
    case False{}:
      {==}

def bits_mix(+s: Bool, +ts: +List<Bool>, +u: Bool, +r: +List<Bool>, +us: +List<Bool>, +e: {take(~Bool, ~Bool, ~(a => b => Bool.not(Bool.xor(a, b))), s, ts) == Some{Pull{u, r}} : Maybe<&2, Pull<Bool>>},
    +h: Yes(mixed(~Bool, ~(a => b => Bool.not(Bool.xor(a, b))), r, us))) -> Yes(mixed(~Bool, ~(a => b => Bool.not(Bool.xor(a, b))), ts, u <> us)):
  mix_in(~Bool, ~Bool, ~(a => b => Bool.not(Bool.xor(a, b))), ~(a => b => Bool.not(Bool.xor(a, b))), ~bit_same, ~bit_self, s, ts, u, r, us, e, h)
