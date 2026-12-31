import arc.*;
import arc.backend.headless.*;
import arc.struct.*;
import arc.util.*;
import mindustry.*;
import mindustry.content.*;
import mindustry.core.*;
import mindustry.ctype.*;
import mindustry.type.*;
import mindustry.world.*;
import mindustry.world.blocks.defense.*;
import mindustry.world.blocks.distribution.*;
import mindustry.world.blocks.liquid.*;
import mindustry.world.blocks.power.*;
import mindustry.world.blocks.production.*;
import mindustry.world.blocks.storage.*;
import mindustry.world.consumers.*;
import mindustry.world.meta.*;
import java.math.BigDecimal;
import java.math.BigInteger;
import java.nio.file.*;
import java.util.*;

/** Dumps exact Serpulo block facts from Mindustry v160.9 as JSON. */
public class DumpFacts implements ApplicationListener {
    static String outPath;

    public static void main(String[] args) {
        outPath = args.length > 0 ? args[0] : "facts.json";
        Vars.platform = new Platform(){};
        Vars.net = new mindustry.net.Net(Vars.platform.getNet());
        Log.level = Log.LogLevel.err;
        new HeadlessApplication(new DumpFacts(), t -> { t.printStackTrace(); System.exit(1); });
    }

    @Override
    public void init() {
        try {
            Core.settings.setDataDirectory(Core.files.local("tmpconfig"));
            Vars.loadLocales = false;
            Vars.headless = true;
            Vars.loadSettings();
            Vars.init();
            Core.bundle = I18NBundle.createEmptyBundle();
            UI.loadColors();
            mindustry.ui.Fonts.loadContentIconsHeadless();
            Vars.content.createBaseContent();
            Vars.content.createModContent();
            Vars.content.init();

            String json = buildJson();
            java.nio.file.Files.writeString(Path.of(outPath), json);
            System.exit(0);
        } catch (Throwable t) {
            t.printStackTrace();
            System.exit(1);
        }
    }

    static BigInteger[] toFrac(BigDecimal bd) {
        BigInteger num = bd.unscaledValue();
        int scale = bd.scale();
        BigInteger den = BigInteger.ONE;
        if (scale > 0) {
            den = BigInteger.TEN.pow(scale);
        } else if (scale < 0) {
            num = num.multiply(BigInteger.TEN.pow(-scale));
        }
        if (num.equals(BigInteger.ZERO)) return new BigInteger[]{BigInteger.ZERO, BigInteger.ONE};
        BigInteger g = num.abs().gcd(den);
        return new BigInteger[]{num.divide(g), den.divide(g)};
    }

    static String frac(float f) {
        BigInteger[] r = toFrac(new BigDecimal(Float.toString(f)));
        return r[0] + "/" + r[1];
    }

    static String fracMul(float a, float b) {
        BigDecimal bd = new BigDecimal(Float.toString(a)).multiply(new BigDecimal(Float.toString(b)));
        BigInteger[] r = toFrac(bd);
        return r[0] + "/" + r[1];
    }

    static String fracDiv(float a, float b) {
        BigInteger[] fa = toFrac(new BigDecimal(Float.toString(a)));
        BigInteger[] fb = toFrac(new BigDecimal(Float.toString(b)));
        BigInteger num = fa[0].multiply(fb[1]);
        BigInteger den = fa[1].multiply(fb[0]);
        if (den.signum() < 0) { num = num.negate(); den = den.negate(); }
        BigInteger g = num.abs().gcd(den);
        return num.divide(g) + "/" + den.divide(g);
    }

    static String fracInt(int num, int den) {
        BigInteger g = BigInteger.valueOf(Math.abs(num)).gcd(BigInteger.valueOf(Math.abs(den)));
        return (num / g.intValue()) + "/" + (den / g.intValue());
    }

