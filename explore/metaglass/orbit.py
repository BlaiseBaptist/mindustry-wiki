# The exact progress of a maker in the model (and the game's float): how many full steps a craft takes, over its cycle.
import struct
f=lambda x: struct.unpack('f',struct.pack('f',x))[0]
for name,t in [('silicon',40),('graphite',90),('kiln',30),('pyratite/blast',80),('pulverizer',40),('weaver',120),('surge',75),('crucible',90)]:
    g=f(1/t); p=0.0; seen={}; n=0; L=[]
    while p not in seen and n<3000000:
        seen[p]=n; k=0
        while True:
            p=f(p+g); k+=1
            if p>=1: p=f(p%1.0); break
        L.append(k); n+=1
    if p in seen:
        c=L[seen[p]:]; print(name,t,'cycle',len(c),'crafts, mean ticks minus',t,'=',sum(c)/len(c)-t, {x:c.count(x) for x in set(c)})
    else: print(name,t,'no cycle in',n,'mean minus',sum(L)/n-t,{x:L.count(x) for x in set(L)})
