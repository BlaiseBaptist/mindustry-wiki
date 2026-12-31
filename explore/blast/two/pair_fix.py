sub('case True{} 1n+c 2n+s2:','case True{} 1n+c 1n+s2:')
sub('Ov{1n+c, 2n+s2,','Ov{1n+c, 1n+s2,')
sub('P.Inlet{','G.Inlet{')
sub('G.Sink{1n}], fs}','G.Sink{1n}], fs, 0n}')
sub('G.oven(t, True{}','G.oven(t, Rs.blast_mixer(), True{}')
t=re.sub(r'(G\.Plant\{parts\((?:[^()]|\((?:[^()]|\([^()]*\))*\))*\), feeds2\((?:[^()]|\([^()]*\))*\))\}',r'\1, 0n}',t)
sub('B.silicon_only()','G.only(1n, None{})')
sub('G.Job{two_fed','G.Job{Rs.blast_compound(), two_fed')
sub('G.start(','G.start(Rs.blast_compound(), ')
# belt front
i0=t.index('def belt('); j0=t.index('\n\n',i0)
t=t[:i0]+'''def belt(speed: U32, x: B.Four) -> G.Part:
  G.track(speed, False{}, Game.East{}, B.pick4(x, Game.East{}), places())'''+t[j0:]
# what a neighbour is offered
i0=t.index('def first_w('); j0=t.index('def due_eq(')
t=t[:i0]+'''def first_w(ok: Bool) -> {G.first_taken(ok, 1n, u => None{}) == wanted(ok) : Maybe<&2, Nat>}:
  match ok:
    case True{}:
      {==}
    case False{}:
      {==}

def wants_eq(+ps: +List<G.Part>, +cs: +List<G.Cell>, +me: Nat, +i: Nat, d: Game.Rot, +ok: Bool,
  +e: {takes_it(ps, cs, me, i, d) == ok : Bool}) ->
    {G.wants(ps, cs, B.plain(me), G.only(1n, None{}), B.Way{i, d}) == wanted(ok) : Maybe<&2, Nat>}:
  match d:
'''+''.join('''    case Game.%s{}:
      %%Equal.sym(Bool, takes_it(ps, cs, me, i, Game.%s{}), ok, e) : {G.first_taken(_, 1n, u => None{}) == wanted(ok) : Maybe<&2, Nat>}
      first_w(ok)
'''%(d,d) for d in ('East','North','West','South'))+'\n'+t[j0:]
# the mixer's craft
t=t.replace('G.crafted(sentm(','G.crafted(sentm(')
for n in ('crafted','dumped'):
    for i in '12':
        t=re.sub(r'(def %s%s\(.*?\n    \{G\.%s\(sentm\(.*?\)), a, s, m, pr, tn, work\('%(n,i,n),r'\1, Rs.blast_mixer(), [a, %s, s], pr, tn, work('%('m' if n=='crafted' else '1n+m'),t,count=1,flags=re.S)
def body(name,new):
    global t
    i=t.index('def %s('%name); j=t.index('\n\n',i); t=t[:i]+new(t[i:j])+t[j:]
def one(s,a,b_):
    if s.count(a)<1: print('?? one',a[:80])
    return s.replace(a,b_)
