import arc.*;
import arc.backend.headless.*;
import arc.struct.*;
import arc.util.*;
import mindustry.*;
import mindustry.content.*;
import mindustry.core.*;
import mindustry.entities.units.BuildPlan;
import mindustry.game.*;
import mindustry.game.EventType.BlockBuildEndEvent;
import mindustry.gen.*;
import mindustry.input.InputHandler;
import mindustry.world.*;
import mindustry.world.blocks.ConstructBlock.ConstructBuild;
import mindustry.world.blocks.distribution.*;
import mindustry.world.blocks.power.PowerNode.PowerNodeBuild;
import java.util.*;

/**
 * Pastes schematics the way a desktop player does and prints what stands afterwards, one JSON line each.
 * args: one file with a job on each line, its fields separated by tabs:
 *   the base64 schematic
 *   the order in which the queued plans are built, as numbers with commas, or - for the queue's own
 *   what stands before, as block,x,y;block,x,y;... in the file's coordinates, or -
 *   where a second copy is pasted after the first one stands, as dx,dy, or -
 *   player, or helper: another unit finishes every block, so playerPlaced is not run
 *   if given: turn (a quarter turn, as the player's key does), flipx or flipy
 *
 * The game's own code: Schematics.readBase64 and toPlans, InputHandler.flushPlans (validPlace, addBuild),
 * BuilderComp.updateBuildLogic of an alpha unit of a real player, Build.beginPlace, ConstructBuild,
 * constructFinish, placed(). Imitated: the mouse click (flushPlans is called on all plans of toPlans),
 * and the one line of constructFinish that a headless game skips, playerPlaced(config) for the local
 * player's blocks, here run from BlockBuildEndEvent. The builder has unlimited range and does not move.
 */
public class PasteMore implements ApplicationListener {
    static final int OX = 40, OY = 40;
    static String[] args;

    static class Input extends InputHandler {
        @Override public void useSchematic(Schematic schem, boolean checkHidden) {}
        @Override public int schemOriginX() { return OX; }
        @Override public int schemOriginY() { return OY; }
        void click(Seq<BuildPlan> plans) { flushPlans(plans); }
    }

    public static void main(String[] a) {
        args = a; Vars.platform = new Platform(){}; Vars.net = new mindustry.net.Net(Vars.platform.getNet()); Log.level = Log.LogLevel.err;
        new HeadlessApplication(new PasteMore(), t -> { t.printStackTrace(); System.exit(1); });
    }

    public void init() {
        try {
            Core.settings.setDataDirectory(Core.files.local("build/tmpconfig")); Vars.loadLocales = false; Vars.headless = true; Vars.loadSettings(); Vars.init();
            Core.bundle = I18NBundle.createBundle(new arc.files.Fi("vendor/assets/bundles/bundle"), Locale.ROOT);
            UI.loadColors(); mindustry.ui.Fonts.loadContentIconsHeadless(); Vars.content.createBaseContent(); Vars.content.createModContent(); Vars.content.init();
            Events.on(BlockBuildEndEvent.class, e -> {
                if (!helper && !e.breaking && e.tile.build != null && Vars.player != null && e.unit == Vars.player.unit()) e.tile.build.playerPlaced(e.config);
            });
            Vars.logic = new Logic();
            UnitTypes.alpha.buildRange = 100000f; // the player stays near enough to every plan
            Input input = new Input();
            for (String line : java.nio.file.Files.readAllLines(java.nio.file.Path.of(args[0]))) paste(input, line.split("\t"));
            System.exit(0);
        } catch (Throwable t) { t.printStackTrace(); System.exit(1); }
    }

    static boolean helper;

