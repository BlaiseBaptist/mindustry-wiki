# Writes the case split of model/LastFromView.bend: which block a kind on the strip stands for.
B='Smelter Node Conveyor Titanium Armored Plastanium Junction Bridge Phase Sorter Inverted Router Distributor Overflow Underflow Unloader Driver Void'.split()
I=['None{}']+[f'Some{{M.{x}{{}}}}' for x in ('Coal','Sand','Silicon')]
T,F='True{}','False{}'
def kind(b,i):
    s=lambda x: i==f'Some{{M.{x}{{}}}}'
    if b in('Smelter','Node','Driver','Void'): return 'Inert'
    if b in('Router','Distributor'): return 'Hub'
    if b in('Overflow','Underflow'): return 'Gate'
    if b=='Junction': return 'Cross'
    if b in('Conveyor','Titanium'): return 'Belt'
    if b=='Armored': return 'Arm'
    if b=='Sorter': return ('Sort',s('Coal'),s('Sand'),s('Silicon'))
    if b=='Inverted': return ('Sort',not s('Coal'),not s('Sand'),not s('Silicon'))
    if b=='Unloader': return 'Unl'
def helpers(o):
    pats=['K.Inert{}','K.Hub{}','K.Gate{}','K.End{}']+['K.Link{m, Game.%s{}}'%d for d in ('East','North','West','South')]+['K.Sort{%s, %s, %s}'%(a,b,c) for a in (T,F) for b in (T,F) for c in (T,F)]
    un=['K.Cross{}','K.Tray{}','K.Load{r2}','K.Belt{r2}','K.Arm{r2}','K.Unl{c, s, z}']
    o.append('# A plastanium conveyor is none of them.\ndef no_tray(l: Bool, r: Game.Rot, k: K.K, +kn: Yes(is_plan(k)), +h: Yes(K.has([k], W.tray_if(l, r)))) -> Empty:\n  match l k:')
    for l in (T,F):
        for q in pats: o.append(f'    case {l} {q}:\n      M.clash(h)')
        for q in un: o.append(f'    case {l} {q}:\n      M.clash(kn)')
    o.append('\n# Nor is a bridge one of those that are none.\ndef no_link(w: Maybe<&2, B.Way>, +g: G.Frame, +lx: Nat, +ly: Nat, +ts: +List<B.Tile>, +n: Nat, k: K.K, +kn: Yes(is_plan(k) && Bool.not(K.is_span(k))), +h: Yes(K.has([k], W.link_kind(w, g, lx, ly, ts, n)))) -> Empty:\n  match w k:')
    for w in ('None{}','Some{B.Way{i, d}}'):
        for q in pats:
            if q=='K.Link{m, Game.East{}}': q='K.Link{m, e}'
            elif 'Link' in q: continue
            o.append(f'    case {w} {q}:\n      M.clash({"kn" if "Link" in q or "End" in q else "h"})')
        for q in un: o.append(f'    case {w} {q}:\n      M.clash(kn)')
    o.append('')

