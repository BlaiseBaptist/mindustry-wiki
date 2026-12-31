import arc.*;
import arc.backend.headless.*;
import arc.util.*;
import mindustry.*;
import mindustry.core.*;
import mindustry.type.*;
import mindustry.world.*;
import mindustry.world.blocks.defense.*;
import mindustry.world.blocks.distribution.*;
import mindustry.world.blocks.liquid.*;
import mindustry.world.blocks.power.*;
import mindustry.world.blocks.production.*;
import mindustry.world.blocks.storage.*;
import mindustry.world.consumers.*;
import java.util.*;

/** Prints data/blocks.tsv: the numbers of every block the simulator knows, read from the game itself.
 *  key=value pairs after the name; rates are per tick, floats as the game has them. */
public class Blocks implements ApplicationListener {
    static final String[] NAMES = """
        silicon-smelter silicon-crucible graphite-press multi-press kiln plastanium-compressor phase-weaver surge-smelter
        pyratite-mixer blast-mixer cryofluid-mixer melter pulverizer coal-centrifuge spore-press cultivator water-extractor
        combustion-generator steam-generator differential-generator rtg-generator solar-panel solar-panel-large
        thorium-reactor impact-reactor battery battery-large power-node power-node-large
        overdrive-projector overdrive-dome conveyor titanium-conveyor junction router distributor sorter inverted-sorter
        overflow-gate underflow-gate unloader bridge-conveyor phase-conveyor conduit pulse-conduit liquid-router
        bridge-conduit""".trim().split("\\s+");

    public static void main(String[] a) {
        Vars.platform = new Platform(){};
        Vars.net = new mindustry.net.Net(Vars.platform.getNet());
        Log.level = Log.LogLevel.err;
        new HeadlessApplication(new Blocks(), t -> { t.printStackTrace(); System.exit(1); });
    }

    static String stacks(ItemStack[] s) {
        var j = new StringJoiner(",");
        for (var x : s) j.add(x.item.id + ":" + x.amount);
        return j.toString();
    }

