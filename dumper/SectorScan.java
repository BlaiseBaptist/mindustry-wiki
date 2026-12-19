import arc.*;
import arc.backend.headless.*;
import arc.util.*;
import mindustry.*;
import mindustry.content.*;
import mindustry.core.*;
import mindustry.game.*;
import mindustry.type.*;
import mindustry.world.*;
import java.util.*;
import java.nio.file.Files;
import java.nio.file.Path;

/** Generates every campaign sector (named and numbered) headlessly and counts the ores,
 *  wall ores and liquid floors on each map. Writes JSON for the wiki generator. */
public class SectorScan implements ApplicationListener {
    static String out;
    public static void main(String[] a) { out = a[0]; Vars.platform = new Platform(){}; Vars.net = new mindustry.net.Net(Vars.platform.getNet()); Log.level = Log.LogLevel.err; new HeadlessApplication(new SectorScan(), t -> { t.printStackTrace(); System.exit(1); }); }
    public void init() {
        try {
            Core.settings.setDataDirectory(Core.files.local("build/tmpconfig")); Vars.loadLocales = false; Vars.headless = true; Vars.loadSettings(); Vars.init();
            Core.bundle = I18NBundle.createBundle(new arc.files.Fi(System.getProperty("bundle", "vendor/assets/bundles/bundle")), Locale.ROOT);
            UI.loadColors(); mindustry.ui.Fonts.loadContentIconsHeadless(); Vars.content.createBaseContent(); Vars.content.createModContent(); Vars.content.init();
            Vars.content.loadColors();
            Path maps = Path.of(out).resolveSibling("maps");
            Files.createDirectories(maps);
            if (Vars.logic == null) Vars.logic = new Logic();
            StringBuilder b = new StringBuilder("{");
            boolean firstP = true;
            long t0 = System.currentTimeMillis();
            int limit = Integer.getInteger("limit", Integer.MAX_VALUE);
            for (Planet p : Vars.content.planets()) {
                if (p.sectors.isEmpty() || !p.accessible || p.generator == null) continue;
                if (!firstP) b.append(','); firstP = false;
                b.append('"').append(p.name).append("\":[");
                boolean first = true; int n = 0;
                for (Sector s : p.sectors) {
                    if (n++ >= limit) break;
                    // only sectors you can actually land on in the campaign
                    if (s.preset == null && !p.allowLaunchToNumbered && !p.generator.allowLanding(s)) continue;
                    Map<String, Integer> items, walls, liquids;
                    try {
                        Vars.state.rules = new Rules();
                        Vars.world.loadSector(s);
                        var counts = resources(); items = counts.get(0); walls = counts.get(1); liquids = counts.get(2);
                    } catch (Throwable e) { System.err.println("sector " + p.name + "#" + s.id + ": " + e); continue; }
                    String map = p.name + "-" + s.id + ".png";
                    SectorMap.write(maps, p.name + "-" + s.id);
                    // waves: what spawns each wave (per spawn point), up to the capture/win wave
                    Rules rules = Vars.state.rules;
                    if (s.preset != null && s.preset.generator != null) { // named sectors keep their rules in the map file
                        rules = s.preset.generator.map.rules();
                        if (s.preset.rules != null) s.preset.rules.get(rules);
                    }
                    int capture = s.preset != null && s.preset.captureWave > 0 ? s.preset.captureWave : rules.winWave;
                    int nWaves = Math.min(100, capture > 0 ? capture : 30);
                    int ground = 0, flyer = 0;
                    try { Vars.spawner.reset(); ground = Vars.spawner.countGroundSpawns(); flyer = Vars.spawner.countFlyerSpawns(); } catch (Throwable ignored) {}
                    StringBuilder wv = new StringBuilder("[");
                    if (rules.waves) for (int w = 0; w < nWaves; w++) {
                        if (w > 0) wv.append(',');
                        wv.append('[');
                        boolean fg = true;
                        for (SpawnGroup g : rules.spawns) {
                            int c = g.getSpawned(w);
                            if (c <= 0) continue;
                            if (!fg) wv.append(','); fg = false;
                            wv.append("[\"").append(g.type.name).append("\",").append(c).append(',').append(Strings.autoFixed(g.getShield(w), 1)).append(',')
                              .append(g.effect == null ? "null" : "\"" + g.effect.name + "\"").append(']');
                        }
                        wv.append(']');
                    }
                    wv.append(']');
                    if (!first) b.append(','); first = false;
                    b.append("{\"id\":").append(s.id).append(",\"preset\":").append(s.preset == null ? "null" : "\"" + s.preset.name + "\"")
                     .append(",\"name\":\"").append(s.name().replace("\"", "'")).append("\",\"threat\":").append(Strings.autoFixed(s.threat, 3))
                     .append(",\"map\":\"").append(map).append("\"")
                     .append(",\"base\":").append(s.generateEnemyBase).append(",\"attack\":").append(rules.attackMode).append(",\"hasWaves\":").append(rules.waves)
                     .append(",\"capture\":").append(capture).append(",\"waveSpacing\":").append(Strings.autoFixed(rules.waveSpacing / 60f, 1))
                     .append(",\"groundSpawns\":").append(ground).append(",\"flyerSpawns\":").append(flyer).append(",\"waves\":").append(wv).append(",\"w\":").append(Vars.world.width()).append(",\"h\":").append(Vars.world.height());
                    for (var e : List.of(Map.entry("ores", items), Map.entry("wallOres", walls), Map.entry("liquids", liquids))) {
                        b.append(",\"").append(e.getKey()).append("\":{");
                        boolean f = true; for (var kv : e.getValue().entrySet()) { if (!f) b.append(','); f = false; b.append('"').append(kv.getKey()).append("\":").append(kv.getValue()); }
                        b.append('}');
                    }
                    b.append('}');
                }
                b.append(']');
                System.out.println(p.name + ": " + n + " sectors, " + (System.currentTimeMillis() - t0) / 1000 + "s");
            }
            b.append('}');
            java.nio.file.Files.writeString(java.nio.file.Path.of(out), b.toString());
            System.exit(0);
        } catch (Throwable t) { t.printStackTrace(); System.exit(1); }
    }

