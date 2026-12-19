import arc.*;
import arc.backend.headless.*;
import arc.files.Fi;
import arc.util.*;
import mindustry.*;
import mindustry.core.*;
import mindustry.game.*;
import mindustry.io.MapIO;
import java.nio.file.Files;
import java.nio.file.Path;
import java.util.*;

/** Loads an uploaded map (.msav) with the game's own reader and exports what the interactive
 *  sector map and drill planner use (SectorMap: {base}.json, .tiles, .png), plus {base}.info.json:
 *  name, author, description, size, planet and resource tile counts.
 *  Usage: MapImport <map.msav> <out dir> <base> */
public class MapImport implements ApplicationListener {
    static String[] args;
    public static void main(String[] a) {
        args = a;
        Vars.platform = new Platform(){};
        Vars.net = new mindustry.net.Net(Vars.platform.getNet());
        Log.level = Log.LogLevel.err;
        new HeadlessApplication(new MapImport(), t -> { t.printStackTrace(); System.exit(1); });
    }

    static String str(String s) {
        StringBuilder b = new StringBuilder("\"");
        for (char c : s.toCharArray()) {
            if (c == '"' || c == '\\') b.append('\\').append(c);
            else if (c < 0x20) b.append(String.format("\\u%04x", (int) c));
            else b.append(c);
        }
        return b.append('"').toString();
    }

    public void init() {
        try {
            Core.settings.setDataDirectory(new Fi(System.getProperty("config", "build/mapimport-config")));
            Vars.loadLocales = false; Vars.headless = true; Vars.loadSettings(); Vars.init();
            Core.bundle = I18NBundle.createBundle(new Fi(System.getProperty("bundle", "vendor/assets/bundles/bundle")), Locale.ROOT);
            UI.loadColors(); mindustry.ui.Fonts.loadContentIconsHeadless();
            Vars.content.createBaseContent(); Vars.content.createModContent(); Vars.content.init(); Vars.content.loadColors();
            if (Vars.logic == null) Vars.logic = new Logic();

            var map = MapIO.createMap(new Fi(args[0]), true);
            if (map.width <= 0 || map.height <= 0 || map.width > 2000 || map.height > 2000) throw new IllegalArgumentException("bad map size " + map.width + "x" + map.height);
            Vars.state.rules = new Rules();
            Vars.world.loadMap(map);
            Path out = Path.of(args[1]);
            Files.createDirectories(out);
            SectorMap.write(out, args[2]);

            var counts = SectorScan.resources();
            var rules = map.rules();
            String planet = rules.planet != null ? rules.planet.name : "serpulo";
            int ground = 0, flyer = 0;
            try { Vars.spawner.reset(); ground = Vars.spawner.countGroundSpawns(); flyer = Vars.spawner.countFlyerSpawns(); } catch (Throwable ignored) {}
            String info = "{\"name\":" + str(Strings.stripColors(map.name())) + ",\"author\":" + str(Strings.stripColors(map.tags.get("author", "")))
                + ",\"description\":" + str(Strings.stripColors(map.tags.get("description", ""))) + ",\"w\":" + Vars.world.width() + ",\"h\":" + Vars.world.height()
                + ",\"planet\":" + str(planet) + ",\"waves\":" + rules.waves + ",\"attack\":" + rules.attackMode + ",\"pvp\":" + rules.pvp
                + ",\"groundSpawns\":" + ground + ",\"flyerSpawns\":" + flyer
                + ",\"ores\":" + SectorScan.counts(counts.get(0)) + ",\"wallOres\":" + SectorScan.counts(counts.get(1)) + ",\"liquids\":" + SectorScan.counts(counts.get(2)) + "}";
            Files.writeString(out.resolve(args[2] + ".info.json"), info);
            System.exit(0);
        } catch (Throwable t) {
            System.err.println("map import failed: " + t);
            System.exit(2);
        }
    }
}