    static void str(StringBuilder b, String s) {
        b.append('"');
        for (char c : s.toCharArray()) {
            switch (c) {
                case '"' -> b.append("\\\"");
                case '\\' -> b.append("\\\\");
                case '\n' -> b.append("\\n");
                case '\r' -> {}
                case '\t' -> b.append("\\t");
                default -> { if (c < 0x20) b.append(String.format("\\u%04x", (int)c)); else b.append(c); }
            }
        }
        b.append('"');
    }

    static boolean isSerpuloBuildable(Block b) {
        return b.isOnPlanet(Planets.serpulo)
            && b.buildVisibility != BuildVisibility.hidden
            && b.buildVisibility != BuildVisibility.debugOnly
            && b.buildVisibility != BuildVisibility.sandboxOnly;
    }

    static String className(Block b) {
        String s = b.getClass().getSimpleName();
        if (s.isEmpty()) s = b.getClass().getSuperclass().getSimpleName();
        return s;
    }

    static void appendCost(StringBuilder b, Block block) {
        b.append("\"buildCost\":{");
        int total = 0;
        for (int i = 0; i < block.requirements.length; i++) {
            ItemStack s = block.requirements[i];
            if (i > 0) b.append(',');
            str(b, s.item.name);
            b.append(':').append(s.amount);
            total += s.amount;
        }
        b.append("},\"totalBuildCost\":").append(total);
    }

    static String buildJson() {
        StringBuilder b = new StringBuilder(1 << 16);
        b.append("{\n  \"version\": "); str(b, Version.buildString());
        b.append(",\n  \"planet\": \"serpulo\"");
        b.append(",\n  \"ticksPerSecond\": 60");

        List<Block> crafters = new ArrayList<>();
        List<Block> transport = new ArrayList<>();
        List<PowerGenerator> generators = new ArrayList<>();
        List<OverdriveProjector> overdrive = new ArrayList<>();

        for (Content raw : Vars.content.getBy(ContentType.block)) {
            if (!(raw instanceof Block blk)) continue;
            if (!isSerpuloBuildable(blk)) continue;
            if (blk instanceof GenericCrafter || blk instanceof Separator || blk instanceof Incinerator) {
                crafters.add(blk);
            } else if (blk instanceof PowerGenerator pg) {
                generators.add(pg);
            } else if (blk instanceof OverdriveProjector op) {
                overdrive.add(op);
            } else if (isTransport(blk)) {
                transport.add(blk);
            }
        }

        appendCrafters(b, crafters);
        appendTransport(b, transport);
        appendGenerators(b, generators);
        appendOverdrive(b, overdrive);

        b.append("\n}\n");
        return b.toString();
    }

    static boolean isTransport(Block blk) {
        return blk instanceof Conveyor
            || blk instanceof StackConveyor
            || blk instanceof Junction
            || blk instanceof ItemBridge
            || blk instanceof Sorter
            || blk instanceof Router
            || blk instanceof OverflowGate
            || blk instanceof Unloader
            || blk instanceof MassDriver
            || blk instanceof Conduit
            || blk instanceof LiquidRouter
            || blk instanceof LiquidJunction
            || blk instanceof PowerNode;
    }

