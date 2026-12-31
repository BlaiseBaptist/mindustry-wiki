# The hand changes of GenAutoGoes after autoport.py: any maker in place of the smelter.
import re, sys
p = 'model/GenAutoGoes.bend'; s = open(p).read()
MK = 'Sp.r_mk(S.h_r(e))'
s = s.replace('import ./AutoDoor.bend as D\n', '').replace('import ./AutoPlan.bend as Pl\n', '').replace('import ./GenAutoSpot.bend as Sp\n', 'import ./GenAutoSpot.bend as Sp\nimport ./GenAutoShut.bend as Sh\n')
for a, b in (('Pl.is_melt(', 'D.is_make('), ('Pl.melt_at(', 'D.make_at('), ('Pl.is_oven(', 'D.is_oven('), ('Pl.passes(', 'D.passes('), ('Pl.every(', 'D.every('), ('Pl.Test', 'D.Test'),
             ('Pl.Melts{S.p_kinds(S.h_p(e)), item}', 'D.Makes{S.p_kinds(S.h_p(e)), True{}}'),
             ('D.dead_part(part, dir, f, item)', 'D.dead_part(part, dir, f, True{})'), ('D.dead_shut(', 'Sh.dead_used('),
             ('M.Yes(Co.solid(item))', f'Free({MK})'), ('G.Smelt{', 'G.Craft{mk, ')):
    s = s.replace(a, b)
