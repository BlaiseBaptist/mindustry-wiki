import arc.*;
import arc.backend.headless.*;
import arc.math.geom.Point2;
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
import mindustry.world.blocks.distribution.*;
import mindustry.world.blocks.production.GenericCrafter.GenericCrafterBuild;
import mindustry.world.blocks.sandbox.ItemVoid;
import mindustry.world.blocks.storage.Unloader.UnloaderBuild;
import java.lang.reflect.Field;
import java.nio.file.*;
import java.util.*;

/** Tick-by-tick traces of small distribution prints in the real game.
 *  args: cases.json, an array of {name, ticks, prox, design}. tests/block-traces.mjs documents
 *  the design and the output, which is one "CASE <json>" line per case. */
public class BlockTrace implements ApplicationListener {
    static final int OX = 30, OY = 30;
    static final int[][] D = {{1, 0}, {0, 1}, {-1, 0}, {0, -1}};
    static final List<String> SIDES = List.of("east", "north", "west", "south");
    static String[] args;
    static Block counter;
    static final Map<Building, Integer> voids = new IdentityHashMap<>();
    static final List<String> left = new ArrayList<>();

    final List<Building> builds = new ArrayList<>();
    final List<String> roles = new ArrayList<>();
    final Map<Building, Integer> index = new IdentityHashMap<>();

    public static void main(String[] a) {
        args = a;
        System.setProperty("playerPlans", "true");
        Vars.platform = new Platform(){};
        Vars.net = new mindustry.net.Net(Vars.platform.getNet());
        Log.level = Log.LogLevel.err;
        new HeadlessApplication(new BlockTrace(), t -> { t.printStackTrace(); System.exit(1); });
    }

    public void init() {
        try {
            Core.settings.setDataDirectory(Core.files.local("build/tmpconfig")); Vars.loadLocales = false; Vars.headless = true; Vars.loadSettings(); Vars.init();
            Core.bundle = I18NBundle.createBundle(new arc.files.Fi(System.getProperty("bundle", "vendor/assets/bundles/bundle")), Locale.ROOT);
            UI.loadColors(); Fonts.loadContentIconsHeadless(); Vars.content.createBaseContent(); Vars.content.createModContent(); Vars.content.init();
            counter = new ItemVoid("trace-counter") {{
                buildType = () -> new ItemVoidBuild() {
                    @Override public void handleItem(Building source, Item it) {
                        left.add("[" + voids.get(this) + ",\"" + it.name + "\"]");
                    }
                };
            }};
            counter.init();
            for (JsonValue c : new JsonReader().parse(java.nio.file.Files.readString(Path.of(args[0])))) {
                voids.clear(); left.clear();
                System.out.println("CASE " + new BlockTrace().run(c));
            }
            System.exit(0);
        } catch (Throwable t) { t.printStackTrace(); System.exit(1); }
    }

    static Object field(Object o, String name) {
        for (Class<?> c = o.getClass(); c != null; c = c.getSuperclass()) {
            try { Field f = c.getDeclaredField(name); f.setAccessible(true); return f.get(o); }
            catch (NoSuchFieldException e) { /* try the parent */ }
            catch (IllegalAccessException e) { throw new RuntimeException(e); }
        }
        throw new IllegalStateException("no field " + name);
    }

    static void set(Object o, String name, Object value) throws Exception {
        Field f = o.getClass().getDeclaredField(name);
        f.setAccessible(true);
        f.set(o, value);
    }

    void own(String role, Building b) {
        index.put(b, builds.size());
        builds.add(b);
        roles.add(role);
    }

    static Block block(String name) {
        Block b = Vars.content.block(name);
        if (b == null) throw new IllegalArgumentException("unknown block " + name);
        return b;
    }
    static Item item(String name) {
        Item i = Vars.content.item(name);
        if (i == null) throw new IllegalArgumentException("unknown item " + name);
        return i;
    }
    static Tile tile(int x, int y) { return Vars.world.tile(OX + x, OY + y); }
    static Tile free(int x, int y, String what) {
        Tile t = tile(x, y);
        if (t.block() != Blocks.air) throw new IllegalStateException(what + " blocked at " + x + "," + y);
        return t;
    }

