# The hand changes after explore/genauto/port2.py for the files about lines and phase conveyors: python3 more.py AutoX
import re, subprocess, sys
from pathlib import Path
sys.path.insert(0, str(Path(__file__).resolve().parent))
from phase import general, imports
SRC = Path('/home/user/mindustry-wiki/model')

def sold(s):
    i = s.index('def ship_sold('); j = s.index('def arrive_sold(')
    return s[:i] + '''def ship_sold(goal: Bool, w: G.Work) -> T.Le(Sl.sold_of(w), Sl.sold_of(G.ship(goal, w))):
  match goal w:
    case True{} G.Work{cells, done, todo, +sold, wrong, lost}:
      A.le_succ(sold)
    case False{} G.Work{cells, done, todo, +sold, wrong, lost}:
      A.le_refl(sold)

''' + s[j:].replace('ship_sold(item, w)', 'ship_sold(Nat.is_eq(item, goal), w)')

def feed(s):
    s = s.replace('D.Feeds{j, item}', 'D.Feeds{j}').replace('D.dead_part(part, way0, f, item)', 'D.dead_part(part, way0, f, True{})').replace('D.dead_shut(', 'Sh.dead_used(')
    return imports(s, 'import ./GenAutoShut.bend as Sh\n')

MK = 'Sp.r_mk(S.h_r(e))'

def one_block(s):
    """The laws about one phase conveyor alone: they are in GenPhaseDoor and take the item with its place among the needs."""
    out = []
    for b in re.split(r'(?m)^(?=def |law |# )', s):
        mk = MK if 'S.Hall' in b or re.search(r'\(e, |, e, ', b) else 'mk' if '+mk: G.Maker' in b else 'Sp.r_mk(r0)' if '+r0: Sp.Rule' in b else 'Sp.r_mk(r)'
        out.append(re.sub(r'\bPh\.(door_asks|span_lands)\(item, ', rf'Dn.\1(Sp.ore({mk}, item), ', b))
    return re.sub(r'\bPh\.(span_of|stock_wakes)\(', r'Dn.\1(', ''.join(out))

def thru(s):
    s = general(s).replace('Pl.opens_up(', 'Ok.opens_up(').replace('Arr.fill_same(', 'Fl.fill_same(')
    # the end knows its side
    s = s.replace('0n, j, js}', '0n, j, side}').replace('+n2: Nat, ', '+n2: Nat, +side: Game.Rot, ').replace('  for +n2: Nat\n', '  for +n2: Nat\n  for +side: Game.Rot\n').replace('had, n2, dir', 'had, n2, side, dir')
    i = s.index('def done_link('); j = s.index('def item_in_with(')
    s = s[:i] + s[i:j].replace('def done_link(', 'def done_link(+mk: G.Maker, ').replace('Sp.r_mk(r)', 'mk') + s[j:].replace('done_link(p, ', f'done_link({MK}, p, ')
    return imports(one_block(s), 'import ./GenPhaseDoor.bend as Dn\nimport ./GenAutoOk.bend as Ok\nimport ./GenAutoFill.bend as Fl\n')

CAPS = Path(__file__).resolve().parent / 'caps.txt'

def tie(s):
    s = general(s)
    # one head for each item: written new, for a list of caps (caps.txt)
    i = s.index('# ---- One head for each item ----'); j = s.index('# ---- Without its credit ----')
    s = s[:i] + CAPS.read_text() + s[j:]
    # the rule has the maker in it
    s = s.replace('ts, o, g, vq, vs, m, owed', 'ts, mk, short, late, o, g, vq, vs, m, owed').replace('+ts: M.Timing, +o: U32', '+ts: M.Timing, +mk: G.Maker, +short: Nat, +late: Nat, +o: U32')
    s = s.replace('  for +ts: M.Timing\n', '  for +ts: M.Timing\n  for +mk: G.Maker\n  for +short: Nat\n  for +late: Nat\n').replace('Pl.Plan', 'Ok.Plan').replace('Pl.Lip', 'C.Lip').replace('Pl.Onto', 'C.Onto').replace('Pl.Thru', 'C.Thru')
    # stand_note and set_same of AutoPaid, which needs more than this file does
    q = subprocess.run([sys.executable, 'explore/genauto/port2.py', str(SRC / 'AutoPaid.bend')], capture_output=True, text=True, check=True).stdout
    a = q.index('def set_same('); b = q.index('# ---- The line one update later ----')
    s = s.replace('# ---- Without its credit ----\n', '# ---- Without its credit ----\n\n' + q[a:b].rstrip() + '\n').replace('Pd.stand_note(', 'stand_note(')
    # an end and its side
    k = s.index('# ---- The other head ----'); h, t = s[:k], s[k:]
    t = t.replace("    case o:\n      G.makes_of(Sp.r_mk(r))", "    case o:\n      0n")
    t = re.sub(r'item, from\)', 'item, from, side)', t).replace('from, same', 'from, side, same').replace('from, {==}', 'from, side, {==}').replace('_, _s}', '_, side}')
    t = t.replace('''r2, h2, _, side}} : Maybe<&2, C.Spot>}
        gx''', '''r2, h2, _, side}} : Maybe<&2, C.Spot>}
        %Equal.cong(C.Spot, Game.Rot, y => side_of(y), C.Tail{False{}, it, 0n, 0n, 0n, fa, fas}, C.Tail{False{}, item, 0n, 0n, 0n, from, side}, e) : {List.get(&2, C.Spot, xs, j) == Some{C.Tail{fresh, it, k2, r2, h2, fa, _}} : Maybe<&2, C.Spot>}
        gx''')
    t = t.replace('+quick, +side, +due, +s9}', '+quick, +sd, +due, +s9}').replace('quick, side, due, s9}', 'quick, sd, due, s9}')
    t = t.replace('def link_like(', """def side_of(x: C.Spot) -> Game.Rot:
  match x:
    case C.Tail{fresh, item, n, r, h, from, side}:
      side
    case o:
      Game.East{}

def link_like(""")
    t = t.replace('{List.get(&2, C.Spot, ks, far) == Some{C.Tail{False{}, item, 0n, 0n, 0n, j, js}} : Maybe<&2, C.Spot>})', 'Sigma<&2, &2, Game.Rot, +side => {List.get(&2, C.Spot, ks, far) == Some{C.Tail{False{}, item, 0n, 0n, 0n, j, side}} : Maybe<&2, C.Spot>}>)')
    return imports(h + t, 'import ./Game.bend as Game\nimport ./GenAutoList.bend as Ls\nimport ./GenMoves.bend as Mo\n')

