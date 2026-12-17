import arc.*;
import arc.backend.headless.*;
import arc.graphics.*;
import arc.struct.*;
import arc.util.*;
import mindustry.*;
import mindustry.content.*;
import mindustry.core.*;
import mindustry.ctype.*;
import mindustry.type.*;
import mindustry.world.*;
import mindustry.world.blocks.Attributes;
import mindustry.world.meta.*;
import mindustry.world.consumers.*;
import mindustry.entities.bullet.*;
import java.lang.reflect.*;
import java.util.*;
import java.io.*;
import java.nio.file.*;

/** Loads Mindustry content headlessly and dumps it as JSON for the wiki generator. */
public class Dump implements ApplicationListener {
    static String out;

    public static void main(String[] args) {
        out = args[0];
        Vars.platform = new Platform(){};
        Vars.net = new mindustry.net.Net(Vars.platform.getNet());
        Log.level = Log.LogLevel.err;
        new HeadlessApplication(new Dump(), t -> { t.printStackTrace(); System.exit(1); });
    }

    @Override
    public void init() {
        try {
            Core.settings.setDataDirectory(Core.files.local("build/tmpconfig"));
            Vars.loadLocales = false;
            Vars.headless = true;
            Vars.loadSettings();
            Vars.init();
            Core.bundle = I18NBundle.createBundle(new arc.files.Fi(System.getProperty("bundle", "vendor/assets/bundles/bundle")), Locale.ROOT);
            UI.loadColors();
            mindustry.ui.Fonts.loadContentIconsHeadless();
            Vars.content.createBaseContent();
            Vars.content.createModContent();
            Vars.content.init();
            dump();
            if (System.getProperty("icons") != null) icons(System.getProperty("icons"));
            System.exit(0);
        } catch (Throwable t) {
            t.printStackTrace();
            System.exit(1);
        }
    }

    // ---------------- JSON ----------------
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

    static final Set<String> skipTypes = Set.of("TextureRegion", "Effect", "Sound", "Interp", "DrawBlock", "Music", "Shader", "Texture", "Drawable", "Mesh", "PlanetMesh", "GenericMesh", "Font", "TextureAtlas", "AtlasRegion");
    static final Set<String> skipFields = Set.of("stats", "techNode", "techNodes", "minfo", "iconId", "uiIcon", "fullIcon", "region", "teamRegion", "variantRegions", "editorVariantRegions", "cacheLayer", "drawer", "parts", "constructor", "aiController", "controller", "defaultController", "envRequired", "sample", "outlineRegion", "rotateSound", "buildType", "lastConfig", "mapColor", "generator", "mesh", "cloudMeshLoader", "meshLoader", "lights", "barMap", "subscribe", "rules");

    static boolean skipValue(Object o) {
        if (o == null) return false;
        Class<?> c = o.getClass();
        if (c.isSynthetic() || c.getName().contains("$$Lambda") || c.isHidden()) return true;
        String n = c.getSimpleName();
        if (skipTypes.contains(n)) return true;
        for (Class<?> k = c; k != null; k = k.getSuperclass()) if (skipTypes.contains(k.getSimpleName())) return true;
        if (o instanceof Runnable) return true;
        String pk = c.getPackageName();
        return pk.startsWith("arc.graphics.g2d") || pk.startsWith("arc.audio") || pk.startsWith("mindustry.entities.effect") || pk.startsWith("mindustry.entities.part") || pk.startsWith("mindustry.world.draw") || pk.startsWith("mindustry.graphics");
    }

