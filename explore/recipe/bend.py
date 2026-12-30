"""A small reader and printer for the part of Bend that the model's functions are written in."""
import re

TOKEN = re.compile(r'\s*(?:#[^\n]*\n\s*)*(\d+n\+\+?|\d+n|\d+|~?[A-Za-z_][\w.]*|\.&\.|\.\|\.|=>|<>|\+\+|&&|\|\||==|->|&2|&1|[-+*(){}\[\]<>,:=|&%@])')


def tokens(text):
    out, i = [], 0
    text = text.rstrip()
    while i < len(text):
        m = TOKEN.match(text, i)
        if not m:
            raise SyntaxError(text[i:i + 60])
        out.append(m[1])
        i = m.end()
    return out


class Reader:
    def __init__(self, toks):
        self.t, self.i = toks, 0

    def peek(self, k=0):
        return self.t[self.i + k] if self.i + k < len(self.t) else None

    def next(self, want=None):
        x = self.peek()
        if want and x != want:
            raise SyntaxError(f'{want} expected, {x} found near {" ".join(self.t[max(0, self.i - 8):self.i + 8])}')
        self.i += 1
        return x

    # type: a string
    def type(self):
        out = ''
        if self.peek() == '+':
            out += self.next()
        x = self.next()
        if x == '&2':
            return out + x
        if x == '(':
            inner = [self.type()]
            while self.peek() in ('&', '->'):
                op = self.next()
                inner += [op, self.type()]
            self.next(')')
            return '(' + ' '.join(inner) + ')'
        out += x
        if self.peek() == '<':
            self.next()
            args = [self.type()]
            while self.peek() == ',':
                self.next()
                args.append(self.type())
            self.next('>')
            out += '<' + ', '.join(args) + '>'
        if self.peek() == '->':
            self.next()
            out += ' -> ' + self.type()
        return out

    def expr(self):
        if re.match(r'[a-z]\w*$', self.peek() or '') and self.peek(1) == '=>':
            x = self.next()
            self.next()
            return ('lam', x, self.expr())
        left = self.and_()
        while self.peek() == '||':
            self.next()
            left = ('op', '||', left, self.and_())
        return left

    def and_(self):
        left = self.cons()
        while self.peek() == '&&':
            self.next()
            left = ('op', '&&', left, self.cons())
        return left

    def cons(self):
        left = self.sum()
        if self.peek() == '<>':
            self.next()
            return ('con', 'Con', [left, self.cons()])
        return left

    def sum(self):
        left = self.atom()
        while self.peek() in ('+', '-', '*', '.&.', '.|.'):
            op = self.next()
            left = ('op', op, left, self.atom())
        return left

    def args(self, close):
        out = []
        while self.peek() != close:
            out.append(self.arg())
            if self.peek() == ',':
                self.next()
        self.next(close)
        return out

    def arg(self):
        x = self.peek()
        if x == '&2':
            self.next()
            return ('type', '&2')
        if x == '+' or (re.match(r'(M\.|B\.|G\.|P\.|Game\.|Rate\.)?[A-Z]\w*$', x) and self.peek(1) in (',', ')', '<')):
            return ('type', self.type())
        return self.expr()

    def atom(self):
        x = self.next()
        m = re.match(r'(\d+)n\+(\+?)$', x)
        if m:
            return ('succ', int(m[1]), self.atom())
        if re.match(r'\d+n?$', x):
            return ('lit', x)
        if x == '(':
            e = self.expr()
            if self.peek() == ':':
                self.next()
                e = ('ann', e, self.type())
            elif self.peek() == ',':
                self.next()
                e = ('pair', e, self.expr())
            self.next(')')
            return e
        if x == '[':
            out = ('con', 'Nil', [])
            for e in reversed(self.args(']')):
                out = ('con', 'Con', [e, out])
            return out
        if self.peek() == '{' and re.match(r'(\w+\.)?[A-Z]\w*$', x):
            self.next()
            return ('con', x, self.args('}'))
        if self.peek() == '(':
            self.next()
            return ('call', x, self.args(')'))
        if re.match(r'~?[\w.]+$', x):
            return ('var', x)
        raise SyntaxError('atom ' + x + ' near ' + ' '.join(self.t[max(0, self.i - 8):self.i + 8]))

    # pattern: ('var', x) | ('con', C, [..]) | ('succ', n, p) | ('lit', '0n')
    def pattern(self):
        x = self.next()
        if x == '+':
            x = self.next()
        m = re.match(r'(\d+)n\+\+?$', x)
        if m:
            return ('succ', int(m[1]), self.pattern())
        if re.match(r'\d+n$', x):
            return ('lit', x)
        if self.peek() == '{':
            self.next()
            out = []
            while self.peek() != '}':
                out.append(self.pattern())
                if self.peek() == ',':
                    self.next()
            self.next('}')
            return ('con', x, out)
        return ('var', x)


