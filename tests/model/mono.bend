import Base
import ../../model/Best.bend as Best
import ../../model/Machine.bend as M
import ../../model/Mono.bend as Mono
import ../../model/Rate.bend as R
import ../../model/Runs.bend as Runs
import ../../model/Service.bend as V

# ---- Random arrival schedules ----

def rnd(+x: U32) -> U32:
  ((x * 1664525 : U32) + 1013904223 : U32)

# A number from 0 to n, from the high bits of x.
def below(+x: U32, +n: U32) -> U32:
  U32.mod(U32.shrn(x, 8n), (n + 1 : U32))

type Gen is Data:
  Gen{seed: U32, xs: +List<Nat>}

def gen_seed(g: Gen) -> U32:
  match g:
    case Gen{s, xs}:
      s

def gen_xs(g: Gen) -> +List<Nat>:
  match g:
    case Gen{s, xs}:
      xs

def pick(b: Bool, x: Nat, y: Nat) -> Nat:
  match b:
    case True{}:
      x
    case False{}:
      y

# n ticks of arrivals, reversed: an item with chance p / 1000, and with chance
# burst / 1000 three at once.
def arrivals(n: Nat, +p: U32, +burst: U32, g: Gen) -> Gen:
  match n:
    case 0n:
      g
    case 1n+k:
      match g:
        case Gen{+s, xs}:
          +s1 = rnd(s)
          +r = below(s1, 999)
          arrivals(k, p, burst, Gen{s1, pick(U32.is_lt(r, burst), 3n, pick(U32.is_lt(r, p), 1n, 0n)) <> xs})

# Running totals, latest first, from counts front first.
def totals(xs: +List<Nat>, +acc: Nat, out: +List<Nat>) -> +List<Nat>:
  match xs:
    case Nil{}:
      out
    case Con{x, rest}:
      +a = Nat.add(acc, x)
      totals(rest, a, a <> out)

def at(xs: +List<Nat>, i: Nat, +last: Nat) -> Nat:
  match xs i:
    case Nil{} i:
      last
    case Con{x, rest} 0n:
      x
    case Con{x, rest} 1n+j:
      at(rest, j, last)

def last_of(xs: +List<Nat>, +l: Nat) -> Nat:
  match xs:
    case Nil{}:
      l
    case Con{x, rest}:
      last_of(rest, x)

# a's totals: at each tick at least b's a random 0 to d ticks later, reversed.
def ahead(n: Nat, +t: Nat, +prev: Nat, +b: +List<Nat>, +last: Nat, +d: U32, g: Gen) -> Gen:
  match n:
    case 0n:
      g
    case 1n+k:
      match g:
        case Gen{+s, xs}:
          +s1 = rnd(s)
          +v = Nat.max(prev, at(b, Nat.add(t, U32.to_nat(below(s1, d))), last))
          ahead(k, 1n+t, v, b, last, d, Gen{s1, v <> xs})

# Per-tick counts from reversed running totals, front first.
def counts(xs: +List<Nat>, out: +List<Nat>) -> +List<Nat>:
  match xs:
    case Nil{}:
      out
    case Con{x, Nil{}}:
      x <> out
    case Con{x, Con{+y, rest}}:
      counts(y <> rest, Nat.sub(x, y) <> out)

def hd(xs: +List<Nat>) -> Nat:
  match xs:
    case Nil{}:
      0n
    case Con{x, r}:
      x

def tl(xs: +List<Nat>) -> +List<Nat>:
  match xs:
    case Nil{}:
      Nil{}
    case Con{x, r}:
      r

# ---- Racing two schedules ----

type Race is Data:
  Race{bad: Bool, tick: Nat, a: Nat, b: Nat}

def check(ok: Bool, +t: Nat, +ca: Nat, +cb: Nat, rest: Unit -> Race) -> Race:
  match ok:
    case True{}:
      rest(Unit{})
    case False{}:
      Race{True{}, t, ca, cb}

