import arc.*;
import arc.backend.headless.*;
import arc.math.geom.*;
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
import mindustry.world.blocks.distribution.ItemBridge;
import mindustry.world.blocks.production.GenericCrafter;
import mindustry.world.blocks.sandbox.ItemVoid;
import java.nio.file.*;
import java.util.*;

/** A copy of explore/game-runs/RunPrint.java with -Dwaiting=N: how many items may wait at a full inlet before
 *  the rest is lost (RunPrint: 1; model/Blocks.bend, sim2 and dumper/Sim.java: 5), a column for what the inlets took,
 *  -Dlaw=true: the outside belts and phase conveyors of model/Blocks.bend (entry_of) in place of RunPrint's own,
 *  and only the rates and supplies of -Drates=7.95 and -Dsupplies=exact,plenty.
 *  -Dsupplies=lumps: some inlets stop for up to 4000 ticks and bring items as fast as they go in between: each inlet by itself,
 *  then all but one, then all, with the others at their rate or with plenty; then 20000 ticks to get going again at
 *  the rate named, and 20000 more in which the print must make all of it (at most 1 in 500 less).
 *  -Dsupplies=flood: as lumps, but afterwards every inlet is always full: what the print can make at most.
 *  -Dsupplies=jitter: the rate named, but in random lumps of 1 to 5 items, for the whole time. This brings less than
 *  model/AnySupply.bend guarantees: what comes while five items wait is lost, and nothing makes up for it.
 *  -Dsupplies=lawful: random supply that keeps the guarantee of model/AnySupply.bend, as in explore/sim2/src/adversary.rs:
 *  at most one item a tick, and one at the latest when the rate asks for it, counted anew after an early item or a full inlet.
 *  Runs silicon print fixtures in the real Mindustry v160.9 headless server.
 *  args: fixture.json...
 *  System properties:
 *    -Dwarmup=120    warm-up seconds before measurement (default 120)
 *    -Dmeasure=600   measurement seconds after warm-up (default 600)
 *    -Dorders=listed,reversed,rand:1,rand:2,rand:3
 */
public class RunSix implements ApplicationListener {
    static final int OX = 20, OY = 20;
    static String[] args;

    static final boolean law = Boolean.getBoolean("law");
    static long curSilicon, curLeakCoal, curLeakSand, curLeakOther;
    static ItemVoid counter;

    public static void main(String[] a) {
        args = a;
        Vars.platform = new Platform(){};
        Vars.net = new mindustry.net.Net(Vars.platform.getNet());
        Log.level = Log.LogLevel.err;
        new HeadlessApplication(new RunSix(), t -> { t.printStackTrace(); System.exit(1); });
    }

    static int sideToDir(String s) {
        return switch (s) {
            case "east" -> 0;
            case "north" -> 1;
            case "west" -> 2;
            case "south" -> 3;
            default -> throw new IllegalArgumentException("unknown side: " + s);
        };
    }

    static Tile outside(Tile t, int dist, int dir) {
        return Vars.world.tile(t.x + dist * Geometry.d4x(dir), t.y + dist * Geometry.d4y(dir));
    }

    public void init() {
        try {
            Core.settings.setDataDirectory(Core.files.absolute(
                System.getProperty("java.io.tmpdir") + "/game-runs-" + ProcessHandle.current().pid()));
            Vars.loadLocales = false;
            Vars.headless = true;
            Vars.loadSettings();
            Vars.init();
            Core.bundle = I18NBundle.createEmptyBundle();
            UI.loadColors();
            Fonts.loadContentIconsHeadless();
            Vars.content.createBaseContent();
            Vars.content.createModContent();
            Vars.content.init();

            counter = new ItemVoid("print-counter") {{
                buildType = () -> new ItemVoidBuild() {
                    @Override public void handleItem(Building source, Item it) {
                        if (it == Items.silicon) curSilicon++;
                        else if (it == Items.coal) curLeakCoal++;
                        else if (it == Items.sand) curLeakSand++;
                        else curLeakOther++;
                    }
                };
            }};
            counter.init();

            int warmup = Integer.getInteger("warmup", 120);
            int measure = Integer.getInteger("measure", 600);
            String[] orders = System.getProperty("orders", "listed,reversed,rand:1,rand:2,rand:3").split(",");

            JsonReader reader = new JsonReader();
            System.out.println("print\trate\tsupply\torder\tmeasured_rate\tlast_min_rate\tleak_coal\tleak_sand\tunpowered\tidle_smelters\ttook\tverdict");

            for (String path : args) {
                JsonValue spec = reader.parse(java.nio.file.Files.readString(java.nio.file.Path.of(path)));
                String name = spec.getString("name");
                double maxRate = spec.getDouble("maxRate");
                double[] rates = Arrays.stream(System.getProperty("rates", "" + maxRate).split(",")).mapToDouble(Double::parseDouble).toArray();
                String[] supplies = System.getProperty("supplies", "exact,plenty").split(",");

                for (double rate : rates) {
                    for (String supply : supplies) {
                        double scale = supply.equals("plenty") ? 2.0 : 1.0;
                        if (supply.equals("lumps") || supply.equals("flood")) {
                            int n = spec.get("inlets").size;
                            List<Integer> victims = new ArrayList<>();
                            for (int j = 0; j < n; j++) victims.add(1 << j);
                            if (n > 2) for (int j = 0; j < n; j++) victims.add(((1 << n) - 1) ^ (1 << j));
                            if (n > 1) victims.add((1 << n) - 1);
                            for (String order : orders) for (int v : victims) for (int o = 0; o < 2; o++)
                                runOne(spec, name, rate, supply, 1.0, order.trim(), 0, 0, v, o == 1);
                            continue;
                        }
                        for (String order : orders) {
                            runOne(spec, name, rate, supply, scale, order.trim(), warmup, measure, 0, false);
                        }
                    }
                }
            }
            System.exit(0);
        } catch (Throwable t) {
            t.printStackTrace();
            System.exit(1);
        }
    }

