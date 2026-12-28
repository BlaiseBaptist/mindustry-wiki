import arc.*;
import arc.backend.headless.*;
import arc.struct.*;
import arc.util.*;
import arc.util.serialization.*;
import mindustry.*;
import mindustry.content.*;
import mindustry.core.*;
import mindustry.game.*;
import mindustry.gen.*;
import mindustry.type.*;
import mindustry.ui.*;
import mindustry.world.*;
import mindustry.world.blocks.distribution.Conveyor.ConveyorBuild;
import mindustry.world.blocks.production.GenericCrafter.GenericCrafterBuild;
import mindustry.world.blocks.sandbox.ItemVoid;
import java.nio.charset.StandardCharsets;
import java.nio.file.*;
import java.security.MessageDigest;
import java.util.*;

/** Tick-by-tick traces of the direct silicon trial, to check model/Machine.bend against the game.
 *  Compile with Sim.java, whose ports, placement and feed rules this repeats.
 *  args: cases-file. Each line is: name TAB schematic-base64 TAB ticks TAB options, with options
 *  separated by spaces:
 *    show=1,2,40   print the full state after these ticks (show=all for every tick)
 *    prox=placed   order of each building's neighbors: placed (default, by placement), reversed,
 *                  shuffle:N, or game. The game itself iterates a set keyed by identity hash.
 *    order=N       shuffle the schematic's tiles with seed N before placement
 *    feed=exact    count the feeds as 1/40 and 1/20 items a tick, not in Sim.java's floats
 *    power=first   update power before buildings, as Logic.java does and Sim.java does not
 *    loop=plain    call Groups.update() like Sim.java, so the visiting order is not recorded
 *    auto          also call placed() on every building, as finishing construction does
 *    cycle         look for a repeated state (keeps 8 bytes a tick)
 *    values        count the distinct values of each float
 *    quiet         no hashes or digest, for long runs
 *  tests/model-traces.mjs documents the output. */
public class Trace implements ApplicationListener {
    static final int OX = 30, OY = 30;
    static String[] args;

    static int received;
    static boolean fault;
    static ItemVoid counter;

    final Map<String, String> opts = new HashMap<>();
    final List<Building> builds = new ArrayList<>();
    final List<String> roles = new ArrayList<>();
    final Map<Building, Integer> index = new IdentityHashMap<>();
    final List<Integer> visited = new ArrayList<>();
    final float[] acc = new float[2], want = new float[2];
    final int[] exact = new int[2], fed = new int[2];
    final Item[] raw = {Items.coal, Items.sand};
    final Building[] entry = new Building[2], back = new Building[2];

    public static void main(String[] a) {
        args = a;
        System.setProperty("playerPlans", "true"); // Sim.portDirection reads it
        Vars.platform = new Platform(){};
        Vars.net = new mindustry.net.Net(Vars.platform.getNet());
        Log.level = Log.LogLevel.err;
        new HeadlessApplication(new Trace(), t -> { t.printStackTrace(); System.exit(1); });
    }

    public void init() {
        try {
            Core.settings.setDataDirectory(Core.files.local("build/tmpconfig")); Vars.loadLocales = false; Vars.headless = true; Vars.loadSettings(); Vars.init();
            Core.bundle = I18NBundle.createBundle(new arc.files.Fi(System.getProperty("bundle", "vendor/assets/bundles/bundle")), Locale.ROOT);
            UI.loadColors(); Fonts.loadContentIconsHeadless(); Vars.content.createBaseContent(); Vars.content.createModContent(); Vars.content.init();
            // Sim.Meter makes one such block per run. One block here serves every case.
            counter = new ItemVoid("trace-counter") {{
                buildType = () -> new ItemVoidBuild() {
                    @Override public void handleItem(Building source, Item it) {
                        if (it == Items.silicon) received++; else fault = true;
                    }
                };
            }};
            counter.init();
            for (String line : java.nio.file.Files.readAllLines(Path.of(args[0]))) if (!line.isBlank()) {
                String[] f = line.split("\t", -1);
                System.out.println("CASE " + f[0]);
                try {
                    new Trace().run(f[1], Integer.parseInt(f[2]), f.length > 3 ? f[3] : "");
                } catch (IllegalArgumentException e) {
                    System.out.println("REJECTED " + e.getMessage());
                }
            }
            System.exit(0);
        } catch (Throwable t) { t.printStackTrace(); System.exit(1); }
    }