# a's arrivals are never later than b's; is a's silicon never behind? ta and tb
# hold the last tick's deliveries and the states.
def race(fuel: Nat, +t: Nat, ta: V.Tally<M.Live>, tb: V.Tally<M.Live>, +ac: +List<Nat>, +as: +List<Nat>,
  +bc: +List<Nat>, +bs: +List<Nat>, +ca: Nat, +cb: Nat) -> Race:
  match fuel ta tb:
    case 0n V.Tally{sa, c1, s1, x} V.Tally{sb, c2, s2, y}:
      Race{False{}, t, Nat.add(ca, sa), Nat.add(cb, sb)}
    case 1n+f V.Tally{sa, c1, s1, x} V.Tally{sb, c2, s2, y}:
      +ca2 = Nat.add(ca, sa)
      +cb2 = Nat.add(cb, sb)
      check(Nat.is_le(cb2, ca2), t, ca2, cb2,
        u => race(f, 1n+t, Mono.step_in(x, hd(ac), hd(as)), Mono.step_in(y, hd(bc), hd(bs)),
          tl(ac), tl(as), tl(bc), tl(bs), ca2, cb2))

def q15() -> R.Request:
  R.Request{R.Rate{3n, 1n}, R.Rate{3n, 1n}, R.Rate{3n, 0n}}

def oven() -> M.Live:
  M.init(Runs.job(q15(), Best.oven(), 1n))

# Running totals are kept latest first (rev); counts are front first.
type Setup is Data:
  Setup{ticks: Nat, d: U32, bc: +List<Nat>, bs: +List<Nat>, ac: +List<Nat>}

def go4(x: Setup, g: Gen) -> Race:
  match x g:
    case Setup{+ticks, d, bc, bs, ac} Gen{s, as}:
      race(ticks, 0n, V.fresh(M.Live, oven()), V.fresh(M.Live, oven()), ac, counts(as, Nil{}),
        counts(bc, Nil{}), counts(bs, Nil{}), 0n, 0n)

def go3(x: Setup, g: Gen) -> Race:
  match x g:
    case Setup{+ticks, +d, bc, +bs, ac} Gen{s, a}:
      go4(Setup{ticks, d, bc, bs, counts(a, Nil{})},
        ahead(ticks, 0n, 0n, List.reverse(&2, Nat, bs), hd(bs), d, Gen{s, Nil{}}))

def go2(x: Setup, g: Gen) -> Race:
  match x g:
    case Setup{+ticks, +d, +bc, bs, ac} Gen{s, b}:
      go3(Setup{ticks, d, bc, totals(List.reverse(&2, Nat, b), 0n, Nil{}), Nil{}},
        ahead(ticks, 0n, 0n, List.reverse(&2, Nat, bc), hd(bc), d, Gen{s, Nil{}}))

def go1(+ps: U32, +burst: U32, x: Setup, g: Gen) -> Race:
  match x g:
    case Setup{+ticks, d, bc, bs, ac} Gen{s, b}:
      go2(Setup{ticks, d, totals(List.reverse(&2, Nat, b), 0n, Nil{}), Nil{}, Nil{}},
        arrivals(ticks, ps, burst, Gen{s, Nil{}}))

# One trial from seed s.
def trial(+s: U32, +ticks: Nat) -> Race:
  +s1 = rnd(s)
  +pc = below(s1, 60)
  +s2 = rnd(s1)
  +ps = below(s2, 120)
  +s3 = rnd(s2)
  +d = below(s3, 200)
  +s4 = rnd(s3)
  +burst = below(s4, 10)
  go1(ps, burst, Setup{ticks, d, Nil{}, Nil{}, Nil{}}, arrivals(ticks, pc, burst, Gen{s4, Nil{}}))

# ---- Random rows ----

def pick32(b: Bool, x: U32, y: U32) -> U32:
  match b:
    case True{}:
      x
    case False{}:
      y

def speed(+s: U32) -> U32:
  pick32(U32.is_lt(below(s, 1), 1), 18790482, 43003360)

# Parts so far, reversed.
type PG is Data:
  PG{seed: U32, parts: +List<M.Part>}

