import arc.math.geom.Geometry;
import arc.struct.Seq;
import arc.util.Time;
import mindustry.*;
import mindustry.content.*;
import mindustry.game.*;
import mindustry.gen.*;
import mindustry.type.*;
import mindustry.world.*;
import mindustry.world.blocks.units.*;
import mindustry.world.blocks.units.UnitBlock.UnitBuild;
import mindustry.world.consumers.*;
import java.util.*;

/** Compares the rules of model/UNITS.md with the game, tick by tick: a unit factory with up to four reconstructors behind it,
 *  fed at random, with the exit walled up and the unit limit lowered at random. MAIN=UnitRules sh explore/units/lab.sh */
public class UnitRules extends UnitLab {
    public static void main(String[] a) { UnitLab.args = a; start(new UnitRules()); }

    /** One machine by the rules. Whole numbers only. */
    static class Rule {
        final boolean factory; final int time, move; final int[] need, room, held;
        int progress, step;          // step: ticks the payload has moved
        int payload;                 // 0 none, 1 comes in, 2 made: goes out
        boolean saw;                 // a reconstructor looks at last tick's payload
        Rule next;
        Rule(boolean factory, int time, int move, int[] need, int[] room) { this.room = room; this.factory = factory; this.time = time; this.move = move; this.need = need; held = new int[need.length]; }
        boolean takes(int i) { return held[i] < room[i]; }
        boolean stocked() { for (int i = 0; i < need.length; i++) if (held[i] < need[i]) return false; return true; }
        /** outside: the finished unit may leave the last machine. Returns whether one left the row. */
        boolean tick(boolean outside, int[] into) {
            boolean waited = step == move;
            boolean work = stocked() && (factory ? payload == 0 : saw);
            boolean left = false;
            if (factory && work) progress++;
            if (!factory) saw = payload == 1;
            if (payload == 2) {
                step = Math.min(step + 1, move);
                turned = Math.min(turned + 1, turn);
                if (step == move && turned == turn) {
                    if (next == null) { if (outside) { payload = 0; left = true; } }
                    else if (next.payload == 0) { next.payload = 1; next.step = 0; next.path = into[waited ? 1 : 0]; payload = 0; }
                }
            } else if (payload == 1) {
                step = Math.min(step + 1, path);
                if (step == path) {
                    if (work) progress++;
                    if (progress >= time) { progress = 0; payload = 2; step = 0; use(); }
                }
            }
            if (factory) {
                if (payload != 0) progress = 0;
                else if (progress >= time) { progress = 0; payload = 2; step = 0; use(); }
            }
            return left;
        }
        int turn, turned;            // ticks before the first unit has turned far enough to leave; the building keeps its angle afterwards
        int path;                    // ticks a unit needs to the middle
        void use() { for (int i = 0; i < need.length; i++) held[i] -= need[i]; }
    }

    static int ticks(double way) { return (int)Math.ceil(way / 0.7 - 1e-6); }
    /** Ticks from the edge of a machine to the middle of the next: for a unit that goes on at once, and for one that had to wait.
     *  The game hands over the place that the unit had a tick earlier, so without a wait the way is a little longer. */
    static int[] way(int x, int y, int nx, int ny, int size, int r) {
        var out = new int[2];
        for (int late = 0; late < 2; late++) {
            var v = new arc.math.geom.Vec2(); var d = new arc.math.geom.Vec2().trns(r * 90, size * 4f); var old = new arc.math.geom.Vec2();
            while (!v.within(d, 0.001f)) { old.set(v); v.approach(d, 0.7f); }
            if (late == 0) v.set(old);
            v.set(x * 8f + v.x, y * 8f + v.y).sub(nx * 8f, ny * 8f);
            while (!v.isZero(0.01f)) { v.approach(arc.math.geom.Vec2.ZERO, 0.7f); out[late]++; }
        }
        ways.merge(blockAt + " " + out[0] + "/" + out[1], 1, Integer::sum);
        return out;
    }
    static int blockAt; static final TreeMap<String, Integer> ways = new TreeMap<>();
    static Block up(int i) { return new Block[]{Blocks.additiveReconstructor, Blocks.multiplicativeReconstructor, Blocks.exponentialReconstructor, Blocks.tetrativeReconstructor}[i]; }
    /** Twice the largest amount that any plan of the block takes of the item, whatever plan is set. */
    static int[] room(Block b, ItemStack[] need) {
        return Arrays.stream(need).mapToInt(s -> b instanceof UnitFactory f ? 2 * most(f, s.item) : 2 * s.amount).toArray();
    }
    static int most(UnitFactory f, Item it) { int m = 0; for (var p : f.plans) m = Math.max(m, of(p.requirements, it)); return m; }
    static int of(ItemStack[] list, Item it) { for (var s : list) if (s.item == it) return s.amount; return 0; }
    static int cycles, compared, left;

