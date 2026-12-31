import arc.*;
import arc.backend.headless.*;
import arc.util.*;
import mindustry.*;
import mindustry.content.*;
import mindustry.core.*;
import mindustry.game.*;
import mindustry.gen.*;
import mindustry.world.*;
import mindustry.world.blocks.production.GenericCrafter.GenericCrafterBuild;
import java.util.*;

/**
 * A node links two networks: how many crafts does a kiln finish then? Power comes from solar panels (7.2 a second each),
 * a kiln uses 36. The kilns get their items by hand and give their glass away. Prints CASE name crafts satisfaction.
 */
public class Shared implements ApplicationListener {
    public static void main(String[] a) {
        Vars.platform = new Platform(){}; Vars.net = new mindustry.net.Net(Vars.platform.getNet()); Log.level = Log.LogLevel.err;
        new HeadlessApplication(new Shared(), t -> { t.printStackTrace(); System.exit(1); });
    }

    static Building put(Block b, int x, int y) {
        Tile t = Vars.world.tile(x, y);
        t.setBlock(b, Team.sharded, 0);
        t.build.placed(); // as when it is finished: nodes link themselves, users are linked
        return t.build;
    }

    // A network with a node at x, a kiln and so many panels.
    static Building[] net(int x, int panels) {
        for (int i = 0; i < panels; i++) put(Blocks.solarPanel, x + i % 5, 20 + i / 5 * 2);
        Building kiln = put(Blocks.kiln, x + 1, 25), node = put(Blocks.powerNode, x + 2, 23);
        for (int i = 0; i < panels; i++) link(node, Vars.world.build(x + i % 5, 20 + i / 5 * 2));
        link(node, kiln);
        return new Building[]{kiln, node};
    }

    static void link(Building node, Building to) { if (!node.power.links.contains(to.pos())) node.configureAny(to.pos()); }

    // other: the panels of the second network, or -1 for none
    static void run(String name, int own, int other) {
        Vars.logic.reset();
        Vars.world.loadGenerator(60, 60, tiles -> tiles.each((x, y) -> tiles.set(x, y, new Tile(x, y, Blocks.stone, Blocks.air, Blocks.air))));
        Vars.state.rules = new Rules(); Vars.state.rules.waves = false;
        Vars.state.set(GameState.State.playing);
        Building[] mine = net(10, own);
        if (other >= 0) { Building[] his = net(16, other); link(his[1], mine[1]); }
        float made = 0; GenericCrafterBuild k = (GenericCrafterBuild)mine[0];
        for (int i = 0; i < 3000; i++) {
            Time.delta = 1f; Time.time += 1f; Vars.state.tick += 1;
            for (Building b : Groups.build) { if (b instanceof GenericCrafterBuild) { b.items.set(Items.sand, 6); b.items.set(Items.lead, 6); } }
            Groups.powerGraph.update(); Groups.build.update();
            made += k.items.get(Items.metaglass);
            for (Building b : Groups.build) if (b instanceof GenericCrafterBuild) b.items.set(Items.metaglass, 0);
        }
        System.out.printf(Locale.ROOT, "CASE %s: %d crafts in 3000 ticks, the kiln has %.2f of its power%n", name, (int)made, k.power.status);
    }

    public void init() {
        try {
            Core.settings.setDataDirectory(Core.files.local("build/tmpconfig")); Vars.loadLocales = false; Vars.headless = true; Vars.loadSettings(); Vars.init();
            Core.bundle = I18NBundle.createBundle(new arc.files.Fi("vendor/assets/bundles/bundle"), Locale.ROOT);
            UI.loadColors(); mindustry.ui.Fonts.loadContentIconsHeadless(); Vars.content.createBaseContent(); Vars.content.createModContent(); Vars.content.init();
            Vars.logic = new Logic();
            run("alone, 5 panels for one kiln", 5, -1);
            run("alone, 6 panels", 6, -1);
            run("joined to a kiln with 5 panels", 5, 5);
            run("joined to a kiln without panels", 5, 0);
            run("6 panels, joined to a kiln with 4", 6, 4);
            run("6 panels, joined to a kiln with 3", 6, 3);
            System.exit(0);
        } catch (Throwable t) { t.printStackTrace(); System.exit(1); }
    }
}
