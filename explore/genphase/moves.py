"""python3 explore/genphase/moves.py: writes model/GenMoves.bend and model/GenLuck.bend from model/Moves.bend and model/Luck.bend."""
from port import ROOT, port
ONE = '''# An item offered alone.
def one_first(a: Bool, +item: Nat) -> {G.first_taken(a, item, u => None{}) == if_so(a, item) : Maybe<&2, Nat>}:
  match a:
    case True{}:
      {==}
    case False{}:
      {==}

def wants_is(+item: Nat, way: B.Way, +parts: +List<G.Part>, +cells: +List<G.Cell>, +f: B.From) ->
    {G.wants(parts, cells, f, G.only(item, None{}), way) == if_so(would(parts, cells, f, item, way), item) : Maybe<&2, Nat>}:
  match way:
    case B.Way{+to, Game.East{}}:
      one_first(would(parts, cells, f, item, B.Way{to, Game.East{}}), item)
    case B.Way{+to, Game.North{}}:
      one_first(would(parts, cells, f, item, B.Way{to, Game.North{}}), item)
    case B.Way{+to, Game.West{}}:
      one_first(would(parts, cells, f, item, B.Way{to, Game.West{}}), item)
    case B.Way{+to, Game.South{}}:
      one_first(would(parts, cells, f, item, B.Way{to, Game.South{}}), item)

'''
s = port((ROOT / 'model/Moves.bend').read_text())
s = s[:s.index('def sand_first')] + ONE + s[s.index('def Near('):]
s = s.replace('# Blocks.step', '# GenBlocks.step').replace('Blocks.accepts', 'GenBlocks.accepts')
s = s.replace("# What one block's update", "# Moves.bend for any recipe, written from it by explore/genphase/moves.py.\n#\n# What one block's update")
(ROOT / 'model/GenMoves.bend').write_text(s)
(ROOT / 'model/GenLuck.bend').write_text(port((ROOT / 'model/Luck.bend').read_text(), [('Moves', 'GenMoves')]))