    void own(String role, Building b) {
        index.put(b, builds.size());
        builds.add(b);
        roles.add(role);
    }

    void run(String print, int ticks, String options) throws Exception {
        for (String o : options.split(" ")) if (!o.isEmpty()) {
            int eq = o.indexOf('=');
            opts.put(eq < 0 ? o : o.substring(0, eq), eq < 0 ? "" : o.substring(eq + 1));
        }
        Schematic s = Schematics.readBase64(print);
        if (opts.containsKey("order")) {
            var tiles = new ArrayList<Schematic.Stile>();
            for (var t : s.tiles) tiles.add(t);
            Collections.shuffle(tiles, new Random(Long.parseLong(opts.get("order"))));
            s.tiles.clear();
            for (var t : tiles) s.tiles.add(t);
        }
        JsonValue ports = Sim.siliconTrial(s).get("ports");

        // A fresh world, with the clock where a new process has it.
        Groups.clear();
        Vars.state.teams = new Teams();
        Time.time = 0f; Time.delta = 1f; Vars.state.tick = 0;
        received = 0; fault = false;
        Vars.world.loadGenerator(s.width + 80, s.height + 80, tiles -> tiles.each((x, y) -> tiles.set(x, y, new Tile(x, y, Blocks.stone, Blocks.air, Blocks.air))));
        Vars.state.rules = new Rules();
        Vars.state.rules.waves = false;
        Vars.state.rules.unitCap = 100;
        Vars.state.set(GameState.State.playing);
        if (Groups.build.size() + Groups.powerGraph.size() + Groups.unit.size() != 0) throw new IllegalStateException("world not empty");
        Team team = Team.sharded;

        var plans = new Schematics().toPlans(s, OX + s.width / 2, OY + s.height / 2, true);
        if (plans.size != s.tiles.size) throw new IllegalStateException("placement planner filtered blocks");
        for (var p : plans) {
            if (!p.placeable(team)) throw new IllegalStateException("cannot place " + p.block.name);
            p.tile().setBlock(p.block, team, p.rotation);
            own("tile", p.build());
        }
        for (var p : plans) if (p.config != null) p.build().configureAny(p.config);
        if (opts.containsKey("auto")) for (var p : plans) p.build().placed();

        for (int j = 0; j < 2; j++) {
            JsonValue in = ports.get("items").get(raw[j].name).get(0);
            Tile port = Sim.at(in.get("at"), OX, OY);
            int dir = Sim.portDirection(port, in, true);
            Tile b = Sim.outside(port, -1, dir);
            Sim.attach(b, Blocks.conveyor, team, dir);
            entry[j] = port.build; back[j] = b.build;
            want[j] = in.getFloat("rate") * 1f / 60f;
            own("feed-" + raw[j].name, b.build);
        }
        JsonValue out = ports.get("products").get("silicon");
        Tile exit = Sim.at(out.get("at"), OX, OY), sink = Sim.outside(exit, 1, Sim.portDirection(exit, out, false));
        Sim.attach(sink, counter, team, exit.build.rotation);
        own("out", sink.build);
        int nx = OX + ports.get("node").getInt(0), ny = OY + ports.get("node").getInt(1);
        Tile ps = null;
        for (int r = 1; r < 6 && ps == null; r++) for (int dx = -r; dx <= r && ps == null; dx++) for (int dy = -r; dy <= r && ps == null; dy++) {
            Tile t = Vars.world.tile(nx + dx, ny + dy);
            if (t != null && t.block() == Blocks.air) ps = t;
        }
        ps.setBlock(Blocks.powerSource, team, 0);
        ps.build.configureAny(Vars.world.build(nx, ny).pos());
        own("source", ps.build);

        orderNeighbors(opts.getOrDefault("prox", "placed"));
        for (int i = 0; i < builds.size(); i++) describe(i);
        System.out.println("GROUP " + group());

        String show = opts.getOrDefault("show", "");
        var shown = new HashSet<String>(Arrays.asList(show.split(",")));
        boolean all = show.equals("all"), quiet = opts.containsKey("quiet"), values = opts.containsKey("values");
        boolean powerFirst = "first".equals(opts.get("power")), plain = "plain".equals(opts.get("loop"));
        boolean exactFeed = "exact".equals(opts.get("feed"));
        long[] seen = opts.containsKey("cycle") ? new long[ticks + 1] : null;
        if (seen != null) seen[0] = state();
        var hashes = new byte[quiet ? 0 : ticks * 4];
        MessageDigest digest = MessageDigest.getInstance("SHA-256");
        int silicon = 0, step = Math.max(1, ticks / 10), faultAt = 0;
        int[] taken = new int[2];
        long[] sets = null;
        var totals = new StringBuilder();
        for (int i = 1; i <= ticks; i++) {
            Time.delta = 1f; Time.time += 1f; Vars.state.tick += 1;
            fed[0] = fed[1] = 0;
            for (int j = 0; j < 2; j++) {
                if (exactFeed) {
                    int den = j == 0 ? 40 : 20;
                    exact[j]++;
                    while (exact[j] >= den && entry[j].acceptItem(back[j], raw[j])) { entry[j].handleItem(back[j], raw[j]); exact[j] -= den; fed[j]++; }
                    exact[j] = Math.min(5 * den, exact[j]);
                } else {
                    acc[j] += want[j];
                    while (acc[j] >= 1f && entry[j].acceptItem(back[j], raw[j])) { entry[j].handleItem(back[j], raw[j]); acc[j] -= 1f; fed[j]++; }
                    acc[j] = Math.min(5f, acc[j]);
                }
            }
            visited.clear();
            if (powerFirst) Groups.powerGraph.each(g -> g.update());
            if (plain || quiet) Groups.update();
            else {
                // The body of Groups.update(), with a filter that only notes who is updated.
                Groups.updatePooling(); Groups.bullet.updatePhysics(); Groups.unit.updatePhysics(); Groups.all.update();
                Groups.build.update(b -> visited.add(index.get(b)));
                Groups.bullet.collide();
            }
            if (!powerFirst) Groups.powerGraph.each(g -> g.update());
            for (int j = 0; j < 2; j++) if (entry[j].items.total() != entry[j].items.get(raw[j])) fault = true;
            if (fault && faultAt == 0) faultAt = i;
            if (Time.delta != 1f) throw new IllegalStateException("delta " + Time.delta);

            int sold = received - silicon;
            silicon = received; taken[0] += fed[0]; taken[1] += fed[1];
            if (seen != null) seen[i] = state();
            if (values) count(i, ticks);
            if (i % step == 0) totals.append(' ').append(silicon).append(',').append(taken[0]).append(',').append(taken[1]);
            if (quiet && !all && !shown.contains("" + i)) continue;
            String core = sold + " " + fed[0] + " " + fed[1] + " " + core();
            String rest = rest(exactFeed);
            if (!quiet) {
                int h = fnv(core);
                for (int k = 0; k < 4; k++) hashes[(i - 1) * 4 + k] = (byte)(h >>> 24 - 8 * k);
                digest.update((core + " # " + rest + "\n").getBytes(StandardCharsets.UTF_8));
            }
            if (all || shown.contains("" + i)) {
                decimal = true;
                String readable = sold + " " + fed[0] + " " + fed[1] + " " + core();
                decimal = false;
                System.out.println("T " + i + " " + silicon + "," + taken[0] + "," + taken[1] + " " + core + " # " + rest + " # " + readable);
            }
        }
        if (!quiet) {
            System.out.println("HASHES " + Base64.getEncoder().encodeToString(hashes));
            System.out.println("DIGEST " + HexFormat.of().formatHex(digest.digest()));
        }
        System.out.println("TOTALS " + step + totals);
        if (faultAt > 0) System.out.println("FAULT " + faultAt);
        if (values) printValues();
        if (seen != null) cycle(seen);
    }