    public void init() {
        Core.settings.setDataDirectory(Core.files.absolute(System.getProperty("java.io.tmpdir") + "/overdrive-config-" + ProcessHandle.current().pid()));
        Vars.loadLocales = false; Vars.headless = true; Vars.loadSettings(); Vars.init();
        Core.bundle = I18NBundle.createEmptyBundle();
        UI.loadColors(); mindustry.ui.Fonts.loadContentIconsHeadless(); Vars.content.createBaseContent(); Vars.content.init();
        System.out.println("# Mindustry v160.9, written by game/Blocks.java. Don't edit.");
        for (Item i : Vars.content.items()) if (i.id < 16)
            System.out.println("item\t" + i.id + "\t" + i.name + "\t" + i.flammability + "\t" + i.radioactivity + "\t" + i.explosiveness);
        for (String name : NAMES) {
            Block b = Vars.content.block(name);
            var s = new StringBuilder("block\t" + name);
            int cost = 0;
            for (var r : b.requirements) cost += r.amount;
            put(s, "kind", kind(b));
            put(s, "size", b.size); put(s, "cost", cost); put(s, "materials", stacks(b.requirements));
            put(s, "items", b.hasItems ? b.itemCapacity : 0); put(s, "liquids", b.hasLiquids ? b.liquidCapacity : 0);
            put(s, "boosted", b.canOverdrive ? 1 : 0);
            put(s, "power", b.hasPower ? 1 : 0); put(s, "gives", b.outputsPower ? 1 : 0); put(s, "uses", b.consumesPower ? 1 : 0);
            if (b.consPower != null) put(s, b.consPower.buffered ? "buffer" : "use", b.consPower.buffered ? b.consPower.capacity : b.consPower.usage);
            for (Consume c : b.consumers) {
                if (c instanceof ConsumeItems i) put(s, c.optional ? "boost" : "in", stacks(i.items));
                if (c instanceof ConsumeLiquid l) put(s, "liquid", l.liquid.id + ":" + l.amount);
                if (c instanceof ConsumeItemFlammable) put(s, "burns", "flammable");
                if (c instanceof ConsumeItemRadioactive) put(s, "burns", "radioactive");
            }
            if (b instanceof GenericCrafter g) {
                put(s, "craft", g.craftTime);
                put(s, "dump", g.dumpTime);
                if (g.outputItems != null) put(s, "out", stacks(g.outputItems));
                if (g.outputLiquid != null) put(s, "pours", g.outputLiquid.liquid.id + ":" + g.outputLiquid.amount);
            }
            if (b instanceof SolidPump p) put(s, "pours", p.result.id + ":" + p.pumpAmount * p.size * p.size / (p.size * p.size));
            if (b instanceof PowerGenerator g) put(s, "make", g.powerProduction);
            if (b instanceof ConsumeGenerator g) {
                put(s, "burn", g.itemDuration);
                var j = new StringJoiner(",");
                for (Item i : Vars.content.items()) if (g.itemDurationMultipliers.containsKey(i)) j.add(i.id + ":" + g.itemDurationMultipliers.get(i, 1));
                if (j.length() > 0) put(s, "longer", j.toString());
            }
            if (b instanceof NuclearReactor r) {
                put(s, "burn", r.itemDuration); put(s, "heating", r.heating); put(s, "coolant", r.coolantPower);
                put(s, "hotter", r.heatConsumeRate); put(s, "ambient", r.ambientCooldownTime);
            }
            if (b instanceof ImpactReactor r) { put(s, "burn", r.itemDuration); put(s, "warmup", r.warmupSpeed); }
            if (b instanceof OverdriveProjector o) {
                put(s, "reload", o.reload); put(s, "range", o.range); put(s, "speed", o.speedBoost); put(s, "phase", o.hasBoost ? o.speedBoostPhase : 0);
                put(s, "farther", o.hasBoost ? o.phaseRangeBoost : 0); put(s, "burn", o.useTime);
            }
            if (b instanceof Conveyor c) put(s, "speed", c.speed);
            if (b instanceof Router r) put(s, "speed", r.speed);
            if (b instanceof Junction r) put(s, "speed", r.speed);
            if (b instanceof Unloader u) put(s, "speed", u.speed);
            if (b instanceof PowerNode n) { put(s, "range", n.laserRange); put(s, "links", n.maxNodes); }
            if (b instanceof Conduit c) put(s, "pressure", c.liquidPressure);
            if (b instanceof ItemBridge i) put(s, "range", i.range);
            System.out.println(s);
        }
        System.exit(0);
    }
    static void put(StringBuilder s, String k, Object v) { s.append('\t').append(k).append('=').append(v); }
    static String kind(Block b) {
        if (b instanceof OverdriveProjector) return "Booster";
        if (b instanceof SolidPump) return "Extractor";
        if (b instanceof GenericCrafter) return "Crafter";
        if (b instanceof ConsumeGenerator) return "Burner";
        if (b instanceof SolarGenerator) return "Solar";
        if (b instanceof NuclearReactor) return "Reactor";
        if (b instanceof ImpactReactor) return "Impact";
        if (b instanceof Battery) return "Battery";
        if (b instanceof PowerNode) return "Node";
        if (b instanceof Conveyor) return "Belt";
        if (b instanceof Router) return "Router";
        if (b instanceof Junction) return "Junction";
        if (b instanceof Sorter s) return s.invert ? "Inverted" : "Sorter";
        if (b instanceof OverflowGate g) return g.invert ? "Underflow" : "Overflow";
        if (b instanceof Unloader) return "Unloader";
        if (b instanceof BufferedItemBridge) return "Bridge";
        if (b instanceof LiquidBridge) return "LiquidBridge";
        if (b instanceof ItemBridge) return "Phase";
        if (b instanceof LiquidRouter) return "LiquidRouter";
        if (b instanceof Conduit) return "Conduit";
        return "Other";
    }
}
