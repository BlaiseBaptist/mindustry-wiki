import arc.*;
import arc.backend.headless.*;
import arc.math.geom.*;
import arc.struct.*;
import arc.util.*;
import mindustry.*;
import mindustry.content.*;
import mindustry.core.*;
import mindustry.game.*;
import mindustry.gen.*;
import mindustry.type.*;
import mindustry.ui.*;
import mindustry.world.*;
import mindustry.world.blocks.distribution.*;
import mindustry.world.blocks.distribution.Conveyor.ConveyorBuild;
import mindustry.world.blocks.production.GenericCrafter.GenericCrafterBuild;
import mindustry.world.blocks.sandbox.ItemVoid;
import mindustry.world.blocks.storage.Unloader;
import mindustry.world.modules.ItemModule;
import java.lang.reflect.Field;
import java.util.*;

/** Runs the cases that `press cases` and `press fuzz` write in the real game, and compares the whole
 *  state after every tick: every item and its position, every buffer, timer and turn, and the
 *  update order. args: cases-file... Prints one line a case; on a difference also the game's state
 *  then and one tick before, for `press show`. See run.sh.
 *  A case says whether power updates before the buildings, as in the running game, or after them, as
 *  in Sim.java, and what the clock and the unloaders' counters start with. */
public class Compare implements ApplicationListener {
    static final int O = 45;
    static String[] args;
    static Compare now;
    static ItemVoid counter;

    final List<Building> builds = new ArrayList<>();
    final List<String[]> specs = new ArrayList<>();
    final List<String[]> feeds = new ArrayList<>();
    final List<String> near = new ArrayList<>();
    final List<Integer> grid = new ArrayList<>();
    final Map<Building, Integer> index = new IdentityHashMap<>();
    final Map<Building, int[]> sunk = new IdentityHashMap<>();
    String name, hashes;
    int ticks, every;
    boolean exactFeed, powerFirst, uneven;
    long clock, seed;
    final Map<Integer, String[]> used = new HashMap<>();

    public static void main(String[] a) {
        args = a;
        Vars.platform = new Platform(){};
        Vars.net = new mindustry.net.Net(Vars.platform.getNet());
        Log.level = Log.LogLevel.err;
        new HeadlessApplication(new Compare(), t -> { t.printStackTrace(); System.exit(1); });
    }

    public void init() {
        try {
            Core.settings.setDataDirectory(Core.files.absolute(System.getProperty("java.io.tmpdir") + "/press-config-" + ProcessHandle.current().pid()));
            Vars.loadLocales = false; Vars.headless = true; Vars.loadSettings(); Vars.init();
            Core.bundle = I18NBundle.createEmptyBundle();
            UI.loadColors(); Fonts.loadContentIconsHeadless(); Vars.content.createBaseContent(); Vars.content.createModContent(); Vars.content.init();
            counter = new ItemVoid("press-counter") {{
                buildType = () -> new ItemVoidBuild() {
                    @Override public void handleItem(Building source, Item it) { now.sunk.computeIfAbsent(this, k -> new int[4])[Compare.id(it)]++; }
                };
            }};
            counter.init();
            int same = 0, differ = 0;
            long total = 0;
            for (String file : args) for (String line : java.nio.file.Files.readAllLines(java.nio.file.Path.of(file))) {
                String[] f = line.split("\t", -1);
                switch (f[0]) {
                    case "CASE" -> {
                        now = new Compare();
                        now.name = f[1]; now.ticks = Integer.parseInt(f[2]); now.every = Integer.parseInt(f[3]); now.exactFeed = f[4].equals("exact");
                        now.uneven = f[4].startsWith("uneven:"); if (now.uneven) now.seed = Long.parseUnsignedLong(f[4].substring(7));
                        now.clock = Long.parseLong(f[5]); now.powerFirst = f[6].equals("first");
                    }
                    case "B" -> now.specs.add(f);
                    case "N" -> now.near.add(f[1]);
                    case "U" -> now.used.put(Integer.parseInt(f[1]), f[2].split(","));
                    case "G" -> now.grid.add(Integer.parseInt(f[1]));
                    case "F" -> now.feeds.add(f);
                    case "H" -> {
                        now.hashes = f[1];
                        total += now.ticks;
                        if (now.run()) same++; else differ++;
                    }
                }
            }
            System.out.println("TOTAL " + same + " cases match on every tick, " + differ + " differ, " + total + " ticks");
            System.exit(differ == 0 ? 0 : 1);
        } catch (Throwable t) { t.printStackTrace(); System.exit(1); }
    }

    static Point2 point(String s) {
        int c = s.indexOf(':');
        return new Point2(Integer.parseInt(s.substring(0, c)), Integer.parseInt(s.substring(c + 1)));
    }

