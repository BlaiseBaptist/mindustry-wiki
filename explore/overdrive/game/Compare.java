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
import mindustry.world.blocks.defense.*;
import mindustry.world.blocks.distribution.*;
import mindustry.world.blocks.liquid.*;
import mindustry.world.blocks.power.*;
import mindustry.world.blocks.production.GenericCrafter.GenericCrafterBuild;
import mindustry.world.blocks.production.SolidPump;
import mindustry.world.blocks.sandbox.ItemVoid;
import mindustry.world.blocks.storage.Unloader;
import java.lang.reflect.Field;
import java.util.*;

/** Runs the cases that `overdrive fuzz` and `overdrive cases` write in the real game and compares the
 *  state after every tick: time scales, power, items, liquids, progress and belts. args: file... */
public class Compare implements ApplicationListener {
    static final int O = 65;
    static String[] args;
    static Compare now;
    static ItemVoid counter;

    /** A load on the grid: uses a set power for ever. */
    static class Load extends Block {
        Load(String name, float use) { super(name); update = true; consumePower(use); canOverdrive = false; buildType = () -> new LoadBuild(); }
        class LoadBuild extends Building {}
    }
    static final Map<String, Block> LOADS = new HashMap<>();
    static Block load(String use) {
        return LOADS.computeIfAbsent(use, k -> { var b = new Load("test-load-" + LOADS.size(), Float.parseFloat(use)); b.init(); return b; });
    }

    final List<Building> builds = new ArrayList<>();
    final List<String[]> specs = new ArrayList<>(), feeds = new ArrayList<>(), puts = new ArrayList<>();
    final List<String> near = new ArrayList<>();
    final List<Integer> grid = new ArrayList<>();
    final List<String[]> joined = new ArrayList<>();
    final Map<Building, int[]> sunk = new IdentityHashMap<>();
    String name, hashes;
    int ticks, every;
    float charge;

    public static void main(String[] a) {
        args = a;
        Vars.platform = new Platform(){};
        Vars.net = new mindustry.net.Net(Vars.platform.getNet());
        Log.level = Log.LogLevel.err;
        new HeadlessApplication(new Compare(), t -> { t.printStackTrace(); System.exit(1); });
    }

    public void init() {
        try {
            Core.settings.setDataDirectory(Core.files.absolute(System.getProperty("java.io.tmpdir") + "/overdrive-config-" + ProcessHandle.current().pid()));
            Vars.loadLocales = false; Vars.headless = true; Vars.loadSettings(); Vars.init();
            Core.bundle = I18NBundle.createEmptyBundle();
            UI.loadColors(); Fonts.loadContentIconsHeadless(); Vars.content.createBaseContent(); Vars.content.createModContent(); Vars.content.init();
            counter = new ItemVoid("test-counter") {{
                buildType = () -> new ItemVoidBuild() {
                    @Override public void handleItem(Building source, Item it) { now.sunk.computeIfAbsent(this, k -> new int[16])[it.id]++; }
                };
            }};
            counter.init();
            int same = 0, differ = 0;
            long total = 0;
            for (String file : args) for (String line : java.nio.file.Files.readAllLines(java.nio.file.Path.of(file))) {
                String[] f = line.split("\t", -1);
                switch (f[0]) {
                    case "CASE" -> { now = new Compare(); now.name = f[1]; now.ticks = Integer.parseInt(f[2]); now.every = Integer.parseInt(f[3]); now.charge = Float.parseFloat(f[4]); }
                    case "B" -> now.specs.add(f);
                    case "N" -> now.near.add(f[1]);
                    case "G" -> now.grid.add(Integer.parseInt(f[1]));
                    case "J" -> now.joined.add(f);
                    case "F" -> now.feeds.add(f);
                    case "I", "L", "S" -> now.puts.add(f);
                    case "H" -> { now.hashes = f[1]; total += now.ticks; if (now.run()) same++; else differ++; }
                }
            }
            System.out.println("TOTAL " + same + " cases match on every tick, " + differ + " differ, " + total + " ticks");
            System.exit(differ == 0 ? 0 : 1);
        } catch (Throwable t) { t.printStackTrace(); System.exit(1); }
    }

    static Point2 point(String s) { int c = s.indexOf(':'); return new Point2(Integer.parseInt(s.substring(0, c)), Integer.parseInt(s.substring(c + 1))); }

