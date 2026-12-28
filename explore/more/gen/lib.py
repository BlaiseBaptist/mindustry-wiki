def rec(name,ctor,pre,fields,doc=""):
    s=doc+f"type {name} is Data:\n  {ctor}{{"+", ".join(f"{f}: {t}" for f,t in fields)+"}\n\n"
    pat=f"{ctor}{{"+", ".join(f for f,_ in fields)+"}"
    for f,t in fields: s+=f"def {pre}_{f}(x: {name}) -> {t}:\n  match x:\n    case {pat}:\n      {f}\n\n"
    return s
def both(xs):
    r=xs[-1]
    for x in reversed(xs[:-1]): r=f"M.Both({x}, {r})"
    return r
def tup(xs):
    r=xs[-1]
    for x in reversed(xs[:-1]): r=f"({x}, {r})"
    return r
def conj(name,pre,args,items,doc=""):
    """items: (short name, type). args: 'e: Env, z: Z' text with +"""
    names=[a.split(":")[0].strip().lstrip("+") for a in args.split(", +")]
    call=f"{name}({', '.join(names)})"
    s=doc+f"def {name}({args}) -> Data:\n  {both([t for _,t in items])}\n\n"
    pat=tup([f"x{i}" for i in range(len(items))])
    for i,(f,t) in enumerate(items):
        s+=f"def {pre}_{f}({args}, all: {call}) -> {t}:\n  {pat} = all\n  x{i}\n\n"
    return s
import re as _re
def topo(s):
    """Order blocks so that every def stands before its first use."""
    i=min(x for x in (s.find("\n\ndef "),s.find("\n\ntype "),s.find("\n\nlaw "),s.find("\n\n# ")) if x>=0)
    head=s[:i]+"\n\n"; body=s[i+2:]
    raw=_re.split(r"\n\n(?=\S)",body.strip("\n")); blocks=[]; pend=""
    for b in raw:
        if not _re.search(r"^(def|type|law) ",b,_re.M): pend+=b+"\n\n"; continue
        blocks.append(pend+b); pend=""
    names={}
    for n,b in enumerate(blocks):
        for m in _re.finditer(r"^(?:def|type|law) ([\w.]+)",b,_re.M): names.setdefault(m[1],n)
    out=[]; done=set(); act=set()
    def go(n):
        if n in done or n in act: return
        act.add(n)
        code="\n".join(l for l in blocks[n].split("\n") if not l.startswith("#"))
        for w in _re.findall(r"(?<![\w.])[A-Za-z_][\w.]*",code):
            if w in names and names[w]!=n: go(names[w])
        done.add(n); out.append(blocks[n])
    for n in range(len(blocks)): go(n)
    return head+"\n\n".join(out)+"\n"