KIN = ('head_none', 'link_none', 'tail_none', 'lane_none', 'alike_val', 'kin_sum')

def kin(s):
    s = s.replace('Ta.when(', 'C.when(').replace('froms', 'side')
    s = re.sub(r'\+from: Nat(?!, \+side)', '+from: Nat, +side: Game.Rot', s).replace('h2, from, item', 'h2, from, side, item')
    s = re.sub(rf'\bdef ({"|".join(KIN)})\(', r'def \1(+qq: Ta.Of, ', s)
    s = re.sub(rf'(?<!def )(?<![\w.])({"|".join(KIN)})\(', r'\1(qq, ', s)
    # the three that look at what is counted: the maker's numbers are in qq
    out = []
    for b in re.split(r'(?m)^(?=def |# )', s):
        if re.match(r'def (head|link|tail)_none', b):
            b = b.replace('+qq: Ta.Of', 'qq: Ta.Of').replace('  match k:', '  match qq k:')
            b = re.sub(r'(?m)^    case ', '    case Ta.Of{+mk, +short} ', b).replace('m2, Sp.worth(it)', 'm2, G.ticks_of(mk)')
        elif b.startswith('def none_by') or b.startswith('def none_when'): pass
        out.append(b)
    # a line of another item: its count is 0
    s = ''.join(out).replace('+no: M.Yes(Bool.not(Nat.is_eq(item, it)))', '+no: M.No(Nat.is_eq(item, it))').replace('M.Yes(Bool.not(Nat.is_eq(_, it)))', '{M.ones(Nat.is_eq(_, it)) == 0n : Nat}')
    i = s.index('def limit_off('); j = s.index('def limit_kin(')
    s = s[:i] + s[i:j].replace('Ti.lim_other(i2, it, ', 'Ti.lim_other(Nat.is_eq(i2, it), ').replace('\n        no))', '\n        Equal.cong(Bool, Nat, b => M.ones(b), Nat.is_eq(item, it), False{}, no)))') + s[j:]
    return imports(s, 'import ./Game.bend as Game\nimport ./GenBlocks.bend as G\n')

def ported(name):
    return subprocess.run([sys.executable, 'explore/genauto/port2.py', str(SRC / f'{name}.bend')], capture_output=True, text=True, check=True).stdout

def paid(s):
    # stand_note and set_same are in GenAutoTie
    a = s.index('def set_same('); b = s.index('# ---- The line one update later ----')
    s = general(s[:a] + s[b:]).replace('D.Feeds{j, item}', 'D.Feeds{j}')
    s = re.sub(r'(?<![\w.])(set_same|stand_note)\(', r'Ti.\1(', s)
    # three small laws of AutoOpen
    o = ported('AutoOpen'); a = o.index('# An empty belt never refuses.'); b = o.index('def empty_runs(')
    o = o[a:b].replace('M.Load', 'G.Load').replace('M.Empty', 'G.Empty').replace('M.One', 'G.One').replace('M.Two', 'G.Two').replace('M.Three', 'G.Three').replace('Dr.lowest(', 'Sp.lowest(').replace('Dr.Row(', 'Sp.Row(')
    k = s.index('def bare_low('); s = s[:k] + o + s[k:]
    s = re.sub(r'\bOp\.(one_of|empty_shut|low_empty)\(', r'\1(', s)
    return imports(s, 'import ./GenAutoTie.bend as Ti\n')