def read_def(text):
    """(name, [(param, type)], result type, body)"""
    text = re.sub(r'#[^\n]*', '', text)
    toks = tokens(text[:header_end(text)])
    r = Reader(toks)
    r.next('def')
    name = r.next()
    r.next('(')
    params = []
    while r.peek() != ')':
        if r.peek() in ('+', '-'):
            r.next()
        x = r.next()
        r.next(':')
        params.append((x, r.type()))
        if r.peek() == ',':
            r.next()
    r.next(')')
    r.next('->')
    return name, params, r.type(), body(text[header_end(text) + 1:])


def header_end(text):
    """Where the colon after the result type is."""
    depth = 0
    for i, c in enumerate(text):
        if c in '({[':
            depth += 1
        elif c in ')}]':
            depth -= 1
        elif c == ':' and depth == 0 and re.match(r':[ \t]*(\n|$)', text[i:]):
            return i
    raise SyntaxError('no body: ' + text[:80])


def body(text):
    lines = [l for l in text.split('\n') if l.strip()]
    return block(lines)


def indent(l):
    return len(l) - len(l.lstrip())


def block(lines):
    """('let', x, e, body) | ('match', [vars], [([patterns], body)]) | an expression"""
    pad = indent(lines[0])
    first = lines[0].strip()
    m = re.match(r'\+?(\w+) = (.*)', first)
    if m:
        k = 1
        while k < len(lines) and indent(lines[k]) > pad:
            k += 1
        e = Reader(tokens(m[2] + ' ' + ' '.join(lines[1:k]))).expr()
        return ('let', m[1], e, block(lines[k:]))
    if first.startswith('match '):
        names = first[6:].rstrip(':').split()
        cases, k = [], 1
        while k < len(lines):
            r = Reader(tokens(lines[k].strip()[5:-1]))
            pats = [r.pattern() for _ in names]
            assert r.peek() is None, lines[k]
            j = k + 1
            while j < len(lines) and indent(lines[j]) > indent(lines[k]):
                j += 1
            cases.append((pats, block(lines[k + 1:j])))
            k = j
        return ('match', names, cases)
    r = Reader(tokens(' '.join(lines)))
    e = r.expr()
    assert r.peek() is None, ' '.join(lines)
    return e


def show(e):
    k = e[0]
    if k in ('var', 'lit', 'type', 'raw'):
        return e[1]
    if k == 'num':
        return e[1]
    if k == 'call':
        return f'{e[1]}({", ".join(map(show, e[2]))})'
    if k == 'con':
        return f'{e[1]}{{{", ".join(map(show, e[2]))}}}'
    if k == 'succ':
        return f'{e[1]}n+{show(e[2])}' if e[2][0] in ('var', 'call', 'succ') else f'{e[1]}n+({show(e[2])})'
    if k == 'op':
        return f'({show(e[2])} {e[1]} {show(e[3])})'
    if k == 'ann':
        inner = show(e[1])
        if inner.startswith('(') and e[1][0] == 'op':
            inner = inner[1:-1]
        return f'({inner} : {e[2]})'
    if k == 'pair':
        return f'({show(e[1])}, {show(e[2])})'
    if k == 'lam':
        return f'({e[1]} => {show(e[2])})'
    raise ValueError(k)


def walk(e, f):
    """e with f applied to every node, the inner ones first."""
    k = e[0]
    if k in ('call', 'con'):
        e = (k, e[1], [walk(a, f) for a in e[2]])
    elif k == 'succ':
        e = (k, e[1], walk(e[2], f))
    elif k == 'op':
        e = (k, e[1], walk(e[2], f), walk(e[3], f))
    elif k == 'ann':
        e = (k, walk(e[1], f), e[2])
    elif k == 'pair':
        e = (k, walk(e[1], f), walk(e[2], f))
    elif k == 'lam':
        e = (k, e[1], walk(e[2], f))
    elif k == 'num':        # a number that the new file computes: (k, number, args, function, law)
        e = (k, e[1], [walk(x, f) for x in e[2]], e[3], e[4])
    return f(e)