    String run(JsonValue c) throws Exception {
        JsonValue design = c.get("design");
        Seq<Schematic.Stile> stiles = new Seq<>();
        int width = 0, height = 0;
        for (JsonValue t : design.get("tiles")) {
            Block b = block(t.getString("block"));
            int x = t.getInt("x"), y = t.getInt("y"), lower = (b.size - 1) / 2;
            Object config = null;
            if (t.has("item")) config = item(t.getString("item"));
            else if (t.has("to")) config = new Point2(t.get("to").getInt(0) - x, t.get("to").getInt(1) - y);
            else if (t.has("links")) {
                var links = new ArrayList<Point2>();
                for (JsonValue l : t.get("links")) links.add(new Point2(l.getInt(0) - x, l.getInt(1) - y));
                config = links.toArray(new Point2[0]);
            }
            stiles.add(new Schematic.Stile(b, x + lower, y + lower, config, (byte)t.getInt("rot", 0)));
            width = Math.max(width, x + b.size);
            height = Math.max(height, y + b.size);
        }
        Schematic s = new Schematic(stiles, new StringMap(), width, height);

        // A fresh world, with the clock where a new process has it.
        Groups.clear();
        Time.clear();
        Vars.state.teams = new Teams();
        Time.time = 0f; Time.delta = 1f; Vars.state.tick = 0;
        // Time.update counts in a second field, which mass drivers' delayed calls need.
        Field clock = Time.class.getDeclaredField("timeRaw");
        clock.setAccessible(true);
        clock.setDouble(null, 0);
        Vars.world.loadGenerator(width + 80, height + 80, tiles -> tiles.each((x, y) -> tiles.set(x, y, new Tile(x, y, Blocks.stone, Blocks.air, Blocks.air))));
        Vars.state.rules = new Rules();
        Vars.state.rules.waves = false;
        Vars.state.rules.unitCap = 100;
        Vars.state.set(GameState.State.playing);
        if (Groups.build.size() + Groups.powerGraph.size() + Groups.unit.size() + Groups.bullet.size() != 0) throw new IllegalStateException("world not empty");
        Team team = Team.sharded;

        var plans = new Schematics().toPlans(s, OX + width / 2, OY + height / 2, true);
        if (plans.size != stiles.size) throw new IllegalStateException("placement planner filtered blocks");
        for (var p : plans) {
            if (!p.placeable(team)) throw new IllegalStateException("cannot place " + p.block.name + " in " + c.getString("name"));
            p.tile().setBlock(p.block, team, p.rotation);
            own("tile", p.build());
        }
        for (var p : plans) if (p.config != null) p.build().configureAny(p.config);

        JsonValue inlets = design.get("inlets"), outlets = design.get("outlets");
        int feeds = inlets.size;
        Building[] port = new Building[feeds], back = new Building[feeds];
        Item[] raw = new Item[feeds];
        long[] rate = new long[feeds], credit = new long[feeds];
        int i = 0;
        for (JsonValue in : inlets) {
            int x = in.getInt("x"), y = in.getInt("y"), from = SIDES.indexOf(in.getString("from"));
            port[i] = tile(x, y).build;
            raw[i] = item(in.getString("item"));
            rate[i] = Math.round(in.getDouble("rate") * 1000);
            // Inlets on the same side of the same tile share one feed.
            Tile t = tile(x + D[from][0], y + D[from][1]);
            if (t.build != null && roles.get(index.get(t.build)).equals("feed") && t.build.rotation == (from + 2) % 4) back[i] = t.build;
            else {
                free(x + D[from][0], y + D[from][1], "inlet feed").setBlock(Blocks.conveyor, team, (from + 2) % 4);
                back[i] = t.build;
                own("feed", t.build);
            }
            i++;
        }
        i = 0;
        for (JsonValue out : outlets) {
            int x = out.getInt("x"), y = out.getInt("y"), dir = SIDES.indexOf(out.getString("side"));
            Tile t = free(x + D[dir][0], y + D[dir][1], "outlet");
            t.setBlock(counter, team, 0);
            voids.put(t.build, i++);
            own("out", t.build);
        }
        if (design.get("nodes").size > 0) {
            int nx = design.get("nodes").get(0).getInt(0), ny = design.get("nodes").get(0).getInt(1);
            Tile source = null;
            int best = 26;
            for (int dx = -5; dx <= 5; dx++) for (int dy = -5; dy <= 5; dy++) {
                int d = dx * dx + dy * dy;
                Tile t = tile(nx + dx, ny + dy);
                if (d >= best || t.block() != Blocks.air) continue;
                boolean touches = false;
                for (int[] step : D) touches |= tile(nx + dx + step[0], ny + dy + step[1]).build != null;
                if (!touches) { source = t; best = d; }
            }
            source.setBlock(Blocks.powerSource, team, 0);
            source.build.configureAny(tile(nx, ny).build.pos());
            own("source", source.build);
        }

        // The game iterates neighbors in a set keyed by identity hash, so the order is fixed here.
        String prox = c.getString("prox", "placed");
        for (Building b : builds) {
            var near = new ArrayList<Building>();
            for (Building o : b.proximity) near.add(o);
            near.sort(Comparator.comparing(index::get));
            if (prox.equals("reversed")) Collections.reverse(near);
            b.proximity.clear();
            for (Building o : near) b.proximity.add(o);
        }
        for (Building b : builds) if (b instanceof UnloaderBuild u) {
            u.onProximityUpdate();
            // Pooled entries keep lastUsed from whatever used them before.
            for (var stat : u.possibleBlocks) set(stat, "lastUsed", 0);
        }

        if (design.has("start")) for (JsonValue st : design.get("start")) {
            Building b = tile(st.getInt("x"), st.getInt("y")).build;
            for (JsonValue n : st.get("items")) b.items.add(item(n.name), n.asInt());
        }

        var out = new StringBuilder("{\"builds\":[");
        for (int k = 0; k < builds.size(); k++) out.append(k == 0 ? "" : ",").append(describe(k));
        out.append("],");

        List<Map<String, String>> last = new ArrayList<>();
        for (Building b : builds) last.add(state(b));
        out.append("\"start\":{\"order\":").append(order()).append(",\"state\":").append(diff(null, last)).append("},\"ticks\":[");
        String group = order();
        int ticks = c.getInt("ticks");
        for (int t = 1; t <= ticks; t++) {
            Time.update();
            Vars.state.tick += 1;
            if (Time.delta != 1f || Time.time != t) throw new IllegalStateException("clock " + Time.delta + " " + Time.time);
            var fed = new ArrayList<String>();
            for (int k = 0; k < feeds; k++) {
                credit[k] += rate[k];
                int n = 0;
                while (credit[k] >= 60000 && port[k].acceptItem(back[k], raw[k])) { port[k].handleItem(back[k], raw[k]); credit[k] -= 60000; n++; }
                credit[k] = Math.min(5 * 60000, credit[k]);
                if (n > 0) fed.add("[" + k + "," + n + "]");
            }
            // Logic.java's order: power, buildings, bullets. Groups.update() leaves bullets out.
            Groups.powerGraph.each(g -> g.update());
            Groups.update();
            Groups.bullet.update();

            var now = new ArrayList<Map<String, String>>();
            for (Building b : builds) now.add(state(b));
            var line = new ArrayList<String>();
            if (!fed.isEmpty()) line.add("\"in\":[" + String.join(",", fed) + "]");
            if (!left.isEmpty()) line.add("\"out\":[" + String.join(",", left) + "]");
            left.clear();
            String g = order();
            if (!g.equals(group)) line.add("\"order\":" + g);
            group = g;
            String changed = diff(last, now);
            if (!changed.equals("{}")) line.add("\"state\":" + changed);
            last = now;
            out.append(t == 1 ? "" : ",").append('{').append(String.join(",", line)).append('}');
        }
        return out.append("]}").toString();
    }

