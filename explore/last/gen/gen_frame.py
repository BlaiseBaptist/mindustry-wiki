CELLS={'Belt':3,'Smelt':5,'Held':7,'Lanes':5,'Stock':8,'Flips':4,'Lift':3,'Tray':6,'Still':0}
PARTS={'Track':5,'Oven':4,'Hub':1,'Cross':1,'Span':5,'Gate':3,'Lifter':3,'Stack':3,'Sink':0,'Fixed':0}
def pat(n,k,v): return 'B.%s{%s}'%(n,', '.join('+%s%d'%(v,i) for i in range(k)))
def val(n,k,v): return 'B.%s{%s}'%(n,', '.join('%s%d'%(v,i) for i in range(k)))
o=[]
w=o.append
w(open('/opt/w/frame_head.bend').read())
# take_eye
w('''def take_eye(cell: Maybe<&2, B.Cell>, part: Maybe<&2, B.Part>, +dir: Game.Rot, +f: B.From, +it: M.Item, +tock: Bool, +y: Eye, +h: M.Yes(eye(y, cell))) ->
    Looks(B.take(part, cell, dir, f, it, tock), y):
  match cell:
    case None{}:
      H.no_yes(Looks(B.take(part, None{}, dir, f, it, tock), y), h)''')
for c,k in CELLS.items():
    w('    case Some{%s}:'%pat(c,k,'z'))
    if c not in('Belt','Stock'):
        w('      H.no_yes(Looks(B.take(part, Some{%s}, dir, f, it, tock), y), h)'%val(c,k,'z')); continue
    w('      match part:\n        case None{}:\n          Unit{}')
    for p,m in PARTS.items():
        w('        case Some{%s}:'%pat(p,m,'q'))
        if (p,c)==('Track','Belt'): w('          belt_take_eye(M.meet(0n, dir, q2), q1, B.belt_of(f), z0, it, z1, z2, y, h)')
        elif (p,c)==('Span','Stock'): w('          guard_eye(B.is_lt10(z0, z1, z2) && (B.link_of(f) || B.not_ahead(q2, dir)), it, z0, z1, z2, z3, z4, z5, z6, z7, y, h)'.replace('B.is_lt10(z0, z1, z2)','Nat.is_lt(Nat.add(z0, Nat.add(z1, z2)), 10n)'))
        else: w('          Unit{}')
w('')
w(open('/opt/w/frame_mid.bend').read())
w('''def hand_seen(fuel: Nat, +parts: +List<B.Part>, +t: B.Tick, +me: Maybe<&2, Nat>, part: Maybe<&2, B.Part>, cell: Maybe<&2, B.Cell>, +dir: Game.Rot, +f: B.From, +it: M.Item,
  +w: B.Work, +q: Mode, +y: Eye, +j: Nat, +h: M.Yes(seen(q, y, j, w)), +ec: {cell == B.cell_at(B.cells_of(w), me) : Maybe<&2, B.Cell>}) ->
    M.Yes(seen(q, y, j, B.hand(fuel, parts, t, me, part, cell, dir, f, it, w))):
  match fuel:
    case 0n:
      lose_seen(w, q, y, j, h)
    case 1n++p:
      match part:
        case Some{B.Gate{+kind, +set, +near}}:
          match cell:
            case Some{B.Flips{+e, +n, +w2, +s}}:
              +g = B.onward(me, kind, f)
              +pick = B.plan(kind, B.straight(kind, set, it), dir,
                B.accepts(p, parts, B.cells_of(w), B.pick4(near, dir), B.part_at(parts, B.pick4(near, dir)),
                  B.cell_at(B.cells_of(w), B.pick4(near, dir)), dir, g, it),
                B.accepts(p, parts, B.cells_of(w), B.pick4(near, B.right(dir)), B.part_at(parts, B.pick4(near, B.right(dir))),
                  B.cell_at(B.cells_of(w), B.pick4(near, B.right(dir))), B.right(dir), g, it),
                B.accepts(p, parts, B.cells_of(w), B.pick4(near, B.left(dir)), B.part_at(parts, B.pick4(near, B.left(dir))),
                  B.cell_at(B.cells_of(w), B.pick4(near, B.left(dir))), B.left(dir), g, it),
                B.Sides{e, n, w2, s})
              +v = B.flip(me, pick, B.Sides{e, n, w2, s}, w)
              hand_seen(p, parts, t, B.target(near, pick), B.part_at(parts, B.target(near, pick)),
                B.cell_at(B.cells_of(v), B.target(near, pick)), B.heading(pick, dir), g, it, v, q, y, j,
                flip_seen(me, pick, B.Sides{e, n, w2, s}, w, q, y, j, h, ec), {==})
            case None{}:
              lose_seen(w, q, y, j, h)''')