    static void val(StringBuilder b, Object o, int depth, IdentityHashMap<Object, Boolean> seen) {
        if (o == null) { b.append("null"); return; }
        if (o instanceof Float f) { if (f.isNaN() || f.isInfinite()) b.append(f.isNaN() ? "null" : (f > 0 ? "1e999" : "-1e999")); else b.append(Float.toString(f)); return; }
        if (o instanceof Double f) { if (f.isNaN() || f.isInfinite()) b.append("null"); else b.append(f); return; }
        if (o instanceof Number || o instanceof Boolean) { b.append(o); return; }
        if (o instanceof String s) { str(b, s); return; }
        if (o instanceof Character ch) { str(b, String.valueOf(ch)); return; }
        if (o instanceof Enum<?> e) { str(b, e.name()); return; }
        if (o instanceof Color c) { str(b, "#" + c.toString()); return; }
        if (o instanceof MappableContent mc && !(o instanceof BulletType)) {
            b.append("{\"$ref\":"); str(b, mc.getContentType().name()); b.append(",\"name\":"); str(b, mc.name); b.append('}'); return;
        }
        if (o instanceof ItemStack s) { b.append("{\"item\":"); str(b, s.item.name); b.append(",\"amount\":").append(s.amount).append('}'); return; }
        if (o instanceof LiquidStack s) { b.append("{\"liquid\":"); str(b, s.liquid.name); b.append(",\"amount\":").append(Float.toString(s.amount)).append('}'); return; }
        if (o instanceof PayloadStack s) { b.append("{\"payload\":"); val(b, s.item, depth, seen); b.append(",\"amount\":").append(s.amount).append('}'); return; }
        if (o instanceof Attributes attrs) {
            b.append('{');
            boolean first = true;
            for (Attribute attr : Attribute.all) {
                float value = attrs.get(attr);
                if (value == 0) continue;
                if (!first) b.append(',');
                first = false;
                str(b, attr.name); b.append(':').append(value);
            }
            b.append('}'); return;
        }
        if (depth <= 0 || seen.containsKey(o)) { b.append("null"); return; }
        if (o.getClass().isArray()) {
            int len = Array.getLength(o);
            if (len > 400) { b.append("null"); return; }
            b.append('[');
            for (int i = 0; i < len; i++) { if (i > 0) b.append(','); Object v = Array.get(o, i); val(b, skipValue(v) ? null : v, depth - 1, seen); }
            b.append(']'); return;
        }
        if (o instanceof Seq<?> s) { val(b, s.toArray(Object.class), depth, seen); return; }
        if (o instanceof ObjectSet<?> s) { val(b, s.toSeq().toArray(Object.class), depth, seen); return; }
        if (o instanceof java.util.EnumSet<?> s) { val(b, s.toArray(), depth, seen); return; }
        if (o instanceof Bits) { b.append("null"); return; }
        if (o instanceof ObjectMap<?,?> m) {
            b.append('[');
            boolean first = true;
            for (var e : m) { if (!first) b.append(','); first = false; b.append("{\"key\":"); val(b, e.key, depth - 1, seen); b.append(",\"value\":"); val(b, skipValue(e.value) ? null : e.value, depth - 1, seen); b.append('}'); }
            b.append(']'); return;
        }
        if (o instanceof ObjectFloatMap<?> m) {
            b.append('[');
            boolean first = true;
            for (var e : m) { if (!first) b.append(','); first = false; b.append("{\"key\":"); val(b, e.key, depth - 1, seen); b.append(",\"value\":").append(Float.toString(e.value)).append('}'); }
            b.append(']'); return;
        }
        if (o instanceof ObjectIntMap<?> m) {
            b.append('[');
            boolean first = true;
            for (var e : m) { if (!first) b.append(','); first = false; b.append("{\"key\":"); val(b, e.key, depth - 1, seen); b.append(",\"value\":").append(e.value).append('}'); }
            b.append(']'); return;
        }
        if (o instanceof Iterable || o instanceof Map || o.getClass().getName().startsWith("java.") || o.getClass().getName().startsWith("arc.")) { b.append("null"); return; }
        seen.put(o, true);
        obj(b, o, depth, seen);
        seen.remove(o);
    }

