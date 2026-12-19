// Turns a map export from dumper/SectorMap.java into what gen/map.js draws: localized tile names,
// the resources each tile kind yields (counted as SectorScan does) and, for the drill planner, what a
// floor drill mines there and whether it can be built on. gen.mjs runs it on sector maps at build
// time; the map library runs it in the browser on uploaded maps, with the table gen.mjs writes to
// /maps/blocks.json (envTable below).
(function (root) {
  const humanize = s => String(s).replace(/([a-z])([A-Z])/g, '$1 $2').replace(/^./, c => c.toUpperCase());

  // Only what enrich() reads, per block: n localized name, drop item, ore (an OreBlock), wallOre,
  // wall (a StaticWall), liquid floor drop, replace (alwaysReplace), drown time, noPlace, icon.
  function envTable(blocks, items) {
    const out = { blocks: {}, items: {} };
    for (const b of blocks) {
      const f = b.fields ?? {}, e = { n: b.localizedName };
      if (f.itemDrop?.name) e.drop = f.itemDrop.name;
      if (f.$class === 'OreBlock') e.ore = 1;
      if (f.wallOre) e.wallOre = 1;
      if (b.classChain?.includes('StaticWall')) e.wall = 1;
      if (f.liquidDrop?.name) e.liquid = f.liquidDrop.name;
      if (f.alwaysReplace) e.replace = 1;
      if (f.drownTime > 0) e.drown = f.drownTime;
      if (f.placeableOn === false) e.noPlace = 1;
      if (b.hasIcon) e.icon = 1;
      out.blocks[b.name] = e;
    }
    for (const it of items) out.items[it.name] = it.localizedName;
    return out;
  }

  function enrich(raw, env) {
    const blk = n => env.blocks[n], names = {};
    const name = n => {
      if (n === 'air' || n in names) return;
      const b = blk(n), drop = b?.drop && b.ore ? env.items[b.drop] : null;
      names[n] = drop ? `${drop} ore` : b?.n ?? humanize(n.replace(/-/g, ' '));
    };
    const kinds = raw.kinds.map(([floor, overlay, block, team, rgb]) => {
      [floor, overlay, block].forEach(name);
      const f = blk(floor) ?? {}, o = blk(overlay) ?? {}, b = blk(block), air = block === 'air', res = [];
      if (air && o.drop && !o.wallOre) res.push('item:' + o.drop);
      else if (air && f.drop) res.push('item:' + f.drop);
      if (!air && o.wallOre && o.drop) res.push('item:' + o.drop);
      else if (b?.wall && b.drop) res.push('item:' + b.drop);
      if (air && f.liquid) res.push('liquid:' + f.liquid);
      const drop = (overlay !== 'air' && o.drop ? o.drop : f.drop) ?? '';
      const buildable = (air || !!b?.replace) && !team && !(f.drown > 0) && !f.noPlace && floor !== 'empty';
      return [floor, overlay, block, team, rgb, res.join(' '), drop, buildable ? 1 : 0];
    });
    const cores = raw.cores.map(c => ({ ...c, name: blk(c.block)?.n ?? humanize(c.block) }));
    const buildings = (raw.buildings ?? []).filter(([, , block]) => blk(block)?.icon);
    return { w: raw.w, h: raw.h, player: raw.player, names, kinds, cores, spawns: raw.spawns, buildings };
  }

  const api = { envTable, enrich };
  if (typeof module !== 'undefined') module.exports = api; else root.MapKinds = api;
})(typeof window !== 'undefined' ? window : globalThis);