    /** The first number of splitmix64 from this seed, below n: Rng in src/lib.rs. */
    static int below(long seed, int n) {
        long z = seed + 0x9E3779B97F4A7C15L;
        z = (z ^ (z >>> 30)) * 0xBF58476D1CE4E5B9L;
        z = (z ^ (z >>> 27)) * 0x94D049BB133111EBL;
        return (int)Long.remainderUnsigned(z ^ (z >>> 31), n);
    }

    boolean run() throws Exception {
        Groups.clear();
        Vars.state.teams = new Teams();
        Groups.bullet.clear();
        Time.clear(); Time.setInternalTime(clock); Time.delta = 1f; Vars.state.tick = 0;
        Vars.world.loadGenerator(160, 160, tiles -> tiles.each((x, y) -> tiles.set(x, y, new Tile(x, y, Blocks.stone, Blocks.air, Blocks.air))));
        Vars.state.rules = new Rules();
        Vars.state.rules.waves = false;
        Vars.state.set(GameState.State.playing);
        Team team = Team.sharded;
        for (String[] f : specs) {
            Block block = f[1].equals("item-void") ? counter : Vars.content.block(f[1]);
            int o = (block.size - 1) / 2;
            Tile t = Vars.world.tile(O + Integer.parseInt(f[2]) + o, O + Integer.parseInt(f[3]) + o);
            t.setBlock(block, team, Integer.parseInt(f[4]));
            index.put(t.build, builds.size());
            builds.add(t.build);
        }
        for (int i = 0; i < specs.size(); i++) {
            String[] f = specs.get(i);
            Building b = builds.get(i);
            if (!f[5].equals("-")) b.configureAny(Vars.content.item(f[5]));
            else if (!f[6].equals("-")) {
                Point2 p = point(f[6]);
                b.configureAny(new Point2(p.x - Integer.parseInt(f[2]), p.y - Integer.parseInt(f[3])));
            } else if (f[7].equals("none")) b.configureAny(new Point2[0]);
            else if (!f[7].equals("-")) {
                var links = new ArrayList<Point2>();
                for (String s : f[7].split(";")) links.add(point(s).sub(Integer.parseInt(f[2]), Integer.parseInt(f[3])));
                b.configureAny(links.toArray(new Point2[0]));
            }
        }
        // The grid joins without a block that could touch the print.
        Tile far = Vars.world.tile(3, 3);
        far.setBlock(Blocks.powerSource, team, 0);
        for (int g : grid) {
            Building b = builds.get(g);
            if (b.block == Blocks.powerNode && b.power.links.size >= 10) continue;
            b.power.graph.addGraph(far.build.power.graph);
        }
        for (int i = 0; i < builds.size(); i++) {
            Building b = builds.get(i);
            var want = new ArrayList<Building>();
            for (String s : near.get(i).split(",")) if (!s.isEmpty()) want.add(builds.get(Integer.parseInt(s)));
            if (want.size() != b.proximity.size || !want.containsAll(b.proximity.list())) {
                System.out.println("DIFFER " + name + " neighbors of " + i);
                return false;
            }
            b.proximity.clear();
            for (Building o : want) b.proximity.add(o);
            if (b instanceof Unloader.UnloaderBuild u) {
                b.onProximityUpdate();
                String[] start = used.get(i);
                for (int k = 0; k < u.possibleBlocks.size; k++) set(u.possibleBlocks.get(k), start == null ? 0 : Integer.parseInt(start[k]));
            }
        }
        int n = feeds.size();
        Building[] entry = new Building[n], back = new Building[n];
        Item[] item = new Item[n];
        float[] acc = new float[n], want = new float[n];
        int[] level = new int[n];
        long[] exact = new long[n], micro = new long[n];
        final long whole = 60_000_000;
        for (int i = 0; i < n; i++) {
            String[] f = feeds.get(i);
            entry[i] = builds.get(Integer.parseInt(f[1])); back[i] = builds.get(Integer.parseInt(f[2]));
            item[i] = Vars.content.item(f[3]);
            double rate = Double.parseDouble(f[4]);
            want[i] = (float)rate * 1f / 60f; micro[i] = Math.round(rate * 1e6);
        }
        var out = new IntSeq();
        var ends = new IntSeq();
        String before = "";
        int h = 0x811c9dc5;
        for (int t = 1, k = 0; t <= ticks; t++) {
            Time.update(); Vars.state.tick += 1;
            if (Time.time != (float)(double)(clock + t) || Time.delta != 1f) throw new IllegalStateException("time " + Time.time);
            for (int i = 0; i < n; i++) {
                if (uneven) {
                    // Items that come by chance, and at least what the rate owes: Uneven in src/world.rs.
                    long at = seed ^ (long)t << 20 ^ (long)i << 8;
                    int mood = below(seed ^ (long)(t >> 8) << 32 ^ 77 ^ i, 5);
                    boolean extra = mood == 2 ? below(at, 20) == 0 : mood == 3 ? below(at, 3) == 0 : mood == 4;
                    boolean dry = false;
                    if (seed >= 1L << 40) {
                        // Pauses, then bursts: LUMPS in src/lib.rs.
                        long len = 64L << (seed % 4), stretch = t / len;
                        boolean pause = t % len < below(seed ^ stretch << 32 ^ 99 ^ (long)i << 8, (int)len), on = t < 12_000;
                        extra = on && !pause && below(seed ^ stretch << 32 ^ 55, 3) + below(at, 4) < 4;
                        dry = on && pause && seed < 1L << 41;
                        if (seed >= 1L << 42) {
                            int m = below(seed ^ stretch << 32 ^ 44, 38), habit = below(seed ^ stretch << 32 ^ 33, 8);
                            extra = on && (habit == 4 || habit == 5 && level[i] < 1 + m % 4 || habit > 5 && t % len % (2 + m) == 0);
                        }
                    }
                    long owed = dry ? 0 : exact[i] + micro[i];
                    boolean came = extra || owed >= whole;
                    exact[i] = came ? Math.max(0, owed - whole) : owed;
                    if (came) level[i]++;
                    while (level[i] > 0 && entry[i].acceptItem(back[i], item[i])) { entry[i].handleItem(back[i], item[i]); level[i]--; }
                    if (level[i] >= 5) { level[i] = 5; exact[i] = 0; }
                } else if (exactFeed) {
                    exact[i] += micro[i];
                    while (exact[i] >= whole && entry[i].acceptItem(back[i], item[i])) { entry[i].handleItem(back[i], item[i]); exact[i] -= whole; }
                    exact[i] = Math.min(5 * whole, exact[i]);
                } else {
                    acc[i] += want[i];
                    while (acc[i] >= 1f && entry[i].acceptItem(back[i], item[i])) { entry[i].handleItem(back[i], item[i]); acc[i] -= 1f; }
                    acc[i] = Math.min(5f, acc[i]);
                }
            }
            // Logic.updateEntities, except where Sim.java updates power after the buildings.
            Groups.updatePooling(); Groups.bullet.updatePhysics(); Groups.unit.updatePhysics(); Groups.all.update();
            if (powerFirst) Groups.powerGraph.each(g -> g.update());
            Groups.build.update();
            Groups.bullet.update(); Groups.bullet.collide();
            if (!powerFirst) Groups.powerGraph.each(g -> g.update());

            out.clear(); ends.clear();
            state(out, ends);
            for (int i = 0; i < n; i++) if (uneven) { out.add((int)(exact[i] >>> 32), (int)exact[i]); out.add(level[i], t); } else if (exactFeed) out.add((int)(exact[i] >>> 32), (int)exact[i]); else out.add(Float.floatToRawIntBits(acc[i]));
            for (int i = 0; i < out.size; i++) { h = (h ^ out.items[i]) * 0x01000193; h ^= h >>> 15; }
            if (t % every == 0 || t == ticks) {
                if (h != (int)Long.parseLong(hashes.substring(k, k + 8), 16)) {
                    System.out.println("DIFFER " + name + " at tick " + t + (every > 1 ? " or up to " + (every - 1) + " ticks before" : ""));
                    System.out.print(before + text(t, out, ends));
                    return false;
                }
                k += 8;
            }
            if (every == 1 && Boolean.getBoolean("before")) before = text(t, out, ends);
        }
        if (Boolean.getBoolean("each")) System.out.println("SAME " + name + " " + ticks + " ticks");
        return true;
    }