def inlet(s):
    s = general(s).replace('Sc.', 'Fm.').replace('D.Feeds{j, item}', 'D.Feeds{j}')
    # what all makers use is counted without the item
    s = s.replace('+hw: T.Le(Sp.item_owed(S.h_r(e), item), ', '+hw: T.Le(Sp.r_owed(S.h_r(e)), ').replace('for +hw: T.Le(Sp.item_owed(S.h_r(e), item), ', 'for +hw: T.Le(Sp.r_owed(S.h_r(e)), ')
    s = s.replace('Pl.line_ok(k, item, quick)', 'C.line_ok(Sp.r_mk(S.h_r(e)), k, Sp.r_short(S.h_r(e)), item, C.Onto{quick})').replace('fine_is(k, item, quick, ok)', 'fine_is(Sp.r_mk(S.h_r(e)), k, Sp.r_short(S.h_r(e)), item, quick, ok)').replace('Fine(k, Sp.worth(item), quick)', 'Fine(Sp.r_mk(S.h_r(e)), k, item, quick)')
    a = s.index('def scale_num('); b = s.index('def went_five(')
    s = s[:a] + """def scale_num(+r: Sp.Rule, +k: Nat, +item: Nat, +l: Nat, +hw: T.Le(Sp.r_owed(r), Nat.mul(Sp.r_m(r), k)), +h: M.Yes(C.spare(Sp.r_mk(r), k, item, l, 1n))) -> T.Le(Nat.mul(l, Sp.item_owed(r, item)), Sp.item_worth(r)):
  %A.one_mul(Sp.item_worth(r)) : T.Le(Nat.mul(l, Sp.item_owed(r, item)), _)
  Fm.spare_num(Sp.r_owed(r), Sp.r_m(r), k, C.need(Sp.r_mk(r), item), G.ticks_of(Sp.r_mk(r)), l, 1n, hw, h)

def Fine(+mk: G.Maker, +k: Nat, +item: Nat, +quick: Bool) -> Data:
  M.Both(M.Yes(C.spare(mk, k, item, C.apart(quick), 1n)), M.Yes(C.spare(mk, k, item, Nat.sub(1n+C.whole(quick), C.room(quick, False{})), 1n)))

def and_go(a: Bool, b: Bool, c: Bool, h: M.Yes(a && (b && c))) -> M.Both(M.Yes(a), M.Yes(b)):
  match a b:
    case True{} True{}:
      ({==}, {==})
    case True{} False{}:
      Empty.absurd(M.Both(M.Yes(True{}), M.Yes(False{})), M.clash(h))
    case False{} b2:
      Empty.absurd(M.Both(M.Yes(False{}), M.Yes(b2)), M.clash(h))

def fine_is(+mk: G.Maker, +k: Nat, +short: Nat, +item: Nat, +quick: Bool, +h: M.Yes(C.line_ok(mk, k, short, item, C.Onto{quick}))) -> Fine(mk, k, item, quick):
  and_go(C.spare(mk, k, item, C.apart(quick), 1n), C.spare(mk, k, item, Nat.sub(1n+C.whole(quick), C.room(quick, False{})), 1n),
    C.spare(mk, k, item, Nat.sub(1n+Nat.add(C.whole(quick), Nat.add(C.apart(quick), C.apart(quick))), C.room(quick, False{})), 4n) &&
      (C.plenty(mk, k, short, item, C.Onto{quick}, Nat.sub(C.whole(quick), C.room(quick, False{})), 7n) && C.plenty(mk, k, short, item, C.Onto{quick}, Nat.sub(Nat.add(C.whole(quick), C.apart(quick)), C.room(quick, False{})), 8n)), h)

def worth_some(+m: Nat, t: Nat, +h: T.Le(1n, m), +ht: T.Le(1n, t)) -> T.Le(1n, Nat.mul(m, t)):
  match t:
    case 0n:
      Empty.absurd(T.Le(1n, Nat.mul(m, 0n)), A.false_true(ht))
    case 1n++n:
      A.le_trans(1n, m, Nat.mul(m, 1n+n), h, (%Equal.sym(Nat, Nat.mul(m, 1n+n), Nat.add(m, Nat.mul(m, n)), A.mul_succ(m, n)) : T.Le(m, _)
        A.le_add_r(m, Nat.mul(m, n))))

""" + s[b:]
    # a craft takes a tick at least
    s = s.replace('worth_some(Sp.r_m(S.h_r(e)), item, some)', 'worth_some(Sp.r_m(S.h_r(e)), G.ticks_of(Sp.r_mk(S.h_r(e))), some, tk)')
    s = s.replace('+some: T.Le(1n, Sp.r_m(S.h_r(e))), ', '+some: T.Le(1n, Sp.r_m(S.h_r(e))), +tk: T.Le(1n, G.ticks_of(Sp.r_mk(S.h_r(e)))), ').replace('  for +some: T.Le(1n, Sp.r_m(S.h_r(e)))\n', '  for +some: T.Le(1n, Sp.r_m(S.h_r(e)))\n  for +tk: T.Le(1n, G.ticks_of(Sp.r_mk(S.h_r(e))))\n').replace('gears, some, hw', 'gears, some, tk, hw')
    # the two uses of scale_num
    F = 'M.Yes(C.spare(Sp.r_mk(S.h_r(e)), k, item, C.apart(quick), 1n)), M.Yes(C.spare(Sp.r_mk(S.h_r(e)), k, item, Nat.sub(1n+C.whole(quick), C.room(quick, False{})), 1n)), fi'
    s = re.sub(r'scale_num\(Sp\.item_owed[^\n]*?, C\.apart\(quick\), hw, M\.fst\([^\n]*, fi\)\)', lambda m: f'scale_num(S.h_r(e), k, item, C.apart(quick), hw, M.fst({F}))', s)
    s = re.sub(r'scale_num\(Sp\.item_owed[^\n]*?, hw, M\.snd\([^\n]*?, fi\)\)', lambda m: f'scale_num(S.h_r(e), k, item, Nat.sub(1n+C.whole(quick), C.room(quick, False{{}})), hw, M.snd({F}))', s)
    return imports(s, 'import ./GenAutoFirm.bend as Fm\nimport ./GenBlocks.bend as G\n')