# n + 1 belts from index k on; the last one exits to last. A link is a turn
# (side entry) one time in four.
def belts(n: Nat, +k: Nat, last: M.Exit, g: PG) -> PG:
  match n g:
    case 0n PG{+s, ps}:
      +s1 = rnd(s)
      PG{s1, M.Track{speed(s1), last, False{}} <> ps}
    case 1n+m PG{+s, ps}:
      +s1 = rnd(s)
      +side = U32.is_lt(below(s1, 3), 1)
      belts(m, 1n+k, last, PG{rnd(s1), M.Track{speed(rnd(s1)), M.Into{1n+k, side}, Bool.not(side)} <> ps})

def pg_seed(g: PG) -> U32:
  match g:
    case PG{s, ps}:
      s

def pg_parts(g: PG) -> +List<M.Part>:
  match g:
    case PG{s, ps}:
      ps

def bit(+s: U32) -> Bool:
  U32.is_lt(below(s, 1), 1)

def item_of(b: Bool) -> M.Item:
  match b:
    case True{}:
      M.Coal{}
    case False{}:
      M.Sand{}

# Chains: lens[i] + 1 belts each, coal for the first nc. The rest of the row
# is the outlet chain, which ends at the sink.
type Plan is Data:
  Plan{lens: +List<Nat>, nc: Nat, out_len: Nat, first: Bool}

def total(lens: +List<Nat>) -> Nat:
  match lens:
    case Nil{}:
      0n
    case Con{l, rest}:
      1n+Nat.add(l, total(rest))

type Built is Data:
  Built{seed: U32, parts: +List<M.Part>, inlets: +List<Mono.Inlet>}

# Inlet chains from index k; the smelter is at index sm.
def chains(lens: +List<Nat>, +nc: Nat, +k: Nat, +sm: Nat, b: Built) -> Built:
  match lens b:
    case Nil{} b:
      b
    case Con{+l, rest} Built{+s, ps, ins}:
      +g = belts(l, k, M.Into{sm, False{}}, PG{s, ps})
      +s1 = pg_seed(g)
      chains(rest, Nat.sub(nc, 1n), Nat.add(k, 1n+l), sm,
        Built{rnd(s1), pg_parts(g), Mono.Inlet{k, bit(s1), item_of(Nat.is_lt(0n, nc))} <> ins})

def oven_part(+out: Nat, side: Bool) -> M.Part:
  M.Oven{True{}, 1, 40, [M.Into{out, side}]}

def place(first: Bool, ps: +List<M.Part>, ov: M.Part) -> +List<M.Part>:
  match first:
    case True{}:
      ov <> ps
    case False{}:
      List.append(&2, M.Part, ps, [ov])

def finish(+p: Plan, b: Built) -> Mono.Row & U32:
  match p b:
    case Plan{+lens, nc, +out_len, +first} Built{+s, ps, ins}:
      +base = pick(first, 1n, 0n)
      +n = total(lens)
      +sm = pick(first, 0n, Nat.add(n, 1n+out_len))
      +outk = Nat.add(base, n)
      +g = belts(out_len, outk, M.Sink{}, PG{s, ps})
      +s1 = rnd(pg_seed(g))
      (Mono.Row{place(first, List.reverse(&2, M.Part, pg_parts(g)), oven_part(outk, bit(s1))),
        List.reverse(&2, Mono.Inlet, ins)}, rnd(s1))

def build(+p: Plan, +s: U32) -> Mono.Row & U32:
  match p:
    case Plan{+lens, +nc, out_len, +first}:
      finish(p, chains(lens, nc, pick(first, 1n, 0n), pick(first, 0n, Nat.add(total(lens), 1n+out_len)),
        Built{s, Nil{}, Nil{}}))

def plan(+s: U32) -> Plan:
  +s1 = rnd(s)
  +s2 = rnd(s1)
  +s3 = rnd(s2)
  +s4 = rnd(s3)
  +s5 = rnd(s4)
  +s6 = rnd(s5)
  +nc = Nat.add(1n, U32.to_nat(below(s1, 1)))
  +ns = Nat.add(1n, U32.to_nat(below(s2, 1)))
  Plan{List.append(&2, Nat, List.replicate(Nat, nc, U32.to_nat(below(s3, 2))),
    List.replicate(Nat, ns, U32.to_nat(below(s4, 2)))), nc, U32.to_nat(below(s5, 2)), bit(s6)}

# ---- Racing two schedules on a row ----

