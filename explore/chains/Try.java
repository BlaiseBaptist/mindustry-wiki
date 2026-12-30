import arc.struct.*;
import arc.*;
import arc.backend.headless.*;
import arc.util.*;
import arc.math.geom.Geometry;
import mindustry.*;
import mindustry.content.*;
import mindustry.core.*;
import mindustry.game.*;
import mindustry.gen.*;
import mindustry.type.*;
import mindustry.world.*;
import java.nio.file.*;
import java.util.*;

/** Runs prints in the real game, each with uneven supplies and shuffled build orders.
 *  args: designs-file seconds seeds [first-seed]. One line of output a print, or a run with -Dall=true.
 *  An inlet brings one item or none a tick and never owes a whole item (AnySupply): at a rate g it brings at
 *  least floor(g t) in every stretch of t ticks in which its backlog isn't full (5 items; more is dropped).
 *  Seed 0 is the file's build order with a steady supply; the others shuffle the order and mix lazy, eager and random supplies.
 *  behind: the most by which the output was behind rate * time, in the first and in the second half of the run. */
public class Try implements ApplicationListener {
    record Part(Block block, int x, int y, int rot, String cfg) {}
    record In(Item item, int x, int y, int dir, double rate) {}
    record Out(Item item, int x, int y, int dir, double rate) {}
    static class Design { String name; List<Part> parts = new ArrayList<>(); List<In> ins = new ArrayList<>(); List<Out> outs = new ArrayList<>(); List<int[]> grid = new ArrayList<>(); }
    static String[] args;
    static final int OX = 20, OY = 20;
    static double[] made; static String wrong;

    public static void main(String[] a) {
        args = a; Vars.platform = new Platform(){}; Vars.net = new mindustry.net.Net(Vars.platform.getNet()); Log.level = Log.LogLevel.err;
        new HeadlessApplication(new Try(), t -> { t.printStackTrace(); System.exit(1); });
    }

    static List<Design> read(String file) throws Exception {
        var all = new ArrayList<Design>(); Design d = null;
        for (String line : java.nio.file.Files.readAllLines(Path.of(file))) {
            String[] w = line.trim().split("\\s+");
            if (w[0].isEmpty() || w[0].startsWith("#")) continue;
            switch (w[0]) {
                case "design" -> { d = new Design(); d.name = w[1]; all.add(d); }
                case "in" -> d.ins.add(new In(Vars.content.item(w[1]), i(w[2]), i(w[3]), i(w[4]), Double.parseDouble(w[5])));
                case "out" -> d.outs.add(new Out(Vars.content.item(w[1]), i(w[2]), i(w[3]), i(w[4]), Double.parseDouble(w[5])));
                case "grid" -> d.grid.add(new int[]{i(w[1]), i(w[2])});
                default -> d.parts.add(new Part(Objects.requireNonNull(Vars.content.block(w[0]), w[0]), i(w[1]), i(w[2]), i(w[3]), w.length > 4 ? w[4] : "-"));
            }
        }
        return all;
    }
    static int i(String s) { return Integer.parseInt(s); }
    static Tile tile(int x, int y) { return Vars.world.tile(OX + x, OY + y); }

    /** The print as a schematic (.b64) and its ports (.json) as dumper/Sim.java reads them. */
    static void export(Design d) {
        int w = 0, h = 0; String[] side = {"east", "north", "west", "south"};
        for (Part p : d.parts) { w = Math.max(w, p.x + p.block.size); h = Math.max(h, p.y + p.block.size); }
        try {
            var tiles = new Seq<mindustry.game.Schematic.Stile>();
            for (Part p : d.parts) { var b = tile(p.x, p.y).build; tiles.add(new mindustry.game.Schematic.Stile(p.block, p.x, p.y, b.config(), (byte)p.rot)); }
            var tags = new StringMap(); tags.put("name", d.name);
            var s = new mindustry.game.Schematic(tiles, tags, w, h);
            var bytes = new java.io.ByteArrayOutputStream(); mindustry.game.Schematics.write(s, bytes);
            var dir = Path.of(System.getProperty("export")); java.nio.file.Files.createDirectories(dir);
            java.nio.file.Files.writeString(dir.resolve(d.name + ".b64"), Base64.getEncoder().encodeToString(bytes.toByteArray()) + "\n");
            var in = new StringJoiner(","); int gameCost = 0; for (Part p : d.parts) for (var q : p.block.requirements) gameCost += q.amount;
            var out = new StringJoiner(",");
            for (In i : d.ins) in.add("\"" + i.item.name + "\":[{\"at\":[" + i.x + "," + i.y + "],\"rate\":" + i.rate + ",\"from\":\"" + side[(i.dir + 2) % 4] + "\",\"block\":\"" + tile(i.x, i.y).block().name + "\"}]");
            for (Out o : d.outs) out.add("\"" + o.item.name + "\":{\"at\":[" + o.x + "," + o.y + "],\"mark\":[" + o.x + "," + o.y + "],\"side\":\"" + side[o.dir] + "\",\"kind\":\"item\",\"rate\":" + o.rate + "}");
            int[] g = d.grid.get(0);
            java.nio.file.Files.writeString(dir.resolve(d.name + ".json"), "{\"cost\":" + gameCost + ",\"width\":" + w + ",\"height\":" + h + ",\"ports\":{\"items\":{" + in + "},\"liquids\":{},\"products\":{" + out + "},\"node\":[" + g[0] + "," + g[1] + "],\"excess\":null,\"byproducts\":[],\"seeds\":[]}}\n");
        } catch (java.io.IOException e) { throw new RuntimeException(e); }
    }