    String text(int t, IntSeq out, IntSeq ends) {
        var s = new StringBuilder("tick " + t + "\n");
        for (int i = 0, k = 0; i <= builds.size(); i++) {
            s.append("  ").append(i).append(' ');
            if (i < builds.size()) { String[] f = specs.get(i); s.append(f[1] + " " + f[2] + "," + f[3] + " r" + f[4]); } else s.append("order and feeds");
            s.append(":");
            for (int e = i < builds.size() ? ends.get(i) : out.size; k < e; k++) s.append(' ').append(out.get(k));
            s.append("\n");
        }
        return s.toString();
    }

    static int id(Item it) { return it == null ? -1 : it == Items.graphite ? 0 : it == Items.sand ? 1 : it == Items.coal ? 2 : 3; }
    int id(Building b) { return b == null ? -1 : index.getOrDefault(b, -2); }
    static Object get(Class<?> c, String field, Object of) {
        try {
            Field f = FIELDS.computeIfAbsent(c.getName() + "." + field, k -> {
                try { Field g = c.getDeclaredField(field); g.setAccessible(true); return g; } catch (ReflectiveOperationException e) { throw new RuntimeException(e); }
            });
            return f.get(of);
        } catch (ReflectiveOperationException e) { throw new RuntimeException(e); }
    }
    static void set(Unloader.ContainerStat stat, int lastUsed) {
        get(Unloader.ContainerStat.class, "lastUsed", stat);
        try { FIELDS.get(Unloader.ContainerStat.class.getName() + ".lastUsed").setInt(stat, lastUsed); } catch (IllegalAccessException e) { throw new RuntimeException(e); }
    }
    static final Map<String, Field> FIELDS = new HashMap<>();
    static int bits(float f) { return Float.floatToRawIntBits(f); }
    static int age(float since, int cap) { return (int)Math.min(cap, Time.time - since); }
    static void items(IntSeq out, Building b) { out.add(b.items.get(Items.graphite), b.items.get(Items.sand), b.items.get(Items.coal)); }
    static int take(ItemModule m) {
        int r = (Integer)get(ItemModule.class, "takeRotation", m);
        return r <= Items.graphite.id ? 0 : r <= Items.sand.id ? 1 : r <= Items.coal.id ? 2 : 0;
    }

