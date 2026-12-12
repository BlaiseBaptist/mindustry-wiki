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
import mindustry.world.blocks.sandbox.LiquidVoid;
import java.util.*;

/** Saturation benchmark for bridges and conduits in gen/blueprint.js.
 *  Each lane is six blocks (bridges `gap` tiles apart, linked in a chain) whose
 *  entrance is kept full every tick and whose exit drains into a counter.
 *  Discard warm-up (first 100s), then count items or liquid units over 100s. */
public class BridgeCheck implements ApplicationListener {
    public static void main(String[] args) {
        Vars.platform = new Platform(){};
        Vars.net = new mindustry.net.Net(Vars.platform.getNet());
        Log.level = Log.LogLevel.err;
        new HeadlessApplication(new BridgeCheck(), t -> { t.printStackTrace(); System.exit(1); });
    }

    record Lane(Block block, int gap, boolean bridge, int count, boolean reverse) {
        Lane(Block block, int gap, boolean bridge) { this(block, gap, bridge, 6, false); }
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
        Vars.world.loadGenerator(200, 300, tiles -> tiles.each((x, y) ->
            tiles.set(x, y, new Tile(x, y, Blocks.stone, Blocks.air, Blocks.air))));
        Vars.state.set(GameState.State.playing);

        List<Lane> lanes = new ArrayList<>();
        for (int g = 1; g <= 4; g++) lanes.add(new Lane(Blocks.itemBridge, g, true));
        lanes.add(new Lane(Blocks.phaseConveyor, 4, true));
        lanes.add(new Lane(Blocks.phaseConveyor, 12, true));
        for (Block b : new Block[]{ Blocks.conduit, Blocks.pulseConduit, Blocks.platedConduit, Blocks.reinforcedConduit })
            lanes.add(new Lane(b, 1, false));
        for (int g = 1; g <= 4; g++) lanes.add(new Lane(Blocks.bridgeConduit, g, true));
        lanes.add(new Lane(Blocks.phaseConduit, 4, true));
        lanes.add(new Lane(Blocks.phaseConduit, 12, true));
        for (int g = 2; g <= 4; g++) lanes.add(new Lane(Blocks.reinforcedBridgeConduit, g, false));

        // Longer chains, also placed exit first (the other update order).
        for (Block b : new Block[]{ Blocks.conduit, Blocks.pulseConduit, Blocks.platedConduit, Blocks.reinforcedConduit })
            for (int c : new int[]{ 6, 20, 40 }) for (boolean r : new boolean[]{ false, true }) lanes.add(new Lane(b, 1, false, c, r));
        for (Block b : new Block[]{ Blocks.bridgeConduit, Blocks.itemBridge }) for (boolean r : new boolean[]{ false, true }) lanes.add(new Lane(b, 4, true, 10, r));
        int n = lanes.size();
        double[] received = new double[n];
        Building[] entrances = new Building[n], sources = new Building[n];
        Team team = Team.sharded;
        Vars.state.rules.teams.get(team).cheat = true; // powers phase bridges
        for (int i = 0; i < n; i++) {
            int lane = i, y = 3 + i * 3, x = 10;
            Lane l = lanes.get(i);
            boolean liquid = l.block.hasLiquids;
            Vars.world.tile(x - 1, y).setBlock(liquid ? Blocks.liquidSource : Blocks.itemSource, team, 0);
            sources[i] = Vars.world.build(x - 1, y);
            for (int j = 0; j < l.count; j++) {
                int k = l.reverse ? l.count - 1 - j : j;
                Vars.world.tile(x + k * l.gap, y).setBlock(l.block, team, 0);
            }
            if (l.bridge) for (int k = 0; k + 1 < l.count; k++) Vars.world.build(x + k * l.gap, y).configureAny(Vars.world.build(x + (k + 1) * l.gap, y).pos());
            entrances[i] = Vars.world.build(x, y);
            int end = x + (l.count - 1) * l.gap + 1;

            Block counter;
            if (liquid) {
                LiquidVoid v = new LiquidVoid("bridge-counter-" + i);
                v.liquidCapacity = 100000f;
                v.buildType = () -> v.new LiquidVoidBuild() {
                    @Override public void handleLiquid(Building source, Liquid liq, float amount) { received[lane] += amount; }
                };
                counter = v;
            } else {
                ItemVoid v = new ItemVoid("bridge-counter-" + i);
                v.buildType = () -> v.new ItemVoidBuild() {
                    @Override public void handleItem(Building source, Item it) { received[lane]++; }
                    @Override public void handleStack(Item it, int c, Teamc source) { received[lane] += c; }
                    @Override public int acceptStack(Item it, int c, Teamc source) { return c; }
                };
                counter = v;
            }
            counter.init();
            Vars.world.tile(end, y).setBlock(counter, team, 0);
        }
        int half = 100 * 60;
        for (int tick = 0; tick < 2 * half; tick++) {
            if (tick == half) Arrays.fill(received, 0);
            Time.delta = 1f;
            Time.time += 1f;
            Vars.state.tick += 1;
            for (int i = 0; i < n; i++) {
                Building e = entrances[i];
                if (e.block.hasLiquids) {
                    float room = e.block.liquidCapacity - e.liquids.get(Liquids.water);
                    if (room > 0) e.handleLiquid(sources[i], Liquids.water, room);
                } else while (e.acceptItem(sources[i], Items.copper)) e.handleItem(sources[i], Items.copper);
            }
            Groups.update();
        }
        for (int i = 0; i < n; i++) {
            Lane l = lanes.get(i);
            System.out.printf(Locale.ROOT, "%s gap %d x%d%s: %.2f %s/s%n", l.block.name, l.gap, l.count, l.reverse ? " reversed" : "", received[i] / 100.0, l.block.hasLiquids ? "units" : "items");
        }
        System.exit(0);
    }
}
