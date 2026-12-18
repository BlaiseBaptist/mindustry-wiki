import arc.*;
import arc.backend.headless.*;
import arc.util.*;
import arc.util.serialization.*;
import mindustry.*;
import mindustry.content.*;
import mindustry.core.*;
import mindustry.game.*;
import mindustry.gen.*;
import mindustry.type.*;
import mindustry.world.*;
import mindustry.world.blocks.environment.*;
import mindustry.world.blocks.production.Drill;
import java.util.*;

/** Runs a drill-planner schematic on the real terrain it was planned for and measures its output.
 *  args: schematic-base64-file spec-json seconds
 *  spec: { planet, item, rate, margin, w, h, tiles: [[floor, overlay, block] per cell, row-major from the bottom],
 *          ports: [{ kind: out|liquid|power, res, sx, sy }] } with port cells in schematic coordinates. */
public class DrillCheck implements ApplicationListener {
    static String[] args;
    public static void main(String[] a) { args = a; Vars.platform = new Platform(){}; Vars.net = new mindustry.net.Net(Vars.platform.getNet()); Log.level = Log.LogLevel.err; new HeadlessApplication(new DrillCheck(), t -> { t.printStackTrace(); System.exit(1); }); }

    public void init() {
        try {
            Core.settings.setDataDirectory(Core.files.local("build/tmpconfig")); Vars.loadLocales = false; Vars.headless = true; Vars.loadSettings(); Vars.init();
            Core.bundle = I18NBundle.createBundle(new arc.files.Fi("vendor/assets/bundles/bundle"), Locale.ROOT);
            UI.loadColors(); mindustry.ui.Fonts.loadContentIconsHeadless(); Vars.content.createBaseContent(); Vars.content.createModContent(); Vars.content.init();
            Schematic s = Schematics.readBase64(new String(java.nio.file.Files.readAllBytes(java.nio.file.Path.of(args[0]))).trim());
            JsonValue spec = new JsonReader().parse(new String(java.nio.file.Files.readAllBytes(java.nio.file.Path.of(args[1]))));
            int secs = Integer.parseInt(args[2]);
            int m = spec.getInt("margin"), W = spec.getInt("w"), H = spec.getInt("h");
            JsonValue cells = spec.get("tiles");
            Vars.world.loadGenerator(W, H, tiles -> tiles.each((x, y) -> {
                JsonValue c = cells.get(y * W + x);
                Block floor = Vars.content.block(c.getString(0)), overlay = Vars.content.block(c.getString(1)), block = Vars.content.block(c.getString(2));
                if (!(floor instanceof Floor)) floor = Blocks.stone;
                // Keep terrain (walls, boulders); buildings on the real map are irrelevant to the plan.
                if (block == null || !(block instanceof StaticWall || block instanceof Prop)) block = Blocks.air;
                tiles.set(x, y, new Tile(x, y, floor, overlay == null ? Blocks.air : overlay, block));
            }));
            Vars.state.rules = new Rules();
            boolean erekir = "erekir".equals(spec.getString("planet"));
            if (erekir) { Planets.erekir.applyRules(Vars.state.rules); Vars.state.rules.planet = Planets.erekir; Vars.state.rules.fog = false; }
            Vars.state.rules.waves = false;
            Vars.state.set(GameState.State.playing);
            Team team = Team.sharded;
            // Paste the way a player does, so terrain that would block placement fails the check.
            var plans = new Schematics().toPlans(s, m + s.width / 2, m + s.height / 2, true);
            int bad = 0;
            for (var p : plans) {
                if (!Build.validPlace(p.block, team, p.x, p.y, p.rotation, false)) { bad++; System.out.println("CANNOT PLACE " + p.block.name + " at " + (p.x - m) + "," + (p.y - m)); continue; }
                p.tile().setBlock(p.block, team, p.rotation);
            }
            for (var p : plans) if (p.config != null && p.build() != null) p.build().configureAny(p.config);
            int ox = plans.min(p -> p.x - (p.block.size - 1) / 2).x - (plans.min(p -> p.x - (p.block.size - 1) / 2).block.size - 1) / 2;
            int oy = plans.min(p -> p.y - (p.block.size - 1) / 2).y - (plans.min(p -> p.y - (p.block.size - 1) / 2).block.size - 1) / 2;
            Item item = Vars.content.item(spec.getString("item"));
            double[] got = {0};
            var counters = new ArrayList<Building>();
            for (JsonValue port : spec.get("ports")) {
                Tile t = Vars.world.tile(ox + port.getInt("sx"), oy + port.getInt("sy"));
                t.setBlock(Blocks.air); t.setOverlay(Blocks.air);
                if (t.floor().isDeep()) t.setFloor((Floor)Blocks.stone);
                switch (port.getString("kind")) {
                    case "out" -> {
                        var counter = new mindustry.world.blocks.sandbox.ItemVoid("drill-counter-" + t.pos()) {{
                            buildType = () -> new ItemVoidBuild() {
                                @Override public void handleItem(Building source, Item it) {
                                    if (it != item) throw new IllegalStateException("OUT carried " + it.name);
                                    got[0]++;
                                }
                            };
                        }};
                        counter.init();
                        t.setBlock(counter, team, 0);
                    }
                    case "liquid" -> { t.setBlock(Blocks.liquidSource, team, 0); t.build.configureAny(Vars.content.liquid(port.getString("res"))); }
                    case "power" -> t.setBlock(Blocks.powerSource, team, 0);
                }
            }
            if (Boolean.getBoolean("debug")) for (var b : Groups.build) if (b.power != null) System.out.println("POWER " + b.block.name + " " + (b.tileX() - ox) + "," + (b.tileY() - oy) + " graph=" + b.power.graph.all.size + " links=" + b.power.links.size);
            int T = secs * 60, half = T / 2;
            double atHalf = 0;
            for (int i = 0; i < T; i++) {
                Time.delta = 1f; Time.time += 1f; Vars.state.tick += 1;
                Groups.update(); Groups.powerGraph.each(g -> g.update());
                if (i == half - 1) atHalf = got[0];
            }
            double rate = (got[0] - atHalf) * 60 / (T - half), want = spec.getDouble("rate");
            int drills = 0, wrong = 0, idle = 0, unboosted = 0;
            for (var b : Groups.build) if (b instanceof Drill.DrillBuild d) {
                drills++;
                if (d.dominantItem != item) { wrong++; System.out.println("WRONG ITEM " + d.block.name + " at " + (d.tileX() - ox) + "," + (d.tileY() - oy) + " mines " + d.dominantItem); }
                if (d.efficiency <= 0) { idle++; System.out.println("IDLE " + d.block.name + " at " + (d.tileX() - ox) + "," + (d.tileY() - oy) + " power=" + (d.power == null ? "-" : d.power.status + " graph=" + d.power.graph.all.size + " links=" + d.power.links.size + " prod=" + d.power.graph.getLastPowerProduced())); }
                if (spec.getBoolean("boost", false) && d.optionalEfficiency <= 0) unboosted++;
            }
            System.out.printf(Locale.ROOT, "RESULT drills=%d rate=%.3f want=%.3f wrong=%d idle=%d unboosted=%d unplaced=%d%n", drills, rate, want, wrong, idle, unboosted, bad);
            // A saturated plan (more ore than its belts carry) backs drills up, so only its delivery is checked.
            boolean saturated = spec.getBoolean("saturated", false);
            boolean ok = bad == 0 && wrong == 0 && (saturated || idle == 0 && unboosted <= spec.getInt("unboosted", 0)) && drills == spec.getInt("drills")
                && rate >= want * (saturated ? 0.9 : 0.97) && rate <= want * (saturated ? 1.15 : 1.03) + 0.05;
            System.exit(ok ? 0 : 2);
        } catch (Throwable t) { t.printStackTrace(); System.exit(1); }
    }
}