    static void obj(StringBuilder b, Object o, int depth, IdentityHashMap<Object, Boolean> seen) {
        b.append("{\"$class\":"); str(b, o.getClass().getSimpleName().isEmpty() ? o.getClass().getSuperclass().getSimpleName() : o.getClass().getSimpleName());
        for (Class<?> c = o.getClass(); c != null && c != Object.class; c = c.getSuperclass()) {
            for (Field f : c.getDeclaredFields()) {
                int mod = f.getModifiers();
                if (Modifier.isStatic(mod) || Modifier.isTransient(mod) || !Modifier.isPublic(mod)) continue;
                if (skipFields.contains(f.getName())) continue;
                try {
                    Object v = f.get(o);
                    if (v == null || skipValue(v)) continue;
                    b.append(','); str(b, f.getName()); b.append(':');
                    val(b, v, depth - 1, seen);
                } catch (Throwable ignored) {}
            }
        }
        b.append('}');
    }

    /** Reads lambda-captured arguments of a StatValue so it can be expressed as data. */
    static void statValue(StringBuilder b, StatValue sv) {
        b.append("{\"kind\":");
        String cn = sv.getClass().getName();
        int i = cn.indexOf("$$Lambda");
        String kind = i > 0 ? cn.substring(0, i) : cn;
        // lambda implementation method name is not exposed; use class + captured args
        str(b, kind.substring(kind.lastIndexOf('.') + 1));
        b.append(",\"args\":[");
        boolean first = true;
        for (Field f : sv.getClass().getDeclaredFields()) {
            if (Modifier.isStatic(f.getModifiers())) continue;
            try {
                f.setAccessible(true);
                Object v = f.get(sv);
                if (!first) b.append(',');
                first = false;
                if (v instanceof StatUnit u) { b.append("{\"unit\":"); str(b, u.name); b.append(",\"label\":"); str(b, u.localized()); b.append('}'); }
                else if (v instanceof StatValue nested) statValue(b, nested);
                else val(b, skipValue(v) ? null : v, 4, new IdentityHashMap<>());
            } catch (Throwable t) { if (!first) {} b.append("null"); }
        }
        b.append("]}");
    }

    static void stats(StringBuilder b, UnlockableContent c) {
        b.append('[');
        try {
            c.checkStats();
            boolean firstCat = true;
            for (var cat : c.stats.toMap()) {
                for (var st : cat.value) {
                    if (!firstCat) b.append(',');
                    firstCat = false;
                    b.append("{\"cat\":"); str(b, cat.key.name); b.append(",\"catLabel\":"); str(b, cat.key.localized());
                    b.append(",\"stat\":"); str(b, st.key.name); b.append(",\"label\":"); str(b, st.key.localized());
                    b.append(",\"values\":[");
                    for (int i = 0; i < st.value.size; i++) { if (i > 0) b.append(','); statValue(b, st.value.get(i)); }
                    b.append("]}");
                }
            }
        } catch (Throwable t) { System.err.println("stats failed for " + c.name + ": " + t); }
        b.append(']');
    }