    String order() {
        var out = new StringJoiner(",", "[", "]");
        for (Building b : Groups.build) if (index.containsKey(b)) out.add("" + index.get(b));
        return out.toString();
    }

    String list(Iterable<Building> bs) {
        var out = new StringJoiner(",", "[", "]");
        for (Building b : bs) out.add("" + index.get(b));
        return out.toString();
    }

    String describe(int i) {
        Building b = builds.get(i);
        int lower = (b.block.size - 1) / 2;
        var links = new ArrayList<Building>();
        if (b.power != null) for (int k = 0; k < b.power.links.size; k++) links.add(Vars.world.build(b.power.links.get(k)));
        return "[\"" + roles.get(i) + "\",\"" + (b.block == counter ? "item-void" : b.block.name) + "\"," +
            (b.tile.x - lower - OX) + "," + (b.tile.y - lower - OY) + "," + b.rotation + "," + list(b.proximity) + "," + list(links) + "]";
    }

    /** Changed fields only, by building index. */
    static String diff(List<Map<String, String>> last, List<Map<String, String>> now) {
        var out = new StringJoiner(",", "{", "}");
        for (int i = 0; i < now.size(); i++) {
            var fields = new StringJoiner(",", "{", "}");
            fields.setEmptyValue("");
            for (var e : now.get(i).entrySet())
                if (last == null || !e.getValue().equals(last.get(i).get(e.getKey()))) fields.add("\"" + e.getKey() + "\":" + e.getValue());
            String f = fields.toString();
            if (!f.isEmpty()) out.add("\"" + i + "\":" + f);
        }
        return out.toString();
    }