    static void row(Block first, int plan, int tiers, int rot, int shift, int turn, long seed, int length) {
        world();
        var rnd = new Random(seed);
        Team team = Team.sharded;
        Vars.state.rules.unitCap = 1000;
        int cx = 40, cy = 40, r = rot;
        if (first.floating) for (Tile t : Vars.world.tiles) t.setFloor((mindustry.world.blocks.environment.Floor)Blocks.water);
        var blocks = new ArrayList<Block>(); blocks.add(first); for (int i = 1; i < tiers; i++) blocks.add(up(i - 1));
        var builds = new ArrayList<Building>(); var rules = new ArrayList<Rule>(); var items = new ArrayList<ItemStack[]>(); var into = new ArrayList<int[]>();
        for (int i = 0; i < tiers; i++) {
            Block b = blocks.get(i);
            Vars.world.tile(cx, cy).setBlock(b, team, r);
            builds.add(Vars.world.tile(cx, cy).build);
            ItemStack[] need; float time;
            if (i == 0) { var p = ((UnitFactory)b).plans.get(plan); need = p.requirements; time = p.time; builds.get(0).configureAny(plan); }
            else { ConsumeItems c = b.findConsumer(x -> x instanceof ConsumeItems); need = c.items; time = ((Reconstructor)b).constructTime; }
            items.add(need);
            rules.add(new Rule(i == 0, (int)time, ticks(b.size * 4), Arrays.stream(need).mapToInt(s -> s.amount).toArray(), room(b, need)));
            if (i > 0) rules.get(i - 1).next = rules.get(i);
            if (i + 1 < tiers) {
                int s = i == 0 ? shift : 0, d = (b.size + blocks.get(i + 1).size) / 2;
                int nx = cx + Geometry.d4x(r) * d + Math.abs(Geometry.d4y(r)) * s, ny = cy + Geometry.d4y(r) * d + Math.abs(Geometry.d4x(r)) * s;
                blockAt = blocks.get(i + 1).size; into.add(way(cx, cy, nx, ny, b.size, r));
                cx = nx; cy = ny;
                if (i == 0) r = (r + turn) % 4;
            } else into.add(null);
        }
        // The first unit starts facing east. A walking or swimming one can't leave to the west until the tile a unit ahead of it is free.
        if (tiers == 1 && rot == 2 && !((UnitFactory)first).plans.get(plan).unit.flying) rules.get(0).turn = 32;
        Building end = builds.get(tiers - 1);
        Tile front = Vars.world.tile(end.tile.x + Geometry.d4x(end.rotation) * (end.block.size / 2 + 1), end.tile.y + Geometry.d4y(end.rotation) * (end.block.size / 2 + 1));
        // Power for all: sources touch nothing, stand away from the exit and link to each machine.
        for (var b : builds) {
            Tile t = null;
            for (int d = b.block.size / 2 + 2; t == null; d++) for (int k = 0; k < 4 && t == null; k++) {
                Tile q = Vars.world.tile(b.tile.x + (k % 2 == 0 ? d : -d), b.tile.y + (k < 2 ? d : -d));
                if (q.block() == Blocks.air && Math.abs(q.x - front.x) + Math.abs(q.y - front.y) > 2) t = q;
            }
            t.setBlock(Blocks.powerSource, team, 0); t.build.configureAny(b.pos());
        }
        boolean open = true; double[] chance = new double[8]; Arrays.fill(chance, 0.05);
        // Settle the power first; nothing has items yet.
        for (int i = 0; i < 3; i++) { Time.delta = 1f; Groups.powerGraph.each(g -> g.update()); }
        var done = new Seq<Unit>();
        for (int i = 0; i < length; i++) {
            Time.delta = 1f; Time.time += 1f; Vars.state.tick += 1;
            if (rnd.nextInt(1500) == 0) {
                open = !open;
                if (open) { front.setBlock(Blocks.air); Vars.state.rules.unitCap = 1000; }
                else if (rnd.nextBoolean()) front.setBlock(Blocks.copperWall, team, 0);
                else Vars.state.rules.unitCap = 0;
            }
            if (rnd.nextInt(400) == 0) for (int k = 0; k < 8; k++) chance[k] = new double[]{0, 0.02, 0.3, 1}[rnd.nextInt(4)];
            for (int m = 0; m < tiers; m++) {
                var b = builds.get(m); var R = rules.get(m);
                for (int k = 0; k < items.get(m).length; k++) for (int n = 0; n < (m > 1 ? 20 : 1); n++) {
                    Item it = items.get(m)[k].item;
                    boolean g = b.acceptItem(b, it);
                    if (g != R.takes(k)) throw new IllegalStateException("tick " + i + ": takes " + it.name + " differs at " + b.block.name);
                    if (g && rnd.nextDouble() < chance[k]) { b.handleItem(b, it); R.held[k]++; }
                }
                if (b.liquids != null && b.block.hasLiquids) b.liquids.set(Liquids.cryofluid, b.block.liquidCapacity);
                // Skip most of the long waits, in both.
                if (R.time > 3000 && R.progress > 100 && R.progress < R.time - 100 && R.payload == (R.factory ? 0 : 1)) { ((UnitBuild)b).progress += R.time - 100 - R.progress; R.progress = R.time - 100; }
            }
            Groups.update(); Groups.powerGraph.each(g -> g.update());
            int out = Groups.unit.size();
            for (var u : Groups.unit) done.add(u);
            done.each(Unit::remove); done.clear();
            boolean gone = false;
            for (int m = 0; m < tiers; m++) gone |= rules.get(m).tick(open, into.get(m));
            if (gone) left++;
            if ((out == 1) != gone) throw new IllegalStateException("tick " + i + ": exit differs, game " + out + " rules " + gone);
            for (int m = 0; m < tiers; m++) {
                var b = (UnitBuild)builds.get(m); var R = rules.get(m); String where = "tick " + i + " " + b.block.name + ": ";
                if (Math.abs(b.progress - R.progress) > 0) throw new IllegalStateException(where + "progress " + b.progress + " rules " + R.progress);
                if ((b.payload != null) != (R.payload != 0)) throw new IllegalStateException(where + "payload " + b.payload + " rules " + R.payload);
                for (int k = 0; k < R.need.length; k++) if (b.items.get(items.get(m)[k].item) != R.held[k]) throw new IllegalStateException(where + items.get(m)[k].item.name + " " + b.items.get(items.get(m)[k].item) + " rules " + R.held[k]);
                compared++;
            }
        }
    }