    void orderNeighbors(String how) {
        if (how.equals("game")) return;
        for (Building b : builds) {
            var near = new ArrayList<Building>();
            for (Building o : b.proximity) near.add(o);
            near.sort(Comparator.comparing(index::get));
            if (how.equals("reversed")) Collections.reverse(near);
            else if (how.startsWith("shuffle:")) Collections.shuffle(near, new Random(Long.parseLong(how.substring(8)) * 31 + index.get(b)));
            else if (!how.equals("placed")) throw new IllegalStateException("unknown prox " + how);
            b.proximity.clear();
            for (Building o : near) b.proximity.add(o);
        }
    }

    String list(Iterable<Building> bs) {
        var out = new StringJoiner(",");
        for (Building b : bs) out.add("" + index.get(b));
        return out.length() == 0 ? "-" : out.toString();
    }
    String group() { return list(Groups.build); }

    void describe(int i) {
        Building b = builds.get(i);
        var links = new ArrayList<Building>();
        if (b.power != null) for (int k = 0; k < b.power.links.size; k++) links.add(Vars.world.build(b.power.links.get(k)));
        var graph = new ArrayList<Building>();
        if (b.power != null) for (Building o : b.power.graph.all) graph.add(o);
        graph.sort(Comparator.comparing(index::get));
        int lower = (b.block.size - 1) / 2;
        System.out.println("BUILD " + i + " " + roles.get(i) + " " + (b.block == counter ? "item-void" : b.block.name) + " " +
            (b.tile.x - lower - OX) + " " + (b.tile.y - lower - OY) + " " + b.rotation + " near=" + list(b.proximity) +
            " links=" + list(links) + " graph=" + list(graph));
    }