    void state(IntSeq out, IntSeq ends) {
        for (Building b : builds) {
            if (b instanceof ConveyorBuild c) {
                out.add(c.len);
                for (int i = 0; i < c.len; i++) out.add(id(c.ids[i]), bits(c.ys[i]));
                out.add(bits(c.minitem), c.mid, (int)(float)(Float)get(Building.class, "sleepTime", b));
            } else if (b instanceof GenericCrafterBuild g) {
                items(out, b);
                out.add(bits(g.progress), b.cdump, (int)Math.min(5, b.timer.getTime(0)));
            } else if (b instanceof Router.RouterBuild r) {
                if (r.lastItem == null) out.add(-1);
                else out.add(id(r.lastItem), id(r.lastInput.build), (int)(Math.min(r.time, 1f) * 8));
                byte[] c = (byte[])get(Router.RouterBuild.class, "cycles", r);
                out.add(c[Items.graphite.id], c[Items.sand.id], c[Items.coal.id]);
            } else if (b instanceof Junction.JunctionBuild j) {
                for (int d = 0; d < 4; d++) {
                    out.add(j.buffer.indexes[d]);
                    for (int i = 0; i < j.buffer.indexes[d]; i++) {
                        long l = j.buffer.buffers[d][i];
                        out.add(id(Vars.content.item(BufferItem.item(l))), age(BufferItem.time(l), 26));
                    }
                }
            } else if (b instanceof ItemBridge.ItemBridgeBuild s) {
                items(out, b);
                out.add(take(b.items), b.cdump);
                if (b instanceof BufferedItemBridge.BufferedItemBridgeBuild x) {
                    out.add((int)Math.min(4, b.timer.getTime(((BufferedItemBridge)b.block).timerAccept)));
                    Object buffer = get(BufferedItemBridge.BufferedItemBridgeBuild.class, "buffer", x);
                    int len = (Integer)get(ItemBuffer.class, "index", buffer);
                    long[] ls = (long[])get(ItemBuffer.class, "buffer", buffer);
                    out.add(len);
                    for (int i = 0; i < len; i++) out.add(id(Vars.content.item(TimeItem.item(ls[i]))), age(TimeItem.time(ls[i]), 74));
                } else out.add((int)s.transportCounter, s.hadValidLink ? 1 : 0);
            } else if (b instanceof Sorter.SorterBuild || b instanceof OverflowGate.OverflowGateBuild) {
                out.add(b.rotation);
            } else if (b instanceof Unloader.UnloaderBuild u) {
                out.add(u.possibleBlocks.size < 2 ? 0 : bits(u.unloadTimer));
                // It starts at item 0, from where the next is graphite, as after coal.
                if (u.sortItem == null) out.add(u.rotations == 0 ? 2 : id(Vars.content.item(u.rotations)));
                for (var p : u.possibleBlocks) out.add(id((Building)get(Unloader.ContainerStat.class, "building", p)), (Integer)get(Unloader.ContainerStat.class, "lastUsed", p));
            } else if (b instanceof StackConveyor.StackConveyorBuild s) {
                out.add(s.state, s.link == -1 ? 0 : 1, bits(s.cooldown), id(s.lastItem));
                items(out, b);
                out.add(b.cdump);
            } else if (b instanceof MassDriver.MassDriverBuild d) {
                items(out, b);
                out.add(d.state.ordinal(), bits(d.rotation), bits(d.reloadCounter), b.cdump);
                out.add(d.waitingShooters.size);
                for (Building w : d.waitingShooters) out.add(id(w));
            } else if (b.block == counter) {
                int[] c = sunk.getOrDefault(b, new int[4]);
                out.add(c[0], c[1], c[2]);
            }
            ends.add(out.size);
        }
        out.add(Groups.build.size());
        for (Building b : Groups.build) out.add(id(b));
    }
}
