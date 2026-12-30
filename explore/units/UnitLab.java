import arc.*;
import arc.backend.headless.*;
import arc.math.geom.Geometry;
import arc.math.geom.Point2;
import arc.struct.*;
import arc.util.*;
import mindustry.*;
import mindustry.content.*;
import mindustry.core.*;
import mindustry.game.*;
import mindustry.gen.*;
import mindustry.type.*;
import mindustry.world.*;
import mindustry.world.blocks.payloads.PayloadBlock.PayloadBlockBuild;
import mindustry.world.blocks.units.UnitBlock.UnitBuild;
import java.nio.file.Files;
import java.nio.file.Path;
import java.util.*;

/** Runs unit prints in the real game under uneven supply. args: case files; see README.md for the format.
 *  One world is made for each case and pattern. Each inlet has a backlog of at most five items, as in
 *  model/AnySupply.bend: in a tick it brings one item or none, and at least its guarantee in every
 *  stretch in which the backlog never holds five. */
public class UnitLab implements ApplicationListener {
    static final int O = 24, W = 80;
    static String[] args;

    record Put(String block, int x, int y, int rot, String config) {}
    record Inlet(String item, int x, int y, int dir, double each) {}
    static class Print {
        String name; List<Put> puts = new ArrayList<>(); List<Inlet> inlets = new ArrayList<>(); int[] node;
        String unit; double rate; int w, h;
    }
    static class Feed { Item item; Building entry, source; double g, owed; int level, mode, left, got; long dropped; }

    static List<Print> read(String file) throws Exception {
        var out = new ArrayList<Print>(); Print p = null;
        for (String line : Files.readAllLines(Path.of(file))) {
            String[] f = line.trim().split("\\s+");
            switch (f[0]) {
                case "PRINT" -> { p = new Print(); out.add(p); p.name = f[1]; p.w = Integer.parseInt(f[2]); p.h = Integer.parseInt(f[3]); p.unit = f[4]; p.rate = Double.parseDouble(f[5]); }
                case "B" -> p.puts.add(new Put(f[1], Integer.parseInt(f[2]), Integer.parseInt(f[3]), Integer.parseInt(f[4]), f.length > 5 ? f[5] : null));
                case "I" -> p.inlets.add(new Inlet(f[1], Integer.parseInt(f[2]), Integer.parseInt(f[3]), Integer.parseInt(f[4]), Double.parseDouble(f[5])));
                case "G" -> p.node = new int[]{Integer.parseInt(f[1]), Integer.parseInt(f[2])};
                default -> {}
            }
        }
        return out;
    }

    static Tile at(int x, int y) { return Vars.world.tile(O + x, O + y); }

    static Object config(String c) {
        if (c == null) return null;
        if (c.startsWith("item:")) return Vars.content.item(c.substring(5));
        if (c.startsWith("unit:")) return Vars.content.unit(c.substring(5));
        String[] n = c.substring(5).split(",");
        if (c.startsWith("link:")) return new Point2(Integer.parseInt(n[0]), Integer.parseInt(n[1]));
        var ps = new Point2[n.length / 2];
        for (int i = 0; i < ps.length; i++) ps[i] = new Point2(Integer.parseInt(n[2 * i]), Integer.parseInt(n[2 * i + 1]));
        return ps;
    }

    static void world() {
        Vars.logic.reset();
        Vars.world.loadGenerator(W, W, tiles -> tiles.each((x, y) -> tiles.set(x, y, new Tile(x, y, Blocks.stone, Blocks.air, Blocks.air))));
        Vars.state.rules = new Rules();
        Vars.state.rules.waves = false;
        Vars.state.rules.unitCap = 1000;
        Vars.state.set(GameState.State.playing);
    }