    static void appendCrafters(StringBuilder b, List<Block> crafters) {
        b.append(",\n  \"crafters\": [\n");
        for (int idx = 0; idx < crafters.size(); idx++) {
            Block blk = crafters.get(idx);
            if (idx > 0) b.append(",\n");
            b.append("    {\n");
            b.append("      \"name\": "); str(b, blk.name); b.append(",\n");
            b.append("      \"class\": "); str(b, className(blk)); b.append(",\n");
            b.append("      \"category\": "); str(b, blk.category.name()); b.append(",\n");
            b.append("      \"size\": ").append(blk.size).append(",\n");
            b.append("      "); appendCost(b, blk); b.append(",\n");
            b.append("      \"hasItems\": ").append(blk.hasItems).append(",\n");
            b.append("      \"itemCapacity\": ").append(blk.itemCapacity).append(",\n");
            b.append("      \"hasLiquids\": ").append(blk.hasLiquids).append(",\n");
            b.append("      \"liquidCapacity\": ").append(Float.toString(blk.liquidCapacity)).append(",\n");
            b.append("      \"unloadable\": ").append(blk.unloadable).append(",\n");
            b.append("      \"dumpTimeTicks\": ").append(blk.dumpTime).append(",\n");

            List<ItemStack> inItems = new ArrayList<>();
            List<ConsumeLiquid> inLiquids = new ArrayList<>();
            float powerPerTick = 0f;
            for (Consume c : blk.consumers) {
                if (c instanceof ConsumeItems ci) {
                    Collections.addAll(inItems, ci.items);
                } else if (c instanceof ConsumeLiquid cl) {
                    inLiquids.add(cl);
                } else if (c instanceof ConsumeLiquids cls) {
                    for (LiquidStack ls : cls.liquids) {
                        inLiquids.add(new ConsumeLiquid(ls.liquid, ls.amount));
                    }
                } else if (c instanceof ConsumePower cp) {
                    powerPerTick = cp.usage;
                }
            }

            b.append("      \"powerPerTick\": ").append(Float.toString(powerPerTick)).append(",\n");
            b.append("      \"powerPerSec\": "); str(b, fracMul(powerPerTick, 60f)); b.append(",\n");

            float craftTime = 0f;
            if (blk instanceof GenericCrafter gc) craftTime = gc.craftTime;
            else if (blk instanceof Separator sep) craftTime = sep.craftTime;

            b.append("      \"craftTimeTicks\": ").append(craftTime > 0 ? Float.toString(craftTime) : "null").append(",\n");
            b.append("      \"craftsPerSec\": ");
            if (craftTime > 0) str(b, fracDiv(60f, craftTime)); else b.append("null");
            b.append(",\n");

            b.append("      \"inputItems\": [");
            for (int i = 0; i < inItems.size(); i++) {
                ItemStack s = inItems.get(i);
                if (i > 0) b.append(", ");
                b.append("{\"item\": "); str(b, s.item.name);
                b.append(", \"amount\": ").append(s.amount);
                b.append(", \"maxAccepted\": ").append(blk.hasItems ? blk.itemCapacity : 0);
                if (craftTime > 0) {
                    b.append(", \"ratePerSec\": "); str(b, fracDiv(s.amount * 60f, craftTime));
                }
                b.append("}");
            }
            b.append("],\n");

            b.append("      \"inputLiquids\": [");
            for (int i = 0; i < inLiquids.size(); i++) {
                ConsumeLiquid cl = inLiquids.get(i);
                if (i > 0) b.append(", ");
                b.append("{\"liquid\": "); str(b, cl.liquid.name);
                b.append(", \"amountPerTick\": "); str(b, frac(cl.amount));
                if (craftTime > 0) {
                    b.append(", \"amountPerCraft\": "); str(b, fracMul(cl.amount, craftTime));
                }
                b.append(", \"ratePerSec\": "); str(b, fracMul(cl.amount, 60f));
                b.append("}");
            }
            b.append("],\n");

            if (blk instanceof GenericCrafter gc) {
                b.append("      \"outputItems\": [");
                if (gc.outputItems != null) {
                    for (int i = 0; i < gc.outputItems.length; i++) {
                        ItemStack s = gc.outputItems[i];
                        if (i > 0) b.append(", ");
                        b.append("{\"item\": "); str(b, s.item.name);
                        b.append(", \"amount\": ").append(s.amount);
                        b.append(", \"ratePerSec\": "); str(b, fracDiv(s.amount * 60f, gc.craftTime));
                        b.append(", \"stopsAtOutput\": ").append(blk.itemCapacity - s.amount + 1);
                        b.append("}");
                    }
                }
                b.append("],\n");

                b.append("      \"outputLiquids\": [");
                if (gc.outputLiquids != null) {
                    for (int i = 0; i < gc.outputLiquids.length; i++) {
                        LiquidStack s = gc.outputLiquids[i];
                        int dir = gc.liquidOutputDirections.length > i ? gc.liquidOutputDirections[i] : -1;
                        if (i > 0) b.append(", ");
                        b.append("{\"liquid\": "); str(b, s.liquid.name);
                        b.append(", \"amountPerTick\": "); str(b, frac(s.amount));
                        b.append(", \"amountPerCraft\": "); str(b, fracMul(s.amount, gc.craftTime));
                        b.append(", \"ratePerSec\": "); str(b, fracMul(s.amount, 60f));
                        b.append(", \"direction\": ").append(dir);
                        b.append("}");
                    }
                }
                b.append("],\n");
                b.append("      \"ignoreLiquidFullness\": ").append(gc.ignoreLiquidFullness).append(",\n");
                b.append("      \"dumpExtraLiquid\": ").append(gc.dumpExtraLiquid);

                if (gc instanceof AttributeCrafter ac) {
                    b.append(",\n      \"attribute\": {");
                    b.append("\"name\": "); str(b, ac.attribute.name);
                    b.append(", \"baseEfficiency\": ").append(Float.toString(ac.baseEfficiency));
                    b.append(", \"boostScale\": ").append(Float.toString(ac.boostScale));
                    b.append(", \"maxBoost\": ").append(Float.toString(ac.maxBoost));
                    b.append(", \"minEfficiency\": ").append(Float.toString(ac.minEfficiency));
                    b.append(", \"outputScale\": ").append(Float.toString(ac.outputScale));
                    b.append(", \"scaleLiquidConsumption\": ").append(ac.scaleLiquidConsumption);
                    b.append("}");
                }
            } else if (blk instanceof Separator sep) {
                int totalW = 0;
                for (ItemStack s : sep.results) totalW += s.amount;
                b.append("      \"randomOutputs\": [");
                for (int i = 0; i < sep.results.length; i++) {
                    ItemStack s = sep.results[i];
                    if (i > 0) b.append(", ");
                    b.append("{\"item\": "); str(b, s.item.name);
                    b.append(", \"weight\": ").append(s.amount);
                    b.append(", \"totalWeight\": ").append(totalW);
                    b.append(", \"probability\": "); str(b, fracInt(s.amount, totalW));
                    b.append(", \"expectedRatePerSec\": "); str(b, fracDiv(s.amount * 60f, sep.craftTime * totalW));
                    b.append("}");
                }
                b.append("],\n");
                b.append("      \"stopsAtNonInputTotal\": ").append(blk.itemCapacity);
            } else if (blk instanceof Incinerator) {
                b.append("      \"acceptsAllItems\": true,\n");
                b.append("      \"acceptsIncinerableLiquids\": true");
            }

            b.append("\n    }");
        }
        b.append("\n  ]");
    }