def hop(s):
    s = general(s)
    HERE = Path(__file__).resolve().parent
    def cut(s, a, b, new=''): i = s.index(a); return s[:i] + new + s[s.index(b, i):]
    # the counts of all items at once: hop.txt, hop2.txt
    s = cut(s, '# ---- The sums stay ----', '# ---- Its end ----', (HERE / 'hop.txt').read_text())
    s = cut(s, '# The link had 1 + k', '# The outlets: first the link', (HERE / 'hop2.txt').read_text())
    s = re.sub(r'level_even\(e, B\.warm_of\(t\).*?(, A\.le_of_eq\(Sl)', r'Le.level_even(e, B.warm_of(t), v, xs, List.set(&2, C.Spot, xs, i, C.Link{False{}, item, k, odd2, True{}, far}), w, out, item, five_wait(e, xs, i, item, k, odd, had, odd2, far, get)\1', s)
    s = re.sub(r'level_even\(e, warm, v, xs.*?(A\.le_trans\(Sl)', r'Le.level_even(e, warm, v, xs, went(xs, i, item, k, far, end, k2, r, h), w, out, item, five_went(e, xs, i, item, k, odd, had, far, end, k2, r, h, gy, gi),\n      \1', s, flags=re.S)
    # small laws that GenPhaseLag has
    s = cut(s, '# ---- The numbers ----', 'def lit_had(', '# ---- Its count ----\n\n')
    s = cut(s, 'def four_moved(', 'def moved_when(')
    s = cut(s, 'def pred_eq(', 'def Goes(')
    s = re.sub(r'(?<![\w.])(lag_wait|lag_room|lag_open|lag_same|counts|four_moved|eq_turn|turn_ne|pred_eq)\(', r'Lg.\1(', s)
    s = re.sub(r'\bSc\.(bare_get|Lit)\b', r'Fm.\1', s)
    # its ore names the item itself
    s = cut(s, 'def door_as(', 'def now_shut(')
    s = re.sub(r'\(%door_as\(.*?\n', '(%M.fst(DOOR, dr) : Mo.Landing(S.h_parts(e), t, item, _, w, w2)\n', s)
    D = '{Mo.outs(3n, S.h_parts(e), Some{far}, G.part_at(S.h_parts(e), Some{far}), Sp.aim_of(p), B.linked(i), item) == [Mo.Door{Some{far}, Sp.aim_of(p), B.linked(i), G.part_at(S.h_parts(e), Some{far})}] : +List<Mo.Door>}, M.Yes(Mo.plain(G.part_at(S.h_parts(e), Some{far})))'
    s = s.replace('M.fst(DOOR, dr)', f'M.fst({D}, dr)')
    s = re.sub(r'\n *%ore_item\([^\n]*', '', s)
    s = re.sub(r'\(%ore_item\([^\n]*\n *a\)', 'a', s)
    # its update
    s = cut(s, 'def ore_go(', 'def part_cell(')
    a = s.index('def update_is('); b = s.index('def wait_go(')
    u = s[a:b].replace('def update_is(', 'def update_is(+mk: G.Maker, ').replace('Sp.r_mk(r)', 'mk').replace('ore_go(item, k, Sp.take_of(c), Sp.scan_of(c), M.ones(odd), had, parts, t, i, far, Sp.aim_of(p), Sp.open_of(p), Sp.near_of(p), w)', 'Dn.link_updates(Sp.ore(mk, item), k, Sp.take_of(c), Sp.scan_of(c), M.ones(odd), had, Sp.open_of(p), Sp.near_of(p), parts, t, i, far, Sp.aim_of(p), w)')
    s = s[:a] + u + s[b:]
    s = s.replace('update_is(p, c, item', f'update_is({MK}, p, c, item')
    s = s.replace('Ph.stock_wakes(', 'Dn.stock_wakes(').replace('Ph.door_asks(item,', 'Dn.door_asks(Sp.ore(Sp.r_mk(r0), item),')
    s = re.sub(r'Ph\.own_stock\((?:[^()]|\([^()]*\))*\)', '{==}', s)
    # the side of the end
    s = re.sub(r'\br, h, (i|j), ?(is|js)\}', r'r, h, \1}', s).replace('h, _, _s}', 'h, _, side}').replace('end, _, k, r, h, j}', 'end, _, k, r, h, j, side}')
    s = re.sub(r'\br, h, (i|j)\}', r'r, h, \1, side}', s)
    s = re.sub(r'(Ph\.tail_\w+\([^\n]*?\br, h, i), ', r'\1, side, ', s)
    head, tail = s.split('# ---- Its count ----')
    head = head.replace('Sigma<&2, &2, Nat, +h => M.Both(', 'Sigma<&2, &2, Nat, +h => Sigma<&2, &2, Game.Rot, +side => M.Both(').replace(', r))>>>>', ', r))>>>>>').replace('(end, (k, (r, (h, ((', '(end, (k, (r, (h, (side, ((').replace('{==}), le)))))', '{==}), le))))))')
    i = tail.index('# The link had 1 + k'); j = tail.index('# The outlets: first the link')
    def sided(t):
        t = re.sub(r'\+r: Nat, \+h: Nat(?!, \+side)', '+r: Nat, +h: Nat, +side: Game.Rot', t)
        return re.sub(r'\br, h, (?!i, side)(?!side)', 'r, h, side, ', t).replace('k2, r, h)', 'k2, r, h, side)').replace('  (+h, r4) = r3\n  (gy, mt) = r4', '  (+h, r4) = r3\n  (+side, r5) = r4\n  (gy, mt) = r5')
    s = head + '# ---- Its count ----' + sided(tail[:i]) + tail[i:j] + sided(tail[j:])
    s = s.replace('exit_part(pf)', 'exit_part(side, pf)').replace('def one_door(+parts: +List<G.Part>, +far: Nat, ', 'def one_door(+parts: +List<G.Part>, +far: Nat, +side: Game.Rot, ').replace('one_door(S.h_parts(e), far, ', 'one_door(S.h_parts(e), far, side, ').replace('def exit_plain(', 'def exit_plain(+side: Game.Rot, ').replace('exit_plain(p,', 'exit_plain(side, p,')
    s = s.replace('Ph.outlets_phase(S.p_outs', 'Ph.outlets_phase(S.h_q(e), S.p_outs')
    a = s.index('def outs_moved('); b = s.index('def sent_after(')
    s = s[:a] + s[a:b].replace('def outs_moved(', 'def outs_moved(+qq: Ta.Of, ').replace('S.h_q(e)', 'qq').replace('Ph.outlets_phase(bs', 'Ph.outlets_phase(qq, bs') + s[b:].replace('outs_moved(', 'outs_moved(S.h_q(e), ')
    return imports(s, 'import ./GenAutoCount.bend as Co\nimport ./GenAutoFirm.bend as Fm\nimport ./GenPhaseDoor.bend as Dn\n')

