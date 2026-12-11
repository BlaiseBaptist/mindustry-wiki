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
 *  args: schematic-base64-file ports-json seconds */
public class Sim implements ApplicationListener {
    static String[] args;
    Runnable feeder;
    public static void main(String[] a) { args = a; Vars.platform = new Platform(){}; Vars.net = new mindustry.net.Net(Vars.platform.getNet()); Log.level = Log.LogLevel.err; new HeadlessApplication(new Sim(), t -> { t.printStackTrace(); System.exit(1); }); }
    public void init() {
        try {
            Core.settings.setDataDirectory(Core.files.local("build/tmpconfig")); Vars.loadLocales = false; Vars.headless = true; Vars.loadSettings(); Vars.init();
            Core.bundle = I18NBundle.createBundle(new arc.files.Fi("vendor/assets/bundles/bundle"), Locale.ROOT);
            UI.loadColors(); mindustry.ui.Fonts.loadContentIconsHeadless(); Vars.content.createBaseContent(); Vars.content.createModContent(); Vars.content.init();
            Schematic s = Schematics.readBase64(new String(java.nio.file.Files.readAllBytes(java.nio.file.Path.of(args[0]))).trim());
            JsonValue spec = new JsonReader().parse(new String(java.nio.file.Files.readAllBytes(java.nio.file.Path.of(args[1]))));
            int secs = Integer.parseInt(args[2]);
            int ox = 30, oy = 30;
            Vars.world.loadGenerator(s.width + 80, s.height + 80, tiles -> tiles.each((x, y) -> tiles.set(x, y, new Tile(x, y, Blocks.stone, Blocks.air, Blocks.air))));
            Vars.state.rules = new Rules(); Vars.state.rules.waves = false; Vars.state.set(GameState.State.playing);
            Team team = Team.sharded;
            for (var st : s.tiles) Vars.world.tile(ox + st.x, oy + st.y).setBlock(st.block, team, st.rotation);
            for (var st : s.tiles) { var b = Vars.world.build(ox + st.x, oy + st.y); if (b != null && st.config != null) b.configureAny(st.config); }
            JsonValue ports = spec.get("ports");
            String[] raws = spec.get("raws").asStringArray();
            float[] want = new float[raws.length], acc = new float[raws.length]; int[] fed = new int[raws.length];
            feeder = () -> {};
            if (raws.length > 0) {
                int ix = ox + ports.get("input").getInt(0), iy = oy + ports.get("input").getInt(1);
                Building entry = Vars.world.build(ix, iy);
                int dir = entry.rotation;
                // A conveyor behind the input acts as the mixed belt source.
                Tile back = Vars.world.tile(ix - Geometry.d4x(dir), iy - Geometry.d4y(dir));
                back.setBlock(Blocks.titaniumConveyor, team, dir);
                for (int i = 0; i < raws.length; i++) want[i] = spec.get("rawRates").getFloat(raws[i]) * Float.parseFloat(System.getProperty("feed", "1.25")) / 60f;
                feeder = () -> { for (int i = 0; i < raws.length; i++) { acc[i] += want[i]; Item it = Vars.content.item(raws[i]); while (acc[i] >= 1f && entry.acceptItem(back.build, it)) { entry.handleItem(back.build, it); acc[i] -= 1f; fed[i]++; } if (acc[i] > 5f) acc[i] = 5f; } };
            }
            if (!ports.get("excess").isNull()) {
                int ex = ox + ports.get("excess").getInt(0), ey = oy + ports.get("excess").getInt(1);
                int ed = Vars.world.build(ex, ey).rotation;
                Vars.world.tile(ex + Geometry.d4x(ed), ey + Geometry.d4y(ed)).setBlock(Blocks.itemVoid, team, 0);
            }
            String product = spec.getString("product");
            Item item = Vars.content.item(product);
            Liquid liquid = Vars.content.liquid(product);
            int px = ox + ports.get("product").getInt(0), py = oy + ports.get("product").getInt(1);
            int pd = Vars.world.build(px, py).rotation;
            Tile out = Vars.world.tile(px + Geometry.d4x(pd) * 2, py + Geometry.d4y(pd) * 2);
            out.setBlock(liquid == null ? Blocks.vault : Blocks.liquidTank, team, 0);
            // power
            if (!ports.get("node").isNull()) {
                int nx = ox + ports.get("node").getInt(0), ny = oy + ports.get("node").getInt(1);
                // power source: nearest empty tile to the first node, linked like a player would
                Tile ps = null;
                for (int r = 1; r < 6 && ps == null; r++) for (int dx = -r; dx <= r && ps == null; dx++) for (int dy = -r; dy <= r && ps == null; dy++) { Tile t = Vars.world.tile(nx + dx, ny + dy); if (t != null && t.block() == Blocks.air) ps = t; }
                ps.setBlock(Blocks.powerSource, team, 0); ps.build.configureAny(Vars.world.build(nx, ny).pos());
            }
            int T = secs * 60, half = T / 2; double received = 0, atHalf = 0; int[] fedHalf = null;
            for (int i = 0; i < T; i++) {
                Time.delta = 1f; Time.time += 1f; Vars.state.tick += 1;
                feeder.run(); Groups.update(); Groups.powerGraph.each(g -> g.update());
                if (liquid != null) {
                    // Empty the meter so a long run doesn't back up the conduit.
                    received += out.build.liquids.get(liquid);
                    out.build.liquids.clear();
                } else received = out.build.items.get(item);
                if (i == half - 1) { atHalf = received; fedHalf = fed.clone(); }
            }
            System.out.println("RESULT product=" + product + " total=" + Strings.autoFixed((float)received, 3) + " rate=" + Strings.autoFixed((float)((received - atHalf) / (T - half) * 60), 3) + "/s");
            for (int i = 0; i < raws.length; i++) System.out.println("fed " + raws[i] + " " + Strings.autoFixed((fed[i] - fedHalf[i]) / (float)(T - half) * 60f, 3) + "/s (asked " + Strings.autoFixed(want[i] * 60f, 3) + ")");
            // per-crafter efficiency and vault contents
            ObjectIntMap<String> unpowered = new ObjectIntMap<>(), idle = new ObjectIntMap<>(), total = new ObjectIntMap<>();
            for (var st : s.tiles) {
                var b = Vars.world.build(ox + st.x, oy + st.y);
                if (b instanceof mindustry.world.blocks.production.GenericCrafter.GenericCrafterBuild || b instanceof mindustry.world.blocks.production.SolidPump.SolidPumpBuild) {
                    total.increment(st.block.name);
                    if (b.power != null && b.power.status < 0.99f) unpowered.increment(st.block.name);
                    if (b.efficiency < 0.5f) idle.increment(st.block.name);
                }
                if (b instanceof mindustry.world.blocks.storage.StorageBlock.StorageBuild v && st.block == Blocks.vault) System.out.println("vault@" + st.x + "," + st.y + " " + v.items);
            }
            if (System.getProperty("debug") != null) for (var st : s.tiles) { var b = Vars.world.build(ox + st.x, oy + st.y); if (b != null && b.block == Blocks.powerNode) System.out.println("  node@" + st.x + "," + st.y + " cfg=" + java.util.Arrays.toString((Object[])st.config) + " links=" + b.power.links.size + " graph=" + b.power.graph.all.size); if (b != null && b.block == Blocks.powerNode && st.config instanceof arc.math.geom.Point2[] pts) for (var pt : pts) { var o = Vars.world.build(ox + st.x + pt.x, oy + st.y + pt.y); System.out.println("     -> " + pt + " " + (o == null ? "null" : o.block.name) + " valid=" + (o != null && ((mindustry.world.blocks.power.PowerNode)Blocks.powerNode).linkValid(b, o)) + " linked=" + (o != null && b.power.links.contains(o.pos()))); } }
            if (System.getProperty("debug") != null) for (var st : s.tiles) { var b = Vars.world.build(ox + st.x, oy + st.y); if (b != null && b.items != null) System.out.println("  " + st.block.name + "@" + st.x + "," + st.y + " r" + st.rotation + " " + b.items + (b.power != null ? " pw=" + b.power.status : "")); }
            if (System.getProperty("debug") != null) for (var st : s.tiles) { var b = Vars.world.build(ox + st.x, oy + st.y); if (b != null && b.liquids != null) System.out.println("  " + st.block.name + "@" + st.x + "," + st.y + " r" + st.rotation + " " + b.liquids.current() + "=" + b.liquids.currentAmount()); }
            for (var e : total) System.out.println("crafter " + e.key + " x" + e.value + " unpowered=" + unpowered.get(e.key) + " idle=" + idle.get(e.key));
            System.exit(0);
        } catch (Throwable t) { t.printStackTrace(); System.exit(1); }
    }
}