    void runOne(JsonValue spec, String name, double rate, String supply, double scale,
                String order, int warmup, int measure, int victims, boolean rich) {
        Groups.clear();
        Vars.state.teams = new Teams();
        Groups.bullet.clear();
        Time.clear();
        Time.setInternalTime(0);
        Time.delta = 1f;
        Vars.state.tick = 0;

        int w = spec.getInt("width"), h = spec.getInt("height");
        Vars.world.loadGenerator(w + 40, h + 40, tiles -> tiles.each((x, y) ->
            tiles.set(x, y, new Tile(x, y, Blocks.stone, Blocks.air, Blocks.air))));
        Vars.state.rules = new Rules();
        Vars.state.rules.waves = false;
        Vars.state.set(GameState.State.playing);
        Team team = Team.sharded;

        JsonValue tilesJson = spec.get("tiles");
        int nTiles = tilesJson.size;
        List<Integer> idx = new ArrayList<>(nTiles);
        for (int i = 0; i < nTiles; i++) idx.add(i);
        if (order.equals("reversed")) {
            Collections.reverse(idx);
        } else if (order.startsWith("rand:")) {
            long seed = Long.parseLong(order.substring(5));
            Collections.shuffle(idx, new Random(seed));
        } else if (!order.equals("listed")) {
            throw new IllegalArgumentException("unknown order: " + order);
        }

        List<Building> placed = new ArrayList<>(nTiles);
        for (int i : idx) {
            JsonValue t = tilesJson.get(i);
            Block block = Vars.content.block(t.getString("block"));
            int o = (block.size - 1) / 2;
            Tile tile = Vars.world.tile(OX + t.getInt("x") + o, OY + t.getInt("y") + o);
            tile.setBlock(block, team, t.getInt("rot", 0));
            placed.add(tile.build);
        }
        for (int k = 0; k < nTiles; k++) {
            JsonValue t = tilesJson.get(idx.get(k));
            Building b = placed.get(k);
            int x = t.getInt("x"), y = t.getInt("y");
            if (t.has("item")) {
                b.configureAny(Vars.content.item(t.getString("item")));
            }
            if (t.has("to")) {
                JsonValue to = t.get("to");
                b.configureAny(new Point2(to.getInt(0) - x, to.getInt(1) - y));
            }
            if (t.has("links")) {
                JsonValue ls = t.get("links");
                Point2[] pts = new Point2[ls.size];
                for (int j = 0; j < ls.size; j++) {
                    pts[j] = new Point2(ls.get(j).getInt(0) - x, ls.get(j).getInt(1) - y);
                }
                b.configureAny(pts);
            }
        }

        // Connect print's node(s) to an external PowerSource far away.
        Tile far = Vars.world.tile(3, 3);
        far.setBlock(Blocks.powerSource, team, 0);
        for (JsonValue np : spec.get("nodes")) {
            Building nb = Vars.world.build(OX + np.getInt(0), OY + np.getInt(1));
            nb.power.graph.addGraph(far.build.power.graph);
        }

        // Outlets
        curSilicon = 0; curLeakCoal = 0; curLeakSand = 0; curLeakOther = 0;
        for (JsonValue out : spec.get("outlets")) {
            int dir = sideToDir(out.getString("side"));
            Tile port = Vars.world.tile(OX + out.getInt("x"), OY + out.getInt("y"));
            Tile voidTile = outside(port, 1, dir);
            if (voidTile.block() != Blocks.air) {
                throw new IllegalStateException("outlet blocked at " + voidTile.x + "," + voidTile.y);
            }
            voidTile.setBlock(counter, team, dir);
        }

        // Inlets
        JsonValue inletsJson = spec.get("inlets");
        int nIn = inletsJson.size;
        Building[] entries = new Building[nIn], backs = new Building[nIn];
        Item[] items = new Item[nIn];
        double[] want = new double[nIn], acc = new double[nIn]; int[] took = new int[nIn];
        for (int j = 0; j < nIn; j++) {
            JsonValue in = inletsJson.get(j);
            String itemName = in.getString("item");
            items[j] = Vars.content.item(itemName);
            double itemRate = (itemName.equals("sand") ? 2.0 : 1.0) * rate * scale;
            want[j] = itemRate / 60.0;

            int dir = (sideToDir(in.getString("from")) + 2) % 4;
            Tile port = Vars.world.tile(OX + in.getInt("x"), OY + in.getInt("y"));
            Tile entry = port;
            if (port.block() == Blocks.phaseConveyor) {
                boolean needsBridge = true;
                if (port.build instanceof ItemBridge.ItemBridgeBuild ib) {
                    Tile to = Vars.world.tile(ib.link);
                    if (to != null && to.build != null && to.block() == port.block()
                            && port.relativeTo(to) != (dir + 2) % 4) {
                        needsBridge = false;
                    }
                }
                if (needsBridge) {
                    entry = outside(port, law ? -2 : -3, dir);
                    if (entry.block() != Blocks.air) {
                        throw new IllegalStateException("phase entry blocked at " + entry.x + "," + entry.y);
                    }
                    entry.setBlock(Blocks.phaseConveyor, team, dir);
                    entry.build.configureAny(port.pos());
                    Tile ps = outside(entry, -2, dir);
                    if (ps.block() != Blocks.air) {
                        throw new IllegalStateException("phase power blocked at " + ps.x + "," + ps.y);
                    }
                    ps.setBlock(Blocks.powerSource, team, 0);
                    ps.build.configureAny(entry.pos());
                }
            }
            else if (law) {
                // Blocks.entry_of: a belt that doesn't point inwards, a sorter or a gate gets a belt just outside.
                boolean belt = port.block() instanceof mindustry.world.blocks.distribution.Conveyor;
                if (!belt || port.build.rotation != dir) {
                    entry = outside(port, -1, dir);
                    entry.setBlock(belt ? port.block() : Blocks.titaniumConveyor, team, dir);
                }
            }
            Tile back = outside(entry, -1, dir);
            if (back.block() != Blocks.air) {
                throw new IllegalStateException("inlet back blocked at " + back.x + "," + back.y);
            }
            back.setBlock(Blocks.conveyor, team, dir);
            entries[j] = entry.build;
            backs[j] = back.build;
        }

        Random rng = new Random(order.hashCode() * 31L + victims * 2 + (rich ? 1 : 0) + Integer.getInteger("seed", 0) * 1000003L);
        boolean plenty = supply.equals("flood"), lumps = plenty || supply.equals("lumps"), jitter = supply.equals("jitter"), lawful = supply.equals("lawful");
        int[] habit = new int[nIn]; int legEnd = 0, legStart = 0;
        List<int[]> plan = new ArrayList<>();
        int stopsEnd = 0, start = lumps && rng.nextBoolean() ? 3000 : 0;
        if (lumps) {
            int n = 3 + rng.nextInt(6), at = start;
            for (int k = 0; k < n; k++) {
                int lump = 1 + rng.nextInt(60), pause = 1 + rng.nextInt(new int[]{40, 400, 4000}[rng.nextInt(3)]);
                plan.add(new int[]{at, at + lump, at + lump + pause});
                at += lump + pause;
            }
            stopsEnd = at;
            warmup = 0;
        }
        double[] due = new double[nIn]; int[] lumpOf = new int[nIn];
        for (int j = 0; j < nIn; j++) lumpOf[j] = 1 + rng.nextInt(5);

        int warmupTicks = warmup * 60;
        int measureTicks = measure * 60;
        if (lumps) { warmupTicks = stopsEnd + 20000; measureTicks = 20000; }
        int totalTicks = warmupTicks + measureTicks;
        long silAtStart = 0, silAtLastMin = 0;
        int lastMinStart = totalTicks - 3600;

        for (int t = 1; t <= totalTicks; t++) {
            Time.update();
            Vars.state.tick += 1;
            if (lawful && t > legEnd) {
                legStart = t; legEnd = t + rng.nextInt(new int[]{20, 200, 2000}[rng.nextInt(3)]);
                // 0: only what it must; -1: an item each tick; -n - 1: while fewer than n wait; n: one every n ticks.
                for (int j = 0; j < nIn; j++) {
                    int c = rng.nextInt(8);
                    habit[j] = c < 4 ? 0 : c == 4 ? -1 : c == 5 ? -2 - rng.nextInt(4) : 2 + rng.nextInt(38);
                }
            }
            for (int j = 0; j < nIn; j++) {
                boolean flood = false, off = false;
                if (lumps && t > start && t <= stopsEnd) {
                    if ((victims >> j & 1) == 1) {
                        for (int[] p : plan) if (t > p[0] && t <= p[2]) { flood = t <= p[1]; off = !flood; }
                    }
                    else flood = rich;
                }
                if (plenty && t > stopsEnd) flood = true;
                if (off) { acc[j] = 0; continue; }
                if (flood) acc[j] = 5;
                else if (lawful) {
                    int kind = habit[j];
                    boolean early = kind == -1 || kind < -1 && acc[j] < -kind - 1 || kind > 0 && (t - legStart) % kind == 0;
                    due[j] += want[j];
                    if (due[j] >= 1 - 1e-9) { acc[j] += 1; due[j] -= 1; }
                    else if (early) { acc[j] += 1; due[j] = 0; }
                }
                else if (jitter) {
                    due[j] += want[j];
                    if (due[j] >= lumpOf[j]) { acc[j] += lumpOf[j]; due[j] -= lumpOf[j]; lumpOf[j] = 1 + rng.nextInt(5); }
                }
                else acc[j] += want[j];
                while (acc[j] >= 1.0 && entries[j].acceptItem(backs[j], items[j])) {
                    entries[j].handleItem(backs[j], items[j]);
                    acc[j] -= 1.0;
                    if (t > warmupTicks) took[j]++;
                }
                acc[j] = Math.min(acc[j], Integer.getInteger("waiting", 5));
                if (lawful && acc[j] >= 5) due[j] = 0;
            }
            Groups.updatePooling();
            Groups.bullet.updatePhysics();
            Groups.unit.updatePhysics();
            Groups.all.update();
            Groups.powerGraph.each(g -> g.update());
            Groups.build.update();
            Groups.bullet.update();
            Groups.bullet.collide();

            if (t == warmupTicks) silAtStart = curSilicon;
            if (t == lastMinStart) silAtLastMin = curSilicon;
        }

        double measuredRate = (curSilicon - silAtStart) / (measureTicks / 60.0);
        double lastMinRate = (curSilicon - silAtLastMin) / 60.0;

        int unpowered = 0, idleSmelters = 0;
        for (int i = 0; i < nTiles; i++) {
            JsonValue t = tilesJson.get(i);
            Building b = Vars.world.build(OX + t.getInt("x"), OY + t.getInt("y"));
            boolean receivingPhase = b instanceof ItemBridge.ItemBridgeBuild ib && ib.link == -1;
            if (!receivingPhase && b.block.consPower != null && b.power.status < 0.99f) unpowered++;
            if (b instanceof GenericCrafter.GenericCrafterBuild && b.efficiency < 0.5f) idleSmelters++;
        }

        long totalLeaks = curLeakCoal + curLeakSand + curLeakOther;
        String verdict;
        if (totalLeaks > 0) verdict = "FAIL(leak)";
        else if (unpowered > 0) verdict = "FAIL(unpowered)";
        else if (lumps ? measuredRate < rate * 0.998 : measuredRate < rate * 0.99) verdict = "FAIL(low_rate)";
        else if (lastMinRate < rate * 0.95) verdict = "FAIL(jammed)";
        else verdict = "PASS";

        System.out.printf(Locale.ROOT, "%s\t%.2f\t%s\t%s\t%.4f\t%.4f\t%d\t%d\t%d\t%d\t%s\t%s%n",
            name, rate, lumps ? supply + ":" + Integer.toBinaryString(victims) + (rich ? "+" : "") : supply, order, measuredRate, lastMinRate,
            curLeakCoal, curLeakSand, unpowered, idleSmelters, rates(items, took, measureTicks / 60), verdict);
    }

    static String rates(Item[] items, int[] took, int measure) {
        StringBuilder s = new StringBuilder();
        for (int j = 0; j < took.length; j++) s.append(j > 0 ? " " : "").append(items[j].name).append(' ').append(String.format(Locale.ROOT, "%.4f", took[j] / (double) measure));
        return s.toString();
    }
}