    /** {behind first half, behind second half, made in the second half per second / rate} */
    static double[] run(Design d, int secs, long seed) {
        Team team = Team.sharded;
        var rnd = new Random(seed * 7919 + 17);
        var used = new ArrayList<Tile>();
        var parts = new ArrayList<>(d.parts);
        if (seed != 0) Collections.shuffle(parts, rnd);
        for (Part p : parts) { Tile t = tile(p.x, p.y); if (t.block() != Blocks.air) throw new IllegalStateException(d.name + ": overlap at " + p); t.setBlock(p.block, team, p.rot); used.add(t); }
        for (Part p : parts) {
            var b = tile(p.x, p.y).build;
            if (p.cfg.equals("-")) continue;
            Item it = Vars.content.item(p.cfg);
            if (it != null) { b.configureAny(it); continue; }
            for (String l : p.cfg.split(",")) { String[] v = l.split(":"); int to = tile(p.x + i(v[0]), p.y + i(v[1])).build.pos(); if (b.power == null || !b.power.links.contains(to)) b.configureAny(to); }
        }
        if (System.getProperty("export") != null && seed == 0) export(d);
        made = new double[d.outs.size()]; wrong = null;
        for (int k = 0; k < d.outs.size(); k++) {
            Out o = d.outs.get(k); int at = k;
            var sink = SINKS.computeIfAbsent(k, n -> { var v = new mindustry.world.blocks.sandbox.ItemVoid("try-sink-" + n); v.init(); return v; });
            sink.buildType = () -> sink.new ItemVoidBuild() { @Override public void handleItem(Building s, Item it) { if (it != o.item) wrong = it.name; else made[at]++; } };
            Tile t = tile(o.x + Geometry.d4x(o.dir), o.y + Geometry.d4y(o.dir)); t.setBlock(sink, team, 0); used.add(t);
        }
        int n = d.ins.size();
        Building[] entry = new Building[n], belt = new Building[n];
        for (int k = 0; k < n; k++) {
            In in = d.ins.get(k); Tile t = tile(in.x - Geometry.d4x(in.dir), in.y - Geometry.d4y(in.dir));
            t.setBlock(in.rate > 4 ? Blocks.titaniumConveyor : Blocks.conveyor, team, in.dir); used.add(t);
            belt[k] = t.build; entry[k] = tile(in.x, in.y).build;
        }
        if (!d.grid.isEmpty()) {
            Tile g = null;
            for (int[] at : d.grid) {
                Tile nd = tile(at[0], at[1]);
                if (g == null) for (int r = 3; r < 6 && g == null; r++) for (int dx = -r; dx <= r && g == null; dx++) for (int dy = -r; dy <= r && g == null; dy++) {
                    Tile t = Vars.world.tile(nd.x + dx, nd.y + dy); if (t.block() != Blocks.air || t.build != null) continue;
                    boolean near = false; for (int s = 0; s < 4; s++) if (Vars.world.tile(t.x + Geometry.d4x(s), t.y + Geometry.d4y(s)).build != null) near = true;
                    if (!near) g = t;
                }
                if (g.block() == Blocks.air) { g.setBlock(Blocks.powerSource, team, 0); used.add(g); }
                g.build.configureAny(nd.build.pos());
            }
        }
        int ticks = secs * 60, half = ticks / 2;
        double[] debt = new double[n]; int[] stock = new int[n], mood = new int[n], left = new int[n];
        double b1 = 0, b2 = 0, atHalf = 0;
        for (int t = 1; t <= ticks; t++) {
            Time.delta = 1f; Time.time += 1f; Vars.state.tick += 1;
            for (int k = 0; k < n; k++) {
                In in = d.ins.get(k); double g = in.rate / 60;
                if (left[k]-- <= 0) { mood[k] = seed == 0 ? 0 : rnd.nextInt(4); left[k] = 1 + rnd.nextInt(rnd.nextBoolean() ? 200 : 3000); }
                debt[k] += g;
                boolean bring = debt[k] >= 1 - 1e-9 || switch (mood[k]) { case 1 -> true; case 2 -> rnd.nextDouble() < g; case 3 -> rnd.nextInt(3) == 0; default -> false; };
                if (bring) { debt[k] = Math.max(0, debt[k] - 1); stock[k]++; }
                while (stock[k] > 0 && entry[k].acceptItem(belt[k], in.item)) { entry[k].handleItem(belt[k], in.item); stock[k]--; }
                if (stock[k] >= 5) { stock[k] = 5; debt[k] = 0; }
            }
            Groups.update(); Groups.powerGraph.each(g -> g.update());
            for (int k = 0; k < n; k++) if (entry[k].items != null && entry[k].items.total() != entry[k].items.get(d.ins.get(k).item)) wrong = "mixed inlet " + d.ins.get(k).item.name;
            if (wrong != null) break;
            for (int k = 0; k < made.length; k++) { double late = d.outs.get(k).rate / 60 * t - made[k]; if (t <= half) b1 = Math.max(b1, late); else b2 = Math.max(b2, late); }
            if (t == half) atHalf = made[0];
        }
        double got = (made[0] - atHalf) * 60 / (ticks - half) / d.outs.get(0).rate;
        for (Tile t : used) t.setBlock(Blocks.air);
        Groups.update();
        return new double[]{b1, b2, got};
    }
    static final Map<Integer, mindustry.world.blocks.sandbox.ItemVoid> SINKS = new HashMap<>();