NEAR = '''# Every way out goes to makers. As in GenAutoBooks.
def near_all(ws: +List<B.Way>, +y: B.Way, +q: D.Test, +ps: +List<G.Part>, +i: Nat, +item: Nat, +h: M.Yes(D.all_ways(ws, q, ps, i, item)), n: Mo.Near(y, ws)) -> M.Yes(D.every(q, D.beyond(ps, i, item, y))):
  match ws:
    case Nil{}:
      Empty.absurd(M.Yes(D.every(q, D.beyond(ps, i, item, y))), n)
    case Con{+x, +r}:
      match n:
        case Inl{e}:
          %e : M.Yes(D.every(q, D.beyond(ps, i, item, _)))
          M.left(D.every(q, D.beyond(ps, i, item, x)), D.all_ways(r, q, ps, i, item), h)
        case Inr{j}:
          near_all(r, y, q, ps, i, item, M.right(D.every(q, D.beyond(ps, i, item, x)), D.all_ways(r, q, ps, i, item), h), j)

def beyond_real(+ps: +List<G.Part>, +i: Nat, +item: Nat, y: B.Way) -> Mo.Real(ps, Mo.beyond(ps, B.plain(i), item, y)):
  match y:
    case B.Way{+to, +dir}:
      Mo.outs_real(3n, G.part_at(ps, Some{to}), ps, Some{to}, dir, B.plain(i), item, {==})

def same_beyond(+ps: +List<G.Part>, +i: Nat, +item: Nat, y: B.Way) -> {Mo.beyond(ps, B.plain(i), item, y) == D.beyond(ps, i, item, y) : +List<Mo.Door>}:
  match y:
    case B.Way{+to, +dir}:
      {==}

'''

