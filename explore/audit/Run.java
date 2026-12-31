import arc.*;
import arc.backend.headless.*;
import arc.math.geom.*;
import arc.util.*;
import mindustry.*;
import mindustry.content.*;
import mindustry.core.*;
import mindustry.game.*;
import mindustry.gen.*;
import mindustry.type.*;
import mindustry.ui.*;
import mindustry.world.*;
import mindustry.world.blocks.sandbox.ItemVoid;
import java.util.*;

/** Runs a file of `sim2 cases` in the real game for SECONDS and says what comes out in the second half.
 *  It places the case's blocks and feeds as explore/sim2/game/Compare.java does, but leaves the game's own
 *  order of neighbors, and takes any block, also those that sim2 doesn't know.
 *  args: case-file seconds [block,x,y ...] [stagger=SEED,TICKS]
 *  The blocks named last are placed after the others and join the grid. stagger: every block is placed at a random
 *  tick of the first TICKS, in random order, while the belts outside already run; power comes when the last one stands. */
public class Run implements ApplicationListener {
    static final int O = 45;
    static String[] args;
    static final int[] out = new int[3];
    static ItemVoid counter;
    public static void main(String[] a) {
        args = a;
        Vars.platform = new Platform(){}; Vars.net = new mindustry.net.Net(Vars.platform.getNet()); Log.level = Log.LogLevel.err;
        new HeadlessApplication(new Run(), t -> { t.printStackTrace(); System.exit(1); });
    }
    static Point2 point(String s) { String[] p = s.split(":"); return new Point2(Integer.parseInt(p[0]), Integer.parseInt(p[1])); }
    static Building put(String name, int x, int y, int rot) {
        Block b = name.equals("item-void") ? counter : Vars.content.block(name);
        int o = (b.size - 1) / 2;
        Tile t = Vars.world.tile(O + x + o, O + y + o);
        t.setBlock(b, Team.sharded, rot);
        return t.build;
    }
    static void configure(Building b, String[] f) {
        int x = Integer.parseInt(f[2]), y = Integer.parseInt(f[3]);
        if (!f[5].equals("-")) b.configureAny(Vars.content.item(f[5]));
        else if (!f[6].equals("-")) b.configureAny(point(f[6]).sub(x, y));
        else if (!f[7].equals("-") && !f[7].equals("none")) { var l = new ArrayList<Point2>(); for (String s : f[7].split(";")) l.add(point(s).sub(x, y)); b.configureAny(l.toArray(new Point2[0])); }
    }
    public void init() {
        try {
            Core.settings.setDataDirectory(Core.files.absolute(System.getProperty("java.io.tmpdir") + "/audit-config-" + ProcessHandle.current().pid()));
            Vars.loadLocales = false; Vars.headless = true; Vars.loadSettings(); Vars.init();
            Core.bundle = I18NBundle.createEmptyBundle();
            UI.loadColors(); Fonts.loadContentIconsHeadless(); Vars.content.createBaseContent(); Vars.content.createModContent(); Vars.content.init();
            counter = new ItemVoid("audit-counter") {{ buildType = () -> new ItemVoidBuild() {
                @Override public void handleItem(Building s, Item it) { out[it == Items.sand ? 0 : it == Items.coal ? 1 : 2]++; } }; }};
            counter.init();
            Vars.state.teams = new Teams(); Time.clear(); Time.delta = 1f;
            Vars.world.loadGenerator(160, 160, ts -> ts.each((x, y) -> ts.set(x, y, new Tile(x, y, Blocks.stone, Blocks.air, Blocks.air))));
            Vars.state.rules = new Rules(); Vars.state.rules.waves = false; Vars.state.set(GameState.State.playing);
            var builds = new ArrayList<Building>(); var specs = new ArrayList<String[]>(); var feeds = new ArrayList<String[]>(); var grid = new ArrayList<Building>(); var gridAt = new ArrayList<Integer>();
            for (String line : java.nio.file.Files.readAllLines(java.nio.file.Path.of(args[0]))) {
                String[] f = line.split("\t", -1);
                if (f[0].equals("B")) { specs.add(f); builds.add(null); }
                if (f[0].equals("F")) feeds.add(f);
                if (f[0].equals("G")) gridAt.add(Integer.parseInt(f[1]));
            }
            var more = new ArrayList<String>(); Random dice = null; int span = 0;
            for (int i = 2; i < args.length; i++) {
                if (args[i].startsWith("stagger=")) { String[] e = args[i].substring(8).split(","); dice = new Random(Long.parseLong(e[0])); span = Integer.parseInt(e[1]); }
                else more.add(args[i]);
            }
            // When each block is placed, and which goes first of those that share a tick.
            int[] when = new int[specs.size()]; var turn = new ArrayList<Integer>();
            for (int i = 0; i < when.length; i++) { when[i] = dice == null ? 0 : dice.nextInt(span); turn.add(i); }
            if (dice != null) Collections.shuffle(turn, dice);
            int n = feeds.size(), ticks = Integer.parseInt(args[1]) * 60; double[] acc = new double[n];
            int[] half = null; int left = specs.size();
            for (int t = 0; t <= ticks; t++) {
                for (int i : turn) if (when[i] == t) { String[] f = specs.get(i); builds.set(i, put(f[1], Integer.parseInt(f[2]), Integer.parseInt(f[3]), Integer.parseInt(f[4]))); left--; if (dice != null && !f[1].equals("power-node")) configure(builds.get(i), f); }
                if (left == 0) {
                    left = -1;
                    for (int i = 0; i < specs.size(); i++) if (dice == null || specs.get(i)[1].equals("power-node")) configure(builds.get(i), specs.get(i));
                    for (int i : gridAt) grid.add(builds.get(i));
                    for (String m : more) { String[] e = m.split(","); grid.add(put(e[0], Integer.parseInt(e[1]), Integer.parseInt(e[2]), 0)); }
                    Tile far = Vars.world.tile(3, 3); far.setBlock(Blocks.powerSource, Team.sharded, 0);
                    for (Building g : grid) g.power.graph.addGraph(far.build.power.graph);
                }
                if (t == 0) continue;
                Time.update(); Vars.state.tick += 1;
                for (int i = 0; i < n; i++) {
                    String[] f = feeds.get(i); Building to = builds.get(Integer.parseInt(f[1])), from = builds.get(Integer.parseInt(f[2])); Item it = Vars.content.item(f[3]);
                    acc[i] += Double.parseDouble(f[4]) / 60;
                    while (acc[i] >= 1 && to != null && from != null && to.acceptItem(from, it)) { to.handleItem(from, it); acc[i] -= 1; }
                    acc[i] = Math.min(5, acc[i]);
                }
                Groups.updatePooling(); Groups.all.update(); Groups.powerGraph.each(g -> g.update()); Groups.build.update();
                if (t == ticks / 2) half = out.clone();
            }
            double s = (ticks - ticks / 2) / 60.0;
            System.out.printf(Locale.ROOT, "%.4f silicon/s in the second half; coal out %d, sand out %d in all%n", (out[2] - half[2]) / s, out[1], out[0]);
            System.exit(0);
        } catch (Throwable t) { t.printStackTrace(); System.exit(1); }
    }
}