    /** Crops each content's full icon out of the packed sprite atlas. */
    void icons(String outDir) throws Exception {
        arc.files.Fi atlasFile = new arc.files.Fi(System.getProperty("atlas", "vendor/assets/sprites/sprites.aatls"));
        var data = new arc.graphics.g2d.TextureAtlas.TextureAtlasData(atlasFile, atlasFile.parent(), false);
        Map<String, arc.graphics.g2d.TextureAtlas.TextureAtlasData.Region> regions = new HashMap<>();
        for (var r : data.getRegions()) regions.putIfAbsent(r.name, r);
        Map<Object, java.awt.image.BufferedImage> pages = new HashMap<>();
        int count = 0, missing = 0;
        ContentType[] types = {ContentType.item, ContentType.liquid, ContentType.block, ContentType.unit, ContentType.status, ContentType.weather, ContentType.planet, ContentType.sector};
        for (ContentType type : types) {
            Path dir = Path.of(outDir, type.name());
            java.nio.file.Files.createDirectories(dir);
            for (Content raw : Vars.content.getBy(type)) {
                if (!(raw instanceof UnlockableContent c)) continue;
                String t = type.name();
                String[] keys = {t + "-" + c.name + "-full", c.name + "-full", t + "-" + c.name + "-ui", t + "-" + c.name, c.name, c.name + "-icon"};
                arc.graphics.g2d.TextureAtlas.TextureAtlasData.Region r = null;
                for (String k : keys) { r = regions.get(k); if (r != null) break; }
                if (r == null) { missing++; continue; }
                var page = pages.computeIfAbsent(r.page, pg -> {
                    try { return javax.imageio.ImageIO.read(((arc.graphics.g2d.TextureAtlas.TextureAtlasData.AtlasPage)pg).textureFile.file()); } catch (IOException e) { throw new UncheckedIOException(e); }
                });
                int w = r.rotate ? r.height : r.width, h = r.rotate ? r.width : r.height;
                var img = page.getSubimage(r.left, r.top, w, h);
                if (r.rotate) {
                    var rot = new java.awt.image.BufferedImage(h, w, java.awt.image.BufferedImage.TYPE_INT_ARGB);
                    for (int x = 0; x < w; x++) for (int y = 0; y < h; y++) rot.setRGB(y, w - 1 - x, img.getRGB(x, y));
                    img = rot;
                }
                javax.imageio.ImageIO.write(img, "png", dir.resolve(c.name + ".png").toFile());
                count++;
                // uiIcon, which the research dialog draws, when it differs from the full icon
                var ui = regions.get(t + "-" + c.name + "-ui");
                if (ui != null && ui != r) {
                    Path uiDir = Path.of(outDir, "ui", t);
                    java.nio.file.Files.createDirectories(uiDir);
                    var upage = pages.computeIfAbsent(ui.page, pg -> {
                        try { return javax.imageio.ImageIO.read(((arc.graphics.g2d.TextureAtlas.TextureAtlasData.AtlasPage)pg).textureFile.file()); } catch (IOException e) { throw new UncheckedIOException(e); }
                    });
                    int uw = ui.rotate ? ui.height : ui.width, uh = ui.rotate ? ui.width : ui.height;
                    var uimg = upage.getSubimage(ui.left, ui.top, uw, uh);
                    if (ui.rotate) {
                        var rot = new java.awt.image.BufferedImage(uh, uw, java.awt.image.BufferedImage.TYPE_INT_ARGB);
                        for (int x = 0; x < uw; x++) for (int y = 0; y < uh; y++) rot.setRGB(y, uw - 1 - x, uimg.getRGB(x, y));
                        uimg = rot;
                    }
                    javax.imageio.ImageIO.write(uimg, "png", uiDir.resolve(c.name + ".png").toFile());
                }
            }
        }
        // The research dialog's node background (Tex.buttonOver, a 12px-split nine-patch).
        Path ui = Path.of(outDir, "ui");
        java.nio.file.Files.createDirectories(ui);
        for (String name : new String[]{"button-over"}) {
            var r = regions.get(name);
            if (r == null) continue;
            var page = pages.computeIfAbsent(r.page, pg -> {
                try { return javax.imageio.ImageIO.read(((arc.graphics.g2d.TextureAtlas.TextureAtlasData.AtlasPage)pg).textureFile.file()); } catch (IOException e) { throw new UncheckedIOException(e); }
            });
            javax.imageio.ImageIO.write(page.getSubimage(r.left, r.top, r.width, r.height), "png", ui.resolve(name + ".png").toFile());
        }
        System.out.println("icons: " + count + " written, " + missing + " missing");
    }

    static String bundleOr(String key) { return Core.bundle.has(key) ? Core.bundle.get(key) : ""; }

