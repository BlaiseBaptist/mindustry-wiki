HEAD = '''
import Base
import ./Blocks.bend as B
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./GenRecipes.bend as Rs
import ./Machine.bend as M
import ./Ports.bend as P
import ./Rate.bend as Rate

# With the recipe of silicon the machine of GenBlocks.bend is that of
# Blocks.bend, state for state: same_step at the end. e_X turns an old value of
# type X into a new one, and same_f says that the new f does on such values what
# the old one does. Written by explore/recipe/same.py; the laws that need more
# than following the old function's cases are from explore/recipe/parts/same_blocks.bend.
'''
K = 'Rs.silicon_smelter()'
R = 'Rs.silicon()'
Q = 'G.Grain{30n, 10n, 3n}'
plan = dict(
    head=HEAD, old='model/Blocks.bend', new='model/GenBlocks.bend', alias_old='B', alias_new='G', last='step',
    parts='parts/same_blocks.bend',
    imports_types={'Game': 'model/Game.bend', 'M': 'model/Machine.bend', 'P': 'model/Ports.bend', 'Rate': 'model/Rate.bend', 'B': 'model/Blocks.bend'},
    types={'M.Item': 'Nat', 'M.Load': 'G.Load', 'P.Inlet': 'G.Inlet'},
    also_changed={
        'M.same_item': 'def f(i: M.Item, j: M.Item) -> Bool:',
        'M.push': 'def f(load: M.Load, item: M.Item, y: U32) -> Maybe<&2, M.Load>:',
    },
    cons={
        'M.Sand': '0n', 'M.Coal': '1n', 'M.Silicon': '2n',
        'B.Smelter': f'G.Factory{{{K}}}',
        'B.Oven': 'G.Oven{powered, True{}, gain, full, near}',
        'B.Lifter': f'G.Lifter{{item, 3n, {Q}, unit, full}}',
        'B.Sink': 'G.Sink{2n}',
        'B.Smelt': f'G.Craft{{{K}, [sand, coal, made], progress, turn}}',
        'B.Held': 'G.Held{item, from, gate, age, [sand, coal, silicon]}',
        'B.Stock': 'G.Stock{[sand, coal, silicon], take, turn, buffer, count, had}',
        'B.Offer': 'G.Offer{G.item_if(sand, 0n, G.item_if(coal, 1n, G.item_if(silicon, 2n, []))), open, skip}',
        'B.Taken': 'G.Taken{item, [sand, coal, silicon], take}',
        'B.Plant': 'G.Plant{parts, feeds, 0n}',
        'B.After': 'G.After{state, M.silicon_in(report)}',
        'B.Pour': 'G.Pour{levels, work}',
        'B.Job': f'G.Job{{{R}, design, timing, luck}}',
    },
    adapt={
        'M.same_item': 'Nat.is_eq(i, j)', 'M.push': 'G.push(load, item, y)',
        'B.stock_add': 'G.Stock{G.more_at([sand, coal, silicon], item), take, turn, buffer, count, had}',
        'B.oven_take': f'G.oven_take({K}, [sand, coal, made], progress, turn, item)',
        'B.hub_take': 'G.hub_take(held, f, item, [sand, coal, silicon])',
        'B.span_take': 'G.span_take(to, [sand, coal, silicon], take, turn, buffer, count, had, dir, f, item)',
        'B.ship': 'G.ship(Nat.is_eq(item, 2n), w)',
        'B.crafted': f'G.crafted(out, {K}, [sand, coal, made], progress, turn, w)',
        'B.heat': f'G.heat(unfinished, {K}, [2n+sand, 1n+coal, made], progress, full, turn, parts, t, me, near, w)',
        'B.cook': f'G.cook(ready && G.affords([sand, coal, made], [2n, 1n, 0n]), {K}, [sand, coal, made], progress, turn, gain, full, parts, t, me, near, w)',
        'B.dumped': f'G.dumped(out, {K}, [sand, coal, 1n+made], progress, turn, w)',
        'B.cycle': 'G.nth0([sand, coal, silicon], item)',
        'B.pick3': 'G.nth0([sand, coal, silicon], item)',
        'B.emptied': 'G.emptied(item, k, [sand, coal, silicon])',
        'B.hub_send': 'G.hub_send(go, parts, t, me, item, from, gate, age, [sand, coal, silicon], k, to, dir, w)',
        'B.hub_go': 'G.hub_go(got, parts, t, me, item, from, gate, age, [sand, coal, silicon], w)',
        'B.hub': 'G.hub(held, from, gate, age, [sand, coal, silicon], parts, t, me, near, w)',
        'B.take_sand': 'G.take_next(0n, [sand, coal, silicon])',
        'B.take_coal': 'G.take_next(1n, [sand, coal, silicon])',
        'B.take_silicon': 'G.take_next(2n, [sand, coal, silicon])',
        'B.take3': 'G.take_next(take, [sand, coal, silicon])',
        'B.room_take': 'G.room_take(room, take, [sand, coal, silicon])',
        'B.bridge_done': 'G.bridge_done(ps, [sand, coal, silicon], take, turn)',
        'B.phase_back': 'G.phase_back(got, i, [sand, coal, silicon], take, turn, count, w)',
        'B.phase_go': 'G.phase_go(now, count, take, [sand, coal, silicon], turn, parts, t, me, to, dir, w)',
        'B.stock_less': 'G.stock_less(item, [sand, coal, silicon], take, turn, buffer, count)',
        'B.out_go': 'G.out_go(s, [sand, coal, silicon], take, turn, buffer, count, w)',
        'B.hand_out': 'G.hand_out([sand, coal, silicon], take, turn, buffer, count, parts, t, me, open, near, w)',
        'B.span': 'G.span(to, phase, powered, open, near, [sand, coal, silicon], take, turn, buffer, count, had, parts, t, me, w)',
        'B.load_of': f'G.load_of({Q}, c, item)',
        'B.stats': f'G.stats(ps, parts, cells, me, item, {Q})',
        'B.try': f'G.try(ps, parts, cells, me, item, {Q})',
        'B.after_item': 'G.wrapped(i, 3n)',
        'B.choose': f'G.choose(set, last, 3n, ps, parts, cells, me, {Q})',
        'B.key': 'G.key(30n, load, gives, takes)',
        'B.before': 'G.before(30n, a, b)',
        'B.insert': 'G.insert(30n, x, sorted)',
        'B.sort': 'G.sort(30n, ss, acc)',
        'B.act': f'G.act(c, {Q}, now, full, last, ps, parts, t, me, w)',
        'B.lifting': f'G.lifting(few, wait, set, 3n, {Q}, timer, now, full, last, ps, parts, t, me, w)',
        'B.lifter': f'G.lifter(set, 3n, {Q}, unit, full, timer, last, ps, parts, t, me, w)',
        'B.absorb': 'G.absorb(f, acc)',
        'B.finish': 'G.finish(fault, cells, order, levels, clock, sold)',
        'B.oven': f'G.oven(t, {K}, on, ws)',
        'B.lifter_part': f'G.lifter_part(t, item, {R})',
        'B.part_of': f'G.part_of(b, rot, item, t, {R}, timing, places, i, on, ws)',
        'B.parts': f'G.parts(ps, k, {R}, places, timing, on, orders)',
        'B.fresh': f'G.fresh(b, rot, {R}, ws, used)',
        'B.cells': f'G.cells(ps, k, {R}, places, orders, used)',
        'B.plant_of': f'G.plant_of({R}, s, timing, luck)',
        'B.start': f'G.start({R}, s, luck, fault)',
        'B.silicon_only': 'G.only(2n, None{})',
    },
    skip='first3 report found or_try tray_done poured hit'.split(), full=(), first=['same_same_item', 'same_push'],
    needs={'wants_ok': ['B.Offer'], 'same_same_item': ['M.Item'], 'same_push': ['M.Load', 'Maybe<&2, M.Load>'], 'found_at': ['Maybe<&2, B.Found>', 'Maybe<&2, M.Item>'],
           'chosen3': ['Maybe<&2, B.Chosen>'], 'hit_at': ['Maybe<&2, B.Spot>', 'B.Tile'], 'poured_at': ['Maybe<&2, B.Sent>'],
           'tray_done_at': ['B.Moved', 'B.Work', 'List<B.Part>', 'Maybe<&2, M.Item>']},
    open={'init': 'j'},
    numbers={'laser': [('144n', ['nb'], 'G.range2', 'range_is')], 'relink': [('10n', ['block_of(q)'], 'G.slots', 'slots_is'), ('10n', ['block_of(pa)'], 'G.slots', 'slots_is')],
             'lit_first': [('10n', ['block_of(t)'], 'G.slots', 'slots_is')]},
    before={'laser': ['range_is', 'slots_is'], 'heat': ['sub_none', 'le_any'], 'wants': ['takes_same', 'or_item', 'first3_is', 'first_at', 'offer_step', 'wants_ok'], 'seek': ['found_at'], 'choose': ['chosen3', 'try3'], 'insert': ['ins_ext'], 'pour_out': ['tray_done_at', 'poured_at'], 'find': ['hit_at']},
)
