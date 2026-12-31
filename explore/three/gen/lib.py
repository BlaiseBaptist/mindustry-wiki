import sys; sys.path.insert(0,'.')
from stock import L
def rec(t,pre,fs):
    o=f"type {t} is Data:\n  {t}{{"+', '.join(f"{n}: {ty}" for n,ty in fs)+"}\n\n"
    names=', '.join(n for n,_ in fs)
    for n,ty in fs: o+=f"def {pre}{n}(x: {t}) -> {ty}:\n  match x:\n    case {t}{{{names}}}:\n      {n}\n\n"
    return o
def nest(ts,w="M.Both"):
    r=ts[-1]
    for t in reversed(ts[:-1]): r=f"{w}({t}, {r})"
    return r
def tup(ts):
    r=ts[-1]
    for t in reversed(ts[:-1]): r=f"({t}, {r})"
    return r
def bundle(name,params,args,fs,doc=''):
    o=doc+f"def {name}({params}) -> Data:\n  {nest([ty for _,ty in fs])}\n\n"
    low=name.lower()
    pat=tup([f"x{i}" for i in range(len(fs))])
    for i,(n,ty) in enumerate(fs):
        o+=f"def {low}_{n}({params}, all: {name}({args})) -> {ty}:\n  {pat} = all\n  x{i}\n\n"
    return o
def sigma(vs,body):
    for n,t in reversed(vs): body=f"Sigma<&2, &2, {t}, +{n} => {body}>"
    return body