    void logic(StringBuilder b) {
        b.append("{\"statements\":[");
        boolean first = true;
        for (var prov : mindustry.gen.LogicIO.allStatements) {
            try {
                mindustry.logic.LStatement st = prov.get();
                if (!first) b.append(',');
                first = false;
                StringBuilder ex = new StringBuilder();
                try { st.write(ex); } catch (Throwable ignored) {}
                b.append("{\"name\":"); str(b, st.name());
                b.append(",\"key\":"); str(b, st.statementKey());
                b.append(",\"category\":"); str(b, st.category().name);
                b.append(",\"privileged\":").append(st.privileged());
                b.append(",\"hidden\":").append(st.hidden());
                b.append(",\"example\":"); str(b, ex.toString());
                b.append(",\"description\":"); str(b, bundleOr("lst." + st.statementKey()));
                b.append('}');
            } catch (Throwable t) { System.err.println("logic stmt failed: " + t); }
        }
        b.append("],\"categories\":[");
        first = true;
        for (var c : mindustry.logic.LCategory.all) {
            if (!first) b.append(',');
            first = false;
            b.append("{\"name\":"); str(b, c.name); b.append(",\"label\":"); str(b, c.localized()); b.append(",\"description\":"); str(b, c.description()); b.append(",\"color\":"); str(b, "#" + c.color); b.append('}');
        }
        b.append("],\"sensors\":[");
        first = true;
        for (var a : mindustry.logic.LAccess.all) {
            if (!first) b.append(',');
            first = false;
            b.append("{\"name\":"); str(b, a.name());
            b.append(",\"senseable\":").append(java.util.Arrays.asList(mindustry.logic.LAccess.senseable).contains(a));
            b.append(",\"controllable\":").append(java.util.Arrays.asList(mindustry.logic.LAccess.controls).contains(a));
            b.append(",\"settable\":").append(java.util.Arrays.asList(mindustry.logic.LAccess.settable).contains(a));
            b.append(",\"params\":"); val(b, a.params, 2, new IdentityHashMap<>());
            b.append(",\"description\":"); str(b, bundleOr("laccess." + a.name()));
            b.append('}');
        }
        b.append("],\"ops\":[");
        first = true;
        for (var o : mindustry.logic.LogicOp.all) {
            if (!first) b.append(',');
            first = false;
            b.append("{\"name\":"); str(b, o.name()); b.append(",\"symbol\":"); str(b, o.symbol);
            b.append(",\"description\":"); str(b, bundleOr("lenum." + o.name().toLowerCase(Locale.ROOT)));
            b.append('}');
        }
        b.append("]}");
    }

    static String objText(mindustry.game.Objectives.Objective o) {
        try { return o.display(); } catch (Throwable t) { return o.getClass().getSimpleName(); }
    }

    void dump() throws Exception {
        StringBuilder b = new StringBuilder(1 << 24);
        b.append("{\"version\":"); str(b, Version.buildString());
        b.append(",\"content\":{");
        boolean firstType = true;
        ContentType[] types = {ContentType.item, ContentType.liquid, ContentType.block, ContentType.unit, ContentType.status, ContentType.weather, ContentType.planet, ContentType.sector};
        for (ContentType type : types) {
            if (!firstType) b.append(',');
            firstType = false;
            str(b, type.name()); b.append(":[");
            boolean first = true;
            for (Content raw : Vars.content.getBy(type)) {
                if (!(raw instanceof UnlockableContent c)) continue;
                if (!first) b.append(',');
                first = false;
                b.append("{\"name\":"); str(b, c.name);
                b.append(",\"id\":").append(c.id);
                b.append(",\"localizedName\":"); str(b, c.localizedName == null ? c.name : c.localizedName);
                b.append(",\"description\":"); str(b, c.description == null ? "" : c.description);
                b.append(",\"details\":"); str(b, c.details == null ? "" : c.details);
                b.append(",\"hidden\":").append(c.isHidden());
                b.append(",\"class\":"); str(b, c.getClass().getSimpleName().isEmpty() ? c.getClass().getSuperclass().getSimpleName() : c.getClass().getSimpleName());
                java.util.List<String> chain = new ArrayList<>();
                for (Class<?> k = c.getClass(); k != null && k != Object.class; k = k.getSuperclass()) chain.add(k.getSimpleName());
                b.append(",\"classChain\":"); val(b, chain.toArray(new String[0]), 2, new IdentityHashMap<>());
                b.append(",\"stats\":"); stats(b, c);
                b.append(",\"fields\":"); obj(b, c, 5, new IdentityHashMap<>());
                b.append('}');
            }
            b.append(']');
        }
        b.append("},\"tech\":[");
        Map<TechTree.TechNode, float[]> techPos = techLayout();
        boolean first = true;
        for (TechTree.TechNode n : TechTree.all) {
            if (n.content == null) continue;
            if (!first) b.append(',');
            first = false;
            b.append("{\"content\":"); val(b, n.content, 1, new IdentityHashMap<>());
            b.append(",\"parent\":"); val(b, n.parent == null ? null : n.parent.content, 1, new IdentityHashMap<>());
            b.append(",\"root\":"); str(b, n.rootNode == null || n.rootNode.name == null ? "" : n.rootNode.name);
            b.append(",\"planet\":"); str(b, n.planet == null ? "" : n.planet.name);
            b.append(",\"requirements\":"); val(b, n.requirements, 3, new IdentityHashMap<>());
            float[] pos = techPos.get(n);
            if (pos != null) b.append(",\"x\":").append(pos[0]).append(",\"y\":").append(pos[1]);
            b.append(",\"objectives\":[");
            for (int i = 0; i < n.objectives.size; i++) {
                if (i > 0) b.append(',');
                var o = n.objectives.get(i);
                b.append("{\"class\":"); str(b, o.getClass().getSimpleName());
                b.append(",\"text\":"); str(b, Strings.stripColors(objText(o)));
                Object target = null;
                for (String fn : new String[]{"content", "preset", "sector"}) {
                    try { target = o.getClass().getField(fn).get(o); if (target != null) break; } catch (Throwable ignored) {}
                }
                b.append(",\"content\":"); val(b, target instanceof MappableContent ? target : null, 1, new IdentityHashMap<>());
                b.append('}');
            }
            b.append("]}");
        }
        b.append("],\"logic\":");
        logic(b);
        b.append('}');
        java.nio.file.Files.writeString(Path.of(out), b.toString());
        System.out.println("wrote " + out + " (" + b.length() / 1024 + " KiB)");
    }