EXIT_LEVEL = '''def exit_level(+e: S.Hall, +warm: Bool, +v: Sc.Eve, +xs: +List<C.Spot>, +zs: +List<C.Spot>, +w: G.Work, +out: G.Work, +item: Nat, +h: Nat, +h2: Nat, +hh: T.Le(h2, h),
  +fv: {Co.more_here(h, Co.five(S.h_q(e), zs, item, Sp.r_m(S.h_r(e)))) == Co.more_here(h2, Co.five(S.h_q(e), xs, item, Sp.r_m(S.h_r(e)))) : Co.Five}, +ei: St.OneOf({h2 == h : Nat}, T.Le(Nat.add(Sc.full(e, item), Nat.mul(Sc.most(e, item), Sc.yet(e, zs))), Sc.stock(e, item, zs))),
  +hs: T.Le(Sl.sold_of(w), Sl.sold_of(out)), +lv: Sc.Level(e, warm, v, xs, w)) -> Sc.Level(e, warm, v, zs, out):
  Le.level_five(e, warm, v, xs, zs, w, out, item, h, h2, fv,
    Le.line_yet(Sc.most(e, item), Sc.full(e, item), Sc.stock(e, item, xs), Sc.stock(e, item, zs), Sc.yet(e, xs), Sc.yet(e, zs),
      Equal.cong(Co.Five, Nat, z => Fw.c_yet(z), Co.more_here(h, Co.five(S.h_q(e), zs, item, Sp.r_m(S.h_r(e)))), Co.more_here(h2, Co.five(S.h_q(e), xs, item, Sp.r_m(S.h_r(e)))), fv),
      line_same(Sc.most(e, item), Sc.full(e, item), h, h2, Sc.stock(e, item, xs), Sc.stock(e, item, zs), Sc.yet(e, zs), here_eq(h, h2, Co.five(S.h_q(e), zs, item, Sp.r_m(S.h_r(e))), Co.five(S.h_q(e), xs, item, Sp.r_m(S.h_r(e))), fv), hh, ei)), hs, lv)

'''

