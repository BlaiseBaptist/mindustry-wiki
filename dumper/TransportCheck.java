import arc.*;
import arc.backend.headless.*;
import arc.util.*;
import mindustry.*;
import mindustry.content.*;
import mindustry.core.*;
import mindustry.game.*;
import mindustry.gen.*;
import mindustry.type.*;
import mindustry.world.*;
import mindustry.world.blocks.sandbox.ItemVoid;
import java.util.Locale;

/** Saturation benchmark for the transport budget in gen/blueprint.js.
 *  Six tiles per lane, with a surge router to unload the surge conveyor.
 *  Feed every time the entrance can accept; discard warm-up (first 100s). */
public class TransportCheck implements ApplicationListener {
    public static void main(String[] args) {
        Vars.platform = new Platform(){};
        Vars.net = new mindustry.net.Net(Vars.platform.getNet());
        Log.level = Log.LogLevel.err;
        new HeadlessApplication(new TransportCheck(), t -> { t.printStackTrace(); System.exit(1); });
    }

    public void init() {
        Core.settings.setDataDirectory(Core.files.local("build/tmpconfig"));
        Vars.loadLocales = false;
        Vars.headless = true;
        Vars.loadSettings();
        Vars.init();
        Core.bundle = I18NBundle.createBundle(new arc.files.Fi("vendor/assets/bundles/bundle"), Locale.ROOT);
        UI.loadColors();
        mindustry.ui.Fonts.loadContentIconsHeadless();
        Vars.content.createBaseContent();
        Vars.content.init();
        Vars.state.rules = new Rules();
        Planets.erekir.applyRules(Vars.state.rules);
        Vars.world.loadGenerator(100, 100, tiles -> tiles.each((x, y) ->
            tiles.set(x, y, new Tile(x, y, Blocks.stone, Blocks.air, Blocks.air))));
        Vars.state.set(GameState.State.playing);

        Block[] blocks = { Blocks.conveyor, Blocks.titaniumConveyor, Blocks.duct, Blocks.armoredDuct, Blocks.ductBridge,
            Blocks.ductRouter, Blocks.underflowDuct, Blocks.surgeConveyor };
        int[] received = new int[blocks.length];
        Building[] entrances = new Building[blocks.length], sources = new Building[blocks.length];
        Team team = Team.sharded;
        for (int i = 0; i < blocks.length; i++) {
            int lane = i, y = 10 + i * 5, x = 10;
            Block block = blocks[i];
            boolean bridge = block == Blocks.ductBridge, surge = block == Blocks.surgeConveyor;
            Vars.world.tile(x - 1, y).setBlock(Blocks.itemSource, team, 0);
            sources[i] = Vars.world.build(x - 1, y);
            for (int n = 0; n < 6; n++) Vars.world.tile(x + n * (bridge ? 4 : 1), y).setBlock(block, team, 0);
            entrances[i] = Vars.world.build(x, y);
            int end = x + (bridge ? 5 * 4 + 1 : 6);
            if (surge) {
                Vars.world.tile(end++, y).setBlock(Blocks.surgeRouter, team, 0);
                Vars.world.tile(x + 4, y + 1).setBlock(Blocks.powerSource, team, 0);
                Building supply = Vars.world.build(x + 4, y + 1);
                for (int j = x; j < end; j++) supply.configureAny(Vars.world.build(j, y).pos());
            }
            ItemVoid counter = new ItemVoid("transport-counter-" + block.name);
            counter.buildType = () -> counter.new ItemVoidBuild() {
                @Override public void handleItem(Building source, Item it) { received[lane]++; }
                @Override public void handleStack(Item it, int n, Teamc source) { received[lane] += n; }
                @Override public int acceptStack(Item it, int n, Teamc source) { return n; }
            };
            counter.init();
            Vars.world.tile(end, y).setBlock(counter, team, 0);
        }
        int half = 100 * 60;
        for (int tick = 0; tick < 2 * half; tick++) {
            if (tick == half) java.util.Arrays.fill(received, 0);
            Time.delta = 1f;
            Time.time += 1f;
            Vars.state.tick += 1;
            for (int i = 0; i < blocks.length; i++) {
                while (entrances[i].acceptItem(sources[i], Items.beryllium)) entrances[i].handleItem(sources[i], Items.beryllium);
            }
            Groups.update();
            Groups.powerGraph.each(g -> g.update());
        }
        for (int i = 0; i < blocks.length; i++) {
            System.out.printf(Locale.ROOT, "%s %.2f items/s%n", blocks[i].name, received[i] / 100.0);
        }
        System.exit(0);
    }
}