for c,k in CELLS.items():
    if c!='Flips': w('            case Some{%s}:\n              lose_seen(w, q, y, j, h)'%pat(c,k,'z'))
w('''        case Some{B.Sink{}}:
          ship_seen(it, w, q, y, j, h)
        case None{}:
          final_seen(me, w, None{}, cell, dir, f, it, B.tock_of(t), q, y, j, h, ec)''')
for p,m in PARTS.items():
    if p not in('Gate','Sink'): w('        case Some{%s}:\n          final_seen(me, w, Some{%s}, cell, dir, f, it, B.tock_of(t), q, y, j, h, ec)'%(pat(p,m,'z'),val(p,m,'z')))
w('')
w(open('/opt/w/frame_tail.bend').read())
# pass_to
w('''def pass_to_seen(front: Maybe<&2, Nat>, part: Maybe<&2, B.Part>, cell: Maybe<&2, B.Cell>, +last: Maybe<&2, M.Item>, +count: Nat, +warm: Nat, +turn: Nat, +w: B.Work,
  +q: Mode, +y: Eye, +j: Nat, +h: M.Yes(seen(q, y, j, w)), +ec: {cell == B.cell_at(B.cells_of(w), front) : Maybe<&2, B.Cell>}) ->
    Moved_seen(B.pass_to(front, part, cell, last, count, warm, turn, w), q, y, j):
  match front:
    case None{}:
      h
    case Some{+k}:
      match part:
        case Some{B.Stack{+d2, +f2, +n2}}:
          match cell:
            case Some{B.Tray{+l2, +c2, +full2, +cool2, +warm2, +t2}}:
              tray_seen(full2, d2, f2, n2, k, last, count, warm, turn, w, l2, c2, cool2, warm2, t2, q, y, j, h, ec)
            case None{}:
              h''')
for c,k in CELLS.items():
    if c!='Tray': w('            case Some{%s}:\n              h'%pat(c,k,'z'))
w('        case None{}:\n          h')
for p,m in PARTS.items():
    if p!='Stack': w('        case Some{%s}:\n          h'%pat(p,m,'z'))
w('')
w(open('/opt/w/frame_haul.bend').read())
# update
calls={'Track':('Belt','roll_seen(z0, z2, q0, B.limit(q4, q3, B.cells_of(w)), parts, t, B.Lane{i, q3, q2}, w, q, y, j, h)'),
'Oven':('Smelt','dump_seen(B.fire_of(t), parts, t, i, q3, B.cook(q0 && (B.warm_of(t) && Nat.is_lt(z2, 10n)), z0, z1, z2, z3, z4, q1, q2, parts, t, i, q3, w), q, y, j,\n            cook_seen(q0 && (B.warm_of(t) && Nat.is_lt(z2, 10n)), z0, z1, z2, z3, z4, q1, q2, parts, t, i, q3, w, q, y, j, h))'),
'Hub':('Held','hub_seen(z0, z1, z2, z3, z4, z5, z6, parts, t, i, q0, w, q, y, j, h)'),
'Cross':('Lanes','cross_seen(z1, z2, z3, z4, parts, t, i, q0, w, q, y, j, h)'),
'Span':('Stock','span_seen(q2, q0, q1, q3, q4, z0, z1, z2, z3, z4, z5, z6, z7, parts, t, i, w, q, y, j, h)'),
'Lifter':('Lift','lifter_seen(q0, q1, q2, z0, z1, z2, parts, t, i, w, q, y, j, h)'),
'Stack':('Tray','hauling_seen(z2 && Nat.is_eq(Nat.sub(z3, 1n), 0n), q0, q1, q2, z0, z1, z2, Nat.sub(z3, 1n), Nat.sub(z4, 1n), z5, parts, t, i, w, q, y, j, h)')}
w('''def update_seen(part: Maybe<&2, B.Part>, c: B.Cell, +parts: +List<B.Part>, +t: B.Tick, +i: Nat, +w: B.Work, +q: Mode, +y: Eye, +j: Nat, +h: M.Yes(seen(q, y, j, w))) ->
    Moved_seen(B.update(part, c, parts, t, i, w), q, y, j):
  match part:
    case None{}:
      h''')
for p,m in PARTS.items():
    w('    case Some{%s}:'%pat(p,m,'q'))
    if p not in calls: w('      h'); continue
    w('      match c:')
    for c,k in CELLS.items():
        w('        case %s:'%pat(c,k,'z')); w('          '+(calls[p][1] if calls[p][0]==c else 'h'))
w('')
w(open('/opt/w/frame_end.bend').read())
open('/home/user/mindustry-wiki/model/LastFrame.bend','w').write('\n'.join(o))