    // The research dialog's own layout (ResearchDialog.treeLayout): 60-unit nodes, 20-unit gaps,
    // the root's first half of children laid out by BranchTreeLayout rooted at the top and the
    // rest rooted at the bottom, then the first half shifted to line the root back up.
    // Coordinates are the game's (y up), relative to each tree's root.
    static final class LNode extends mindustry.ui.layout.TreeLayout.TreeNode<LNode> {
        final TechTree.TechNode tech;
        LNode(TechTree.TechNode tech, LNode parent) {
            this.tech = tech; this.parent = parent; width = height = 60f;
            children = tech.children.map(c -> new LNode(c, this)).toArray(LNode.class);
        }
    }

    static Map<TechTree.TechNode, float[]> techLayout() {
        Map<TechTree.TechNode, float[]> out = new IdentityHashMap<>();
        for (TechTree.TechNode root : TechTree.roots) {
            float spacing = 20f;
            LNode node = new LNode(root, null);
            LNode[] children = node.children;
            int half = (int) Math.ceil(children.length / 2f);
            LNode[] left = Arrays.copyOfRange(children, 0, half), right = Arrays.copyOfRange(children, half, children.length);
            node.children = left;
            var top = new mindustry.ui.layout.BranchTreeLayout();
            top.gapBetweenLevels = top.gapBetweenNodes = spacing;
            top.rootLocation = mindustry.ui.layout.BranchTreeLayout.TreeLocation.top;
            top.layout(node);
            float lastY = node.y;
            if (right.length > 0) {
                node.children = right;
                var bottom = new mindustry.ui.layout.BranchTreeLayout();
                bottom.gapBetweenLevels = bottom.gapBetweenNodes = spacing;
                bottom.rootLocation = mindustry.ui.layout.BranchTreeLayout.TreeLocation.bottom;
                bottom.layout(node);
                shiftTech(left, node.y - lastY);
            }
            node.children = children;
            float ox = node.x, oy = node.y;
            ArrayDeque<LNode> todo = new ArrayDeque<>(List.of(node));
            while (!todo.isEmpty()) {
                LNode n = todo.pop();
                out.put(n.tech, new float[]{n.x - ox, n.y - oy});
                todo.addAll(Arrays.asList(n.children));
            }
        }
        return out;
    }

    static void shiftTech(LNode[] nodes, float dy) {
        for (LNode n : nodes) { n.y += dy; shiftTech(n.children, dy); }
    }
}