s = s.replace('=> Sigma<&2, &2, Nat, +coal => Sigma<&2, &2, Nat, +sand => Sigma<&2, &2, Nat, +made => ', '=> Sigma<&2, &2, +List<Nat>, +held => ').replace('>>>>>>>>>\n', '>>>>>>>\n')
s = s.replace('(coal, (sand, (made, (steps, (rest, {==})))))))))', '(held, (steps, (rest, {==})))))))')
s = s.replace('''  (+coal, h5) = h4
  (+sand, h6) = h5
  (+made, h7) = h6
  (+steps, h8) = h7
  (+rest, +gx) = h8
''', '''  (+held, h5) = h4
  (+steps, h6) = h5
  (+rest, +gx) = h6
''')
s = re.sub(r'\bcoal, sand, made\b', 'held', s); s = re.sub(r'\bcoal\b(?=, steps)', 'held', s)
s = s.replace('+coal, +steps', '+held, +steps')
s = s.replace('+coal: Nat, +sand: Nat, +made: Nat', '+held: +List<Nat>')
s = re.sub(r'Co\.five\((ys|xs), item, m\)', r'Co.five(S.h_q(e), \1, item, m)', s)
s = s.replace('Sp.worth(item)', f'G.ticks_of({MK})').replace('Ta.Outlets(S.p_outs', 'Ta.Outlets(S.h_q(e), S.p_outs')
# the fuel of a landing
i = s.index('def fire_fuel_go('); j = s.index('# ---- One landing ----')
s = s[:i] + '''def fire_fuel_go(+n: Nat, +top: Nat, +w: G.Work, +j: Nat, +dir: Game.Rot, +f: B.From, +item: Nat, +t: B.Tick, +ts: M.Timing, +mk: G.Maker, +p: G.Part, +c: G.Cell, +held: +List<Nat>, +ep: {p == Sp.oven_part(ts, mk, p) : G.Part}, +ec: {c == Sp.make_cell(mk, held, c) : G.Cell},
  +gc: {List.get(&2, G.Cell, G.cells_of(w), j) == Some{c} : Maybe<&2, G.Cell>}, +h: Pu.Fuel(n, top, w), b: La.Burns(j, dir, f, Sp.oven_part(ts, mk, p), item, mk, held, Sp.clock_of(c), Sp.turn_of(c), t, w)) -> Pu.Fuel(n, top, Mo.land(Mo.Door{Some{j}, dir, f, Some{p}}, item, t, w)):
  (ten, +land) = b
  +d = {G.Craft{mk, G.more_at(held, item), Sp.clock_of(c), Sp.turn_of(c)} : G.Cell}
  %Equal.sym(G.Part, p, Sp.oven_part(ts, mk, p), ep) : Pu.Fuel(n, top, Mo.land(Mo.Door{Some{j}, dir, f, Some{_}}, item, t, w))
  %Equal.sym(G.Work, Mo.land(Mo.Door{Some{j}, dir, f, Some{Sp.oven_part(ts, mk, p)}}, item, t, w), G.put(j, d, False{}, w), land) : Pu.Fuel(n, top, _)
  fuel_awake(n, top, w, j, c, d, gc, Fi.awake(mk, held, Sp.clock_of(c), Sp.turn_of(c), c, ec), {==}, h)

# No maker needs what it makes.
def Free(+mk: G.Maker) -> Data:
  {C.need(mk, G.makes_of(mk)) == 0n : Nat}

# One more of the item is one more in the list, and it isn't what the maker makes.
def Grows(+mk: G.Maker, +held: +List<Nat>, +item: Nat) -> Data:
  M.Both({G.nth0(G.more_at(held, item), item) == 1n+G.nth0(held, item) : Nat}, M.No(Nat.is_eq(item, G.makes_of(mk))))

def grows_go(+mk: G.Maker, +held: +List<Nat>, +item: Nat, +fr: Free(mk), +room: Sp.Room(held, G.needs_of(mk), 0n, G.makes_of(mk), G.cap_of(mk)), wants: Fi.Wants(mk, held, item)) -> Grows(mk, held, item):
  (+u, l) = wants
  (Co.more_there(held, G.needs_of(mk), item, 0n, G.makes_of(mk), G.cap_of(mk), room, u), Co.not_goal(Nat.is_eq(item, G.makes_of(mk)), G.needs_of(mk), item, G.makes_of(mk), {==}, fr, u))

def burns_wants(+j: Nat, +dir: Game.Rot, +f: B.From, +p: G.Part, +item: Nat, +mk: G.Maker, +held: +List<Nat>, +q: U32, +turn: Nat, +t: B.Tick, +w: G.Work, b: La.Burns(j, dir, f, p, item, mk, held, q, turn, t, w)) -> Fi.Wants(mk, held, item):
  (ten, land) = b
  ten

def makes_room(+r: Sp.Rule, +p: G.Part, +c: G.Cell, +c0: G.Cell, +fresh: Bool, +did: Bool, +held: +List<Nat>, +steps: Nat, +rest: Nat, h: Sp.Makes(r, p, c, c0, fresh, did, held, steps, rest)) ->
    Sp.Room(held, G.needs_of(Sp.r_mk(r)), 0n, G.makes_of(Sp.r_mk(r)), G.cap_of(Sp.r_mk(r))):
  (a, x1) = h
  (b, x2) = x1
  (d, x3) = x2
  d

# What a landing in a maker keeps and shows.
def fire_fuel(+e: S.Hall, +v: Maybe<&2, Nat>, +n: Nat, +top: Nat, +w: G.Work, +j: Nat, +dir: Game.Rot, +f: B.From, +item: Nat, +t: B.Tick, +p: G.Part, +c: G.Cell, +fresh: Bool, +did: Bool, +out: Nat, +g: Nat, +held: +List<Nat>, +steps: Nat, +rest: Nat, +fr: Free(MK),
  +gc: {List.get(&2, G.Cell, G.cells_of(w), j) == Some{c} : Maybe<&2, G.Cell>}, +go: M.Yes(Mo.taker(Some{p}, Some{c}, dir, f, item)), +h: Pu.Fuel(n, top, w), s: De.Seen(e, v, w, j, C.Make{fresh, did, out, g, held, steps, rest}, p, c)) ->
    M.Both(Pu.Fuel(n, top, Mo.land(Mo.Door{Some{j}, dir, f, Some{p}}, item, t, w)), Grows(MK, held, item)):
  (+c0, s1) = s
  (go0, s2) = s1
  (+fit, q) = s2
  +ep = {Fi.melt_part(S.h_r(e), p, c, c0, fresh, did, held, steps, rest, fit) : {p == Sp.oven_part(Sp.r_t(S.h_r(e)), MK, p) : G.Part}}
  +ec = {Fi.melt_cell(S.h_r(e), p, c, c0, fresh, did, held, steps, rest, fit) : {c == Sp.make_cell(MK, held, c) : G.Cell}}
  +b = {Fi.burn_at(w, j, dir, f, item, t, Sp.r_t(S.h_r(e)), MK, p, c, held, ep, ec, gc, go) : La.Burns(j, dir, f, Sp.oven_part(Sp.r_t(S.h_r(e)), MK, p), item, MK, held, Sp.clock_of(c), Sp.turn_of(c), t, w)}
  (fire_fuel_go(n, top, w, j, dir, f, item, t, Sp.r_t(S.h_r(e)), MK, p, c, held, ep, ec, gc, h, b),
    grows_go(MK, held, item, fr, makes_room(S.h_r(e), p, c, c0, fresh, did, held, steps, rest, fit), burns_wants(j, dir, f, Sp.oven_part(Sp.r_t(S.h_r(e)), MK, p), item, MK, held, Sp.clock_of(c), Sp.turn_of(c), t, w, b)))

def seen_fire(+qq: Ta.Of, +item: Nat, +fresh: Bool, +did: Bool, +out: Nat, +g: Nat, +held: +List<Nat>, +steps: Nat, +rest: Nat, +ne: M.No(Nat.is_eq(item, G.makes_of(Ta.mk_of(qq))))) ->
    {Ta.seen(qq, C.Make{fresh, did, out, g, held, steps, rest}) == Ta.seen(qq, Fi.more(item, fresh, did, out, g, held, steps, rest)) : C.Spot}:
  Equal.cong(Nat, C.Spot, z => C.Make{fresh, False{}, out, g, [z], steps, 0n}, Ta.made(Ta.mk_of(qq), held), Ta.made(Ta.mk_of(qq), G.more_at(held, item)),
    Equal.sym(Nat, Ta.made(Ta.mk_of(qq), G.more_at(held, item)), Ta.made(Ta.mk_of(qq), held), Co.more_else(held, item, G.makes_of(Ta.mk_of(qq)), ne)))

'''.replace('MK', MK) + s[j:]
# the end of fires_at
i = s.index('  (List.set(&2, C.Spot, xs, k, y), (Fi.fire_is('); j = s.index('# The smelter there and its block.')
s = s[:i] + '''  fires_all(e, v, xs, i, x0, item, m, n, top, own, extra, w, t, k, dir, f, p, c, fresh, did, out, g, held, steps, rest, g0, no, gx, st, ou, gp, gc, tk,
    fire_fuel(e, v, n, top, w, k, dir, f, item, t, p, c, fresh, did, out, g, held, steps, rest, so, gc, tk, fu, De.seen_is(e, v, w, k, x, p, c, gp, gc, Fi.found(e, v, xs, w, k, x, gx, st))))

''' + s[j:]
i = s.index('# The block k there is in the way of the door.')
s = s[:i] + '''def fires_all(+e: S.Hall, +v: Maybe<&2, Nat>, +xs: +List<C.Spot>, +i: Nat, +x0: C.Spot, +item: Nat, +m: Nat, +n: Nat, +top: Nat, +own: Nat, +extra: Nat, +w: G.Work, +t: B.Tick, +k: Nat, +dir: Game.Rot, +f: B.From, +p: G.Part, +c: G.Cell,
  +fresh: Bool, +did: Bool, +out: Nat, +g: Nat, +held: +List<Nat>, +steps: Nat, +rest: Nat,
  +g0: {List.get(&2, C.Spot, xs, i) == Some{x0} : Maybe<&2, C.Spot>}, +no: M.No(D.is_make(Some{x0})), +gx: {List.get(&2, C.Spot, xs, k) == Some{C.Make{fresh, did, out, g, held, steps, rest}} : Maybe<&2, C.Spot>},
  +st: Pu.Stand(e, v, xs, w), +ou: Ta.Outlets(S.h_q(e), S.p_outs(S.h_p(e)), xs, own, extra), +gp: {List.get(&2, G.Part, S.h_parts(e), k) == Some{p} : Maybe<&2, G.Part>}, +gc: {List.get(&2, G.Cell, G.cells_of(w), k) == Some{c} : Maybe<&2, G.Cell>},
  +tk: M.Yes(Mo.taker(Some{p}, Some{c}, dir, f, item)), +h: M.Both(Pu.Fuel(n, top, Mo.land(Mo.Door{Some{k}, dir, f, Some{p}}, item, t, w)), Grows(MK, held, item))) -> Fires(e, v, xs, i, x0, item, m, n, top, own, extra, Mo.land(Mo.Door{Some{k}, dir, f, Some{p}}, item, t, w)):
  +fu = {M.fst(Pu.Fuel(n, top, Mo.land(Mo.Door{Some{k}, dir, f, Some{p}}, item, t, w)), Grows(MK, held, item), h) : Pu.Fuel(n, top, Mo.land(Mo.Door{Some{k}, dir, f, Some{p}}, item, t, w))}
  +gr = {M.snd(Pu.Fuel(n, top, Mo.land(Mo.Door{Some{k}, dir, f, Some{p}}, item, t, w)), Grows(MK, held, item), h) : Grows(MK, held, item)}
  +has = {M.fst({G.nth0(G.more_at(held, item), item) == 1n+G.nth0(held, item) : Nat}, M.No(Nat.is_eq(item, G.makes_of(MK))), gr) : {G.nth0(G.more_at(held, item), item) == 1n+G.nth0(held, item) : Nat}}
  +ne = {M.snd({G.nth0(G.more_at(held, item), item) == 1n+G.nth0(held, item) : Nat}, M.No(Nat.is_eq(item, G.makes_of(MK))), gr) : M.No(Nat.is_eq(item, G.makes_of(MK)))}
  +x = {C.Make{fresh, did, out, g, held, steps, rest} : C.Spot}
  +y = {Fi.more(item, fresh, did, out, g, held, steps, rest) : C.Spot}
  (List.set(&2, C.Spot, xs, k, y), (Fi.fire_is(e, v, xs, w, k, dir, f, item, t, p, c, fresh, did, out, g, held, steps, rest, gx, gp, gc, tk, st),
    (Co.five_fire(S.h_q(e), xs, k, item, m, fresh, did, out, g, held, steps, rest, has, ne, gx),
      (spot_kept(Nat.is_eq(k, i), xs, k, i, x, x0, y, {==}, {==}, no, gx, g0),
        (Ta.outlets_same(S.h_q(e), S.p_outs(S.h_p(e)), xs, own, extra, k, x, y, gx, seen_fire(S.h_q(e), item, fresh, did, out, g, held, steps, rest, ne), ou), fu)))))

'''.replace('MK', MK) + s[i:]
# every_in is in GenAutoShut; the argument is what it says now
s = s.replace("# Coal or sand that leaves a belt lands in a smelter, whatever door it takes.", "# An item that leaves a belt lands in a maker, whatever door it takes.").replace("# ---- A smelter's spot ----", "# ---- A maker's spot ----").replace('# ---- A smelter never slept ----', '# ---- A maker never slept ----').replace('# The smelter there and its block.', '# The maker there and its block.')
s = re.sub(r'\+so: Free', '+fr: Free', s); s = s.replace(' for +so: ', ' for +fr: '); s = re.sub(r'\bso\b(?=, )', 'fr', s)
for m in re.findall(r'import \./\w+\.bend as (\w+)\n', s):
    if not re.search(rf'(?<![\w.]){m}\.', re.sub(r'import .*', '', s)): s = re.sub(rf'import \./\w+\.bend as {m}\n', '', s)
open(p, 'w').write(s)
