"""Random runs of two presses behind an overflow gate, with the titanium belt outside.
Checks the invariant of model/FluidDuoSums.bend: python3 explore/fluids/tests/duo_belt.py"""
import random
E,h,c=13,6,20
v=0.0801; K=24; A=6
def run(seed,T=3000):
    R=random.Random(seed)
    k=R.randint(1,30);q=c*k;y=2*k;x=R.randint(1,y)
    a=b=l=n=base=g=0;l1=l2=c;warm=False
    belt=[];due=[];low=1.0;mode=R.random();burst=0;worst=[99]*6
    for t in range(T):
        old=base;base+=x
        br=0
        if burst>0:br=1;burst-=1
        elif R.random()<mode*0.05: burst=R.randint(1,12)
        if g+x>q: br=1
        g0=g+x;new=max(0,g0-br*q);l+=br
        for _ in range(6):
            if l and len(belt)<3 and (not belt or low>=0.4):
                belt.append(0.0);due.append(max(E,due[-1]+h) if due else E);l-=1
                if len(belt)==1: low=1.0
        N=n+a+b;r=len(belt)
        if l: assert due and due[-1]+h>=E+1,('waits',seed,t)
        for j,e in enumerate(due): assert old+e*y<=(N+j+A)*q,('push',seed,t)
        cut=min(l,5)
        assert base<=(N+r+l)*q+g0
        g=0 if l>=5 else new
        assert g<=q
        assert base<=(N+r+cut)*q+g,('cap',seed,t)
        l0=l;l=cut
        def turn(a,le,n):
            if not warm or a==0:return a,le,n
            if le>1:return a,le-1,n
            return a-1,c,n+1
        a,l1,n=turn(a,l1,n);b,l2,n=turn(b,l2,n);warm=True
        worst[0]=min(worst[0],((n+K)*q-base-(l1+l2)*k)/q)
        assert base+(l1+l2)*k<=(n+K)*q,('near',seed,t)
        nb=[];nd=[];blocked=False
        for p,e in zip(belt,due):
            prev=nb[-1] if nb else None
            p2=min(p+v,1.0) if prev is None else max(p,min(p+v,prev-0.4))
            e2=e-1 if prev is None else max(e-1,nd[-1]+h)
            if prev is None and p2>=1.0:
                if a<10:a+=1;continue
                if b<10:b+=1;continue
                blocked=True
            nb.append(p2);nd.append(e2)
        if blocked: nd=[E+j*h for j in range(len(nb))]
        belt,due=nb,nd;low=min(belt) if belt else 1.0
        N=n+a+b;r=len(belt)
        for j,(p,e) in enumerate(zip(belt,due)):
            assert e>=1 and p+e*v>=1-1e-9,('some',seed,t)
            assert base+e*y<=(N+j+A)*q,('due',seed,t,j)
            worst[1]=min(worst[1],((N+j+A)*q-base-e*y)/q)
        if l:
            assert base+E*y<=(N+r+A)*q,('enter',seed,t)
        assert base<=(N+r+l)*q+g,('here',seed,t)
    return worst
w=[run(s) for s in range(1200)]
print('ok',[round(min(i),2) for i in zip(*w)][:2])
