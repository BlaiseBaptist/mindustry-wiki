import arc.*;
import arc.backend.headless.*;
import arc.graphics.Color;
import arc.util.*;
import mindustry.*;
import mindustry.core.*;
import mindustry.graphics.g3d.PlanetGrid;
import mindustry.type.*;
import java.util.*;
import java.nio.file.Files;
import java.nio.file.Path;

/** Exports each campaign planet as the game draws it from orbit: a hex grid colored by the
 *  planet generator, plus the outline of every sector on it. Writes JSON for gen/globe.js. */
public class Globe implements ApplicationListener {
    static String out;
    /** Terrain grid subdivision. The game draws Serpulo at 6; finer grids add little at wiki sizes. */
    static final int DETAIL = Integer.getInteger("detail", 6);

    public static void main(String[] a) { out = a[0]; Vars.platform = new Platform(){}; Vars.net = new mindustry.net.Net(Vars.platform.getNet()); Log.level = Log.LogLevel.err; new HeadlessApplication(new Globe(), t -> { t.printStackTrace(); System.exit(1); }); }

    static void vec(StringBuilder b, arc.math.geom.Vec3 v) {
        b.append(Strings.autoFixed(v.x, 4)).append(',').append(Strings.autoFixed(v.y, 4)).append(',').append(Strings.autoFixed(v.z, 4));
    }

    public void init() {
        try {
            Core.settings.setDataDirectory(Core.files.local("build/tmpconfig")); Vars.loadLocales = false; Vars.headless = true; Vars.loadSettings(); Vars.init();
            Core.bundle = I18NBundle.createBundle(new arc.files.Fi(System.getProperty("bundle", "vendor/assets/bundles/bundle")), Locale.ROOT);
            UI.loadColors(); mindustry.ui.Fonts.loadContentIconsHeadless(); Vars.content.createBaseContent(); Vars.content.createModContent(); Vars.content.init();
            Vars.content.loadColors();
            StringBuilder b = new StringBuilder("{");
            boolean firstP = true;
            Color c = new Color();
            for (Planet p : Vars.content.planets()) {
                if (p.sectors.isEmpty() || !p.accessible || p.generator == null) continue;
                if (!firstP) b.append(','); firstP = false;
                PlanetGrid g = PlanetGrid.create(DETAIL);
                b.append('"').append(p.name).append("\":{\"atmosphere\":\"").append(p.hasAtmosphere ? p.atmosphereColor.toString().substring(0, 6) : "").append('"');
                // terrain: shared corners, then each hex as corner indices with the generator's color
                b.append(",\"corners\":[");
                for (int i = 0; i < g.corners.length; i++) { if (i > 0) b.append(','); vec(b, g.corners[i].v); }
                b.append("],\"tiles\":[");
                for (int i = 0; i < g.tiles.length; i++) {
                    var t = g.tiles[i];
                    if (i > 0) b.append(',');
                    b.append('[');
                    for (int k = 0; k < t.corners.length; k++) { if (k > 0) b.append(','); b.append(t.corners[k].id); }
                    b.append(']');
                }
                b.append("],\"colors\":\"");
                for (var t : g.tiles) {
                    c.set(Color.black);
                    p.generator.getColor(t.v, c);
                    b.append(c.toString(), 0, 6);
                }
                // which sector each terrain hex belongs to: the sector outline holding its center
                // (as the viewer draws and picks them), else the nearest sector center
                b.append("\",\"owner\":[");
                var e = new arc.math.geom.Vec3();
                for (int i = 0; i < g.tiles.length; i++) {
                    var v = g.tiles[i].v;
                    int best = 0; float bd = -2f;
                    for (Sector s : p.sectors) {
                        float d = s.tile.v.dot(v);
                        if (d > bd) { bd = d; best = s.id; }
                        if (d <= 0) continue;
                        var cs = s.tile.corners;
                        boolean in = true;
                        for (int k = 0; k < cs.length && in; k++) {
                            e.set(cs[k].v).crs(cs[(k + 1) % cs.length].v);
                            in = e.dot(v) * e.dot(s.tile.v) > 1e-6f; // hexes on a border go to the nearest center
                        }
                        if (in) { best = s.id; break; }
                    }
                    if (i > 0) b.append(',');
                    b.append(best);
                }
                b.append("],\"sectors\":[");
                boolean first = true;
                for (Sector s : p.sectors) {
                    if (!first) b.append(','); first = false;
                    boolean landable = s.preset != null || p.allowLaunchToNumbered || p.generator.allowLanding(s);
                    b.append("{\"id\":").append(s.id).append(",\"preset\":").append(s.preset == null ? "null" : "\"" + s.preset.name + "\"")
                     .append(",\"landable\":").append(landable).append(",\"threat\":").append(Strings.autoFixed(s.threat, 3))
                     .append(",\"base\":").append(s.generateEnemyBase).append(",\"center\":[");
                    vec(b, s.tile.v);
                    b.append("],\"outline\":[");
                    for (int k = 0; k < s.tile.corners.length; k++) { if (k > 0) b.append(','); vec(b, s.tile.corners[k].v); }
                    b.append("]}");
                }
                b.append("]}");
                System.out.println("globe " + p.name + ": " + p.sectors.size + " sectors, " + g.tiles.length + " terrain hexes");
            }
            b.append('}');
            Files.writeString(Path.of(out), b.toString());
            System.exit(0);
        } catch (Throwable t) { t.printStackTrace(); System.exit(1); }
    }
}