    boolean run() throws Exception {
        Groups.clear();
        Vars.state.teams = new Teams();
        Time.clear(); Time.setInternalTime(0); Time.delta = 1f; Vars.state.tick = 0;
        Vars.world.loadGenerator(170, 170, tiles -> tiles.each((x, y) -> tiles.set(x, y, new Tile(x, y, mindustry.content.Blocks.stone, mindustry.content.Blocks.air, mindustry.content.Blocks.air))));
        Vars.state.rules = new Rules();
        Vars.state.rules.waves = false;
        Vars.state.rules.fire = false;
        // A blast compound in a generator would hurt it at random.
        Vars.state.rules.reactorExplosions = false;
        Vars.state.set(GameState.State.playing);
        Team team = Team.sharded;
        for (String[] f : specs) {
            Block block = f[1].equals("item-void") ? counter : f[1].equals("test-load") ? load(f[8]) : Vars.content.block(f[1]);
            int o = (block.size - 1) / 2;
            Tile t = Vars.world.tile(O + Integer.parseInt(f[2]) + o, O + Integer.parseInt(f[3]) + o);
            t.setBlock(block, team, Integer.parseInt(f[4]));
            builds.add(t.build);
        }
        for (int i = 0; i < specs.size(); i++) {
            String[] f = specs.get(i);
            Building b = builds.get(i);
            if (!f[5].equals("-")) b.configureAny(Vars.content.item(Integer.parseInt(f[5])));
            else if (!f[6].equals("-")) { Point2 p = point(f[6]); b.configureAny(new Point2(p.x - Integer.parseInt(f[2]), p.y - Integer.parseInt(f[3]))); }
            else if (!f[7].equals("-")) for (String s : f[7].split(";")) {
                Point2 p = point(s);
                b.configureAny(Vars.world.build(O + p.x, O + p.y).pos());
            }
        }
        for (int i = 1; i < grid.size(); i++) builds.get(grid.get(i)).power.graph.addGraph(builds.get(grid.get(0)).power.graph);
        for (String[] f : joined) builds.get(Integer.parseInt(f[1])).power.graph.addGraph(builds.get(Integer.parseInt(f[2])).power.graph);
        // The sums of a graph are taken in this order.
        var seen = new HashSet<PowerGraph>();
        for (Building b : builds) if (b.power != null && seen.add(b.power.graph)) for (var list : List.of(b.power.graph.producers, b.power.graph.consumers, b.power.graph.batteries)) {
            var all = new Seq<Building>(list);
            list.clear();
            for (Building x : builds) if (all.contains(x, true)) list.add(x);
        }
        for (int i = 0; i < builds.size(); i++) {
            Building b = builds.get(i);
            var want = new ArrayList<Building>();
            for (String s : near.get(i).split(",")) if (!s.isEmpty()) want.add(builds.get(Integer.parseInt(s)));
            if (want.size() != b.proximity.size || !want.containsAll(b.proximity.list())) { System.out.println("DIFFER " + name + " neighbors of " + i); return false; }
            b.proximity.clear();
            for (Building o : want) b.proximity.add(o);
            if (b instanceof Unloader.UnloaderBuild u) {
                b.onProximityUpdate();
                for (var s : u.possibleBlocks) set(s, 0);
            }
            if (b instanceof OverdriveProjector.OverdriveBuild o) o.charge = charge;
        }
        for (String[] f : puts) {
            Building b = builds.get(Integer.parseInt(f[1]));
            if (f[0].equals("I")) b.items.add(Vars.content.item(Integer.parseInt(f[2])), Integer.parseInt(f[3]));
            if (f[0].equals("L")) b.liquids.add(Vars.content.liquid(Integer.parseInt(f[2])), Float.parseFloat(f[3]));
            if (f[0].equals("S")) b.power.status = Float.parseFloat(f[2]);
        }
        int n = feeds.size();
        long[] exact = new long[n];
        final long whole = 60_000_000;
        var out = new IntSeq();
        var ends = new IntSeq();
        String before = "";
        int h = 0x811c9dc5;
        for (int t = 1, k = 0; t <= ticks; t++) {
            Time.update(); Vars.state.tick += 1;
            if (Time.time != t || Time.delta != 1f) throw new IllegalStateException("time " + Time.time);
            for (int i = 0; i < n; i++) {
                String[] f = feeds.get(i);
                Building entry = builds.get(Integer.parseInt(f[1])), back = builds.get(Integer.parseInt(f[2]));
                double rate = Double.parseDouble(f[5]);
                if (f[4].equals("1")) {
                    Liquid l = Vars.content.liquid(Integer.parseInt(f[3]));
                    float flow = Math.min(entry.block.liquidCapacity - entry.liquids.get(l), (float)rate / 60f);
                    if (flow > 0 && entry.acceptLiquid(back, l)) entry.handleLiquid(back, l, flow);
                    continue;
                }
                Item it = Vars.content.item(Integer.parseInt(f[3]));
                boolean plan = !f[6].equals("-");
                exact[i] += plan ? (f[6].charAt((t - 1) % f[6].length()) - '0') * whole : Math.round(rate * 1e6);
                while (exact[i] >= whole && entry.acceptItem(back, it)) { entry.handleItem(back, it); exact[i] -= whole; }
                if (!plan) exact[i] = Math.min(5 * whole, exact[i]);
            }
            // Logic.updateEntities
            Groups.updatePooling(); Groups.bullet.updatePhysics(); Groups.unit.updatePhysics(); Groups.all.update();
            Groups.powerGraph.update();
            Groups.build.update();
            out.clear(); ends.clear();
            state(out, ends);
            for (int i = 0; i < out.size; i++) { h = (h ^ out.items[i]) * 0x01000193; h ^= h >>> 15; }
            if (t % every == 0) {
                if (h != (int)Long.parseLong(hashes.substring(k, k + 8), 16)) {
                    System.out.println("DIFFER " + name + " at tick " + t);
                    if (!Boolean.getBoolean("quiet")) System.out.print(before + text(t, out, ends));
                    return false;
                }
                k += 8;
            }
        }
        if (Boolean.getBoolean("each")) System.out.println("SAME " + name + " " + ticks + " ticks");
        return true;
    }

