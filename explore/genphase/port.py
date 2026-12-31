"""Rewrites a file about Blocks.bend as one about GenBlocks.bend: what GenBlocks restates is taken from there (G.),
items become places in the recipe's list. Prints the text; what is about sand and coal is replaced by hand afterwards.

  python3 explore/genphase/port.py model/Moves.bend [Old=New ...] > model/GenMoves.bend     Old=New: modules renamed too
"""
import re
import sys
from pathlib import Path
ROOT = Path(__file__).parent.parent.parent
gen = (ROOT / 'model/GenBlocks.bend').read_text()
NEW = set(re.findall(r'^(?:def|type) ([\w.]+)', gen, re.M))
for m in re.finditer(r'^type \w+ is Data:\n((?:  .*\n)+)', gen, re.M):
    NEW |= set(re.findall(r'^  ([A-Z]\w*)\{', m[1], re.M))


def port(text, ren=()):
    text = re.sub(r'(?<![\w.])B\.([a-zA-Z_][\w.]*)', lambda m: ('G.' if m[1] in NEW else 'B.') + m[1], text)
    text = re.sub(r'(?<![\w.])M\.Item\b', 'Nat', text)
    text = re.sub(r'(?<![\w.])M\.same_item\b', 'Nat.is_eq', text)
    text = re.sub(r'(?<![\w.])M\.(Load|push|Empty|One|Two|Three)\b', r'G.\1', text)
    text = re.sub(r'(?<![\w.])B\.Smelt\b', 'G.Smelt', text)
    # blocks with other fields; a new field gets the name of its neighbour with a letter more
    N = r'(\+?\w+)'
    text = re.sub(r'G\.Oven\{' + ', '.join([N] * 4) + r'\}', r'G.Oven{\1, \2l, \2, \3, \4}', text)
    text = re.sub(r'G\.Lifter\{' + ', '.join([N] * 3) + r'\}', r'G.Lifter{\1, \2k, \2g, \2, \3}', text)
    text = re.sub(r'(case [^\n]*)G\.Sink\{\}', r'\1G.Sink{+goal}', text)
    text = text.replace('G.Sink{}', 'G.Sink{goal}')
    text = text.replace('G.ship(item, w)', 'G.ship(Nat.is_eq(item, goal), w)')
    text = re.sub(r'G\.Smelt\{' + ', '.join([N] * 5) + r'\}', r'G.Craft{\1, \2, \4, \5}', text)
    text = re.sub(r'G\.Held\{' + ', '.join([N] * 7) + r'\}', r'G.Held{\1, \2, \3, \4, \5}', text)
    text = re.sub(r'G\.Stock\{' + ', '.join([N] * 8) + r'\}', r'G.Stock{\1, \4, \5, \6, \7, \8}', text)
    for a, b in ren:
        text = text.replace(f'import ./{a}.bend', f'import ./{b}.bend')
    return text.replace('import ./Game.bend as Game', 'import ./Game.bend as Game\nimport ./GenBlocks.bend as G')


if __name__ == '__main__':
    print(port((ROOT / sys.argv[1]).read_text(), [a.split('=') for a in sys.argv[2:]]), end='')
