import re,sys
def cost(l):
    c=0
    b=l.split('; ')[1]
    for t in re.findall(r'\)=(\w+)(?:\(([^)]*)\))?',b):
        k,a=t; a=a.split(', ') if a else []
        c+={'Inert':0,'Junction':3,'Router':3,'Gate':6,'Sorter':4,'Unloader':55,'Plast':3}.get(k,0)
        if k=='Belt': c+=1 if a[0]=='0' else 3
        if k in('End','Link'): c+=32 if a[0]=='true' else 12
        if k=='Quarter' and a[0]=='0': c+=8
    return c
if __name__=='__main__':
    L=[]
    for f in sys.argv[2:]:
        for l in open(f):
            if l.startswith('left'): L.append((cost(l),f.split('/')[-1],l.strip()))
    L=sorted(set(L))
    for x in L[:int(sys.argv[1])]: print(x[0],x[1],x[2][:420])