K='Rs.blast_mixer()'
for i,o in (('1','2'),('2','1')):
    # dumped: one product less
    def f(s,i=i):
        k=s.index('    case Some{Hit{k, y}}:\n      {==}')
        w=re.search(r'work\(Z\{.*?\}, done, todo, sold, lost\)',s)
        sm=re.search(r'\{G\.dumped\((sentm\(x, .*?sold, lost\)), Rs',s,re.S).group(1)
        rhs=re.search(r'== (movedh\d\(mcrafted\(x, .*) : G\.Moved\}:',s).group(1)
        g=sm.replace('sentm(x,','sentw(k, y,')
        new='''    case Some{Hit{k, y}}:
      %%Equal.sym(Nat, Nat.sub(m, 0n), m, Q.sub_zero(m)) :
        {G.dumped_to(%s, a, _, s, pr, k) == %s : G.Moved}
      {==}'''
        return s
    # heat
    def h(s,i=i):
        s=one(s,'{G.heat(unfinished, c, s, m, p, fu, tn,','{G.heat(unfinished, Rs.blast_mixer(), [1n+c, m, 1n+s], p, fu, tn,')
        m_=re.search(r'\{G\.crafted\(_, c, s, m, (M\.lower\(\(p - fu : U32\), 1073741824\)), tn, (work\(Z.*?sold, lost\))\) == (movedh.*?) : G\.Moved\}',s,re.S)
        u=re.search(r'%Equal\.sym\(Maybe<&2, G\.Sent>, (G\.unload\(.*?work\(Z.*?sold, lost\)\)), sentm',s,re.S).group(1)
        pre='''      %%Equal.sym(+List<Nat>, G.paid([1n+c, m, 1n+s], [1n, 0n, 1n]), [c, m, s], Q.paid_eq(c, m, s)) :
        {G.crafted(%s, Rs.blast_mixer(), _, M.lower((p - fu : U32), 1073741824), tn, %s) == %s : G.Moved}
'''%(u,m_.group(2),m_.group(3))
        s=one(s,'{G.crafted(_, c, s, m, ','{G.crafted(_, Rs.blast_mixer(), [c, m, s], ')
        k=s.index('      %Equal.sym(Maybe'); return s[:k]+pre+s[k:]
    body('heat'+i,h)
    def c(s,i=i):
        s=one(s,'{G.cook(ready, a%s, s%s, m%s, p%s,'%(i,)*1 if False else '{G.cook(ready, a%s, s%s, m%s, p%s,'%(i,i,i,i),'{G.cook(ready && G.affords([a%s, m%s, s%s], [1n, 0n, 1n]), Rs.blast_mixer(), [a%s, m%s, s%s], p%s,'%((i,)*7))
        head=s[:s.index('  match ready:')]
        lhs,rhs=re.search(r'\{(G\.cook\(.*?) ==\s*(movedh.*?) : G\.Moved\}:',head,re.S).groups()
        def inst(x,a,b_):
            x=re.sub(r'\ba%s\b'%i,a,x); return re.sub(r'\bs%s\b'%i,b_,x)
        R=rhs.replace('mcook(ready','mcook(True{}')
        L=lhs.replace('ready && G.affords([a%s, m%s, s%s], [1n, 0n, 1n])'%(i,i,i),'_')
        call=re.search(r'              heat%s\(.*'%i,s,re.S).group(0)
        call=call.replace(', 1n+c, 2n+d,',', 1n+c, 1n+d,')
        return head+'''  match ready:
    case False{}:
      {==}
    case True{}:
      match a%s:
        case 0n:
          {==}
        case 1n+(+c):
          match s%s:
            case 0n:
              %%Equal.sym(Bool, G.affords([1n+c, m%s, 0n], [1n, 0n, 1n]), False{}, Q.affords_no(c, m%s)) :
                {%s == %s : G.Moved}
              {==}
            case 1n+(+d):
              %%Equal.sym(Bool, G.affords([1n+c, m%s, 1n+d], [1n, 0n, 1n]), True{}, Q.affords_yes(c, m%s, d)) :
                {%s == %s : G.Moved}
'''%(i,i,i,i,inst(L,'1n+c','0n'),inst(R,'1n+c','0n'),i,i,inst(L,'1n+c','1n+d'),inst(R,'1n+c','1n+d'))+call
    body('cook'+i,c)
    def d(s):
        return one(s,'{G.dumped(_, a, s, made, pr, tn,','{G.dumped(_, Rs.blast_mixer(), [a, 1n+made, s], pr, tn,')
    body('dump'+i,d)
    def v(s,i=i):
        return s.replace('G.cook(ready(t, m%s), a%s, s%s, m%s, p%s,'%((i,)*5),'G.cook(ready(t, m%s) && G.affords([a%s, m%s, s%s], [1n, 0n, 1n]), Rs.blast_mixer(), [a%s, m%s, s%s], p%s,'%((i,)*8))
    body('visit'+('0' if i=='1' else '1'),v)
    def f(s):
        # the piled glass goes down by one
        rhs=re.search(r'== (movedh\d\(mcrafted\(x, .*) : G\.Moved\}:',s).group(1)
        z=re.search(r'\{G\.dumped\(sentm\(x, (.*?)\), Rs\.blast_mixer',s,re.S).group(1)
        return one(s,'    case Some{Hit{k, y}}:\n      {==}','''    case Some{Hit{k, y}}:
      %%Equal.sym(Nat, Nat.sub(m, 0n), m, Q.sub_zero(m)) :
        {less_sent(_, a, s, pr, sentm(Some{Hit{k, y}}, %s)) == %s : G.Moved}
      {==}'''%(z,rhs.replace('mcrafted(x','mcrafted(Some{Hit{k, y}}')))
    body('dumped'+i,f)
