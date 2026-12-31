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
import mindustry.world.meta.BlockGroup;
import mindustry.world.blocks.distribution.*;
import mindustry.world.blocks.distribution.Conveyor.ConveyorBuild;
import mindustry.world.blocks.units.*;
import mindustry.world.blocks.defense.OverdriveProjector;
import mindustry.world.blocks.liquid.*;
import mindustry.world.blocks.power.PowerNode;
import mindustry.world.blocks.production.GenericCrafter;
import mindustry.world.blocks.production.Separator;
import mindustry.world.blocks.production.GenericCrafter.GenericCrafterBuild;
import mindustry.world.blocks.sandbox.*;
import mindustry.world.blocks.storage.StorageBlock;
import mindustry.world.blocks.storage.Unloader;
import mindustry.world.modules.ItemModule;
import java.lang.reflect.Field;
import java.util.*;

/** Runs the cases that `sim2 cases` and `sim2 fuzz` write in the real game, and compares the whole
 *  state after every tick: every item and its position, every buffer, timer and turn, and the
 *  update order. args: cases-file... Prints one line a case; on a difference also the game's state
 *  then and one tick before, for `sim2 show`. See run.sh.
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
    final List<String[]> stock = new ArrayList<>();
    final List<String[]> seeds = new ArrayList<>();
    final List<String[]> charges = new ArrayList<>();
    final List<String[]> shops = new ArrayList<>();
    int born, kindsBorn;
    final List<String[]> tanks = new ArrayList<>();
    /** Whether the case has blocks with liquids. */
    boolean wet;
    final List<String> near = new ArrayList<>();
    final List<Integer> grid = new ArrayList<>();
    final Map<Building, Integer> index = new IdentityHashMap<>();
    final Map<Building, int[]> sunk = new IdentityHashMap<>();
    String name, hashes;
    int ticks, every;
    boolean exactFeed, powerFirst;
    long clock;
    final Map<Integer, String[]> used = new HashMap<>();
    /** By feed, the ticks in which it brings an item, instead of a rate. */
    final Map<Integer, int[]> arrivals = new HashMap<>();

    public static void main(String[] a) {
        args = a;
        Vars.platform = new Platform(){};
        Vars.net = new mindustry.net.Net(Vars.platform.getNet());
        Log.level = Log.LogLevel.err;
        new HeadlessApplication(new Compare(), t -> { t.printStackTrace(); System.exit(1); });
    }

    public void init() {
        try {
            Core.settings.setDataDirectory(Core.files.absolute(System.getProperty("java.io.tmpdir") + "/sim2-config-" + ProcessHandle.current().pid()));
            Vars.loadLocales = false; Vars.headless = true; Vars.loadSettings(); Vars.init();
            Core.bundle = I18NBundle.createEmptyBundle();
            UI.loadColors(); Fonts.loadContentIconsHeadless(); Vars.content.createBaseContent(); Vars.content.createModContent(); Vars.content.init();
            counter = new ItemVoid("sim2-counter") {{
                buildType = () -> new ItemVoidBuild() {
                    @Override public void handleItem(Building source, Item it) { now.sunk.computeIfAbsent(this, k -> new int[NAMES.length])[Compare.id(it)]++; }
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
                        now.clock = Long.parseLong(f[5]); now.powerFirst = f[6].equals("first");
                    }
                    case "B" -> now.specs.add(f);
                    case "I" -> now.kinds = Arrays.stream(f[1].split(",")).map(n -> Vars.content.item(n)).toArray(Item[]::new);
                    case "S" -> now.stock.add(f);
                    case "R" -> now.seeds.add(f);
                    case "V" -> now.shops.add(f);
                    case "O" -> now.charges.add(f);
                    case "L" -> now.wet = true;
                    case "Q" -> now.tanks.add(f);
                    case "N" -> now.near.add(f[1]);
                    case "U" -> now.used.put(Integer.parseInt(f[1]), f[2].split(","));
                    case "G" -> now.grid.add(Integer.parseInt(f[1]));
                    case "F" -> now.feeds.add(f);
                    case "P" -> now.arrivals.put(Integer.parseInt(f[1]), f[2].isEmpty() ? new int[0] : Arrays.stream(f[2].split(",")).mapToInt(Integer::parseInt).toArray());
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

    boolean run() throws Exception {
        Groups.clear();
        Vars.state.teams = new Teams();
        Groups.bullet.clear();
        Time.clear(); Time.setInternalTime(clock); Time.delta = 1f; Vars.state.tick = 0;
        Vars.world.loadGenerator(160, 160, tiles -> tiles.each((x, y) -> tiles.set(x, y, new Tile(x, y, Blocks.stone, Blocks.air, Blocks.air))));
        Vars.state.rules = new Rules();
        Vars.state.rules.waves = false;
        Vars.state.rules.unitCap = 1000000;
        if (specs.stream().anyMatch(f -> f[1].equals("naval-factory")) || shops.stream().anyMatch(f -> UNITS.indexOf(f[4]) >= 25)) for (Tile t : Vars.world.tiles) t.setFloor((mindustry.world.blocks.environment.Floor)Blocks.water);
        // On water an extractor would give more.
        for (String[] f : specs) if (f[1].equals("water-extractor")) for (int i = 0; i < 4; i++) Vars.world.tile(O + Integer.parseInt(f[2]) + i % 2, O + Integer.parseInt(f[3]) + i / 2).setFloor((mindustry.world.blocks.environment.Floor)Blocks.stone);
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
            if (b.block instanceof PowerNode p && b.power.links.size >= p.maxNodes) continue;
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
        for (String[] f : stock) builds.get(Integer.parseInt(f[1])).items.add(Vars.content.item(f[2]), Integer.parseInt(f[3]));
        for (String[] f : seeds) ((Separator.SeparatorBuild)builds.get(Integer.parseInt(f[1]))).seed = Integer.parseInt(f[2]);
        for (String[] f : shops) {
            var b = (UnitBlock.UnitBuild)builds.get(Integer.parseInt(f[1]));
            if (!f[2].equals("-")) b.configureAny(Vars.content.unit(f[2]));
            b.progress = Float.intBitsToFloat(Integer.parseInt(f[3]));
            if (!f[4].equals("-")) b.payload = new mindustry.world.blocks.payloads.UnitPayload(Vars.content.unit(f[4]).create(b.team));
        }
        for (String[] f : charges) ((OverdriveProjector.OverdriveBuild)builds.get(Integer.parseInt(f[1]))).charge = Float.intBitsToFloat(Integer.parseInt(f[2]));
        for (String[] f : tanks) builds.get(Integer.parseInt(f[1])).liquids.add(Vars.content.liquid(f[2]), Float.intBitsToFloat(Integer.parseInt(f[3])));
        int n = feeds.size();
        Building[] entry = new Building[n], back = new Building[n];
        Item[] item = new Item[n];
        Liquid[] liquid = new Liquid[n];
        float[] acc = new float[n], want = new float[n];
        long[] exact = new long[n], micro = new long[n];
        int[] stock = new int[n], due = new int[n];
        long[] whole = new long[n];
        for (int i = 0; i < n; i++) {
            String[] f = feeds.get(i);
            entry[i] = builds.get(Integer.parseInt(f[1])); back[i] = builds.get(Integer.parseInt(f[2]));
            item[i] = Vars.content.item(f[3]);
            liquid[i] = item[i] == null ? Vars.content.liquid(f[3]) : null;
            double rate = Double.parseDouble(f[4]);
            want[i] = (float)rate * 1f / 60f; micro[i] = Long.parseLong(f[5]); whole[i] = Long.parseLong(f[6]);
        }
        var out = new IntSeq();
        var ends = new IntSeq();
        String before = "";
        int h = 0x811c9dc5;
        for (int t = 1, k = 0; t <= ticks; t++) {
            Time.update(); Vars.state.tick += 1;
            if (Time.time != (float)(double)(clock + t) || Time.delta != 1f) throw new IllegalStateException("time " + Time.time);
            for (int i = 0; i < n; i++) {
                if (liquid[i] != null) {
                    float flow = Math.min(want[i], entry[i].block.liquidCapacity - entry[i].liquids.get(liquid[i]));
                    if (flow > 0f && entry[i].acceptLiquid(back[i], liquid[i])) entry[i].handleLiquid(back[i], liquid[i], flow);
                } else if (!arrivals.isEmpty()) {
                    int[] a = arrivals.get(i);
                    if (due[i] < a.length && a[due[i]] == t) { stock[i]++; due[i]++; }
                    while (stock[i] >= 1 && entry[i].acceptItem(back[i], item[i])) { entry[i].handleItem(back[i], item[i]); stock[i]--; }
                    stock[i] = Math.min(5, stock[i]);
                } else if (exactFeed) {
                    exact[i] += micro[i];
                    while (exact[i] >= whole[i] && entry[i].acceptItem(back[i], item[i])) { entry[i].handleItem(back[i], item[i]); exact[i] -= whole[i]; }
                    exact[i] = Math.min(5 * whole[i], exact[i]);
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
            // Units leave at once.
            if (Groups.unit.size() > 0) {
                var out2 = new ArrayList<Unit>();
                for (Unit u : Groups.unit) out2.add(u);
                for (Unit u : out2) { born++; kindsBorn += unit(u) + 1; u.remove(); }
            }

            out.clear(); ends.clear();
            state(out, ends);
            for (int i = 0; i < n; i++) if (liquid[i] != null) continue; else if (!arrivals.isEmpty()) out.add(stock[i]); else if (exactFeed) out.add((int)(exact[i] >>> 32), (int)exact[i]); else out.add(Float.floatToRawIntBits(acc[i]));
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

    /** Our numbers of the items, as in lib.rs. */
    static final String[] NAMES = {"sand", "coal", "silicon", "copper", "lead", "metaglass", "graphite", "titanium", "thorium", "scrap", "plastanium", "phase-fabric", "surge-alloy", "spore-pod", "blast-compound", "pyratite"};
    static final List<String> UNITS = List.of("dagger mace fortress scepter reign crawler atrax spiroct arkyid toxopid nova pulsar quasar vela corvus flare horizon zenith antumbra eclipse mono poly mega quad oct risso minke bryde sei omura retusa oxynoe cyerce aegires navanax".split(" "));
    static int unit(Unit u) { return UNITS.indexOf(u.type.name); }
    static int[] ids;
    static Liquid[] liquids() { return new Liquid[]{Liquids.water, Liquids.slag, Liquids.oil, Liquids.cryofluid}; }
    /** The items a case is about, by the game's id. */
    Item[] kinds;
    static int id(Item it) {
        if (ids == null) {
            int[] all = new int[Vars.content.items().size];
            Arrays.fill(all, -3);
            for (int i = 0; i < NAMES.length; i++) all[Vars.content.item(NAMES[i]).id] = i;
            ids = all;
        }
        return it == null ? -1 : ids[it.id];
    }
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
    void items(IntSeq out, Building b) { for (Item i : kinds) out.add(b.items.get(i)); }
    /** The place among `kinds` from which `take` goes on. */
    int take(ItemModule m) {
        int r = (Integer)get(ItemModule.class, "takeRotation", m);
        for (int i = 0; i < kinds.length; i++) if (kinds[i].id >= r) return i;
        return 0;
    }

    void state(IntSeq out, IntSeq ends) {
        for (Building b : builds) {
            if (b.block.group == BlockGroup.liquids) {
                // No items.
            } else if (b instanceof ConveyorBuild c) {
                out.add(c.len);
                for (int i = 0; i < c.len; i++) out.add(id(c.ids[i]), bits(c.ys[i]));
                out.add(bits(c.minitem), c.mid, (int)(float)(Float)get(Building.class, "sleepTime", b));
            } else if (b instanceof GenericCrafterBuild g) {
                items(out, b);
                out.add(bits(g.progress), b.cdump, ((GenericCrafter)b.block).outputItems == null ? 0 : (int)Math.min(5, b.timer.getTime(0)));
            } else if (b instanceof UnitBlock.UnitBuild g) {
                items(out, b);
                out.add(bits(g.progress), g.payload == null ? -1 : unit(g.payload.unit), b instanceof Reconstructor.ReconstructorBuild && (Boolean)get(Reconstructor.ReconstructorBuild.class, "constructing", b) ? 1 : 0);
                out.add(bits(g.payVector.x), bits(g.payVector.y), bits(g.payRotation));
                if (g.payload != null && (g.payload.unit.x != 0 || g.payload.unit.y != 0)) out.add(bits(g.payload.unit.x), bits(g.payload.unit.y), bits(g.payload.unit.rotation));
            } else if (b instanceof OverdriveProjector.OverdriveBuild g) {
                items(out, b);
                out.add(bits(g.heat), bits(g.charge), bits(g.phaseHeat), bits(g.useProgress));
            } else if (b instanceof Separator.SeparatorBuild g) {
                items(out, b);
                out.add(bits(g.progress), b.cdump, (int)Math.min(5, b.timer.getTime(0)), g.seed);
            } else if (b instanceof Router.RouterBuild r) {
                if (r.lastItem == null) out.add(-1);
                else out.add(id(r.lastItem), id(r.lastInput.build), charges.isEmpty() ? (int)(Math.min(r.time, 1f) * 8) : bits(Math.min(r.time, 1f)));
                byte[] c = (byte[])get(Router.RouterBuild.class, "cycles", r);
                for (Item i : kinds) out.add(c[i.id]);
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
                } else {
                    out.add(charges.isEmpty() ? (int)s.transportCounter : bits(s.transportCounter), s.hadValidLink ? 1 : 0);
                    if (!charges.isEmpty()) out.add(bits((Float)get(Building.class, "dumpAccum", b)));
                }
            } else if (b instanceof Sorter.SorterBuild || b instanceof OverflowGate.OverflowGateBuild) {
                out.add(b.rotation);
            } else if (b instanceof Unloader.UnloaderBuild u) {
                out.add(u.possibleBlocks.size < 2 ? 0 : bits(u.unloadTimer));
                // It starts at item 0, copper: without copper that is as after the last item.
                if (u.sortItem == null) out.add(u.rotations == 0 && kinds[0] != Items.copper ? id(kinds[kinds.length - 1]) : id(Vars.content.item(u.rotations)));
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
                if (!charges.isEmpty()) out.add(bits((Float)get(Building.class, "dumpAccum", b)));
            } else if (b.block == counter) {
                int[] c = sunk.getOrDefault(b, new int[NAMES.length]);
                for (Item i : kinds) out.add(c[id(i)]);
            } else if (b instanceof StorageBlock.StorageBuild) {
                items(out, b);
            }
            if (wet && b.block.hasLiquids && b.liquids != null && !(b.block instanceof LiquidVoid) && !(b.block instanceof LiquidJunction)) {
                for (Liquid l : liquids()) out.add(bits(b.liquids.get(l)));
                out.add(b.liquids.current().id);
                if (b instanceof Conduit.ConduitBuild) out.add((int)(float)(Float)get(Building.class, "sleepTime", b));
                else if (b instanceof LiquidBridge.LiquidBridgeBuild x) out.add(bits(x.warmup));
            }
            if (!charges.isEmpty() && b.block.update && b.block.canOverdrive && !(b.block instanceof LiquidVoid)) out.add(bits(b.timeScale()), bits(Math.max(0f, (Float)get(Building.class, "timeScaleDuration", b))));
            ends.add(out.size);
        }
        if (!shops.isEmpty()) out.add(born, kindsBorn);
        out.add(Groups.build.size());
        for (Building b : Groups.build) out.add(id(b));
    }
}