def hds(xs: +List<+List<Nat>>) -> +List<Nat>:
  match xs:
    case Nil{}:
      Nil{}
    case Con{x, rest}:
      hd(x) <> hds(rest)

def tls(xs: +List<+List<Nat>>) -> +List<+List<Nat>>:
  match xs:
    case Nil{}:
      Nil{}
    case Con{x, rest}:
      tl(x) <> tls(rest)

def race_row(fuel: Nat, +t: Nat, +r: Mono.Row, oa: Mono.Out, ob: Mono.Out, +a: +List<+List<Nat>>,
  +b: +List<+List<Nat>>, +ca: Nat, +cb: Nat) -> Race:
  match fuel oa ob:
    case 0n Mono.Out{sa, x} Mono.Out{sb, y}:
      Race{False{}, t, Nat.add(ca, sa), Nat.add(cb, sb)}
    case 1n+f Mono.Out{sa, x} Mono.Out{sb, y}:
      +ca2 = Nat.add(ca, sa)
      +cb2 = Nat.add(cb, sb)
      check(Nat.is_le(cb2, ca2), t, ca2, cb2,
        u => race_row(f, 1n+t, r, Mono.tick_row(r, hds(a), x), Mono.tick_row(r, hds(b), y),
          tls(a), tls(b), ca2, cb2))

# For each inlet, b's counts and a's (moved earlier), from rates that give
# each item enough on average or not, as the seed falls.
type Feeds is Data:
  Feeds{seed: U32, a: +List<+List<Nat>>, b: +List<+List<Nat>>}

def pair_of(+ticks: Nat, +d: U32, +burst: U32, +s: U32, +rate: U32, f: Feeds) -> Feeds:
  match f:
    case Feeds{s0, a, b}:
      +gb = arrivals(ticks, rate, burst, Gen{s, Nil{}})
      +tb = totals(List.reverse(&2, Nat, gen_xs(gb)), 0n, Nil{})
      +ga = ahead(ticks, 0n, 0n, List.reverse(&2, Nat, tb), hd(tb), d, Gen{gen_seed(gb), Nil{}})
      Feeds{rnd(gen_seed(ga)), counts(gen_xs(ga), Nil{}) <> a, counts(tb, Nil{}) <> b}

def feeds(ins: +List<Mono.Inlet>, +ticks: Nat, +d: U32, +burst: U32, f: Feeds) -> Feeds:
  match ins f:
    case Nil{} Feeds{s, a, b}:
      Feeds{s, List.reverse(&2, +List<Nat>, a), List.reverse(&2, +List<Nat>, b)}
    case Con{Mono.Inlet{k, side, item}, rest} Feeds{+s, a, b}:
      +s1 = rnd(s)
      feeds(rest, ticks, d, burst, pair_of(ticks, d, burst, rnd(s1), below(s1, 70), Feeds{s1, a, b}))

def race_feeds(+ticks: Nat, +r: Mono.Row, f: Feeds) -> Race:
  match f:
    case Feeds{s, a, b}:
      race_row(ticks, 0n, r, Mono.Out{0n, Mono.start_row(r)}, Mono.Out{0n, Mono.start_row(r)}, a, b, 0n, 0n)

def row_trial2(+ticks: Nat, rs: Mono.Row & U32) -> Race:
  match rs:
    case (Mono.Row{+parts, +ins}, +s):
      +s1 = rnd(s)
      +s2 = rnd(s1)
      race_feeds(ticks, Mono.Row{parts, ins},
        feeds(ins, ticks, below(s1, 200), below(s2, 10), Feeds{rnd(s2), Nil{}, Nil{}}))

def row_trial(+s: U32, +ticks: Nat) -> Race:
  row_trial2(ticks, build(plan(s), rnd(s)))

# ---- Fixed rows ----

def conv() -> U32:
  18790482

# The 4x2 print as a row: smelter 0, coal belt 1 and sand belt 2 into it, exit 3.
def row4x2() -> Mono.Row:
  Mono.Row{[M.Oven{True{}, 1, 40, [M.Into{3n, False{}}]}, M.Track{conv(), M.Into{0n, False{}}, False{}},
    M.Track{conv(), M.Into{0n, False{}}, False{}}, M.Track{conv(), M.Sink{}, False{}}],
    [Mono.Inlet{1n, False{}, M.Coal{}}, Mono.Inlet{2n, False{}, M.Sand{}}]}