    /** Ore, wall-ore and liquid tile counts of the loaded world, as [ores, wallOres, liquids]. */
    static List<Map<String, Integer>> resources() {
        Map<String, Integer> items = new TreeMap<>(), walls = new TreeMap<>(), liquids = new TreeMap<>();
        for (Tile t : Vars.world.tiles) {
            if (t.overlay() != null && t.overlay().itemDrop != null && !t.overlay().wallOre && t.block() == Blocks.air) items.merge(t.overlay().itemDrop.name, 1, Integer::sum);
            else if (t.floor().itemDrop != null && t.block() == Blocks.air) items.merge(t.floor().itemDrop.name, 1, Integer::sum);
            if (t.block() != Blocks.air && t.overlay() != null && t.overlay().wallOre && t.overlay().itemDrop != null) walls.merge(t.overlay().itemDrop.name, 1, Integer::sum);
            else if (t.block().itemDrop != null && t.block() instanceof mindustry.world.blocks.environment.StaticWall) walls.merge(t.block().itemDrop.name, 1, Integer::sum);
            if (t.floor().liquidDrop != null && t.block() == Blocks.air) liquids.merge(t.floor().liquidDrop.name, 1, Integer::sum);
        }
        return List.of(items, walls, liquids);
    }

    /** {"a":1,"b":2} */
    static String counts(Map<String, Integer> m) {
        StringBuilder b = new StringBuilder("{");
        for (var kv : m.entrySet()) { if (b.length() > 1) b.append(','); b.append('"').append(kv.getKey()).append("\":").append(kv.getValue()); }
        return b.append('}').toString();
    }
}