    /** Patterns: even, flood (always one ready), burst (each inlet switches between least, flood and random), lean:ITEM. */
    static String run(Print p, String pattern, long seed, int ticks, double more) {
        world();
        var rnd = new Random(seed);
        Team team = Team.sharded;
        var order = new ArrayList<>(p.puts);
        if (seed != 0) Collections.shuffle(order, rnd);
        var last = new ArrayList<Building>();
        for (var b : order) {
            Block block = Vars.content.block(b.block);
            int a = (block.size - 1) / 2;
            if (block.floating) for (Tile t : Vars.world.tiles) t.setFloor((mindustry.world.blocks.environment.Floor)Blocks.water);
            at(b.x + a, b.y + a).setBlock(block, team, b.rot);
        }
        for (var b : order) if (b.config != null) {
            int a = (Vars.content.block(b.block).size - 1) / 2;
            at(b.x + a, b.y + a).build.configureAny(config(b.config));
        }
        var feeds = new ArrayList<Feed>();
        for (var in : p.inlets) {
            var f = new Feed();
            f.item = Vars.content.item(in.item);
            Tile port = at(in.x, in.y);
            int dx = Geometry.d4x(in.dir), dy = Geometry.d4y(in.dir);
            Tile back = at(in.x - dx, in.y - dy);
            f.entry = port.build;
            boolean linked = port.build instanceof mindustry.world.blocks.distribution.ItemBridge.ItemBridgeBuild q && Vars.world.tile(q.link) != null && q.link != -1;
            if (!linked && (port.block() == Blocks.phaseConveyor || port.block() == Blocks.itemBridge)) {
                back.setBlock(port.block(), team, 0);
                back.build.configureAny(port.pos());
                f.entry = back.build;
                if (port.block() == Blocks.phaseConveyor) {
                    // Power for the outside phase conveyor, away from the print.
                    Tile src = at(in.x - 5 * dx, in.y - 5 * dy);
                    src.setBlock(Blocks.powerSource, team, 0);
                    src.build.configureAny(back.pos());
                }
                back = at(in.x - 2 * dx, in.y - 2 * dy);
            }
            back.setBlock(Blocks.conveyor, team, in.dir);
            f.source = back.build;
            f.g = in.each * p.rate / 3600 * more;
            feeds.add(f);
        }
        if (p.node != null) {
            Tile src = null, n = at(p.node[0], p.node[1]);
            for (int r = 2; r < 6 && src == null; r++) for (int[] d : new int[][]{{-1, -1}, {-1, 1}, {1, -1}, {1, 1}, {0, 1}, {0, -1}, {1, 0}, {-1, 0}}) {
                Tile t = Vars.world.tile(n.x + d[0] * r, n.y + d[1] * r);
                int px = t.x - O, py = t.y - O;
                if (src == null && t.block() == Blocks.air && (px < -1 || px > p.w || py < -1 || py > p.h)) src = t;
            }
            src.setBlock(Blocks.powerSource, team, 0);
            src.build.configureAny(n.build.pos());
        }
        int units = 0; double rate = p.rate / 3600, late1 = 0, late2 = 0; String bad = null;
        var done = new Seq<Unit>();
        for (int i = 0; i < ticks; i++) {
            Time.delta = 1f; Time.time += 1f; Vars.state.tick += 1;
            for (var f : feeds) {
                boolean must = f.owed + f.g >= 1 - 1e-12;
                if (f.left-- <= 0) { f.mode = rnd.nextInt(4); f.left = 1 + (int)(Math.pow(rnd.nextDouble(), 2) * 12000); }
                boolean came = switch (pattern.split(":")[0]) {
                    case "even" -> must;
                    case "flood" -> true;
                    case "lean" -> must || !f.item.name.equals(pattern.substring(5));
                    default -> must || f.mode == 1 || f.mode == 2 && rnd.nextInt(10) == 0;
                };
                f.owed = came ? Math.max(0, f.owed + f.g - 1) : f.owed + f.g;
                if (came) f.level++;
                // One item a tick can enter a belt: a second is refused, since minitem is old. Try as Sim.java does.
                while (f.level > 0 && f.entry.acceptItem(f.source, f.item)) { f.entry.handleItem(f.source, f.item); f.level--; f.got++; }
                if (f.level >= 5) { f.level = 5; f.owed = 0; }
            }
            Groups.update(); Groups.powerGraph.each(g -> g.update());
            for (var u : Groups.unit) { if (!u.type.name.equals(p.unit)) bad = "made " + u.type.name; done.add(u); }
            units += done.size;
            done.each(Unit::remove); done.clear();
            double late = rate * (i + 1) - units;
            if (i < ticks / 2) late1 = Math.max(late1, late); else late2 = Math.max(late2, late);
        }
        for (var f : feeds) if (f.entry.items.total() != f.entry.items.get(f.item)) bad = "mixed " + f.item.name;
        boolean ok = bad == null && late2 <= Math.max(late1, 2) + 1.01;
        var sb = new StringBuilder();
        sb.append(ok ? "ok" : "FAIL").append(" ").append(p.name).append(" ").append(pattern).append(" seed=").append(seed)
          .append(String.format(Locale.ROOT, " units=%d perMin=%.4f late=%.2f/%.2f", units, units * 3600.0 / ticks, late1, late2));
        if (bad != null) sb.append(" ").append(bad);
        if (!ok && System.getProperty("debug") != null) for (var b : p.puts) {
            int a = (Vars.content.block(b.block).size - 1) / 2; var bl = at(b.x + a, b.y + a).build;
            sb.append("\n   ").append(b.block).append("@").append(b.x).append(",").append(b.y).append(" ").append(bl.items == null ? "" : bl.items).append(" eff=").append(bl.efficiency)
              .append(bl instanceof UnitBuild u ? " progress=" + u.progress + " payload=" + (u.payload == null ? "none" : u.payload.unit.type.name) : "");
        }
        return sb.toString();
    }

