HEAD = '''
import Base
import ./Blocks.bend as B
import ./Game.bend as Game
import ./Machine.bend as M
import ./Ports.bend as P
import ./Rate.bend as Rate

# The tick model of Blocks.bend for any recipe that only needs items and power.
# GEN.md explains how to use it.
#
# An item is its place in the recipe's list of items, which is in the order of
# the game's ids. What a block holds is a list with one number for each of them.
# A block that makes something carries its data with it (Maker), so a print can
# hold any of them. All else is as in Blocks.bend: what doesn't deal with items or
# with the blocks that make them is used from there (B.), the rest is restated in
# the same words by explore/recipe/port.py. GenSame.bend proves that with the recipe of
# silicon it is the same machine.
#
# Sources are below core/src/mindustry/ of v160.9.
'''
plan = dict(
    old='model/Blocks.bend', last='report', parts='parts/blocks.bend', alias='B', head=HEAD,
    foreign=[r'\bM\.(Item|Load|Report|Coal|Sand|Silicon)\b', r'\bP\.Inlet\b'],
    drop=set("""first3 stock_add take_sand take_coal take_silicon take3 cycle pick3 item_of silicon_only after_item""".split()),
    first="""nth0 set_at more_at less_at sum zeros0 Maker maker_size maker_cost power_of whole_of cap_of fill_of makes_of count_of
      gain_of name_of ticks_of needs_of Grain Toil Recipe kinds_of goal_of first_of grain_of recipe_items makers_of uses_of
      toils_of Load push""".split(),
    before={'oven_take': ['needed'], 'wants': ['first_taken', 'wanted_one', 'wants_if'], 'crafted': [],
            'heat': ['offload_one', 'offload', 'affords', 'paid'], 'dump': ['dump_if', 'dump_one', 'dump_all', 'moved_count'],
            'room_take': ['held_or', 'next_held', 'wrap_if', 'wrapped', 'taken_at', 'or_before', 'take_next'],
            'hand_out': ['item_if', 'held_items'], 'choose': ['seek_item'], 'act': ['full_of', 'key', 'before', 'insert', 'sort'],
            'update': ['has_room'], 'Design': ['Inlet'], 'own_tile': ['middle'], 'oven': ['oven_on'], 'is_node_spot': ['spot_if'], 'laser': ['slots', 'range2'],
            'design_of': ['recipe_of']},
    end=['aim'],
    subs=[(r'\bM\.Item\b', 'Nat'), (r'\bM\.Load\b', 'Load'), (r'\bM\.push\b', 'push'), (r'\bM\.(Empty|One|Two|Three)\b', r'\1'),
          (r'\bM\.same_item\b', 'Nat.is_eq'), (r'\bP\.Inlet\b', 'Inlet')],
)