    static String quote(Item i) { return i == null ? "null" : "\"" + i.name + "\""; }
    static String num(float f) { return f == (int)f ? "" + (int)f : "" + f; }
    String ref(Building b) { return b == null || !index.containsKey(b) ? "null" : "" + index.get(b); }

    String items(Building b) {
        var out = new StringJoiner(",", "{", "}");
        for (Item i : Vars.content.items()) if (b.items.get(i) != 0) out.add("\"" + i.name + "\":" + b.items.get(i));
        return out.toString();
    }

    Map<String, String> state(Building b) {
        var m = new LinkedHashMap<String, String>();
        if (b.block == counter || b.block == Blocks.powerSource || b.block == Blocks.powerNode) return m;
        if (b.items != null && b.block.itemCapacity > 0) m.put("items", items(b));
        if (b instanceof Conveyor.ConveyorBuild c) {
            var out = new StringJoiner(",", "[", "]");
            for (int i = c.len - 1; i >= 0; i--) out.add("[" + quote(c.ids[i]) + "," + num(c.ys[i]) + "]");
            m.put("belt", out.toString());
            m.put("minitem", num(c.minitem));
            m.put("mid", "" + c.mid);
            m.put("sleep", num((float)field(b, "sleepTime")));
        } else if (b instanceof GenericCrafterBuild g) {
            m.put("progress", num(g.progress));
            m.put("cdump", "" + b.cdump);
            m.put("dumpTimer", num(b.timer.getTime(0)));
            m.put("efficiency", num(b.efficiency));
        } else if (b instanceof UnloaderBuild u) {
            m.put("timer", num(u.unloadTimer));
            m.put("rotations", "" + u.rotations);
            var out = new StringJoiner(",", "[", "]");
            for (var s : u.possibleBlocks)
                out.add("[" + ref((Building)field(s, "building")) + "," + field(s, "lastUsed") + "," +
                    ((boolean)field(s, "canLoad") ? 1 : 0) + "," + ((boolean)field(s, "canUnload") ? 1 : 0) + "," + num((float)field(s, "loadFactor")) + "]");
            m.put("possible", out.toString());
        } else if (b instanceof Sorter.SorterBuild || b instanceof OverflowGate.OverflowGateBuild) {
            m.put("flip", "" + b.rotation);
        } else if (b instanceof Router.RouterBuild r) {
            m.put("lastItem", quote(r.lastItem));
            m.put("lastInput", r.lastInput == null ? "null" : ref(r.lastInput.build));
            m.put("time", num(r.time));
            byte[] cycles = (byte[])field(b, "cycles");
            var out = new StringJoiner(",", "{", "}");
            for (Item i : Vars.content.items()) if (cycles[i.id] != 0) out.add("\"" + i.name + "\":" + cycles[i.id]);
            m.put("cycles", out.toString());
        } else if (b instanceof Junction.JunctionBuild j) {
            var out = new StringJoiner(",", "[", "]");
            for (int d = 0; d < 4; d++) {
                var side = new StringJoiner(",", "[", "]");
                for (int i = 0; i < j.buffer.indexes[d]; i++) {
                    long l = j.buffer.buffers[d][i];
                    side.add("[" + quote(Vars.content.item(BufferItem.item(l))) + "," + num(BufferItem.time(l)) + "]");
                }
                out.add(side.toString());
            }
            m.put("sides", out.toString());
        } else if (b instanceof ItemBridge.ItemBridgeBuild br) {
            var link = br.link == -1 ? null : Vars.world.build(br.link);
            m.put("link", ref(link));
            var in = new StringJoiner(",", "[", "]");
            for (int i = 0; i < br.incoming.size; i++) in.add(ref(Vars.world.build(br.incoming.items[i])));
            m.put("incoming", in.toString());
            m.put("cdump", "" + b.cdump);
            if (b instanceof BufferedItemBridge.BufferedItemBridgeBuild) {
                Object buffer = field(b, "buffer");
                long[] data = (long[])field(buffer, "buffer");
                var out = new StringJoiner(",", "[", "]");
                for (int i = 0; i < (int)field(buffer, "index"); i++)
                    out.add("[" + quote(Vars.content.item(TimeItem.item(data[i]))) + "," + num(TimeItem.time(data[i])) + "]");
                m.put("buffer", out.toString());
                m.put("acceptTimer", num(b.timer.getTime(((BufferedItemBridge)b.block).timerAccept)));
            } else {
                m.put("counter", num(br.transportCounter));
                m.put("dumpAccum", num((float)field(b, "dumpAccum")));
                m.put("efficiency", num(b.efficiency));
            }
        } else if (b instanceof StackConveyor.StackConveyorBuild st) {
            m.put("mode", "" + st.state);
            m.put("link", st.link == -1 ? "null" : ref(Vars.world.build(st.link)));
            m.put("cooldown", num(st.cooldown));
            m.put("lastItem", quote(st.lastItem));
            m.put("cdump", "" + b.cdump);
        } else if (b instanceof MassDriver.MassDriverBuild md) {
            m.put("link", ref(md.link == -1 ? null : Vars.world.build(md.link)));
            m.put("angle", num(md.rotation));
            m.put("reload", num(md.reloadCounter));
            m.put("mode", "\"" + md.state + "\"");
            var out = new StringJoiner(",", "[", "]");
            for (Building w : md.waitingShooters) out.add(ref(w));
            m.put("waiting", out.toString());
            m.put("cdump", "" + b.cdump);
            m.put("dumpAccum", num((float)field(b, "dumpAccum")));
            m.put("efficiency", num(b.efficiency));
        }
        return m;
    }
}