    static void appendTransport(StringBuilder b, List<Block> transport) {
        b.append(",\n  \"transport\": [\n");
        for (int idx = 0; idx < transport.size(); idx++) {
            Block blk = transport.get(idx);
            if (idx > 0) b.append(",\n");
            b.append("    {\n");
            b.append("      \"name\": "); str(b, blk.name); b.append(",\n");
            b.append("      \"class\": "); str(b, className(blk)); b.append(",\n");
            b.append("      \"category\": "); str(b, blk.category.name()); b.append(",\n");
            b.append("      \"size\": ").append(blk.size).append(",\n");
            b.append("      "); appendCost(b, blk); b.append(",\n");
            b.append("      \"itemCapacity\": ").append(blk.itemCapacity).append(",\n");
            b.append("      \"liquidCapacity\": ").append(Float.toString(blk.liquidCapacity)).append(",\n");
            b.append("      \"unloadable\": ").append(blk.unloadable);

            float powerPerTick = 0f;
            for (Consume c : blk.consumers) {
                if (c instanceof ConsumePower cp) powerPerTick = cp.usage;
            }
            if (powerPerTick > 0f) {
                b.append(",\n      \"powerPerTick\": ").append(Float.toString(powerPerTick));
                b.append(",\n      \"powerPerSec\": "); str(b, fracMul(powerPerTick, 60f));
            }

            if (blk instanceof Conveyor conv) {
                b.append(",\n      \"speedPerTick\": "); str(b, frac(conv.speed));
                b.append(",\n      \"displayedSpeedPerSec\": ").append(Float.toString(conv.displayedSpeed));
                // Item spacing is 0.4 along tile length 1.0: rate = speed * 60 / 0.4 = speed * 150
                b.append(",\n      \"nominalRatePerSec\": "); str(b, fracMul(conv.speed, 150f));
            } else if (blk instanceof StackConveyor sc) {
                b.append(",\n      \"speedPerTick\": "); str(b, frac(sc.speed));
                b.append(",\n      \"rechargeTicks\": ").append(Float.toString(sc.recharge));
                // StackConveyor cooldown starts at 2.0 on send and falls by speed per tick; 10 items per batch
                b.append(",\n      \"nominalRatePerSec\": "); str(b, fracMul(sc.speed * sc.itemCapacity, 30f));
            } else if (blk instanceof Junction junc) {
                b.append(",\n      \"speedTicks\": ").append(Float.toString(junc.speed));
                b.append(",\n      \"displayedSpeedPerSec\": ").append(Float.toString(junc.displayedSpeed));
                b.append(",\n      \"capacityPerDirection\": ").append(junc.capacity);
                b.append(",\n      \"nominalRatePerSecPerDirection\": \"60/1\"");
            } else if (blk instanceof BufferedItemBridge bib) {
                b.append(",\n      \"range\": ").append(bib.range);
                b.append(",\n      \"bufferCapacity\": ").append(bib.bufferCapacity);
                b.append(",\n      \"speedTicks\": ").append(Float.toString(bib.speed));
                b.append(",\n      \"transportTimeTicks\": ").append(Float.toString(bib.transportTime));
                b.append(",\n      \"displayedSpeedPerSec\": ").append(Float.toString(bib.displayedSpeed));
                // Emits 1 item every 4 ticks when buffer has items >= 74 ticks old (BufferedItemBridge.java:103, ItemBridge.transportTime=2 -> timer=4)
                b.append(",\n      \"nominalRatePerSec\": \"15/1\"");
            } else if (blk instanceof LiquidBridge lb) {
                b.append(",\n      \"range\": ").append(lb.range);
                b.append(",\n      \"transportTimeTicks\": ").append(Float.toString(lb.transportTime));
            } else if (blk instanceof ItemBridge ib) {
                b.append(",\n      \"range\": ").append(ib.range);
                b.append(",\n      \"transportTimeTicks\": ").append(Float.toString(ib.transportTime));
                // Phase conveyor sends 1 item every transportTime ticks (2 ticks -> 30/1 per sec)
                b.append(",\n      \"nominalRatePerSec\": "); str(b, fracDiv(60f, ib.transportTime));
            } else if (blk instanceof Router r) {
                b.append(",\n      \"speedTicks\": ").append(Float.toString(r.speed));
            } else if (blk instanceof Unloader u) {
                b.append(",\n      \"speedTicksFloat\": ").append(Float.toString(u.speed));
                b.append(",\n      \"nominalRatePerSec\": "); str(b, fracDiv(60f, u.speed));
                b.append(",\n      \"sourceSpeedFormula\": \"60f/11f\"");
            } else if (blk instanceof MassDriver md) {
                b.append(",\n      \"rangeWorld\": ").append(Float.toString(md.range));
                b.append(",\n      \"rangeTiles\": ").append(Float.toString(md.range / 8f));
                b.append(",\n      \"reloadTicks\": ").append(Float.toString(md.reload));
                b.append(",\n      \"minDistribute\": ").append(md.minDistribute);
                b.append(",\n      \"bulletSpeed\": ").append(Float.toString(md.bulletSpeed));
                b.append(",\n      \"rotateSpeedDegPerTick\": ").append(Float.toString(md.rotateSpeed));
            } else if (blk instanceof Conduit c) {
                b.append(",\n      \"liquidPressure\": ").append(Float.toString(c.liquidPressure));
                b.append(",\n      \"leaks\": ").append(c.leaks);
            } else if (blk instanceof LiquidBlock lb) {
                b.append(",\n      \"liquidPressure\": ").append(Float.toString(lb.liquidPressure));
            } else if (blk instanceof PowerNode pn) {
                b.append(",\n      \"laserRangeTiles\": ").append(Float.toString(pn.laserRange));
                b.append(",\n      \"maxNodes\": ").append(pn.maxNodes);
            }

            b.append("\n    }");
        }
        b.append("\n  ]");
    }