def exit(s):
    s = general(s)
    HERE = Path(__file__).resolve().parent
    def cut(s, a, b, new=''): i = s.index(a); return s[:i] + new + s[s.index(b, i):]
    MK, RM = 'Sp.r_mk(S.h_r(e))', 'Sp.r_m(S.h_r(e))'
    KS = 'S.p_kinds(S.h_p(e))'
    # full makers and the numbers of the line: exit1.txt
    s = cut(s, '# ---- All full ----', '# ---- The end of the update ----', (HERE / 'exit1.txt').read_text())
    # laws that GenPhaseLag has
    s = cut(s, 'def lag_gave(', '# It keeps what it has.')
    s = cut(s, 'def stuck_or(', 'def exit_raised(')
    s = cut(s, 'def few_lag(', 'def exit_none(')
    s = re.sub(r'(?<![\w.])(lag_gave|lag_three|stuck_or|few_lag|cut|Cut)\(', r'Lg.\1(', s)
    s = re.sub(r'\bHo\.(lag_open|lag_room|turn_ne|pred_eq)\(', r'Lg.\1(', s)
    # the end that a block alone shows
    s = s.replace('Ph.stock_wakes(', 'Dn.stock_wakes(').replace('Sp.stock_cell(Sp.r_mk(r), ', 'Sp.stock_cell(Sp.r_mk(r0), ').replace('Dn.stock_wakes(Sp.ore(Sp.r_mk(r), item)', 'Dn.stock_wakes(Sp.ore(Sp.r_mk(r0), item)')
    s = s.replace('Ph.own_cell(item, k, tk, tu, count, hd)', '{==}').replace('Ho.exit_plain(p,', 'Ho.exit_plain(side, p,')
    s = s.replace('Ph.outlets_phase(S.p_outs', 'Ph.outlets_phase(S.h_q(e), S.p_outs')
    s = re.sub(r'%Ho\.ore_item\([^\n]*\n *', '', s)
    # the side of the end
    for n in ('meets', 'pulls', 'drawn_lag', 'Linked'):
        a = s.index(f'def {n}('); b = s.index('\n', a); s = s[:a] + s[a:b].replace('+side: Game.Rot, ', '', 1) + s[b:]
    a = s.index('def drawn_lag('); b = s.index('\n', a); s = s[:a] + s[a:b].replace('+h: Nat, d:', '+h: Nat, +side: Game.Rot, d:') + s[b:]
    for n in ('linked_go', 'linked'):
        a = s.index(f'def {n}('); b = s.index('\n', a); s = s[:a] + s[a:b].replace('+side: Game.Rot, ', '', 1).replace('+h: Nat, +gx', '+h: Nat, +side: Game.Rot, +gx') + s[b:]
    s = s.replace('drawn_lag(from, fr, item, n3, odd, had, n, r, h,', 'drawn_lag(from, fr, item, n3, odd, had, n, r, h, side,').replace('linked_go(ys, from, i, item, n, r, h, gx', 'linked_go(ys, from, i, item, n, r, h, side, gx')
    s = re.sub(r'(?<![\w.])linked\((S\.[^\n]*?, r, h), ', r'linked(S.h_q(e), \1, side, ', s)
    s = s.replace('def linked(', 'def linked(+qq: Ta.Of, ')
    s = re.sub(r'(\bh2?, from), (?!side\b)', r'\1, side, ', s)
    # the site
    s = s.replace('M.Yes(Ok.by_link(S.h_p(e), item))', f'M.Yes(Fm.by_link({KS}, item))')
    s = s.replace('M.Yes(Pl.link_ok(S.p_k(S.h_p(e)), item))', 'Asks(e, item)').replace('Pl.reaches_by(', 'Ok.reaches_by(').replace('Sc.Firm(', 'Fm.Firm(').replace('Sc.firm_', 'Fm.firm_')
    s = s.replace(f'D.Makes{{{KS}, item}}, S.h_parts(e), i)', f'D.Makes{{{KS}, True{{}}}}, S.h_parts(e), i, item)').replace(f'D.Makes{{{KS}, item}}', f'D.Makes{{{KS}, True{{}}}}')
    s = s.replace('Fl.Full(xs, item)', f'Fl.Full(xs, {MK}, item)')
    s = s.replace('En.open3()', 'En.open_but(side)').replace('Game.South{}', 'side')
    # the level
    a = s.index('def exit_level('); b = s.index('# ---- The other end ----')
    s = s[:a] + EXIT_LEVEL + s[b:]
    s = s.replace('h, h, bl, A.le_refl(h)', 'h, h, A.le_refl(h)').replace('h, h2, bl, hh', 'h, h2, hh')
    s = re.sub(r'flow_tail\(xs, (xs|ys), ', r'flow_tail(S.h_r(e), xs, \1, ', s).replace(f'from, side, {RM}, gx', 'from, side, gx').replace(f'from, side, {RM}, gy', 'from, side, gy')
    s = re.sub(r'T\.Le\(Nat\.add\(Nat\.mul\(Sp\.r_m\(S\.h_r\(e\)\), Pl\.brim\([^\n]*?\), ei,', 'T.Le(Nat.add(Sc.full(e, item), Nat.mul(Sc.most(e, item), Sc.yet(e, zs))), Sc.stock(e, item, zs)), ei,', s)
    s = re.sub(r'stuck_full\(Sp\.r_m[^\n]*?, zs, i, from, item, n, 3n, h2, fr, n3, odd, had, Le\.melts_are\(([^\n]*), fi\), Fm\.firm_owed\(e, t, z, fi\), lk,', r'stuck_full(e, t, z, zs, i, from, side, item, n, 3n, h2, fr, n3, odd, had, bl, makers_are(\1, fi), fi, lk,', s)
    s = s.replace('full_set(xs, i, item, ', f'full_set(xs, i, {MK}, item, ')
    s = s.replace('full_is(e, Some{i}, xs, w, i, item, ws', 'full_is(e, Some{i}, xs, w, i, item, lk, ws')
    s = re.sub(r'owed_few\(Sp\.r_m[^\n]*', 'link_few(e, t, z, item, fi, lk)))', s)
    # its update
    s = s.replace('S.h_parts(e), i, dr, nr)', 'S.h_parts(e), i, item, dr, nr)').replace('w2, gx, {==}, st, ou', 'w2, asks_free(e, item, lk), gx, {==}, st, ou')
    s = cut(s, 'def exit_same(', 'law exit_with:')
    s = s.replace('Sp.count_of(c), S.h_parts(e)', 'Sp.count_of(c), side, S.h_parts(e)').replace('(%exit_same(item, n, Sp.take_of(c), Sp.scan_of(c), Sp.count_of(c), Sp.had_of(c), Sp.power_of(p), Sp.near_of(p), S.h_parts(e), t, i, w)', f'(%Dn.end_updates(Sp.ore({MK}, item), n, Sp.take_of(c), Sp.scan_of(c), Sp.count_of(c), Sp.had_of(c), Sp.power_of(p), side, Sp.near_of(p), S.h_parts(e), t, i, w)')
    s = s.replace('  for si: Sc.SiteTail(e, i, Sp.near_of(p), item)', f'  for +free: Go.Free({MK})\n  for si: Fm.SiteTail(e, i, Sp.near_of(p), item, side)').replace('fi, get, si, fit', 'fi, get, free, si, fit').replace('  (lk) = a\n', '  (us, lo) = a\n').replace('fi, get, lk, bl, hd, dr, rb, fit, st, ou, fu, lv)\n', 'fi, get, (us, (lo, free)), bl, hd, dr, rb, fit, st, ou, fu, lv)\n')
    i = s.index('law exit_is:'); j = s.rindex('def exit_with(', 0, i)
    s = s.replace('def exit_with(e, t, z, v, top, n0, xs, w, i, p, c, c0, item, n, r, h, from, side, fi, get, (us, (lo, free)),', 'def exit_with(e, t, z, v, top, n0, xs, w, i, p, c, c0, item, n, r, h, from, side, fi, get, lk,')
    a = s.index('def near_all(') if 'def near_all(' in s else s.index('# It gave an item to a smelter.')
    s = s[:a] + NEAR + s[a:]
    s = re.sub(r'\bBk\.', '', s).replace('smelter', 'maker')
    s = '\n'.join(l for l in s.split('\n') if not re.match(r'import \./(AutoBooks|AutoGauge|AutoPlan|GenAutoLand|Game2)\.bend', l))
    return imports(s, 'import ./GenAutoFirm.bend as Fm\nimport ./GenPhaseDoor.bend as Dn\n')

