# two presses, overflow gate, titanium belt (float positions), feed; checks the invariant of the proof
import random, struct
E,h,c=13,6,20
f=lambda b: struct.unpack('f',struct.pack('I',b))[0]
def run(seed,T=4000):
    R=random.Random(seed)
    den=R.randint(1,30);x=R.randint(1,2*den);k=den;q=c*k;y=2*k
    a=b=l=n=base=g=0;l1=l2=c;warm=False
    sp=0.0794  # 43003360-ish per tick, as tested below by E
    v=1/12.5
    belt=[];due=[];low=1.0;mode=R.random();burst=0
    for t in range(T):
        base+=x
        if burst>0:br=1;burst-=1
        else:
            br=0
            if R.random()<mode*0.05: burst=R.randint(1,8)
        if g+x>q: br=1
        g=max(0,g+x-br*q); 
        l+=br
        for _ in range(6):
            if l and len(belt)<3 and (not belt or low>=0.4):
                belt.append(0.0);due.append(max(E,due[-1]+h) if due else E);l-=1
                if len(belt)==1: low=1.0
                low=0.0 if len(belt)>1 or True else low
        if l>=5:l=5;g=0
        assert g<=q
        N=n+a+b
        assert base<=N*q+6*q,('late',seed,t,(base-N*q)/q)
        if l: assert base+E*y<=(N+len(belt))*q+5*q,('enter',seed,t)
        def turn(a,le,n):
            if not warm or a==0:return a,le,n
            if le>1 and R.random()>0.01:return a,le-1,n
            return a-1,c,n+1
        a,l1,n=turn(a,l1,n);b,l2,n=turn(b,l2,n);warm=True
        assert base+(l1+l2)*k<=(n+23)*q,('near',seed,t)
        # belt
        i=0;prev=None;nb=[];nd=[]
        blocked=False
        for p,e in zip(belt,due):
            lim=1.0 if prev is None else prev-0.4
            p2=min(max(p,min(p+v,lim)),1.0)
            e2=max(e-1,0) if prev is None else max(e-1,nd[-1]+h)
            if prev is None and p2>=1.0-1e-9:
                if a<10:a+=1;continue
                if b<10:b+=1;continue
                blocked=True
            nb.append(p2);nd.append(e2);prev=p2
        if blocked: nd=[E+j*h for j in range(len(nb))]
        belt,due=nb,nd;low=min(belt) if belt else 1.0
        N=n+a+b
        for j,(p,e) in enumerate(zip(belt,due)):
            assert e>=1,('some',seed,t)
            assert base+e*y<=(N+j)*q+5*q,('due',seed,t,j)
            assert p+e*v>=1-1e-6,('pos',seed,t,p,e)
        assert base<=(N+len(belt)+l)*q+g,('here',seed,t)
for s in range(1500):run(s)
print('ok')