    static void appendGenerators(StringBuilder b, List<PowerGenerator> generators) {
        b.append(",\n  \"generators\": [\n");
        for (int idx = 0; idx < generators.size(); idx++) {
            PowerGenerator pg = generators.get(idx);
            if (idx > 0) b.append(",\n");
            b.append("    {\n");
            b.append("      \"name\": "); str(b, pg.name); b.append(",\n");
            b.append("      \"class\": "); str(b, className(pg)); b.append(",\n");
            b.append("      \"size\": ").append(pg.size).append(",\n");
            b.append("      "); appendCost(b, pg); b.append(",\n");
            b.append("      \"itemCapacity\": ").append(pg.itemCapacity).append(",\n");
            b.append("      \"liquidCapacity\": ").append(Float.toString(pg.liquidCapacity)).append(",\n");
            b.append("      \"unloadable\": ").append(pg.unloadable).append(",\n");
            b.append("      \"powerProductionPerTick\": ").append(Float.toString(pg.powerProduction)).append(",\n");
            b.append("      \"powerProductionPerSec\": "); str(b, fracMul(pg.powerProduction, 60f));

            float powerCons = 0f;
            List<String> itemCons = new ArrayList<>();
            List<String> liquidCons = new ArrayList<>();
            for (Consume c : pg.consumers) {
                if (c instanceof ConsumePower cp) {
                    powerCons = cp.usage;
                } else if (c instanceof ConsumeItems ci) {
                    for (ItemStack s : ci.items) itemCons.add(s.item.name + ":" + s.amount);
                } else if (c instanceof ConsumeItemFlammable cif) {
                    itemCons.add("flammable(min=" + cif.minFlammability + ")");
                } else if (c instanceof ConsumeItemRadioactive cir) {
                    itemCons.add("radioactive(min=" + cir.minRadioactivity + ")");
                } else if (c instanceof ConsumeLiquid cl) {
                    liquidCons.add(cl.liquid.name + ":" + fracMul(cl.amount, 60f) + "/s");
                } else if (c instanceof ConsumeLiquidFlammable clf) {
                    liquidCons.add("flammableLiquid(min=" + clf.minFlammability + ",amount=" + fracMul(clf.amount, 60f) + "/s)");
                }
            }
            b.append(",\n      \"powerConsumptionPerSec\": "); str(b, fracMul(powerCons, 60f));
            b.append(",\n      \"consumesItemsDesc\": "); str(b, String.join(", ", itemCons));
            b.append(",\n      \"consumesLiquidsDesc\": "); str(b, String.join(", ", liquidCons));

            if (pg instanceof ConsumeGenerator cg) {
                b.append(",\n      \"itemDurationTicks\": ").append(Float.toString(cg.itemDuration));
                if (cg.outputLiquid != null) {
                    b.append(",\n      \"outputLiquid\": {\"liquid\": "); str(b, cg.outputLiquid.liquid.name);
                    b.append(", \"ratePerSec\": "); str(b, fracMul(cg.outputLiquid.amount, 60f));
                    b.append("}");
                }
            } else if (pg instanceof ThermalGenerator tg) {
                b.append(",\n      \"attribute\": "); str(b, tg.attribute.name);
                b.append(",\n      \"displayEfficiencyScale\": ").append(Float.toString(tg.displayEfficiencyScale));
                if (tg.outputLiquid != null) {
                    b.append(",\n      \"outputLiquid\": {\"liquid\": "); str(b, tg.outputLiquid.liquid.name);
                    b.append(", \"ratePerSec\": "); str(b, fracMul(tg.outputLiquid.amount, 60f));
                    b.append("}");
                }
            } else if (pg instanceof NuclearReactor nr) {
                b.append(",\n      \"itemDurationTicks\": ").append(Float.toString(nr.itemDuration));
                b.append(",\n      \"fuelItem\": "); str(b, nr.fuelItem.name);
                b.append(",\n      \"heatingPerTick\": ").append(Float.toString(nr.heating));
                b.append(",\n      \"coolantPower\": ").append(Float.toString(nr.coolantPower));
                b.append(",\n      \"minCoolantPerSec\": "); str(b, fracMul(nr.heating / nr.coolantPower, 60f));
            } else if (pg instanceof ImpactReactor ir) {
                b.append(",\n      \"itemDurationTicks\": ").append(Float.toString(ir.itemDuration));
                b.append(",\n      \"warmupSpeed\": ").append(Float.toString(ir.warmupSpeed));
            }

            b.append("\n    }");
        }
        b.append("\n  ]");
    }

