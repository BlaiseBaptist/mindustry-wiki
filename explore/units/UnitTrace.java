import arc.*;
import arc.struct.*;
import mindustry.*;
import mindustry.content.*;
import mindustry.game.*;
import mindustry.gen.*;
import mindustry.type.*;
import mindustry.world.*;
import mindustry.world.blocks.distribution.Conveyor.ConveyorBuild;
import java.util.*;

/** Writes what the prints of model/UnitLaw.bend and UnitNova.bend do in the real game, for tests/unit-traces.mjs. One case:
 *  CASE unit. Then a line of ticks, one word each: for each item the bit that came; for each item 1 if its conveyor
 *  updates before the factory in this tick; for each item wait,belt,stock after the tick; the units that left.
 *  args: ticks, cases for each unit, seed. */
public class UnitTrace implements ApplicationListener {
    static String[] args;
    static final String[][] UNITS = {
        {"dagger", "ground-factory", "silicon", "lead"}, {"crawler", "ground-factory", "silicon", "coal"}, {"flare", "air-factory", "silicon"},
        {"mono", "air-factory", "silicon", "lead"}, {"risso", "naval-factory", "silicon", "metaglass"}, {"retusa", "naval-factory", "silicon", "titanium"},
        {"nova", "ground-factory", "silicon", "lead", "titanium"}};
    public static void main(String[] a) { args = a; UnitLab.start(new UnitTrace()); }

    public void init() {
        try {
            UnitLab.load();
            int ticks = Integer.parseInt(args[0]), cases = Integer.parseInt(args[1]); var rnd = new Random(Long.parseLong(args[2]));
            var out = new StringBuilder();
            for (var u : UNITS) for (int c = 0; c < cases; c++) one(u, c, ticks, rnd, out);
            System.out.print(out); System.out.flush();
            System.exit(0);
        } catch (Throwable t) { t.printStackTrace(); System.exit(1); }
    }

    static void one(String[] u, int c, int ticks, Random rnd, StringBuilder out) {
        UnitLab.world();
        int n = u.length - 2; boolean nova = n == 3; Team team = Team.sharded;
        if (u[1].startsWith("naval")) for (Tile t : Vars.world.tiles) t.setFloor((mindustry.world.blocks.environment.Floor)Blocks.water);
        var order = new ArrayList<Integer>(); for (int i = 0; i <= n + 1; i++) order.add(i);
        Collections.shuffle(order, rnd);
        for (int i : order) {
            if (i == n) UnitLab.at(1, nova ? 2 : 1).setBlock(Vars.content.block(u[1]), team, nova ? 0 : 3);
            else if (i == n + 1) UnitLab.at(nova ? 0 : 3, nova ? 4 : n).setBlock(Blocks.powerNode, team, 0);
            else UnitLab.at(nova ? i : 3, nova ? 0 : i).setBlock(Blocks.conveyor, team, nova ? 1 : 2);
        }
        Building factory = UnitLab.at(1, nova ? 2 : 1).build, node = UnitLab.at(nova ? 0 : 3, nova ? 4 : n).build;
        factory.configureAny(Vars.content.unit(u[0]));
        node.configureAny(factory.pos());
        Building[] belts = new Building[n], from = new Building[n]; Item[] items = new Item[n]; int[] level = new int[n];
        // How often each inlet brings an item: from starved to flooded, changing now and then.
        double[] often = new double[n];
        for (int i = 0; i < n; i++) {
            belts[i] = UnitLab.at(nova ? i : 3, nova ? 0 : i).build; items[i] = Vars.content.item(u[2 + i]);
            Tile back = UnitLab.at(nova ? i : 4, nova ? -1 : i); back.setBlock(Blocks.conveyor, team, nova ? 1 : 2); from[i] = back.build;
        }
        Tile src = UnitLab.at(nova ? 0 : 6, nova ? 8 : 5); src.setBlock(Blocks.powerSource, team, 0); src.build.configureAny(node.pos());
        out.append("CASE ").append(u[0]).append('\n');
        var done = new Seq<Unit>();
        for (int t = 0; t < ticks; t++) {
            arc.util.Time.delta = 1f; arc.util.Time.time += 1f; Vars.state.tick += 1;
            var word = new StringBuilder();
            for (int i = 0; i < n; i++) {
                if (t == 0 || rnd.nextInt(700) == 0) often[i] = new double[]{0, 0.01, 0.02, 0.04, 0.08, 0.2, 1}[rnd.nextInt(7)];
                boolean came = rnd.nextDouble() < often[i];
                word.append(came ? 1 : 0);
                if (came) level[i]++;
                if (level[i] > 0 && belts[i].acceptItem(from[i], items[i])) { belts[i].handleItem(from[i], items[i]); level[i]--; }
                level[i] = Math.min(level[i], 5);
            }
            // The order changes: a sleeping conveyor leaves the list, one that wakes joins at the end (an item wakes it, above).
            int at = 0, mine = -1; int[] place = new int[n];
            for (var b : Groups.build) { if (b == factory) mine = at; for (int i = 0; i < n; i++) if (b == belts[i]) place[i] = at; at++; }
            word.append(',');
            for (int i = 0; i < n; i++) word.append(place[i] < mine ? 1 : 0);
            Groups.update(); Groups.powerGraph.each(g -> g.update());
            for (var x : Groups.unit) done.add(x);
            for (int i = 0; i < n; i++) word.append(',').append(level[i]).append(',').append(((ConveyorBuild)belts[i]).len).append(',').append(factory.items.get(items[i]));
            word.append(',').append(done.size);
            done.each(Unit::remove); done.clear();
            out.append(word).append(t + 1 < ticks ? ' ' : '\n');
        }
    }
}
