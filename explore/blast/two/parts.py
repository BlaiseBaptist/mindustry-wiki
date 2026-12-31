"""Shared by the writers in this folder: puts a proof text together. fill does the arithmetic, order sorts the
definitions, and a name that another file defines gets that file's alias."""
import os, re, sys
HERE=os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0,HERE)
ROOT=os.environ.get('ROOT') or os.path.abspath(os.path.join(HERE,'..','..','..'))
from macro import fill
from order import order
M=lambda f: os.path.join(ROOT,'model',f+'.bend')
def names(t):
    r=set(re.findall(r'^(?:def|type|law) ([\w.]+)',t,re.M))
    for b in re.findall(r'^type [^\n]*\n((?:  [^\n]*\n)+)',t,re.M): r|=set(re.findall(r'^  (\w+)\{',b,re.M))
    return r
def over(m):
    b=m.group(1)
    if re.search(r'\bOV\b',b) and 'OV:' not in b: b=b.replace(';;',';; OV: ov ;;',1)
    return '@lin{'+b+'}@'
def write(name,note,files,text,extra=()):
    """files: (alias, file), the nearest first; extra: more imports, (alias, file)."""
    text=order(fill(re.sub(r'@lin\{((?:(?!@lin\{).)*?)\}@',over,text,flags=re.S))); own=names(text); where={}
    for a,f in reversed(files):
        for n in names(open(M(f)).read()): where[n]=a
    def q(m):
        n=m.group(0)
        return n if n in own or n not in where else where[n]+'.'+n
    lines=[]
    for l in text.split('\n'):
        if not l.lstrip().startswith('#'): l=re.sub(r'(?<![\w.])[A-Za-z_]\w*(?:\.[a-z]\w*)*(?=[({])|(?<=~)[a-z]\w*(?![\w.(])|(?<![\w.])(?:'+'|'.join(sorted(TYPES))+r')(?![\w.({])',q,l)
        lines.append(l)
    text='\n'.join(lines)
    im=[('A','Arith'),('B','Blocks'),('G','GenBlocks'),('M','Machine'),('T','Timing'),('R','Rate')]+list(files)+list(extra)
    im=[(a,f) for a,f in im if re.search(r'(?<![\w.])'+a+r'\.',text)]
    open(M(name),'w').write('import Base\n'+''.join(f'import {f if f.startswith("..") else "./"+f}.bend as {a}\n' for a,f in im)+'\n'+note.strip()+'\n'+re.sub(r'\n{3,}','\n\n',text).rstrip()+'\n')
    print(name,text.count('\n'),'lines')
TYPES={'Pot','Kl','Bl','Kv','Gear','Pos','Sk','Fd','Out','Sold','Ov','St','Tk','U','Z','Run','Env','Hit'}