def emit(o):
    ks=[('Inert','K.Inert{}'),('Hub','K.Hub{}'),('Gate','K.Gate{}'),('End','K.End{}'),('Link','K.Link{+m, +d}'),
        (('Sort',False,True,True),'K.Sort{False{}, True{}, True{}}'),(('Sort',True,False,True),'K.Sort{True{}, False{}, True{}}'),(('Sort',False,False,False),'K.Sort{False{}, False{}, False{}}')]
    sig='+x: Nat, +y: Nat, +r: Game.Rot, i: Maybe<&2, M.Item>, +to: Maybe<&2, Game.Link>, +ls: +List<Game.Link>, +kk: Nat, +g: G.Frame, +lx: Nat, +ly: Nat, +ts: +List<B.Tile>, +n: Nat'
    pre='+no: {W.is_oven(b) == False{} : Bool}, +nv: {C.is_void(b) == False{} : Bool}, +sz: {B.size(b) == 1n : Nat}'
    ar='x, y, r, i, to, ls, kk, g, lx, ly, ts, n'
    names=[]
    for k,pat in ks:
        nm='of_'+(k.lower() if isinstance(k,str) else 'sort_'+''.join('t' if v else 'f' for v in k[1:])); names.append((k,pat,nm))
        kx=pat.replace('+','')
        ex=', +m: Nat, +d: Game.Rot' if k=='Link' else ''
        goal=lambda b,i,un: f'Is(slot_b({kx}, {un}), slot_set({kx}), {b}, {i})'
        o.append(f'def {nm}(b: B.Block, {sig}{ex}, un: Bool, {pre}, +bu: Yes(under_ok({kx}, b, un)), +ph: Yes(phase_ok({kx}, b)), +h: Yes(K.has([{kx}], W.kind(B.Tile{{b, {ar.split(", kk")[0]}}}, kk, g, lx, ly, ts, n)))) -> {goal("b","i","un")}:')
        o.append('  match b i un:')
        for b in B:
            bx=f'B.{b}{{}}'; ii=I if b in('Sorter','Inverted') else ['i']; uu=[T,F] if k=='Gate' and b in('Overflow','Underflow') else ['un']
            for i in ii:
                for u in uu:
                    o.append(f'    case {bx} {i} {u}:'); g=goal(bx,i,u)
                    if b=='Smelter': o.append(f'      Empty.absurd({g}, M.clash(Equal.sym(Bool, True{{}}, False{{}}, no)))'); continue
                    if b=='Void': o.append(f'      Empty.absurd({g}, M.clash(Equal.sym(Bool, True{{}}, False{{}}, nv)))'); continue
                    if b in('Driver','Distributor'): o.append(f'      Empty.absurd({g}, big({"3n" if b=="Driver" else "2n"}, sz, {{==}}))'); continue
                    if b=='Plastanium': o.append(f'      Empty.absurd({g}, no_tray(CL.loads_xy(B.docks_of(B.docks(ts, Nil{{}})), ts, x, y), G.tn(G.turn_of(g), r), {kx}, {{==}}, h))'); continue
                    if b in('Bridge','Phase'):
                        w=f'B.link_way(ts, B.Tile{{{bx}, x, y, r, i, to, ls}})'
                        if k in('End','Link'): o.append('      {==}' if b=='Phase' else f'      Empty.absurd({g}, M.clash(ph))')
                        else: o.append(f'      Empty.absurd({g}, no_link({w}, g, lx, ly, ts, n, {kx}, {{==}}, h))')
                        continue
                    kd=kind(b,i)
                    ok=kd==k
                    if k=='Gate' and ok: ok=(b=='Underflow')==(u==T); 
                    if ok: o.append('      {==}')
                    elif k=='Gate' and kd=='Gate': o.append(f'      Empty.absurd({g}, M.clash(bu))')
                    else: o.append(f'      Empty.absurd({g}, M.clash(h))')
        o.append('')
    ks2='k: K.K, +b: B.Block, +x: Nat, +y: Nat, +r: Game.Rot, +i: Maybe<&2, M.Item>, +to: Maybe<&2, Game.Link>, +ls: +List<Game.Link>, +kk: Nat, +g: G.Frame, +lx: Nat, +ly: Nat, +ts: +List<B.Tile>, +n: Nat'
    o.append(f'# All of them.\ndef kind_is({ks2}, +un: Bool, {pre}, +kn: Yes(known(k)), +bu: Yes(under_ok(k, b, un)), +ph: Yes(phase_ok(k, b)), +h: Yes(K.has([k], W.kind(B.Tile{{b, x, y, r, i, to, ls}}, kk, g, lx, ly, ts, n)))) -> Is(slot_b(k, un), slot_set(k), b, i):\n  match k:')
    for k,pat,nm in names:
        o.append(f'    case {pat}:\n      {nm}(b, {ar}{", m, d" if k=="Link" else ""}, un, no, nv, sz, bu, ph, h)')
    done={k for k,_,_ in names}
    for a in (True,False):
        for b in (True,False):
            for c in (True,False):
                if ('Sort',a,b,c) not in done:
                    p='K.Sort{%s}'%', '.join(T if v else F for v in (a,b,c)); o.append(f'    case {p}:\n      Empty.absurd(Is(slot_b({p}, un), slot_set({p}), b, i), M.clash(kn))')
    for p in ('Cross{}','Tray{}','Load{r2}','Belt{r2}','Arm{r2}','Unl{c, s, z}'):
        o.append(f'    case K.{p}:\n      Empty.absurd(Is(slot_b(K.{p}, un), slot_set(K.{p}), b, i), M.clash(kn))')
    o.append('')
if __name__=='__main__':
    o=[]; helpers(o); emit(o); print('\n'.join(o))