def dawn(s):
    """The part of AutoMorn about one line, from evening to morning: GenAutoDawn."""
    s = general(ported('AutoMorn'))
    a = s.index('# ---- The head of a line, between two ticks ----'); b = s.index('def Fronts('); c = s.index('# ---- A head in the evening ----'); d = s.index('# ---- The whole print ----')
    s = s[:s.index('# ---- What never changes ----')] + s[a:b] + s[c:d]
    def cut(s, a, b): return s[:s.index(a)] + s[s.index(b):]
    s = cut(s, 'def none_due(', 'def wake_get(')
    s = cut(s, '# A night takes one tick off the wait.', 'def dawn_thru(')
    s = re.sub(r'(?<![\w.])(none_due|lag_night|Ni\.lag_fall)\(', lambda m: 'Lg.' + m[1].split('.')[-1] + '(', s)
    s = re.sub(r'\bPl\.(Lip|Onto|Thru)\b', r'C.\1', s)
    # the side of the end
    s = s.replace('j, js}', 'j, side}')
    s = s.replace('Sigma<&2, &2, Nat, +r => M.Both(', 'Sigma<&2, &2, Nat, +r => Sigma<&2, &2, Game.Rot, +side => M.Both(').replace('>>>>>)>', '>>>>>>)>')
    a = s.index('def Front('); b = s.index('\n\n', a); s = s[:b].rstrip() + '>' + s[b:]
    s = s.replace('+r: Nat, +h: Nat, +e1:', '+r: Nat, +h: Nat, +side: Game.Rot, +e1:').replace('+r: Nat, +h: Nat, +gl:', '+r: Nat, +h: Nat, +side: Game.Rot, +gl:').replace('+h: Nat, +j: Nat, +ps:', '+h: Nat, +j: Nat, +side: Game.Rot, +ps:').replace('+g: Nat, +j: Nat, +get:', '+g: Nat, +j: Nat, +side: Game.Rot, +get:').replace('+n2: Nat, +r: Nat, +gl:', '+n2: Nat, +r: Nat, +side: Game.Rot, +gl:')
    s = s.replace('(n2, (r, (', '(n2, (r, (side, (').replace('d), low))))))))))', 'd), low)))))))))))').replace('fr2, n2, r, h,\n', 'fr2, n2, r, h, side,\n').replace('item, n2, r, h, j, (%gt', 'item, n2, r, h, j, side, (%gt').replace('n2, r, h, gl, gt', 'n2, r, h, side, gl, gt').replace('n2, r, h, j, S.h', 'n2, r, h, j, side, S.h').replace('n2, r, g, j, get)', 'n2, r, g, j, side, get)').replace('n2, r, h, j, gt)', 'n2, r, h, j, side, gt)').replace('n2, r, gl, gt', 'n2, r, side, gl, gt')
    s = s.replace('+tie: Sp.Ties(zs, zs, 0n), a: Ti.Linked', '+tie: Sp.Ties(zs, zs, 0n), +side: Game.Rot, a: Ti.Linked').replace('Ti.Tailed(zs, far, item, j)', 'Ti.Tailed(zs, far, item, j, side)')
    s = s.replace('      (k1, k2) = kj\n', '      (k1, kt) = kj\n      (+side, k2) = kt\n').replace('st, nil, tie, Ti.linked', 'st, nil, tie, side, Ti.linked').replace('far, item, j, k2', 'far, item, j, side, k2')
    s = s.replace('      (+r, h7) = h6\n      (gl, h8) = h7', '      (+r, hs) = h6\n      (+side, h7) = hs\n      (gl, h8) = h7')
    s = s.replace('Sp.r_owed(r0)', 'Sp.item_owed(r0, item)').replace('Nat.mul(Sp.r_m(r0), Sp.worth(item))', 'Sp.item_worth(r0)').replace('Sp.item_worth(r0))', 'Sp.item_worth(r0))')
    s = '\n'.join(l for l in s.split('\n') if not re.match(r'import \./(AutoPlan|AutoNight|GenAutoGoes|GenAutoCaps|GenAutoScene)\.bend', l))
    return imports(s + (Path(__file__).resolve().parent / 'dawn.txt').read_text(), 'import ./Game.bend as Game\n')

# files that silicon hasn't
NEW = ('AutoDawn',)

def port(name):
    s = '' if name in NEW else ported(name)
    fix = globals().get(name[4:].lower())
    if fix: s = fix(s)
    Path(f'model/Gen{name}.bend').write_text(s)

if __name__ == '__main__':
    for n in sys.argv[1:]: port(n)