t=t.replace('def dumped1(','''def less_sent(m: Nat, a: Nat, s: Nat, pr: U32, x: Maybe<&2, G.Sent>) -> G.Moved:
  match x:
    case Some{G.Sent{j, item, v}}:
      G.Moved{G.Craft{Rs.blast_mixer(), [a, m, s], pr, j}, v}
    case None{}:
      G.Moved{G.Craft{Rs.blast_mixer(), [a, m, s], pr, 0n}, G.Work{[], [], [], 0n, False{}, True{}}}

def dumped1(''',1)
# the report is a count
sub('M.Report{M.deliver(fault_of(u), sold), coal, sand}','M.deliver(fault_of(u), sold)')
i0=t.index('def silicon_of('); j0=t.index('def z0(')
t=t[:i0]+'''def glass_of(k: Tk) -> {G.report_of(after_of(k)) == msold(k) : Nat}:
  match k:
    case Tk{+u, sold, coal, sand}:
      {==}

def glass_eq(x: Run) -> {G.report(emb(x)) == msold(mreport(x)) : Nat}:
  match x:
    case Run{Env{+g, +fu, +e1, +e2, +r1, +r2}, +u}:
      %Equal.sym(G.After, G.tick(G.Plant{parts(g, fu, e1, e2), feeds2(r1, r2), 0n}, state(u)), after_of(mtick(g, fu, e1, e2, r1, r2, u)), tick_eq(u, g, fu, e1, e2, r1, r2)) :
        {G.report_of(_) == msold(mtick(g, fu, e1, e2, r1, r2, u)) : Nat}
      glass_of(mtick(g, fu, e1, e2, r1, r2, u))

'''+t[j0:]
# coal and sand counted in the machine stay, unused
t=re.sub(r'B\.Smelt\{([^{},]*), ([^{},]*), ([^{},]*), ([^{},]*), ([^{},]*)\}',r'G.Craft{Rs.blast_mixer(), [\1, \3, \2], \4, \5}',t)
if 'Smelt{' in t: print('Smelt left',t[t.index('Smelt{'):][:80])
sub('G.Pour{[lv1, lv2], c1, c2, wk(st)}','G.Pour{[lv1, lv2], wk(st)}')
sub('[lv1, lv2], now, sold, c1, c2) ==','[lv1, lv2], now, sold) ==')
sub('G.Pour{[lv1], c1, 0n, wold}, 2n)','G.Pour{[lv1], wold})')
sub('G.Pour{[lv1, level], c1, count, _}','G.Pour{[lv1, level], _}')
sub('G.Pour{Nil{}, 0n, 0n, wold}, 0n)','G.Pour{Nil{}, wold})')
sub('G.Pour{[level], count, 0n, work','G.Pour{[level], work')
sub('sold, 0n, False{})}, 2n)','',1) if False else None
t=t.replace('Nil{}, todo, 0n, False{})}, 2n)','Nil{}, todo, 0n, False{})})')
sub('G.Pour{Nil{}, 0n, 0n, work','G.Pour{Nil{}, work')
t=t.replace('Nil{}, order, 0n, False{})}, 0n)','Nil{}, order, 0n, False{})})')
