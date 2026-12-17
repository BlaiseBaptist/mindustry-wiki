import mindustry.Vars;
import mindustry.content.Blocks;
import mindustry.io.MapIO;
import mindustry.world.Tile;
import mindustry.world.blocks.storage.CoreBlock;
import java.awt.*;
import java.awt.geom.*;
import java.awt.image.BufferedImage;
import java.io.ByteArrayOutputStream;
import java.io.IOException;
import java.nio.file.Files;
import java.nio.file.Path;
import java.util.*;
import java.util.zip.DeflaterOutputStream;
import javax.imageio.ImageIO;

/** Render the game's minimap while the scanned sector is still loaded, and export the tile data
 *  the interactive viewer needs: a palette of tile kinds and a zlib grid of kind indices. */
class SectorMap {
    /** Writes {base}.png (static map with markers), {base}.tiles (zlib uint16 LE kind per tile,
     *  rows top to bottom like the image) and {base}.json (kinds, buildings, cores, drop zones). */
    static void write(Path dir, String base) throws IOException {
        var tiles = Vars.world.tiles;
        int tw = tiles.width, th = tiles.height;
        var terrain = new BufferedImage(tw, th, BufferedImage.TYPE_INT_RGB);
        var preview = MapIO.generatePreview(tiles);
        var kinds = new LinkedHashMap<String, Integer>();
        var grid = new byte[tw * th * 2];
        try {
            for (int y = 0; y < th; y++) {
                for (int x = 0; x < tw; x++) {
                    int rgb = preview.get(x, y) >>> 8; // Arc RGBA to RGB
                    terrain.setRGB(x, y, rgb);
                    // MapIO flips the game's bottom-left origin to the image's top left.
                    Tile t = tiles.getn(x, th - 1 - y);
                    String key = String.format("[\"%s\",\"%s\",\"%s\",\"%s\",%d]", t.floor().name, t.overlay().name, t.block().name,
                        t.block() == Blocks.air || !t.block().synthetic() ? "" : t.team().name, rgb);
                    int k = kinds.computeIfAbsent(key, s -> kinds.size());
                    if (k > 0xffff) throw new IOException("too many tile kinds");
                    int i = (y * tw + x) * 2;
                    grid[i] = (byte) k;
                    grid[i + 1] = (byte) (k >>> 8);
                }
            }
        } finally {
            preview.dispose();
        }

        StringBuilder buildings = new StringBuilder(), cores = new StringBuilder(), spawns = new StringBuilder();
        for (Tile tile : tiles) {
            // One game-space anchor per building, including adjacent identical multiblocks.
            if (tile.build != null && tile.isCenter() && tile.block().synthetic()) {
                if (buildings.length() > 0) buildings.append(',');
                buildings.append(String.format("[%d,%d,\"%s\",%d,%d]", tile.x, tile.y,
                    tile.block().name, tile.block().size, tile.block().rotate && tile.block().rotateDraw ? tile.build.rotation : 0));
            }
            if (tile.overlay() == Blocks.spawn) {
                if (spawns.length() > 0) spawns.append(',');
                spawns.append('[').append(tile.x).append(',').append(tile.y).append(']');
            } else if (tile.block() instanceof CoreBlock && tile.isCenter()) {
                if (cores.length() > 0) cores.append(',');
                cores.append(String.format("{\"x\":%d,\"y\":%d,\"block\":\"%s\",\"size\":%d,\"team\":\"%s\"}",
                    tile.x, tile.y, tile.block().name, tile.block().size, tile.team().name));
            }
        }
        var zipped = new ByteArrayOutputStream();
        try (var z = new DeflaterOutputStream(zipped)) { z.write(grid); }
        Files.write(dir.resolve(base + ".tiles"), zipped.toByteArray());
        Files.writeString(dir.resolve(base + ".json"), "{\"w\":" + tw + ",\"h\":" + th
            + ",\"player\":\"" + Vars.state.rules.defaultTeam.name + "\",\"kinds\":[" + String.join(",", kinds.keySet())
            + "],\"buildings\":[" + buildings + "],\"cores\":[" + cores + "],\"spawns\":[" + spawns + "]}");

        // Static fallback: keep the tile grid crisp, but give the marker outlines room to resolve.
        int scale = Math.max(2, 1000 / Math.max(tw, th));
        int w = tw * scale, h = th * scale;
        var image = new BufferedImage(w, h, BufferedImage.TYPE_INT_RGB);
        Graphics2D g = image.createGraphics();
        try {
            g.drawImage(terrain, 0, 0, w, h, null);
            g.setRenderingHint(RenderingHints.KEY_ANTIALIASING, RenderingHints.VALUE_ANTIALIAS_ON);
            for (Tile tile : tiles) {
                boolean spawn = tile.overlay() == Blocks.spawn;
                if (!spawn && !(tile.block() instanceof CoreBlock && tile.isCenter())) continue;
                double x = (tile.x + .5) * scale, y = h - (tile.y + .5) * scale;
                Shape marker;
                if (spawn) {
                    var cross = new Path2D.Double();
                    cross.moveTo(x - 9, y - 9);
                    cross.lineTo(x + 9, y + 9);
                    cross.moveTo(x - 9, y + 9);
                    cross.lineTo(x + 9, y - 9);
                    marker = cross;
                } else {
                    marker = new Ellipse2D.Double(x - 13, y - 13, 26, 26);
                }
                g.setStroke(new BasicStroke(8));
                g.setColor(new Color(0x181922));
                g.draw(marker);
                g.setStroke(new BasicStroke(4));
                g.setColor(new Color(!spawn && tile.team() == Vars.state.rules.defaultTeam ? 0xffd45a : 0xff6262));
                g.draw(marker);
            }
        } finally {
            g.dispose();
        }
        ImageIO.write(image, "png", dir.resolve(base + ".png").toFile());
    }
}