    String text(int t, IntSeq out, IntSeq ends) {
        var s = new StringBuilder("tick " + t + "\n");
        for (int i = 0, k = 0; i < builds.size(); i++) {
            String[] f = specs.get(i);
            s.append("  ").append(i).append(' ').append(f[1] + " " + f[2] + "," + f[3] + " r" + f[4] + ":");
            for (int e = ends.get(i); k < e; k++) s.append(' ').append(out.get(k));
            s.append("\n");
        }
        return s.toString();
    }

    static final Map<String, Field> FIELDS = new HashMap<>();
    static Field field(Class<?> c, String name) {
        return FIELDS.computeIfAbsent(c.getName() + "." + name, k -> {
            for (Class<?> x = c; x != null; x = x.getSuperclass()) try { Field g = x.getDeclaredField(name); g.setAccessible(true); return g; } catch (NoSuchFieldException e) { }
            throw new RuntimeException(k);
        });
    }
    static Object get(Class<?> c, String name, Object of) { try { return field(c, name).get(of); } catch (IllegalAccessException e) { throw new RuntimeException(e); } }
    static void set(Unloader.ContainerStat stat, int lastUsed) { try { field(Unloader.ContainerStat.class, "lastUsed").setInt(stat, lastUsed); } catch (IllegalAccessException e) { throw new RuntimeException(e); } }
    static int bits(float f) { return Float.floatToRawIntBits(f); }

    void state(IntSeq out, IntSeq ends) {
        for (Building b : builds) {
            Block k = b.block;
            boolean still = b instanceof Sorter.SorterBuild || b instanceof OverflowGate.OverflowGateBuild || b instanceof PowerNode.PowerNodeBuild || b instanceof Battery.BatteryBuild || k == counter;
            if (!still) out.add(bits(b.timeScale()), bits((Float)get(b.getClass(), "timeScaleDuration", b)));
            if (b.power != null && k.consPower != null) out.add(bits(b.power.status));
            if (b.items != null && !(b instanceof Conveyor.ConveyorBuild) && !(b instanceof Router.RouterBuild) && !still && !(b instanceof Unloader.UnloaderBuild) && !(b instanceof Junction.JunctionBuild))
                for (int i = 0; i < 16; i++) out.add(b.items.get(i));
            if (b.liquids != null && k.hasLiquids) for (int i = 0; i < 4; i++) out.add(bits(b.liquids.get(Vars.content.liquid(i))));
            if (b instanceof Conveyor.ConveyorBuild c) {
                out.add(c.len);
                for (int i = 0; i < c.len; i++) out.add(c.ids[i].id, bits(c.ys[i]));
                out.add(bits(c.minitem), c.mid);
            } else if (b instanceof GenericCrafterBuild g) out.add(bits(g.progress), bits(g.efficiency), b.cdump);
            else if (b instanceof ConsumeGenerator.ConsumeGeneratorBuild g) out.add(bits(g.generateTime), bits(g.productionEfficiency));
            else if (b instanceof SolarGenerator.SolarGeneratorBuild g) out.add(bits(g.productionEfficiency));
            else if (b instanceof NuclearReactor.NuclearReactorBuild g) out.add(bits(g.heat), bits(g.productionEfficiency));
            else if (b instanceof ImpactReactor.ImpactReactorBuild g) out.add(bits(g.warmup), bits(g.productionEfficiency));
            else if (b instanceof OverdriveProjector.OverdriveBuild g) out.add(bits(g.heat), bits(g.charge), bits(g.phaseHeat), bits(g.useProgress));
            else if (b instanceof Router.RouterBuild r) out.add(r.lastItem == null ? -1 : r.lastItem.id);
            else if (b instanceof BufferedItemBridge.BufferedItemBridgeBuild x) {
                Object buffer = get(BufferedItemBridge.BufferedItemBridgeBuild.class, "buffer", x);
                int len = (Integer)get(ItemBuffer.class, "index", buffer);
                long[] ls = (long[])get(ItemBuffer.class, "buffer", buffer);
                out.add(len);
                for (int i = 0; i < len; i++) out.add(TimeItem.item(ls[i]));
            } else if (b instanceof ItemBridge.ItemBridgeBuild s) out.add(bits(s.transportCounter));
            else if (b instanceof Unloader.UnloaderBuild u) { if (u.possibleBlocks.size >= 2) out.add(bits(u.unloadTimer)); }
            else if (k == counter) for (int c : sunk.getOrDefault(b, new int[16])) out.add(c);
            ends.add(out.size);
        }
    }
}