    static boolean decimal;
    static String bits(float f) { return decimal ? Float.toString(f) : String.format("%08x", Float.floatToRawIntBits(f)); }
    static char letter(Item it) { return it == Items.coal ? 'c' : it == Items.sand ? 'a' : it == Items.silicon ? 's' : '?'; }
    static float slept(Building b) {
        try { return SLEPT.getFloat(b); } catch (IllegalAccessException e) { throw new RuntimeException(e); }
    }
    static final java.lang.reflect.Field SLEPT;
    static {
        try { SLEPT = Building.class.getDeclaredField("sleepTime"); SLEPT.setAccessible(true); }
        catch (ReflectiveOperationException e) { throw new ExceptionInInitializerError(e); }
    }

    /** What the model must reproduce, except the feeds' fractions (it counts those exactly). */
    String core() {
        var out = new StringBuilder();
        for (Building b : builds) {
            if (b.delta() != 1f) throw new IllegalStateException("building delta " + b.delta());
            if (b instanceof ConveyorBuild c) {
                out.append('B');
                for (int i = c.len - 1; i >= 0; i--) out.append(i == c.len - 1 ? "" : ",").append(letter(c.ids[i])).append(bits(c.ys[i]));
                out.append('/').append(bits(c.minitem)).append('/').append((int)slept(b)).append(' ');
            } else if (b instanceof GenericCrafterBuild g) {
                out.append('S').append(b.items.get(Items.coal)).append('/').append(b.items.get(Items.sand)).append('/')
                    .append(b.items.get(Items.silicon)).append('/').append(bits(g.progress)).append('/').append(b.cdump)
                    .append('/').append((int)b.timer.getTime(0)).append(' ');
            }
        }
        return out + "o" + group() + (fault ? " fault" : "");
    }

    String rest(boolean exactFeed) {
        var out = new StringBuilder("v");
        for (int i = 0; i < visited.size(); i++) out.append(i == 0 ? "" : ",").append(visited.get(i));
        for (int j = 0; j < 2; j++) out.append(j == 0 ? " f" : ",").append(exactFeed ? "" + exact[j] : bits(acc[j]));
        for (Building b : builds) {
            if (b instanceof ConveyorBuild c) {
                out.append(" x");
                for (int i = c.len - 1; i >= 0; i--) out.append(i == c.len - 1 ? "" : ",").append(bits(c.xs[i]));
                out.append('/').append(c.mid).append('/').append(bits(c.clogHeat));
            } else if (b instanceof GenericCrafterBuild) {
                out.append(" e").append(bits(b.efficiency)).append('/').append(bits(b.power.status)).append('/').append(bits(b.power.graph.getSatisfaction()));
            }
        }
        return out.toString();
    }