    static void paste(Input input, String[] job) throws Exception {
        Schematic s = Schematics.readBase64(job[0]);
        Vars.player = Player.create();
        Vars.logic.reset();
        for (Block b : Vars.content.blocks()) if (b instanceof ItemBridge bridge) bridge.lastBuild = null;
        Vars.world.loadGenerator(120, 120, tiles -> tiles.each((x, y) -> tiles.set(x, y, new Tile(x, y, Blocks.stone, Blocks.air, Blocks.air))));
        Vars.state.rules = new Rules();
        Vars.state.rules.waves = false;
        Vars.state.set(GameState.State.playing);
        Team team = Team.sharded;
        Vars.world.tile(100, 100).setBlock(Blocks.coreNucleus, team);
        var core = team.core();
        for (var item : Vars.content.items()) core.items.set(item, 100000);

        Player player = Player.create();
        player.name = "paster";
        player.team(team);
        Vars.player = player;
        Unit unit = UnitTypes.alpha.create(team);
        unit.set(36 * 8f, 36 * 8f);
        unit.add();
        player.unit(unit);
        player.add();

        var plans = new Schematics().toPlans(s, OX + s.width / 2, OY + s.height / 2);
        if (plans.size != s.tiles.size) throw new IllegalStateException("toPlans dropped plans");
        helper = job[4].equals("helper");
        var before = new HashSet<Building>();
        if (!job[2].equals("-")) for (String one : job[2].split(";")) {
            String[] f = one.split(",");
            Tile tile = Vars.world.tile(OX + Integer.parseInt(f[1]), OY + Integer.parseInt(f[2]));
            tile.setBlock(Vars.content.block(f[0]), team, 0);
            before.add(tile.build);
            tile.build.placed();
        }
        if (job.length > 5) {
            if (job[5].equals("turn")) input.rotatePlans(plans, 1); else input.flipPlans(plans, job[5].equals("flipx"));
        }
        input.click(plans);
        if (!job[1].equals("-")) {
            var all = new ArrayList<BuildPlan>();
            for (BuildPlan p : unit.plans) all.add(p);
            unit.plans.clear();
            for (String k : job[1].split(",")) unit.plans.addLast(all.get(Integer.parseInt(k)));
            if (unit.plans.size != all.size()) throw new IllegalStateException("not an order");
        }
        var queued = new ArrayList<String>();
        for (BuildPlan p : unit.plans) queued.add(at(p.block, p.x, p.y));

        int ticks = 0;
        while (unit.plans.size > 0 && ticks < 100000) {
            Time.delta = 1f; Time.time += 1f; Vars.state.tick += 1; ticks++;
            unit.updateBuildLogic();
        }

        if (!job[3].equals("-")) {
            String[] d = job[3].split(",");
            input.click(new Schematics().toPlans(s, OX + s.width / 2 + Integer.parseInt(d[0]), OY + s.height / 2 + Integer.parseInt(d[1])));
            ticks = 0;
            while (unit.plans.size > 0 && ticks < 100000) {
                Time.delta = 1f; Time.time += 1f; Vars.state.tick += 1; ticks++;
                unit.updateBuildLogic();
            }
        }

        if (unit.plans.size > 0) throw new IllegalStateException("unbuilt plans: " + unit.plans.size);
        var out = new ArrayList<String>();
        var seen = new HashSet<Building>();
        for (Tile tile : Vars.world.tiles) {
            Building b = tile.build;
            if (b == null || b.block == Blocks.coreNucleus || !seen.add(b)) continue;
            if (b instanceof ConstructBuild c) throw new IllegalStateException("unfinished " + c.current.name);
            String item = null, to = "null", valid = "null";
            var links = new ArrayList<String>();
            if (b instanceof Sorter.SorterBuild so && so.sortItem != null) item = so.sortItem.name;
            if (b instanceof mindustry.world.blocks.storage.Unloader.UnloaderBuild u && u.sortItem != null) item = u.sortItem.name;
            if (b instanceof ItemBridge.ItemBridgeBuild br && br.link != -1) {
                to = point(br.link);
                valid = String.valueOf(((ItemBridge)br.block).linkValid(br.tile, Vars.world.tile(br.link)));
            }
            if (b instanceof MassDriver.MassDriverBuild m && m.link != -1) {
                to = point(m.link);
                var other = Vars.world.build(m.link);
                valid = String.valueOf(other != null && other.block == m.block && other.team == team && m.within(other, ((MassDriver)m.block).range));
            }
            if (b instanceof PowerNodeBuild) for (int i = 0; i < b.power.links.size; i++) links.add(point(b.power.links.get(i)));
            Collections.sort(links);
            int low = (b.block.size - 1) / 2;
            int graph = b.power == null ? 0 : b.power.graph.getID();
            out.add("{\"graph\":" + graph + ",\"before\":" + before.contains(b) + ",\"block\":\"" + b.block.name + "\",\"x\":" + (b.tileX() - low - OX) + ",\"y\":" + (b.tileY() - low - OY) +
                ",\"rot\":" + b.rotation + ",\"item\":" + (item == null ? "null" : "\"" + item + "\"") + ",\"to\":" + to +
                ",\"valid\":" + valid + ",\"links\":[" + String.join(",", links) + "]}");
        }
        System.out.println("PASTE {\"queued\":[" + String.join(",", queued) + "],\"ticks\":" + ticks + ",\"tiles\":[" + String.join(",", out) + "]}");
        unit.remove();
        player.remove();
    }

    static String point(int pos) {
        return "[" + (arc.math.geom.Point2.x(pos) - OX) + "," + (arc.math.geom.Point2.y(pos) - OY) + "]";
    }

    static String at(Block b, int x, int y) {
        int low = (b.size - 1) / 2;
        return "\"" + b.name + "@" + (x - low - OX) + "," + (y - low - OY) + "\"";
    }
}