    public void init() {
        try {
            Core.settings.setDataDirectory(Core.files.local(System.getProperty("cfg", "build/trycfg"))); Vars.loadLocales = false; Vars.headless = true; Vars.loadSettings(); Vars.init();
            Vars.content.createBaseContent(); Vars.content.createModContent();
            for (int k = 0; k < 4; k++) { var v = new mindustry.world.blocks.sandbox.ItemVoid("try-sink-" + k); SINKS.put(k, v); }
            Vars.content.init();
            Vars.world.loadGenerator(70, 70, tiles -> tiles.each((x, y) -> tiles.set(x, y, new Tile(x, y, Blocks.stone, Blocks.air, Blocks.air))));
            Vars.state.rules = new Rules(); Vars.state.rules.waves = false; Vars.state.set(GameState.State.playing);
            int secs = i(args[1]), seeds = i(args[2]), first = args.length > 3 ? i(args[3]) : 0;
            boolean all = Boolean.getBoolean("all"), quick = Boolean.getBoolean("quick");
            for (Design d : read(args[0])) {
                double w1 = 0, w2 = 0, low = 9; String bad = null; int fails = 0;
                for (int s = first; s < first + seeds; s++) {
                    double[] r = run(d, secs, s);
                    boolean ok = wrong == null && r[1] <= Math.max(r[0] + 1.5, 0) ;
                    if (all) System.out.printf(Locale.ROOT, "  %s seed %d behind %.2f %.2f share %.4f %s%n", d.name, s, r[0], r[1], r[2], wrong == null ? "" : "WRONG " + wrong);
                    w1 = Math.max(w1, r[0]); w2 = Math.max(w2, r[1]); low = Math.min(low, r[2]);
                    if (!ok) { fails++; if (wrong != null) bad = wrong; if (quick) break; }
                }
                System.out.printf(Locale.ROOT, "%s %s behind %.2f then %.2f share %.4f fails %d/%d%s%n", fails == 0 ? "OK  " : "FAIL", d.name, w1, w2, low, fails, seeds, bad == null ? "" : " wrong: " + bad);
            }
            System.exit(0);
        } catch (Throwable t) { t.printStackTrace(); System.exit(1); }
    }
}