    static int fnv(String s) {
        int h = 0x811c9dc5;
        for (int i = 0; i < s.length(); i++) h = (h ^ s.charAt(i)) * 0x01000193;
        return h;
    }

    // 64-bit mix of everything the next tick can depend on. Left out, as only drawing or
    // statistics read them: clogHeat, xs, warmup, totalProgress and the power history.
    long mix;
    void mix(int v) { mix = (mix ^ v) * 0x9E3779B97F4A7C15L; mix ^= mix >>> 32; }
    void mix(float v) { mix(Float.floatToRawIntBits(v)); }
    long state() {
        mix = 1;
        for (int j = 0; j < 2; j++) { mix(acc[j]); mix(exact[j]); }
        for (Building b : builds) {
            if (b instanceof ConveyorBuild c) {
                mix(c.len);
                for (int i = 0; i < c.len; i++) { mix(c.ids[i].id); mix(c.ys[i]); }
                mix(c.minitem); mix(c.mid); mix(slept(b));
            } else if (b instanceof GenericCrafterBuild g) {
                mix(b.items.get(Items.coal)); mix(b.items.get(Items.sand)); mix(b.items.get(Items.silicon));
                mix(g.progress); mix(b.cdump); mix(b.timer.getTime(0)); mix(b.power.status);
            }
        }
        for (Building b : Groups.build) mix(index.get(b));
        mix(fault ? 1 : 0);
        return mix;
    }

    /** The last state's previous visit gives the period, then the first repeat gives the start. */
    void cycle(long[] seen) {
        int n = seen.length - 1, last = n - 1;
        while (last >= 0 && seen[last] != seen[n]) last--;
        if (last < 0) { System.out.println("CYCLE none within " + n); return; }
        int period = n - last, start = last;
        while (start > 0 && seen[start - 1] == seen[start - 1 + period]) start--;
        System.out.println("CYCLE start=" + start + " period=" + period + " ticks=" + n);
    }

    // Distinct float values, by quantity: total, how many first appeared in the second half, and
    // whether all are multiples of 2^-29.
    final Map<String, HashMap<Integer, Integer>> vals = new TreeMap<>();
    void note(String k, float v, int i) { vals.computeIfAbsent(k, x -> new HashMap<>()).putIfAbsent(Float.floatToRawIntBits(v), i); }
    int half;
    void count(int i, int ticks) {
        half = ticks / 2;
        note("feed-coal", acc[0], i); note("feed-sand", acc[1], i);
        for (Building b : builds) {
            if (b instanceof ConveyorBuild c) {
                String k = b.block == Blocks.conveyor ? "conveyor" : "titanium";
                for (int j = 0; j < c.len; j++) { note(k + "-y", c.ys[j], i); note(k + "-x", c.xs[j], i); }
                note(k + "-minitem", c.minitem, i);
            } else if (b instanceof GenericCrafterBuild g) {
                note("progress", g.progress, i); note("efficiency", b.efficiency, i); note("status", b.power.status, i);
            }
        }
    }
    void printValues() {
        for (var e : vals.entrySet()) {
            int late = 0; boolean grid = true; float min = Float.MAX_VALUE, max = -Float.MAX_VALUE;
            for (var v : e.getValue().entrySet()) {
                float f = Float.intBitsToFloat(v.getKey());
                if (v.getValue() > half) late++;
                double u = f * 536870912.0;
                grid &= u == Math.rint(u); min = Math.min(min, f); max = Math.max(max, f);
            }
            System.out.println("VALUES " + e.getKey() + " count=" + e.getValue().size() + " late=" + late + " grid=" + grid + " min=" + min + " max=" + max);
        }
    }
}
