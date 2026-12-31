"""Splits a Bend file into its top-level items, each with the comments above it."""
import re

HEAD = re.compile(r'^(type|def|law|import)\s+([\w.]+)')


class Item:
    def __init__(self, kind, name, notes, text):
        self.kind, self.name, self.notes, self.text = kind, name, notes, text


def chunks(source):
    out, notes, body, head = [], [], [], None

    def flush():
        nonlocal head, body
        if head:
            while body and not body[-1].strip():
                body.pop()
            out.append(Item(head[0], head[1], lead, '\n'.join(body)))
        head, body = None, []

    lead = ''
    for line in source.split('\n'):
        m = HEAD.match(line)
        if m:
            flush()
            head, body = m.groups(), [line]
            lead = '\n'.join(notes).strip('\n')
            notes = []
        elif line.startswith('#'):
            flush()
            notes.append(line)
        elif head and (line.startswith((' ', ')')) or not line.strip()):
            body.append(line)
        elif not line.strip():
            notes.append(line)
        else:
            body.append(line)
    flush()
    return out


def constructors(item):
    """Names of the constructors of a type."""
    return re.findall(r'^  (\w+)\{', item.text, re.M)
