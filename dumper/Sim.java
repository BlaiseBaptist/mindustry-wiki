import arc.*;
import arc.backend.headless.*;
import arc.struct.*;
import arc.util.*;
import arc.util.serialization.*;
import arc.math.geom.Geometry;
import mindustry.*;
import mindustry.content.*;
import mindustry.core.*;
import mindustry.game.*;
import mindustry.gen.*;
import mindustry.type.*;
import mindustry.world.*;
import java.util.*;

/** Runs a generated factory blueprint inside the real game simulation and reports its output rate.
 *  args: schematic-base64-file ports-json seconds
 *  -Dverify=true checks that outputs meet their labels and all blocks have power.
 *  -DrealPhase=true feeds fast Serpulo inlets through external phase links.
 *  A phase inlet that refuses a conveyor is always fed that way.
 *  Generator exports use only their own power during measurement.
 *  startupSeconds in the fixture (or -Dstartup) sets temporary grid power.
 *  -Dprime=water,pyratite,… fills generator buffers once instead.
 *  -Dplanet=erekir checks planet compatibility even for old, untagged exports.
 *  -Dplanet=any selects the game's mixed-planet rules for placement checks.
 *  -DplayerPlans=true validates the imported schematic with the player placement planner.
 *  Use a long, cycle-aligned sample window for exact rates. */
public class Sim implements ApplicationListener {
    static String[] args;
    static boolean erekir;
    static class Meter {
        final String name;
        final String kind;
        final double target;
        final boolean atLeast;
        final Tile port;
        Tile out;
        Liquid liquid;
        double received, atHalf;

        Meter(JsonValue spec, int ox, int oy, Team team) {
            this(spec.name, spec.getString("kind"), spec.getDouble("rate", 0),
                spec.getBoolean("atLeast", false), spec, ox, oy, team);
        }

        Meter(String name, String kind, double target, boolean atLeast, JsonValue spec, int ox, int oy, Team team) {
            this.name = name;
            this.kind = kind;
            this.target = target;
            this.atLeast = atLeast;
            port = at(spec.get("at"), ox, oy);
            switch (kind) {
                case "item" -> {
                    Item expected = Vars.content.item(name);
                    // Accept every item so a misrouted item fails the test instead of hiding.
                    var counter = new mindustry.world.blocks.sandbox.ItemVoid("sim-counter-" + name + "-" + port.pos()) {{
                        buildType = () -> new ItemVoidBuild() {
                            @Override public void handleItem(Building source, Item it) {
                                if (it != expected) throw new IllegalStateException(name + " OUT carried " + it.name);
                                received++;
                            }
                        };
                    }};
                    counter.init();
                    attach(outside(port, 1, portDirection(port, spec, false)), counter, team, port.build.rotation);
                }
                case "liquid" -> {
                    liquid = Vars.content.liquid(name);
                    out = outside(port, 1, portDirection(port, spec, false));
                    attach(out, erekir ? Blocks.reinforcedLiquidRouter : Blocks.liquidRouter, team, port.build.rotation);
                }
                case "unit" -> {
                    if (spec.getBoolean("naval", false)) {
                        // Place just the water a player must leave at the marked naval exit.
                        Tile edge = at(spec.get("mark"), ox, oy);
                        int dx = Geometry.d4x(port.build.rotation), dy = Geometry.d4y(port.build.rotation);
                        for (int i = 1; i <= 5; i++) for (int j = -4; j <= 4; j++) {
                            Vars.world.tile(edge.x + i * dx + j * dy, edge.y + i * dy + j * dx)
                                .setFloor((mindustry.world.blocks.environment.Floor)Blocks.water);
                        }
                    }
                    if (port.build.front() != null && port.build.front().tile.solid()) {
                        throw new IllegalStateException(name + " unit OUT is blocked by " + port.build.front().block.name);
                    }
                }
                default -> throw new IllegalArgumentException("unknown outlet kind " + kind);
            }
        }

        void sampleLiquid() {
            if (liquid == null) return;
            received += out.build.liquids.get(liquid);
            for (Liquid other : Vars.content.liquids()) if (other != liquid && (out.build.liquids.get(other) > 1e-4f ||
                    erekir && port.build.liquids.get(other) > 1e-4f)) {
                throw new IllegalStateException(name + " OUT carried " + other.name);
            }
            out.build.liquids.clear();
        }

        boolean atUnitExit(Unit u) {
            var b = port.build;
            float d = b.block.size * Vars.tilesize / 2f;
            return u.within(b.x + Geometry.d4x(b.rotation) * d, b.y + Geometry.d4y(b.rotation) * d, Vars.tilesize);
        }
    }