    static void appendOverdrive(StringBuilder b, List<OverdriveProjector> overdrive) {
        b.append(",\n  \"overdrive\": [\n");
        for (int idx = 0; idx < overdrive.size(); idx++) {
            OverdriveProjector op = overdrive.get(idx);
            if (idx > 0) b.append(",\n");
            b.append("    {\n");
            b.append("      \"name\": "); str(b, op.name); b.append(",\n");
            b.append("      \"size\": ").append(op.size).append(",\n");
            b.append("      "); appendCost(b, op); b.append(",\n");
            b.append("      \"itemCapacity\": ").append(op.itemCapacity).append(",\n");
            b.append("      \"rangeWorld\": ").append(Float.toString(op.range)).append(",\n");
            b.append("      \"rangeTiles\": ").append(Float.toString(op.range / 8f)).append(",\n");
            b.append("      \"phaseRangeBoostWorld\": ").append(Float.toString(op.phaseRangeBoost)).append(",\n");
            b.append("      \"phaseRangeBoostTiles\": ").append(Float.toString(op.phaseRangeBoost / 8f)).append(",\n");
            b.append("      \"speedBoost\": ").append(Float.toString(op.speedBoost)).append(",\n");
            b.append("      \"speedBoostPhase\": ").append(Float.toString(op.speedBoostPhase)).append(",\n");
            b.append("      \"hasBoost\": ").append(op.hasBoost).append(",\n");
            b.append("      \"reloadTicks\": ").append(Float.toString(op.reload)).append(",\n");
            b.append("      \"useTimeTicks\": ").append(Float.toString(op.useTime));

            float powerPerTick = 0f;
            List<ItemStack> inItems = new ArrayList<>();
            for (Consume c : op.consumers) {
                if (c instanceof ConsumePower cp) powerPerTick = cp.usage;
                else if (c instanceof ConsumeItems ci) Collections.addAll(inItems, ci.items);
            }
            b.append(",\n      \"powerPerTick\": ").append(Float.toString(powerPerTick));
            b.append(",\n      \"powerPerSec\": "); str(b, fracMul(powerPerTick, 60f));
            b.append(",\n      \"boostItems\": [");
            for (int i = 0; i < inItems.size(); i++) {
                ItemStack s = inItems.get(i);
                if (i > 0) b.append(", ");
                b.append("{\"item\": "); str(b, s.item.name);
                b.append(", \"amount\": ").append(s.amount);
                b.append(", \"ratePerSec\": "); str(b, fracDiv(s.amount * 60f, op.useTime));
                b.append("}");
            }
            b.append("]");
            b.append("\n    }");
        }
        b.append("\n  ]");
    }
}