    public void init() {
        try {
            load();
            int bad = 0, runs = 0; long seed = Long.getLong("seed", 1);
            for (int tiers = 1; tiers <= Integer.getInteger("tiers", 5); tiers++) for (Block f : new Block[]{Blocks.groundFactory, Blocks.airFactory, Blocks.navalFactory}) for (int p = 0; p < ((UnitFactory)f).plans.size; p++)
                for (int rot = 0; rot < 4; rot++) for (int shift = tiers == 2 ? -1 : 0; shift <= (tiers == 2 ? 1 : 0); shift++) for (int turn = 0; turn < 4; turn++) {
                    if (turn == 2 || tiers != 2 && turn > 0) continue;
                    String name = ((UnitFactory)f).plans.get(p).unit.name + " tier " + tiers + " rot " + rot + " shift " + shift + " turn " + turn;
                    runs++;
                    try { row(f, p, tiers, rot, shift, turn, seed++, Integer.getInteger("ticks", 40000)); } catch (IllegalStateException e) { bad++; System.out.println("DIFFERS " + name + ": " + e.getMessage()); }
                }
            System.out.println(runs + " rows, " + bad + " differ; " + compared + " machine ticks compared, " + left + " units left; size and ticks in: " + ways);
            System.exit(0);
        } catch (Throwable t) { t.printStackTrace(); System.exit(1); }
    }
}