    record LiquidFeed(String name, Building source, Building port, Liquid liquid, float rate) {}
    static Tile at(JsonValue xy, int ox, int oy) {
        return Vars.world.tile(ox + xy.getInt(0), oy + xy.getInt(1));
    }
    static Iterable<JsonValue> inlets(JsonValue group) {
        return group.isArray() ? group : List.of(group); // old fixture exports had one port object per resource
    }
    static Tile outside(Tile port, int sign) {
        return outside(port, sign, port.build.rotation);
    }
    static int portDirection(Tile port, JsonValue spec, boolean input) {
        // Non-rotating blocks lose their encoded byte rotation in toPlans.
        // Connect test equipment from the same labeled side a player uses.
        int side = switch (spec.getString(input ? "from" : "side", "")) {
            case "east" -> 0;
            case "north" -> 1;
            case "west" -> 2;
            case "south" -> 3;
            default -> -1;
        };
        return Boolean.getBoolean("playerPlans") && side >= 0 ? (side + (input ? 2 : 0)) % 4 : port.build.rotation;
    }
    static Tile outside(Tile port, int sign, int dir) {
        return Vars.world.tile(port.x + sign * Geometry.d4x(dir), port.y + sign * Geometry.d4y(dir));
    }
    static void attach(Tile tile, Block block, Team team, int dir) {
        if (tile.block() != Blocks.air) throw new IllegalArgumentException("port blocked by " + tile.block().name + " at " + tile.x + "," + tile.y);
        tile.setBlock(block, team, dir);
    }
    public static void main(String[] a) { args = a; Vars.platform = new Platform(){}; Vars.net = new mindustry.net.Net(Vars.platform.getNet()); Log.level = Log.LogLevel.err; new HeadlessApplication(new Sim(), t -> { t.printStackTrace(); System.exit(1); }); }

    static void checkSiliconBlock(Block block, int size, int items) {
        int cost = 0;
        for (var req : block.requirements) cost += req.amount;
        if (block.size != size || cost != items)
            throw new IllegalStateException("silicon proof needs updated game data for " + block.name);
    }

    // Fixed external interface for the direct silicon proof. Derive the score
    // from the imported blocks, never from tags or the generator's estimates.
    static JsonValue siliconTrial(Schematic s) {
        // Check even alternatives absent from this candidate: a cheaper rival
        // block in another game version would invalidate the lower bound.
        checkSiliconBlock(Blocks.siliconSmelter, 2, 55);
        checkSiliconBlock(Blocks.powerNode, 1, 8);
        checkSiliconBlock(Blocks.conveyor, 1, 1);
        checkSiliconBlock(Blocks.titaniumConveyor, 1, 3);
        int left = s.width, bottom = s.height, right = -1, top = -1, cost = 0;
        int nx = -1, ny = -1, machines = 0, conveyors = 0, premium = 0;
        var belts = new HashSet<String>();
        var occupied = new HashSet<String>();
        for (var t : s.tiles) {
            if (t.block == Blocks.siliconSmelter) machines++;
            else if (t.block == Blocks.powerNode) {
                if (nx != -1) throw new IllegalArgumentException("expected one grid connection");
                nx = t.x; ny = t.y;
            } else if (t.block == Blocks.conveyor || t.block == Blocks.titaniumConveyor) {
                conveyors++;
                if (t.block == Blocks.titaniumConveyor) premium += 2;
                if (t.rotation == 0) belts.add(t.x + "," + t.y);
            } else throw new IllegalArgumentException("unsupported block " + t.block);
            for (var req : t.block.requirements) cost += req.amount;
            // The supported blocks are 1x1 or 2x2 (anchor at lower left).
            for (int x = t.x; x < t.x + t.block.size; x++) for (int y = t.y; y < t.y + t.block.size; y++) {
                if (x < 0 || x >= s.width || y < 0 || y >= s.height || !occupied.add(x + "," + y))
                    throw new IllegalArgumentException("invalid footprint");
                left = Math.min(left, x); right = Math.max(right, x);
                bottom = Math.min(bottom, y); top = Math.max(top, y);
            }
        }
        if (machines < 1 || nx < 0 || right <= left || !belts.contains(left + "," + bottom) ||
            !belts.contains(left + "," + (bottom + 1)) || !belts.contains(right + "," + bottom))
            throw new IllegalArgumentException("missing machine, power node or directed silicon ports");
        int width = right - left + 1, height = top - bottom + 1;
        System.out.printf("SILICON %d %d %d %d %d %d %d%n", width, height, cost,
            machines, conveyors, width * height - occupied.size(), premium);
        return new JsonReader().parse("""
            {"ports":{"items":{"coal":[{"at":[%d,%d],"rate":1.5,"from":"west"}],
                              "sand":[{"at":[%d,%d],"rate":3,"from":"west"}]},
             "products":{"silicon":{"kind":"item","at":[%d,%d],"side":"east","rate":1.5}},
             "node":[%d,%d],"excess":null}}
            """.formatted(left, bottom, left, bottom + 1, right, bottom, nx, ny));
    }

