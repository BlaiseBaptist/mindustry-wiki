# claim: feed rounds with whole items and a credit = rounds at a varying rate, unit 1+p
import random
def fill(level,unit,num,room):  # room: how many items the belt lets in, rounds 6, cap 5
    level+=num; k=0
    for _ in range(6):
        if level>=unit and k<room: level-=unit; k+=1
    return min(level,5*unit),k
bad=0
for _ in range(20000):
    p=random.randint(0,40); n=random.randint(1,max(1,p)); 
    if n>p: continue
    w=g=0; u=1+p
    for _ in range(100):
        came=random.random()<random.choice([.05,.5,.95]); room=random.choice([0,0,1,2,3])
        w2,k=fill(w,1,int(came),room); full=w2>=5
        g2=0 if full else max(0,n+g-(u if came else 0))
        if g2>p: came=True; w2,k=fill(w,1,1,room); full=w2>=5; g2=0 if full else max(0,n+g-u)
        num=max(n,u-g) if came else n
        L,k2=fill(w*u+g,u,num,room)
        if (L,k2)!=(w2*u+g2,k) or num<n: bad+=1
        w,g=w2,g2
print("bad",bad)