    public static void main(String[] a) { args = a; start(new UnitLab()); }

    static void start(ApplicationListener app) {
        Vars.platform = new Platform(){}; Vars.net = new mindustry.net.Net(Vars.platform.getNet()); Log.level = Log.LogLevel.err;
        new HeadlessApplication(app, t -> { t.printStackTrace(); System.exit(1); });
    }

    static void load() {
        Core.settings.setDataDirectory(Core.files.absolute(System.getProperty("java.io.tmpdir") + "/unitlab-" + ProcessHandle.current().pid()));
        Vars.loadLocales = false; Vars.headless = true; Vars.loadSettings(); Vars.init();
        Core.bundle = I18NBundle.createEmptyBundle();
        UI.loadColors(); mindustry.ui.Fonts.loadContentIconsHeadless(); Vars.content.createBaseContent(); Vars.content.createModContent(); Vars.content.init();
        Vars.logic = new Logic();
    }

    /** -Dticks, -Dseeds (random patterns and build orders a print), -Dmore (supply as a multiple of the need), -Dquick stops at the first failure. */
    public void init() {
        try {
            load();
            int ticks = Integer.getInteger("ticks", 108000), seeds = Integer.getInteger("seeds", 3);
            boolean quick = Boolean.getBoolean("quick");
            double more = Double.parseDouble(System.getProperty("more", "1"));
            for (String file : args) for (Print p : read(file)) {
                var patterns = new ArrayList<String>(List.of("even", "flood"));
                p.inlets.stream().map(Inlet::item).distinct().forEach(i -> patterns.add("lean:" + i));
                for (int s = 0; s < seeds; s++) patterns.add("burst");
                int seed = 0; boolean all = true; double slow = 1e9;
                for (String pat : patterns) {
                    String r;
                    try { r = run(p, pat, seed++, ticks, more); } catch (Throwable t) { if (System.getProperty("debug") != null) t.printStackTrace(); r = "FAIL " + p.name + " " + t; }
                    if (!quick) System.out.println(r);
                    if (r.startsWith("FAIL")) { all = false; if (quick) { System.out.println(r); break; } }
                }
                System.out.println((all ? "PASS " : "BROKEN ") + p.name + " " + p.w + "x" + p.h);
            }
            System.exit(0);
        } catch (Throwable t) { t.printStackTrace(); System.exit(1); }
    }
}