    public void init() {
        try {
            Core.settings.setDataDirectory(Core.files.local("build/tmpconfig")); Vars.loadLocales = false; Vars.headless = true; Vars.loadSettings(); Vars.init();
            Core.bundle = I18NBundle.createBundle(new arc.files.Fi("vendor/assets/bundles/bundle"), Locale.ROOT);
            UI.loadColors(); mindustry.ui.Fonts.loadContentIconsHeadless(); Vars.content.createBaseContent(); Vars.content.createModContent(); Vars.content.init();
            Schematic s = Schematics.readBase64(new String(java.nio.file.Files.readAllBytes(java.nio.file.Path.of(args[0]))).trim());
            JsonValue spec = Boolean.getBoolean("siliconTrial") ? siliconTrial(s) :
                new JsonReader().parse(new String(java.nio.file.Files.readAllBytes(java.nio.file.Path.of(args[1]))));
            int secs = Integer.parseInt(args[2]);
            int ox = 30, oy = 30;
            Vars.world.loadGenerator(s.width + 80, s.height + 80, tiles -> tiles.each((x, y) -> tiles.set(x, y, new Tile(x, y, Blocks.stone, Blocks.air, Blocks.air))));
            Vars.state.rules = new Rules();
            // -Dplanet also validates older schematics without planet metadata.
            JsonValue ports = spec.get("ports");
            erekir = "erekir".equals(System.getProperty("planet", ports.getString("planet", "serpulo")));
            if ("any".equals(System.getProperty("planet"))) Vars.state.rules.planet = Planets.sun;
            if (erekir) {
                Planets.erekir.applyRules(Vars.state.rules);
                Vars.state.rules.planet = Planets.erekir;
                // The clean test world is fully scouted so the import can
                // be placed without a unit running ahead to reveal it.
                Vars.state.rules.fog = false;
                // The planet's raw environment mask alone does not exclude
                // Serpulo logistics. Check the block's planet membership too.
                for (var st : s.tiles) if (!st.block.databaseTabs.contains(Planets.erekir) ||
                        !st.block.isPlaceable() || !st.block.supportsEnv(Vars.state.rules.env)) {
                    throw new IllegalStateException(st.block.name + " is not buildable on Erekir");
                }
                System.out.println("Erekir block check: ok");
            }
            Vars.state.rules.waves = false;
            Vars.state.rules.unitCap = 100;
            Vars.state.set(GameState.State.playing);
            Team team = Team.sharded;
            if (Boolean.getBoolean("playerPlans")) {
                // Desktop and mobile both turn a pasted schematic into these build plans.
                // This checks a larger import against that path rather than just setBlock.
                var plans = new Schematics().toPlans(s, ox + s.width / 2, oy + s.height / 2, true);
                if (plans.size != s.tiles.size) throw new IllegalStateException("placement planner filtered blocks from imported schematic");
                for (var p : plans) {
                    if (!p.placeable(team)) throw new IllegalStateException("cannot place " + p.block.name + " at " + p.x + "," + p.y);
                    p.tile().setBlock(p.block, team, p.rotation);
                }
                for (var p : plans) if (p.config != null) p.build().configureAny(p.config);
                System.out.printf("Player placement plans: %d/%d blocks (%dx%d)%n", plans.size, s.tiles.size, s.width, s.height);
            } else {
                for (var st : s.tiles) Vars.world.tile(ox + st.x, oy + st.y).setBlock(st.block, team, st.rotation);
                for (var st : s.tiles) { var b = Vars.world.build(ox + st.x, oy + st.y); if (b != null && st.config != null) b.configureAny(st.config); }
            }
            var itemPorts = new ArrayList<JsonValue>();
            var rawNames = new ArrayList<String>();
            var vaultFeedList = new ArrayList<Boolean>();
            for (JsonValue group : ports.get("items")) for (JsonValue in : inlets(group)) {
                itemPorts.add(in);
                rawNames.add(group.name);
                vaultFeedList.add(false);
            }
            if (ports.has("inputVaults")) for (JsonValue v : ports.get("inputVaults")) {
                for (JsonValue entry : v.get("items")) {
                    var synth = new JsonValue(JsonValue.ValueType.object);
                    // A JsonValue can only have one parent; reusing it would share the first entry's rate.
                    var point = new JsonValue(JsonValue.ValueType.array);
                    point.addChild("x", new JsonValue(v.get("at").getInt(0)));
                    point.addChild("y", new JsonValue(v.get("at").getInt(1)));
                    synth.addChild("at", point);
                    synth.addChild("rate", new JsonValue(entry.asDouble()));
                    synth.addChild("vault", new JsonValue(true));
                    itemPorts.add(synth);
                    rawNames.add(entry.name);
                    vaultFeedList.add(true);
                }
            }
            String[] raws = rawNames.toArray(String[]::new);
            boolean[] vaultFeed = new boolean[raws.length];
            for (int j = 0; j < raws.length; j++) vaultFeed[j] = vaultFeedList.get(j);
            float[] want = new float[raws.length], acc = new float[raws.length]; int[] fed = new int[raws.length];
            Building[] entries = new Building[raws.length], belts = new Building[raws.length];
            float feedScale = Float.parseFloat(System.getProperty("feed", "1.0"));
            // -Dskew=sand:20,coal:0 multiplies those inlet feeds for the first quarter of the run.
            // Normal feeds return afterwards, so -Dverify checks that the factory recovers.
            var skew = new HashMap<String, Float>();
            for (String part : System.getProperty("skew", "").split(",")) if (part.contains(":")) {
                String[] kv = part.split(":");
                skew.put(kv[0], Float.parseFloat(kv[1]));
            }
            boolean realPhase = Boolean.getBoolean("realPhase") && !erekir;
            if (realPhase && ports.has("generation")) throw new IllegalArgumentException("the phase test feeder supplies sandbox power");
            var clearances = new HashSet<Integer>();
            {
                for (var group : ports.get("products")) {
                    Iterable<JsonValue> outlets = group.has("outlets") ? group.get("outlets") : List.of(group);
                    for (var outlet : outlets) {
                        var tile = at(outlet.get("at"), ox, oy);
                        int facing = portDirection(tile, outlet, false);
                        if (outlet.getString("kind").equals("unit")) {
                            var edge = at(outlet.get("mark"), ox, oy);
                            int span = Math.min(3, (tile.block().size - 1) / 2);
                            for (int d = 1; d <= 4; d++) for (int w = -span; w <= span; w++)
                                clearances.add(outside(outside(edge, d, facing), w, (facing + 1) % 4).pos());
                        } else clearances.add(outside(tile, 1, facing).pos());
                    }
                }
                for (var inlet : itemPorts) {
                    var tile = at(inlet.get("at"), ox, oy);
                    clearances.add(outside(tile, -1, portDirection(tile, inlet, true)).pos());
                }
                // External phase feeders must leave space for the liquid
                // connections installed later, including their backing tile.
                if (ports.has("liquids")) for (JsonValue group : ports.get("liquids")) for (JsonValue in : inlets(group)) {
                    Tile port = at(in.get("at"), ox, oy);
                    clearances.add(outside(port, -1, portDirection(port, in, true)).pos());
                }
            }
            for (int j = 0; j < raws.length; j++) {
                JsonValue in = itemPorts.get(j);
                Tile port = at(in.get("at"), ox, oy);
                if (vaultFeed[j]) {
                    entries[j] = port.build;
                    belts[j] = port.build;
                    want[j] = in.getFloat("rate") * feedScale / 60f;
                    continue;
                }
                int dir = portDirection(port, in, true);
                Tile entry = port;
                // Build an external powered phase hop, not a source that
                // injects directly into the marked router or conveyor.
                // A phase bridge takes a conveyor's items only if it links away from that side.
                // Anything else can only be fed the way a player would: by another phase bridge.
                boolean bridgeOnly = false;
                if (!erekir && !ports.has("generation") && port.build instanceof mindustry.world.blocks.distribution.ItemBridge.ItemBridgeBuild b
                        && port.block() == Blocks.phaseConveyor) {
                    Tile to = Vars.world.tile(b.link);
                    bridgeOnly = to == null || to.build == null || to.block() != port.block()
                        || port.relativeTo(to) == (dir + 2) % 4;
                }
                if (bridgeOnly || realPhase && in.getDouble("rate") > 11) {
                    Tile receive = port;
                    if (port.block() != Blocks.phaseConveyor) {
                        receive = outside(port, -1, dir);
                        attach(receive, Blocks.phaseConveyor, team, dir);
                    }
                    // Approach along the labeled face even when an aisle
                    // needs a longer hop. Keep every new test block clear of
                    // unit exits and other inlets.
                    Tile source = null;
                    for (int dist = 2; dist <= 12 && source == null; dist++) {
                        Tile candidate = outside(receive, -dist, dir), feed = outside(candidate, -1, dir);
                        if (candidate.block() != Blocks.air || feed.block() != Blocks.air ||
                            clearances.contains(candidate.pos()) || clearances.contains(feed.pos())) continue;
                        boolean adjacent = false;
                        for (int side = 0; side < 4; side++) if (outside(candidate, 1, side).block() != Blocks.air) adjacent = true;
                        if (adjacent) continue;
                        for (int x = candidate.x - 6; x <= candidate.x + 6 && source == null; x++) {
                            for (int y = candidate.y - 6; y <= candidate.y + 6 && source == null; y++) {
                                Tile tile = Vars.world.tile(x, y);
                                if (tile == null || tile == candidate || tile == feed || tile.block() != Blocks.air ||
                                    clearances.contains(tile.pos())) continue;
                                if (Math.hypot(x - candidate.x, y - candidate.y) <= 6 &&
                                    Math.hypot(x - receive.x, y - receive.y) <= 6) { entry = candidate; source = tile; }
                            }
                        }
                    }
                    if (source == null) throw new IllegalStateException("no clear phase feed behind " + receive);
                    attach(entry, Blocks.phaseConveyor, team, dir);
                    entry.build.configureAny(receive.pos());
                    attach(source, Blocks.powerSource, team, 0);
                    source.build.configureAny(entry.pos());
                    // Powering the layout's own bridge would hide a missing power link.
                    if (realPhase) source.build.configureAny(receive.pos());
                }
                Tile back = outside(entry, -1, dir);
                entries[j] = entry.build;
                attach(back, erekir ? Blocks.duct : Blocks.conveyor, team, dir);
                belts[j] = back.build;
                want[j] = in.getFloat("rate") * feedScale / 60f;
            }
            var liquids = new ArrayList<LiquidFeed>();
            if (ports.has("liquids")) for (JsonValue group : ports.get("liquids")) for (JsonValue in : inlets(group)) {
                Tile port = at(in.get("at"), ox, oy);
                int dir = portDirection(port, in, true);
                Tile back = outside(port, -1, dir);
                attach(back, erekir ? Blocks.reinforcedConduit : Blocks.pulseConduit, team, dir);
                liquids.add(new LiquidFeed(group.name, back.build, port.build, Vars.content.liquid(group.name), in.getFloat("rate") * feedScale));
            }
            if (!ports.get("excess").isNull() && !Boolean.getBoolean("blockExcess")) {
                Tile ep = at(ports.get("excess"), ox, oy);
                int es = switch (ports.getString("excessSide", "")) {
                    case "east" -> 0; case "north" -> 1; case "west" -> 2; case "south" -> 3; default -> -1;
                };
                attach(es >= 0 && Boolean.getBoolean("playerPlans") ? outside(ep, 1, es) : outside(ep, 1), Blocks.itemVoid, team, 0);
            }
            if (ports.has("excesses")) {
                JsonValue esides = ports.get("excessSides");
                JsonValue ex = ports.get("excesses");
                for (int j = 0; j < ex.size; j++) {
                    Tile ep = at(ex.get(j), ox, oy);
                    int es = esides != null && j < esides.size ? switch (esides.get(j).asString()) {
                        case "east" -> 0; case "north" -> 1; case "west" -> 2; case "south" -> 3; default -> -1;
                    } : -1;
                    attach(es >= 0 && Boolean.getBoolean("playerPlans") ? outside(ep, 1, es) : outside(ep, 1), Blocks.itemVoid, team, 0);
                }
            }
            var liquidByproducts = new ArrayList<Meter>();
            if (ports.has("byproducts")) for (JsonValue exit : ports.get("byproducts")) {
                boolean liquid = exit.getBoolean("liquid", false);
                if (erekir && liquid) {
                    liquidByproducts.add(new Meter(exit.get("resources").getString(0), "liquid", 0, true, exit, ox, oy, team));
                } else {
                    attach(outside(at(exit.get("at"), ox, oy), 1), liquid ? Blocks.liquidVoid : Blocks.itemVoid, team, 0);
                }
            }
            var meters = new ArrayList<Meter>();
            for (JsonValue exit : ports.get("products")) {
                if (exit.has("outlets")) for (JsonValue p : exit.get("outlets")) {
                    meters.add(new Meter(exit.name, p.getString("kind"), p.getDouble("rate"),
                        p.getBoolean("atLeast", false), p, ox, oy, team));
                } else meters.add(new Meter(exit, ox, oy, team));
            }
            var unitMeters = meters.stream().filter(m -> m.kind.equals("unit")).toList();
            var boostTargets = new ArrayList<Building>();
            JsonValue boost = ports.get("overdrive");
            if (boost != null) for (JsonValue point : boost.get("targets")) boostTargets.add(at(point, ox, oy).build);
            int[] unboostedTicks = new int[boostTargets.size()];
            var finished = new Seq<Unit>();
            if (ports.has("seeds")) for (JsonValue seed : ports.get("seeds")) {
                Building b = at(seed.get("craftAt"), ox, oy).build;
                String res = seed.getString("res");
                int amount = seed.getInt("amount");
                if (seed.getBoolean("liquid")) b.liquids.add(Vars.content.liquid(res), amount);
                else b.items.add(Vars.content.item(res), amount);
            }
            // power
            JsonValue generation = ports.get("generation");
            mindustry.world.blocks.power.PowerGraph graph = null;
            int startupSeconds = Integer.getInteger("startup", spec.getInt("startupSeconds", 0));
            Tile startupPower = null;
            if (generation != null) {
                if (startupSeconds > 0) {
                    if (startupSeconds >= secs / 2) throw new IllegalArgumentException("startup must finish before measurement");
                    if (erekir) {
                        startupPower = at(ports.get("powerFeed"), ox, oy);
                        attach(startupPower, Blocks.powerSource, team, 0);
                    } else {
                        Tile node = at(ports.get("node"), ox, oy);
                        for (int dx = -4; dx <= 4 && startupPower == null; dx++) for (int dy = -4; dy <= 4; dy++) {
                            if (dx * dx + dy * dy > 25) continue;
                            var tile = Vars.world.tile(node.x + dx, node.y + dy);
                            if (tile.block() == Blocks.air) { startupPower = tile; break; }
                        }
                        if (startupPower == null) throw new IllegalStateException("no room for startup power");
                        attach(startupPower, Blocks.powerSource, team, 0);
                        startupPower.build.configureAny(node.pos());
                    }
                }
                for (String name : System.getProperty("prime", "").split(",")) if (!name.isEmpty()) {
                    var item = Vars.content.item(name);
                    var liquid = Vars.content.liquid(name);
                    for (var st : s.tiles) if (st.block instanceof mindustry.world.blocks.power.PowerGenerator) {
                        var b = Vars.world.build(ox + st.x, oy + st.y);
                        if (item != null && b.items != null) b.items.add(item, b.block.itemCapacity);
                        else if (liquid != null && b.liquids != null) b.liquids.add(liquid, b.block.liquidCapacity);
                        else throw new IllegalArgumentException("cannot prime " + st.block.name + " with " + name);
                    }
                }
            } else if (erekir && ports.has("powerFeed")) {
                // Use adjacency to the indicated beam node. No sandbox
                // PowerNode links may conceal a disconnected beam network.
                attach(at(ports.get("powerFeed"), ox, oy), Blocks.powerSource, team, 0);
            } else if (!ports.get("node").isNull()) {
                int nx = ox + ports.get("node").getInt(0), ny = oy + ports.get("node").getInt(1);
            // power source: nearest empty tile to the first node, linked like a player would
                Tile ps = null;
                for (int r = 1; r < 6 && ps == null; r++) for (int dx = -r; dx <= r && ps == null; dx++) for (int dy = -r; dy <= r && ps == null; dy++) { Tile t = Vars.world.tile(nx + dx, ny + dy); if (t != null && t.block() == Blocks.air) ps = t; }
                ps.setBlock(Blocks.powerSource, team, 0); ps.build.configureAny(Vars.world.build(nx, ny).pos());
            }
            // Warm up in the first half; report throughput only for the second half.
            int T = secs * 60, half = T / 2; int[] fedHalf = null;
            double[] liquidFed = new double[liquids.size()];
            double generated = 0, demand = 0;
            for (int i = 0; i < T; i++) {
                if (startupPower != null && i == startupSeconds * 60) startupPower.remove();
                Time.delta = 1f; Time.time += 1f; Vars.state.tick += 1;
                for (int j = 0; j < raws.length; j++) {
                    acc[j] += want[j] * (i < T / 4 ? skew.getOrDefault(raws[j], 1f) : 1f);
                    Item it = Vars.content.item(raws[j]);
                    while (acc[j] >= 1f && entries[j].acceptItem(belts[j], it)) {
                        entries[j].handleItem(belts[j], it);
                        acc[j] -= 1f;
                        fed[j]++;
                    }
                    acc[j] = Math.min(5f, acc[j]);
                }
                for (int j = 0; j < liquids.size(); j++) {
                    var f = liquids.get(j);
                    float amount = Math.min(f.rate / 60f, f.port.block.liquidCapacity - f.port.liquids.get(f.liquid));
                    if (amount > 0 && f.port.acceptLiquid(f.source, f.liquid)) {
                        f.port.handleLiquid(f.source, f.liquid, amount);
                        if (i >= half) liquidFed[j] += amount;
                    }
                }
                Groups.update(); Groups.powerGraph.each(g -> g.update());
                if (generation != null && i >= half) {
                    graph = at(ports.get("node"), ox, oy).build.power.graph;
                    generated += graph.getLastPowerProduced();
                    demand += graph.getLastPowerNeeded();
                }
                if (boost != null && i >= half) for (int j = 0; j < boostTargets.size(); j++) {
                    if (boostTargets.get(j).timeScale() + 0.001 < boost.getFloat("mult")) unboostedTicks[j]++;
                }
                for (var meter : meters) meter.sampleLiquid();
                for (var meter : liquidByproducts) meter.sampleLiquid();
                if (!unitMeters.isEmpty()) {
                    Groups.unit.each(u -> {
                        for (var meter : unitMeters) if (meter.atUnitExit(u)) {
                            if (!u.type.name.equals(meter.name)) throw new IllegalStateException(meter.name + " OUT spawned " + u.type.name);
                            meter.received++;
                            finished.add(u);
                            return;
                        }
                        throw new IllegalStateException("unit spawned away from its marked OUT: " + u.type.name);
                    });
                    finished.each(Unit::remove);
                    finished.clear();
                }
                for (int j = 0; j < raws.length; j++) {
                    if (!vaultFeed[j] && entries[j].items.total() != entries[j].items.get(Vars.content.item(raws[j]))) {
                        throw new IllegalStateException("mixed input for " + raws[j] + ": " + entries[j].items);
                    }
                }
                if (i == half - 1) {
                    fedHalf = fed.clone();
                    for (var meter : meters) meter.atHalf = meter.received;
                    for (var meter : liquidByproducts) meter.atHalf = meter.received;
                }
            }
            boolean verify = Boolean.getBoolean("verify");
            int rateProblems = 0;
            if (generation != null) {
                double gross = generated * 60 / (T - half), draw = demand * 60 / (T - half);
                System.out.printf(Locale.ROOT, "RESULT power gross=%.3f draw=%.3f net=%.3f power/s (rated %.3f gross, %.3f net)%n",
                    gross, draw, gross - draw, generation.getDouble("gross"), generation.getDouble("net"));
                if (verify && (gross < .98 * generation.getDouble("gross") ||
                    gross - draw < generation.getDouble("net") - .02 * generation.getDouble("gross"))) rateProblems++;
                for (JsonValue point : ports.get("powered")) {
                    var b = at(point, ox, oy).build;
                    if (b.power.graph != graph) {
                        System.out.println("disconnected from marked grid: " + b.block.name + " at " + b.tile);
                        rateProblems++;
                    }
                }
            }
            if (boost != null) {
                int maxUnboosted = java.util.Arrays.stream(unboostedTicks).max().orElse(0);
                double uptime = 1 - maxUnboosted / (double)(T - half);
                // The effect can expire a tick before the next projector pulse,
                // depending on building update order. Check full-window uptime
                // using the same tolerance as the production rate.
                System.out.printf(Locale.ROOT, "overdrive %.2f%% minimum uptime across %d buildings%n", uptime * 100, boostTargets.size());
                if (verify && uptime < .98) rateProblems++;
            }
            for (var m : meters) {
                double measured = (m.received - m.atHalf) * 60 / (T - half);
                System.out.printf(Locale.ROOT, "RESULT product=%s total=%.3f measured=%.3f rate=%.6f/s (asked %.6f/s)%n",
                    m.name, m.received, m.received - m.atHalf, measured, m.target);
                // Allow 2% under the target. Above an exact label, allow one item or
                // unit delivery to fall across the measurement boundary. Liquids are
                // continuous; allow 0.05% for pumps that run a hair over their rating
                // (Water Extractors read 30.005 units/s on a 30 units/s label).
                double over = m.kind.equals("liquid") ? m.target * .0005 : Math.max(m.target * .00001, 60.0 / (T - half));
                if (verify && (measured < m.target * .98 || !m.atLeast && measured > m.target + over)) {
                    System.out.println("rate mismatch at " + m.name + " OUT (" + (m.atLeast ? "minimum" : "exact") + ")");
                    rateProblems++;
                }
            }
            for (int i = 0; i < raws.length; i++) System.out.println("fed " + raws[i] + " " + Strings.autoFixed((fed[i] - fedHalf[i]) / (float)(T - half) * 60f, 3) + "/s (asked " + Strings.autoFixed(want[i] * 60f, 3) + ")");
            for (int j = 0; j < liquids.size(); j++) {
                var f = liquids.get(j);
                System.out.printf(Locale.ROOT, "fed %s %.3f/s (asked %.3f)%n", f.name, liquidFed[j] * 60 / (T - half), f.rate);
            }
            for (var m : liquidByproducts) System.out.printf(Locale.ROOT, "byproduct %s %.6f/s%n",
                m.name, (m.received - m.atHalf) * 60 / (T - half));
            // Per-crafter efficiency and all powered blocks, including phase conveyors.
            ObjectIntMap<String> unpowered = new ObjectIntMap<>(), idle = new ObjectIntMap<>(), total = new ObjectIntMap<>();
            int powerProblems = 0;
            for (var st : s.tiles) {
                var b = Vars.world.build(ox + st.x, oy + st.y);
                if (b.block.consPower != null && b.power.status < 0.99f) powerProblems++;
                if (b instanceof mindustry.world.blocks.production.GenericCrafter.GenericCrafterBuild || b instanceof mindustry.world.blocks.production.Separator.SeparatorBuild || b instanceof mindustry.world.blocks.units.UnitBlock.UnitBuild) {
                    total.increment(st.block.name);
                    if (b.power != null && b.power.status < 0.99f) unpowered.increment(st.block.name);
                    if (b.efficiency < 0.5f) idle.increment(st.block.name);
                }
                if (b instanceof mindustry.world.blocks.storage.StorageBlock.StorageBuild v && st.block == Blocks.vault) System.out.println("vault@" + st.x + "," + st.y + " " + v.items);
            }
            if (System.getProperty("debug") != null) for (var st : s.tiles) { var b = Vars.world.build(ox + st.x, oy + st.y); if (b != null && b.block == Blocks.powerNode) System.out.println("  node@" + st.x + "," + st.y + " cfg=" + java.util.Arrays.toString((Object[])st.config) + " links=" + b.power.links.size + " graph=" + b.power.graph.all.size); if (b != null && b.block == Blocks.powerNode && st.config instanceof arc.math.geom.Point2[] pts) for (var pt : pts) { var o = Vars.world.build(ox + st.x + pt.x, oy + st.y + pt.y); System.out.println("     -> " + pt + " " + (o == null ? "null" : o.block.name) + " valid=" + (o != null && ((mindustry.world.blocks.power.PowerNode)Blocks.powerNode).linkValid(b, o)) + " linked=" + (o != null && b.power.links.contains(o.pos()))); } }
            if (System.getProperty("debug") != null) for (var st : s.tiles) { var b = Vars.world.build(ox + st.x, oy + st.y); if (b != null && b.items != null) System.out.println("  " + st.block.name + "@" + st.x + "," + st.y + " r" + st.rotation + " " + b.items + (b.power != null ? " pw=" + b.power.status : "")); }
            if (System.getProperty("debug") != null) for (var st : s.tiles) { var b = Vars.world.build(ox + st.x, oy + st.y); if (b != null && b.liquids != null) System.out.println("  " + st.block.name + "@" + st.x + "," + st.y + " r" + st.rotation + " " + b.liquids.current() + "=" + b.liquids.currentAmount()); }
            if (System.getProperty("debug") != null) for (var st : s.tiles) {
                if (Vars.world.build(ox + st.x, oy + st.y) instanceof mindustry.world.blocks.units.UnitBlock.UnitBuild u) {
                    System.out.println("  " + st.block.name + " progress=" + u.progress + " payload=" + u.payload
                        + " front=" + (u.front() == null ? "air" : u.front().block.name) + " efficiency=" + u.efficiency);
                }
            }
            System.out.println("unpowered=" + powerProblems);
            for (var e : total) System.out.println("crafter " + e.key + " x" + e.value + " unpowered=" + unpowered.get(e.key) + " idle=" + idle.get(e.key));
            System.exit(verify && (meters.isEmpty() && generation == null || powerProblems + rateProblems > 0) ? 2 : 0);
        } catch (Throwable t) { t.printStackTrace(); System.exit(1); }
    }
}