# The same with a second exit belt: smelter at x = 1, exit belts at x = 3 and 4.
def row5x2() -> Mono.Row:
  Mono.Row{[M.Oven{True{}, 1, 40, [M.Into{3n, False{}}]}, M.Track{conv(), M.Into{0n, False{}}, False{}},
    M.Track{conv(), M.Into{0n, False{}}, False{}}, M.Track{conv(), M.Into{4n, False{}}, True{}},
    M.Track{conv(), M.Sink{}, False{}}],
    [Mono.Inlet{1n, False{}, M.Coal{}}, Mono.Inlet{2n, False{}, M.Sand{}}]}

# Two-belt inlet chains: smelter at x = 2, coal belts at (0, 0) and (1, 0),
# sand belts at (0, 1) and (1, 1), exit at (4, 0), node at (4, 1).
def row6x2() -> Mono.Row:
  Mono.Row{[M.Oven{True{}, 1, 40, [M.Into{5n, False{}}]}, M.Track{conv(), M.Into{2n, False{}}, True{}},
    M.Track{conv(), M.Into{0n, False{}}, False{}}, M.Track{conv(), M.Into{4n, False{}}, True{}},
    M.Track{conv(), M.Into{0n, False{}}, False{}}, M.Track{conv(), M.Sink{}, False{}}],
    [Mono.Inlet{1n, False{}, M.Coal{}}, Mono.Inlet{3n, False{}, M.Sand{}}]}

def fixed_trial(+r: Mono.Row, +s: U32, +ticks: Nat) -> Race:
  row_trial2(ticks, (r, s))

def show(+s: U32, r: Race) -> String:
  match r:
    case Race{bad, t, a, b}:
      "seed " ++ U32.show(s) ++ " bad " ++ Bool.show(bad) ++ " tick " ++ Nat.show(t) ++
        " a " ++ Nat.show(a) ++ " b " ++ Nat.show(b)

def failed(r: Race) -> Bool:
  match r:
    case Race{bad, t, a, b}:
      bad

def say(bad: Bool, msg: String) -> IO(Unit):
  match bad:
    case True{}:
      IO.print(msg)
    case False{}:
      IO.pure(Unit, Unit{})

def one_if(b: Bool) -> Nat:
  match b:
    case True{}:
      1n
    case False{}:
      0n

# 0: the 4x2 on Machine.tick's own rules; 1: random rows; 2: the 4x2 as a
# row; 3: the 5x2.
def trial_of(mode: Nat, +s: U32, +ticks: Nat) -> Race:
  match mode:
    case 0n:
      trial(s, ticks)
    case 1n:
      row_trial(s, ticks)
    case 2n:
      fixed_trial(row4x2(), s, ticks)
    case 3n:
      fixed_trial(row5x2(), s, ticks)
    case m:
      fixed_trial(row6x2(), s, ticks)

def sweep(n: Nat, +rows: Nat, +s: U32, +ticks: Nat, +fails: Nat) -> IO(Unit):
  match n:
    case 0n:
      IO.print("trials done, failures " ++ Nat.show(fails))
    case 1n++p:
      +r = trial_of(rows, s, ticks)
      do IO<Unit>:
        say(failed(r), show(s, r))
        sweep(p, rows, rnd((s .^. 1540483477 : U32)), ticks, Nat.add(fails, one_if(failed(r))))

# Compiled: random dominated feeds on the 4x2 print under Machine.tick's own
# rules (0), on the 4x2, 5x2 and 6x2 as rows (2, 3, 4), and on random rows (1),
# where some trials are expected to fail (see Mono.not_monotone).
def main() -> IO(Unit):
  do IO<Unit>:
    sweep(200n, 0n, 12345, 3000n, 0n)
    sweep(200n, 2n, 98, 3000n, 0n)
    sweep(200n, 3n, 99, 3000n, 0n)
    sweep(200n, 4n, 97, 3000n, 0n)
    sweep(500n, 1n, 777, 3000n, 0n)
