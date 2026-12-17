import mindustry.Vars;
import mindustry.content.Blocks;
import mindustry.io.MapIO;
import mindustry.world.Tile;
import mindustry.world.blocks.storage.CoreBlock;
import java.awt.*;
import java.awt.geom.*;
import java.awt.image.BufferedImage;
import java.io.IOException;
import java.nio.file.Path;
import javax.imageio.ImageIO;

/** Render the game's minimap while the scanned sector is still loaded. */
class SectorMap {
    static void write(Path file) throws IOException {
        var tiles = Vars.world.tiles;
        var terrain = new BufferedImage(tiles.width, tiles.height, BufferedImage.TYPE_INT_RGB);
        var preview = MapIO.generatePreview(tiles);
        try {
            for (int y = 0; y < tiles.height; y++) {
                for (int x = 0; x < tiles.width; x++) {
                    terrain.setRGB(x, y, preview.get(x, y) >>> 8); // Arc RGBA to RGB
                }
            }
        } finally {
            preview.dispose();
        }

        // Keep the tile grid crisp, but give the marker outlines room to resolve.
        int scale = Math.max(2, 1000 / Math.max(tiles.width, tiles.height));
        int w = tiles.width * scale, h = tiles.height * scale;
        var image = new BufferedImage(w, h, BufferedImage.TYPE_INT_RGB);
        Graphics2D g = image.createGraphics();
        try {
            g.drawImage(terrain, 0, 0, w, h, null);
            g.setRenderingHint(RenderingHints.KEY_ANTIALIASING, RenderingHints.VALUE_ANTIALIAS_ON);
            for (Tile tile : tiles) {
                boolean spawn = tile.overlay() == Blocks.spawn;
                if (!spawn && !(tile.block() instanceof CoreBlock && tile.isCenter())) continue;
                // MapIO flips the game's bottom-left origin to the image's top left.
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
        ImageIO.write(image, "png", file.toFile());
    }
}
