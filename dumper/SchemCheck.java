import arc.*;
import arc.backend.headless.*;
import arc.util.*;
import mindustry.*;
import mindustry.core.*;
import mindustry.game.*;
import java.util.*;

/** Test helper: decodes a schematic (base64 in a file) with the real game code and checks overlaps. */
public class SchemCheck implements ApplicationListener {
    static String file;
    public static void main(String[] a) { file = a[0]; Vars.platform = new Platform(){}; Vars.net = new mindustry.net.Net(Vars.platform.getNet()); Log.level = Log.LogLevel.err; new HeadlessApplication(new SchemCheck(), t -> { t.printStackTrace(); System.exit(1); }); }
    public void init() {
        try {
            Core.settings.setDataDirectory(Core.files.local("build/tmpconfig")); Vars.loadLocales = false; Vars.headless = true; Vars.loadSettings(); Vars.init();
            Core.bundle = I18NBundle.createBundle(new arc.files.Fi("vendor/assets/bundles/bundle"), Locale.ROOT);
            UI.loadColors(); mindustry.ui.Fonts.loadContentIconsHeadless(); Vars.content.createBaseContent(); Vars.content.createModContent(); Vars.content.init();
            Schematic s = Schematics.readBase64(new String(java.nio.file.Files.readAllBytes(java.nio.file.Path.of(file))).trim());
            System.out.println("name=" + s.name() + " size=" + s.width + "x" + s.height + " tiles=" + s.tiles.size + " requirements=" + s.requirements());
            boolean[][] occ = new boolean[s.width][s.height]; int problems = 0;
            for (var t : s.tiles) {
                int off = -(t.block.size - 1) / 2;
                for (int dx = 0; dx < t.block.size; dx++) for (int dy = 0; dy < t.block.size; dy++) {
                    int x = t.x + off + dx, y = t.y + off + dy;
                    if (x < 0 || y < 0 || x >= s.width || y >= s.height) { problems++; System.out.println("OUT " + t.block.name + " " + t.x + "," + t.y); }
                    else if (occ[x][y]) { problems++; System.out.println("OVERLAP " + t.block.name + " " + t.x + "," + t.y); }
                    else occ[x][y] = true;
                }
            }
            System.out.println("problems=" + problems);
            System.exit(problems == 0 ? 0 : 2);
        } catch (Throwable t) { t.printStackTrace(); System.exit(1); }
    }
}
