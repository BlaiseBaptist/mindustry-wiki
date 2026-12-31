// Static site generator for the self-hosted Mindustry wiki.
// Input: build/data.json (from dumper/Dump.java), build/site/icons, vendor/wiki/docs (official guides).
import fs from 'node:fs';
import crypto from 'node:crypto';
import path from 'node:path';
import vm from 'node:vm';
import { marked } from 'marked';
import { guideHtml } from './guide-html.mjs';
import { checkPrints } from './prints.mjs';
import { WIKIS_NAV, wikisFooterLink, wikisBody } from './wikis.mjs';

marked.use(guideHtml);

const ROOT = path.resolve(path.dirname(new URL(import.meta.url).pathname), '..');
// Shared with the browser (map library): turns a SectorMap export into what map.js draws.
const MapKinds = (() => { const module = {}; vm.runInNewContext(fs.readFileSync(path.join(ROOT, 'gen/mapkinds.js'), 'utf8'), { module }); return module.exports; })();
const DATA = process.env.DATA ?? path.join(ROOT, 'build/data.json');
const OUT = process.env.OUT ?? path.join(ROOT, 'build/site');
const GUIDES = process.env.GUIDES ?? path.join(ROOT, 'vendor/wiki/docs');

const data = JSON.parse(fs.readFileSync(DATA, 'utf8'));
// Every landable campaign sector, with map images beside the scan in maps/.
const SECTORS = process.env.SECTORS ?? path.join(path.dirname(DATA), 'sectors.json');
const SECTOR_SCAN = (() => { try { return JSON.parse(fs.readFileSync(SECTORS, 'utf8')); } catch { return {}; } })();
// Each planet's hex mesh and sector outlines, as dumper/Globe.java exports them.
const GLOBE = process.env.GLOBE ?? path.join(path.dirname(SECTORS), 'globe.json');
const GLOBES = (() => { try { return JSON.parse(fs.readFileSync(GLOBE, 'utf8')); } catch { return {}; } })();
// Cache-busting: assets are cached by browsers, so every reference carries a content hash.
const asset = f => `/assets/${f}?v=${crypto.createHash('sha1').update(fs.readFileSync(path.join(ROOT, 'gen', f))).digest('hex').slice(0, 10)}`;
const C = data.content;
const VERSION = data.version;

// ---------- helpers ----------
const esc = s => String(s ?? '').replace(/[&<>"']/g, c => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;' }[c]));
const PUA = /[\uE000-\uF8FF]/g;
// Mindustry markup: [accent]text[] / [#hex] / [red] → spans
function markup(s) {
  if (!s) return '';
  s = esc(String(s).replace(PUA, '').replace(/\\n/g, '\n'));
  let depth = 0;
  s = s.replace(/\[(#?[a-zA-Z0-9]*)\]/g, (m, tag) => {
    if (tag === '') { if (depth > 0) { depth--; return '</span>'; } return ''; }
    if (tag.startsWith('#')) { depth++; return `<span style="color:${tag.slice(0, 7)}">`; }
    const known = ['accent', 'stat', 'lightgray', 'gray', 'red', 'green', 'yellow', 'orange', 'scarlet', 'sky', 'royal', 'coral', 'lime', 'white', 'cyan', 'pink', 'purple', 'gold', 'negstat', 'unlaunched', 'highlight', 'lightgray'];
    if (known.includes(tag.toLowerCase())) { depth++; return `<span class="mc-${tag.toLowerCase()}">`; }
    return m;
  });
  s += '</span>'.repeat(depth);
  return s.replace(/\n/g, '<br>');
}
const plain = s => String(s ?? '').replace(PUA, '').replace(/\[[#a-zA-Z0-9]*\]/g, '').trim();
function fmt(n, digits = 2) {
  if (n === null || n === undefined) return '—';
  if (typeof n !== 'number') return esc(n);
  if (n >= 1e300) return '∞';
  if (Math.abs(n) >= 1000) return n.toLocaleString('en-US', { maximumFractionDigits: 0 });
  return String(+n.toFixed(digits));
}
const humanize = s => String(s).replace(/([a-z])([A-Z])/g, '$1 $2').replace(/^./, c => c.toUpperCase());

// ---------- index of content ----------
const TYPE_LABEL = { item: 'Item', liquid: 'Liquid', block: 'Block', unit: 'Unit', status: 'Status Effect', weather: 'Weather', planet: 'Planet', sector: 'Sector' };
const byRef = new Map(); // "type:name" → entry
for (const [type, list] of Object.entries(C)) for (const e of list) { e.type = type; byRef.set(`${type}:${e.name}`, e); }
const get = (type, name) => byRef.get(`${type}:${name}`);
const refOf = r => r && r.$ref ? get(r.$ref, r.name) : null;
const iconExists = e => fs.existsSync(path.join(OUT, 'icons', e.type, e.name + '.png'));
for (const e of byRef.values()) e.hasIcon = iconExists(e);
const url = e => `/${e.type}/${e.name}/`;
const PLANET_ORDER = ['serpulo', 'erekir'];
const planetRank = n => { const i = PLANET_ORDER.indexOf(n); return i < 0 ? 99 : i; };
const planetsOf = e => (e.fields?.databaseTabs ?? []).map(p => p.name).filter(Boolean).sort((a, b) => planetRank(a) - planetRank(b));

const ENV_CLASSES = ['Floor', 'Prop', 'StaticWall', 'StaticTree', 'TreeBlock', 'OreBlock', 'Cliff', 'ShallowLiquid', 'SteamVent', 'SeaBush', 'ShrubBlock', 'WobbleProp', 'TallBlock', 'AirBlock', 'SpawnBlock', 'EmptyFloor', 'OverlayFloor', 'StaticClusterWall'];
function blockKind(b) {
  if (b.classChain.some(c => ENV_CLASSES.includes(c))) return 'environment';
  if (b.hidden || !(b.fields.requirements?.length)) return 'special';
  return b.fields.category ?? 'special';
}
const BLOCK_CATS = [
  ['turret', 'Turrets'], ['production', 'Production'], ['distribution', 'Distribution'], ['liquid', 'Liquids'],
  ['power', 'Power'], ['defense', 'Defense'], ['crafting', 'Crafting'], ['units', 'Units'], ['effect', 'Effect'], ['logic', 'Logic'],
  ['environment', 'Environment'], ['special', 'Special / Hidden'],
];
for (const b of C.block) b.kind = blockKind(b);
C.planet.sort((a, b) => planetRank(a.name) - planetRank(b.name) || a.id - b.id);
const isListed = e => !(e.type === 'block' && e.kind === 'special') && !(e.hidden && e.type !== 'block');

// ---------- chips ----------
function chip(e, opts = {}) {
  if (!e) return '';
  const img = e.hasIcon ? `<img class="ic" src="/icons/${e.type}/${e.name}.png" alt="" loading="lazy">` : '';
  const label = opts.noLabel ? '' : `<span>${esc(e.localizedName)}</span>`;
  const amt = opts.amount !== undefined ? `<b class="amt">${opts.amount}</b>` : '';
  return `<a class="chip" href="${url(e)}" title="${esc(e.localizedName)}">${img}${amt}${label}</a>`;
}
const stack = (s, opts = {}) => chip(get('item', s.item), { amount: fmt(s.amount), noLabel: opts.compact });
const lstack = (s, perTick = true) => chip(get('liquid', s.liquid), { amount: fmt(perTick ? s.amount * 60 : s.amount) + '/s' });
const stacks = (arr, opts) => `<span class="chips">${(arr ?? []).map(s => s.item ? stack(s, opts) : s.liquid ? lstack(s) : '').join('')}</span>`;

// ---------- relations ----------
const rel = new Map(); // key → {producedBy, consumedBy, buildMaterialFor, ammoFor, minedBy, foundIn, builtIn, upgradedFrom}
const R = (e, k) => { if (!e) return new Set(); const key = `${e.type}:${e.name}`; if (!rel.has(key)) rel.set(key, {}); const o = rel.get(key); return (o[k] ??= new Set()); };
function walkRefs(v, cb) {
  if (Array.isArray(v)) return v.forEach(x => walkRefs(x, cb));
  if (v && typeof v === 'object') {
    if (v.$ref) return cb(get(v.$ref, v.name));
    if (typeof v.item === 'string') cb(get('item', v.item));
    if (typeof v.liquid === 'string') cb(get('liquid', v.liquid));
    for (const [k, x] of Object.entries(v)) if (k !== 'item' && k !== 'liquid') walkRefs(x, cb);
  }
}
const statVals = (e, stat) => e.stats.filter(s => s.stat === stat).flatMap(s => s.values);
for (const b of C.block) {
  for (const s of b.fields.requirements ?? []) R(get('item', s.item), 'buildMaterialFor').add(b);
  for (const c of b.fields.consumers ?? []) walkRefs(c, r => r && r.type !== 'block' && R(r, c.booster || c.optional ? 'boosts' : 'consumedBy').add(b));
  const outs = [b.fields.outputItem, b.fields.outputItems, b.fields.outputLiquid, b.fields.outputLiquids, b.fields.results, statVals(b, 'output').map(v => v.args)];
  walkRefs(outs, r => r && (r.type === 'item' || r.type === 'liquid') && r !== b && R(r, 'producedBy').add(b));
  for (const kv of b.fields.ammoTypes ?? []) { const it = refOf(kv.key); if (it) R(it, 'ammoFor').add(b); }
  if (b.fields.itemDrop) R(refOf(b.fields.itemDrop), 'foundIn').add(b);
  if (b.fields.liquidDrop) R(refOf(b.fields.liquidDrop), 'foundIn').add(b);
  for (const p of b.fields.plans ?? []) { const u = refOf(p.unit); if (u) { R(u, 'builtIn').add(b); for (const s of p.requirements ?? []) R(get('item', s.item), 'consumedBy').add(b); } }
  for (const [from, to] of b.fields.upgrades ?? []) { const t = refOf(to); if (t) { R(t, 'builtIn').add(b); R(t, 'upgradedFrom').add(refOf(from)); R(refOf(from), 'upgradesTo').add(t); } }
}
// drills & miners
// floor ores (and sand floors) feed regular drills; wall ores feed beam drills / wall crafters
const isWallOre = b => b.fields.wallOre === true || b.classChain.includes('StaticWall');
const oreItems = new Set(C.block.filter(b => b.fields.itemDrop && !isWallOre(b)).map(b => b.fields.itemDrop.name));
const wallOreItems = new Set(C.block.filter(b => b.fields.itemDrop && isWallOre(b)).map(b => b.fields.itemDrop.name));
for (const b of C.block) {
  if (!b.classChain.includes('Drill') || typeof b.fields.tier !== 'number') continue;
  const pl = planetsOf(b);
  for (const it of C.item) {
    if (!oreItems.has(it.name) || it.fields.hardness > b.fields.tier) continue;
    if ((b.fields.blockedItems ?? []).some(r => r.name === it.name)) continue;
    if (b.fields.blockedItem?.name === it.name) continue;
    const ip = planetsOf(it);
    if (pl.length && ip.length && !pl.some(p => ip.includes(p))) continue;
    R(it, 'minedBy').add(b);
  }
}
for (const u of C.unit) {
  const tier = u.fields.mineTier ?? -1;
  if (tier < 0) continue;
  for (const it of C.item) if (oreItems.has(it.name) && it.fields.hardness <= tier && (u.fields.mineItems ?? []).some(r => r.name === it.name)) R(it, 'minedBy').add(u);
}
for (const u of C.unit) for (const s of u.fields.immunities ?? []) { const st = refOf(s); if (st) R(st, 'immune').add(u); }
// bullets applying statuses
function walkBullets(v, cb, depth = 0) {
  if (depth > 6 || !v || typeof v !== 'object') return;
  if (Array.isArray(v)) return v.forEach(x => walkBullets(x, cb, depth + 1));
  if (v.$class && /Bullet/.test(v.$class)) cb(v);
  for (const x of Object.values(v)) walkBullets(x, cb, depth + 1);
}
for (const e of [...C.block, ...C.unit]) {
  const src = e.type === 'unit' ? statVals(e, 'weapons') : e.fields.ammoTypes ?? e.fields.shootType ?? [];
  walkBullets(src, bl => { const st = refOf(bl.status); if (st && st.name !== 'none') R(st, 'appliedBy').add(e); });
}
// tech tree
const tech = new Map();
for (const n of data.tech) { const e = refOf(n.content); if (e) tech.set(`${e.type}:${e.name}`, n); }
const techChildren = new Map();
for (const n of data.tech) if (n.parent) { const k = `${n.parent.$ref}:${n.parent.name}`; if (!techChildren.has(k)) techChildren.set(k, []); techChildren.get(k).push(n); }

// ---------- bullets / weapons ----------
function bulletSummary(bl, depth = 0) {
  if (!bl) return '';
  const parts = [];
  const dmg = bl.damage ?? 0;
  if (dmg) parts.push(`<b>${fmt(dmg)}</b> damage`);
  if (bl.splashDamage) parts.push(`<b>${fmt(bl.splashDamage)}</b> area dmg ~${fmt((bl.splashDamageRadius ?? 0) / 8, 1)} blocks`);
  if (bl.$class?.includes('Continuous') || bl.$class?.includes('Laser')) { if (bl.length) parts.push(`length ${fmt(bl.length / 8, 1)} blocks`); }
  if (bl.pierce) parts.push(bl.pierceCap > 0 ? `pierces ${bl.pierceCap}` : 'pierces');
  if (bl.buildingDamageMultiplier !== undefined && bl.buildingDamageMultiplier !== 1) parts.push(`${fmt(bl.buildingDamageMultiplier * 100, 0)}% building dmg`);
  if (bl.ammoMultiplier && bl.ammoMultiplier !== 1 && depth === 0) parts.push(`${fmt(bl.ammoMultiplier)}× ammo`);
  if (bl.reloadMultiplier && bl.reloadMultiplier !== 1) parts.push(`${fmt(bl.reloadMultiplier)}× fire rate`);
  if (bl.homingPower > 0) parts.push('homing');
  if (bl.knockback) parts.push(`knockback ${fmt(bl.knockback)}`);
  if (bl.lightning > 0) parts.push(`${bl.lightning}× lightning (${fmt(bl.lightningDamage > 0 ? bl.lightningDamage : dmg)} dmg)`);
  if (bl.healPercent > 0) parts.push(`heals ${fmt(bl.healPercent)}%`);
  if (bl.collidesAir === false) parts.push('ground only');
  if (bl.collidesGround === false && bl.collidesTiles === false) parts.push('air only');
  const st = refOf(bl.status);
  if (st && st.name !== 'none') parts.push(`inflicts ${chip(st)}`);
  let s = parts.join(' · ');
  if (bl.fragBullets > 0 && bl.fragBullet && depth < 2) s += `<div class="sub">${bl.fragBullets}× frag: ${bulletSummary(bl.fragBullet, depth + 1)}</div>`;
  if (bl.intervalBullet && depth < 2) s += `<div class="sub">interval: ${bulletSummary(bl.intervalBullet, depth + 1)}</div>`;
  for (const sp of (bl.spawnBullets ?? []).filter(Boolean)) if (depth < 2) s += `<div class="sub">spawns: ${bulletSummary(sp, depth + 1)}</div>`;
  const su = refOf(bl.spawnUnit);
  if (su) s += `<div class="sub">launches ${chip(su)}</div>`;
  return s || '<span class="muted">no direct damage</span>';
}
// ---- bullet tables: one row per ammo/weapon, one column per property, empty columns dropped ----
const hasFrag = bl => bl?.fragBullet && bl.fragBullets > 0;
function bulletDamage(bl, depth = 0) { // total damage of one bullet incl. splash, frags, lightning
  if (!bl || depth > 3) return 0;
  let d = (bl.damage ?? 0) + (bl.splashDamage ?? 0);
  if (bl.lightning > 0) d += bl.lightning * (bl.lightningDamage > 0 ? bl.lightningDamage : bl.damage ?? 0) * 0.5;
  if (hasFrag(bl)) d += bl.fragBullets * bulletDamage(bl.fragBullet, depth + 1) * 0.5; // frags rarely all hit
  return d;
}
// Continuous beams (meltdown, sublimate, lustre, vela) hit every damageInterval ticks while on,
// not once per reload, so their DPS is damage × hits/s × the share of time the beam is on.
const isBeam = bl => bl?.damageInterval > 0 && (bl.continuous || /PointLaser/.test(bl.$class ?? ''));
const beamHits = bl => 60 / bl.damageInterval;
// LaserTurret (meltdown): fires shootDuration ticks, then cools for `reload` ticks, which only
// counts down at coolant amount × heat capacity × coolantMultiplier per tick (no coolant, no refire).
function laserCoolants(e) {
  const f = e.fields, c = f.coolant;
  if (!(f.shootDuration > 0) || !c?.amount) return [];
  return (C.liquid ?? []).filter(l => !l.hidden && !l.fields.gas && l.fields.temperature <= (c.maxTemp ?? 1) && l.fields.flammability <= (c.maxFlammability ?? 1))
    .map(l => ({ liquid: l, duty: f.shootDuration / (f.shootDuration + f.reload / (c.amount * l.fields.heatCapacity * (f.coolantMultiplier ?? 1))) }));
}
function bulletTags(bl) {
  const t = [];
  const st = refOf(bl.status);
  if (st && st.name !== 'none') t.push(`${chip(st)}${bl.statusDuration ? ` <span class="muted">${fmt(bl.statusDuration / 60, 1)}s</span>` : ''}`);
  if (hasFrag(bl)) t.push(`<span class="tag" title="${esc(plain(bulletSummary(bl.fragBullet, 1).replace(/<[^>]+>/g, '')))}">${bl.fragBullets}× frag · ${fmt(bulletDamage(bl.fragBullet, 1))} dmg</span>`);
  if (bl.lightning > 0) t.push(`<span class="tag">${bl.lightning}× lightning · ${fmt(bl.lightningDamage > 0 ? bl.lightningDamage : bl.damage)} dmg</span>`);
  if (bl.homingPower > 0) t.push('<span class="tag">homing</span>');
  if (bl.makeFire || bl.incendAmount > 0) t.push('<span class="tag fire">incendiary</span>');
  if (bl.healPercent > 0) t.push(`<span class="tag heal">heals ${fmt(bl.healPercent)}%</span>`);
  if (bl.knockback >= 1) t.push(`<span class="tag">knockback ${fmt(bl.knockback, 1)}</span>`);
  if (bl.collidesAir === false) t.push('<span class="tag">ground only</span>');
  if (bl.collidesGround === false && bl.collidesTiles === false) t.push('<span class="tag">air only</span>');
  if (bl.rangeChange) t.push(`<span class="tag">${bl.rangeChange > 0 ? '+' : ''}${fmt(bl.rangeChange / 8, 1)} range</span>`);
  if (bl.intervalBullet) t.push(`<span class="tag">emits bullets</span>`);
  for (const sp of (bl.spawnBullets ?? []).filter(Boolean)) t.push(`<span class="tag">+ ${fmt(sp.damage)} dmg sub-bullet</span>`);
  const su = refOf(bl.spawnUnit); if (su) t.push(`launches ${chip(su)}`);
  return t.join(' ');
}
const BULLET_COLS = [
  { label: 'Damage', title: 'Direct hit damage', get: r => r.bl.damage > 0 ? fmt(r.bl.damage) : null },
  { label: 'Area', title: 'Splash damage · radius in blocks', get: r => r.bl.splashDamage > 0 ? `${fmt(r.bl.splashDamage)} <span class="muted">· ${fmt(r.bl.splashDamageRadius / 8, 1)}b</span>` : null },
  { label: 'Pierce', get: r => r.bl.pierce || r.bl.pierceBuilding ? (r.bl.pierceCap > 0 ? `${r.bl.pierceCap}` : '∞') : null },
  { label: 'Fire rate', title: 'Shots per second with this ammo (beams: damage ticks per second while firing)', get: r => isBeam(r.bl) ? `beam · ${fmt(beamHits(r.bl))} hits/s` : r.rate ? `${fmt(r.rate)}/s` : null },
  { label: 'DPS', title: 'Rough damage per second: (direct + splash + half of frags/lightning) × fire rate, single target. Beams: damage × hits/s while firing, then averaged over the fire/cooldown cycle', get: r => {
    if (isBeam(r.bl)) {
      const on = bulletDamage(r.bl) * beamHits(r.bl);
      if (!(on > 0)) return null;
      const avg = (r.cycles ?? []).map(x => `${fmt(on * x.duty, 0)}${x.label ? ` ${x.label}` : ''}`).join(' · ');
      return `<b>${fmt(on, 0)}</b> <span class="muted">firing${avg ? ` · ${avg} sustained` : ''}</span>`;
    }
    return r.rate && bulletDamage(r.bl) > 0 ? `<b>${fmt(bulletDamage(r.bl) * r.rate, 0)}</b>` : null;
  } },
  { label: 'Vs buildings', get: r => r.bl.buildingDamageMultiplier !== undefined && r.bl.buildingDamageMultiplier !== 1 ? `${fmt(r.bl.buildingDamageMultiplier * 100, 0)}%` : null },
  { label: 'Bullets / item', title: 'Bullets fired per item loaded (ammo multiplier ÷ ammo per shot, × shots per salvo when a salvo uses ammo once)', get: r => r.perItem ? fmt(r.perItem) : null },
  { label: 'Dmg / item', title: 'Rough damage per item of ammo: bullet damage (as for DPS) × bullets per item. Higher = more ammo-efficient', get: r => r.perItem && !isBeam(r.bl) && bulletDamage(r.bl) > 0 ? `<b>${fmt(bulletDamage(r.bl) * r.perItem, 0)}</b>` : null },
  { label: 'Effects', cls: 'fx', get: r => bulletTags(r.bl) || null },
];
function bulletTable(first, rows) {
  const cols = BULLET_COLS.filter(c => rows.some(r => c.get(r) !== null));
  return `<table class="data bullets"><thead><tr><th>${first}</th>${cols.map(c => `<th${c.title ? ` title="${esc(c.title)}"` : ''}>${c.label}</th>`).join('')}</tr></thead><tbody>${rows.map(r =>
    `<tr><td class="nm">${r.name}</td>${cols.map(c => { const v = c.get(r); return `<td class="${c.cls ?? 'n'}">${v === null ? '<span class="muted">—</span>' : c.cls === 'fx' ? `<div class="fxw">${v}</div>` : v}</td>`; }).join('')}</tr>`).join('')}</tbody></table>`;
}
// Rough single-target DPS for each ammo a turret takes (same estimate as the ammo table).
function turretDps(e) {
  const base = statNum(e, 'reload');
  const kvs = e.fields.ammoTypes ?? (e.fields.shootType ? [{ key: null, value: e.fields.shootType }] : []);
  return kvs.map(kv => {
    const it = kv.key ? refOf(kv.key) : null, bl = kv.value ?? {};
    const row = { key: it ? it.name : 'power', label: it ? it.localizedName : 'Power', icon: it?.hasIcon ? `/icons/${it.type}/${it.name}.png` : '' };
    if (!isBeam(bl)) return base ? [{ ...row, dps: bulletDamage(bl) * base * (bl.reloadMultiplier ?? 1) }] : [];
    const on = bulletDamage(bl) * beamHits(bl), cool = laserCoolants(e);
    // A laser turret needs coolant to refire, so list its sustained DPS per coolant.
    return cool.length ? cool.map(x => ({ key: x.liquid.name, label: `${row.label} + ${x.liquid.localizedName} coolant`, icon: x.liquid.hasIcon ? `/icons/liquid/${x.liquid.name}.png` : '', dps: on * x.duty }))
      : [{ ...row, dps: on }];
  }).flat().filter(x => x.dps > 0);
}
// Coolant and overdrive data for the turret table's boost buttons (applied in app.js).
// Coolant adds amount × heat capacity × coolantMultiplier to the reload counter each tick
// (ReloadTurret.updateCooling), on top of the normal 1 per tick, and overdrive speeds up both.
// Laser turrets (meltdown) already list DPS per coolant, and overdrive shortens beam and cooldown alike.
function turretBoost(e) {
  if (e.fields.shootDuration > 0 && e.class === 'LaserTurret') return { laser: 1 };
  const c = e.fields.coolant, cool = {};
  if (c?.amount) for (const name of ['water', 'cryofluid']) {
    const l = get('liquid', name);
    if (!l) continue;
    const ok = c.$class === 'ConsumeCoolant' ? !l.fields.gas && l.fields.temperature <= (c.maxTemp ?? 0.5) && l.fields.flammability < (c.maxFlammability ?? 0.1) && l.fields.coolant !== false
      : c.liquid?.name === name;
    if (ok) cool[name] = +(c.amount * l.fields.heatCapacity * (e.fields.coolantMultiplier ?? 5)).toFixed(6);
  }
  // Beam turrets (lustre, sublimate) deal damage on the bullet's own timer, so overdrive doesn't raise their DPS.
  const beam = Object.values(e.fields.ammoTypes ?? {}).map(kv => kv.value).concat(e.fields.shootType ?? []).some(bl => bl?.damageInterval > 0 && (bl.continuous || /PointLaser/.test(bl.$class ?? '')));
  return { cool, od: e.fields.canOverdrive !== false && !beam ? 1 : 0 };
}
function turretBoostBar() {
  const proj = get('block', 'overdrive-projector'), dome = get('block', 'overdrive-dome');
  const ods = [[1, 'None']];
  if (proj) ods.push([proj.fields.speedBoost, `${esc(proj.localizedName)} ${fmt(proj.fields.speedBoost)}×`], [proj.fields.speedBoost + proj.fields.speedBoostPhase, `+ phase fabric ${fmt(proj.fields.speedBoost + proj.fields.speedBoostPhase)}×`]);
  if (dome) ods.push([dome.fields.speedBoost, `${esc(dome.localizedName)} ${fmt(dome.fields.speedBoost)}×`]);
  const liq = n => { const l = get('liquid', n); return l ? `<button data-cool="${n}">${l.hasIcon ? `<img src="/icons/liquid/${n}.png" alt="">` : ''}${esc(l.localizedName)}</button>` : ''; };
  return `<div class="tboost"><span class="grp">Coolant <button data-cool="" class="on">None</button>${liq('water')}${liq('cryofluid')}</span><span class="grp">Overdrive <button data-od="1" class="on">None</button>${ods.slice(1).map(([v, l]) => `<button data-od="${v}">${l}</button>`).join('')}</span><span class="muted">Fire rate and DPS update to match. Turrets that only take water use water when cryofluid is picked.</span></div>`;
}
// Bullets one item of ammo is worth: an item adds (int) ammoMultiplier ammo, each use takes
// ammoPerShot, and a use fires the whole salvo when consumeAmmoOnce is set (else one bullet).
function bulletsPerItem(e, bl) {
  const f = e.fields;
  return Math.trunc(bl?.ammoMultiplier ?? 2) / (f.ammoPerShot || 1) * (f.consumeAmmoOnce ? (f.shoot?.shots ?? 1) : 1);
}
// Rough damage per item for each item ammo a turret takes, best first.
function turretDmgPerItem(e) {
  return (e.fields.ammoTypes ?? []).map(kv => ({ it: refOf(kv.key), bl: kv.value ?? {} })).filter(x => x.it?.type === 'item' && !isBeam(x.bl))
    .map(x => ({ it: x.it, dmg: bulletDamage(x.bl) * bulletsPerItem(e, x.bl) })).filter(x => x.dmg > 0).sort((a, b) => b.dmg - a.dmg);
}
function ammoTable(e, kvs) {
  if (!kvs?.length) return '';
  const base = statNum(e, 'reload');
  return bulletTable('Ammo', kvs.map(kv => {
    const it = refOf(kv.key);
    const ammo = it && (it.type === 'item' || it.type === 'liquid');
    const cycles = laserCoolants(e).map(x => ({ duty: x.duty, label: `with ${chip(x.liquid)}` }));
    return { name: ammo ? chip(it) : '<span class="muted">Power</span>', bl: kv.value ?? {}, rate: base ? base * (kv.value?.reloadMultiplier ?? 1) : null, ammo: it?.type === 'item', perItem: it?.type === 'item' ? bulletsPerItem(e, kv.value) : null, cycles };
  }));
}
function weaponsTable(ws) {
  if (!ws?.length) return '';
  const seenW = new Set();
  const rows = ws.filter(w => w.display !== false && w.bullet).filter(w => { const k = `${w.name}|${Math.abs(w.x ?? 0)}|${w.y}|${w.reload}`; if (seenW.has(k)) return false; seenW.add(k); return true; }).map(w => {
    const shots = w.shoot?.shots ?? 1, mult = w.mirror && !w.alternate ? 2 : 1;
    const rate = w.reload > 0 ? (60 / w.reload) * shots * mult * (w.mirror && w.alternate ? 2 : 1) : null;
    // Continuous weapons hold the beam for its lifetime, then reload.
    const cycles = w.continuous && !w.alwaysContinuous && w.bullet.lifetime > 0 ? [{ duty: w.bullet.lifetime / (w.bullet.lifetime + (w.reload ?? 0)) }] : [];
    return { name: `${esc(humanize((w.name || w.$class).replace(/-/g, ' ')))}${w.mirror ? ' <span class="muted">×2</span>' : ''}`, bl: w.bullet, rate, cycles };
  });
  return rows.length ? bulletTable('Weapon', rows) : '';
}
// In-game ability names/descriptions come from the game's English bundle.
const BUNDLE = (() => {
  const m = new Map();
  try {
    for (const line of fs.readFileSync(path.join(ROOT, 'vendor/assets/bundles/bundle.properties'), 'utf8').split('\n')) {
      const i = line.indexOf('=');
      if (i > 0 && !line.startsWith('#')) m.set(line.slice(0, i).trim(), line.slice(i + 1).trim());
    }
  } catch {}
  return m;
})();
function abilityList(abs) {
  const sec = t => `${fmt(t / 60, 2)} s`, blocks = r => `${fmt(r / 8, 1)} blocks`;
  const every = t => t > 0 ? ` every ${sec(t)}` : '';
  const details = {
    ForceFieldAbility: a => [`${fmt(a.max)} shield`, `regenerates ${fmt(a.regen * 60)}/s`, `radius ${blocks(a.radius)}`, `${sec(a.cooldown)} to recover after breaking`],
    ShieldArcAbility: a => [`${fmt(a.max)} shield`, `regenerates ${fmt(a.regen * 60)}/s`, `radius ${blocks(a.radius)}`, `${fmt(a.angle)}° arc`, `${sec(a.cooldown)} to recover after breaking`],
    RepairFieldAbility: a => [`heals ${a.healPercent > 0 ? fmt(a.healPercent) + '%' : fmt(a.amount) + ' hp'}${every(a.reload)}`, `range ${blocks(a.range)}`, a.maxTargets ? `up to ${a.maxTargets} units` : '', a.sameTypeHealMult !== 1 ? `${fmt(a.sameTypeHealMult * 100, 0)}% on its own type` : ''],
    ShieldRegenFieldAbility: a => [`+${fmt(a.amount)} shield${every(a.reload)}`, `up to ${fmt(a.max)}`, `range ${blocks(a.range)}`],
    StatusFieldAbility: a => [`applies ${chip(refOf(a.effect))} for ${sec(a.duration)}${every(a.reload)}`, `range ${blocks(a.range)}`],
    EnergyFieldAbility: a => [`zaps up to ${a.maxTargets} enemies for ${fmt(a.damage)} damage${every(a.reload)}`, `range ${blocks(a.range)}`, refOf(a.status) && refOf(a.status).name !== 'none' ? `inflicts ${chip(refOf(a.status))}` : '', a.healPercent > 0 ? `heals allies ${fmt(a.healPercent)}%` : ''],
    SuppressionFieldAbility: a => [`pulses${every(a.reload)}`, `range ${blocks(a.range)}`],
    RegenAbility: a => [a.percentAmount > 0 ? `${fmt(a.percentAmount * 60, 2)}% health/s` : `${fmt(a.amount * 60)} health/s`],
    LiquidRegenAbility: a => [`${fmt(a.regenPerSlurp)} health per unit of ${chip(refOf(a.liquid))} absorbed`],
    LiquidExplodeAbility: a => [`spills ${fmt(a.amount)} ${chip(refOf(a.liquid))} on death`],
    SpawnDeathAbility: a => [`releases ${a.amount}${a.randAmount ? `–${a.amount + a.randAmount}` : ''} ${chip(refOf(a.unit))} on death`],
    ArmorPlateAbility: a => [a.healthMultiplier ? `${fmt(a.healthMultiplier * 100, 0)}% damage reduction while shooting` : ''],
  };
  return `<ul class="abilities">${abs.filter(a => a.display !== false).map(a => {
    const key = a.$class.replace(/Ability$/, '').toLowerCase();
    const name = BUNDLE.get(`ability.${key}`) ?? humanize(a.$class.replace(/Ability$/, ''));
    const desc = (a.healPercent > 0 && BUNDLE.get(`ability.${key}.healdescription`)) || BUNDLE.get(`ability.${key}.description`) || '';
    const d = (details[a.$class]?.(a) ?? []).filter(Boolean);
    return `<li><b>${esc(name)}</b>${desc ? ` <span class="muted">— ${esc(desc)}</span>` : ''}${d.length ? `<div class="abil-d">${d.join(' · ')}</div>` : ''}</li>`;
  }).join('')}</ul>`;
}

// ---------- stat value rendering ----------
const isUnit = v => v && typeof v === 'object' && 'unit' in v && 'label' in v;
const isStack = v => v && typeof v === 'object' && (typeof v.item === 'string' || typeof v.liquid === 'string');
function renderStatValue(e, stat, sv) {
  const a = sv.args;
  if (!a) return '';
  if (a.length === 3 && isUnit(a[0]) && typeof a[1] === 'number') {
    const u = a[0];
    if (u.unit === 'percent') return `${fmt(a[1])}%`;
    return `${fmt(a[1])} ${esc(u.label)}`;
  }
  if (a.length === 2 && typeof a[0] === 'number' && isUnit(a[1])) return `${fmt(a[0])} ${esc(a[1].label)}`;
  if (a.length === 1 && typeof a[0] === 'string') return markup(a[0].startsWith('@') ? '' : a[0]);
  if (a.length === 1 && typeof a[0] === 'boolean') return a[0] ? '<span class="yes">Yes</span>' : '<span class="no">No</span>';
  if (Array.isArray(a[0]) && (a[0].length === 0 || isStack(a[0][0]))) {
    const period = typeof a[1] === 'number' && a[1] > 0 ? ` <span class="muted">per ${fmt(a[1] / 60)} s</span>` : '';
    if (a[0][0]?.liquid) return `<span class="chips">${a[0].map(s => lstack(s, true)).join('')}</span>`;
    let extra = '';
    if (stat === 'booster' && typeof a[3] === 'number' && typeof a[4] === 'string') extra = ` <span class="muted">${esc(a[4].replace('{0}', fmt(a[3])))}</span>`;
    return stacks(a[0]) + period + extra;
  }
  if (a[0]?.$ref === 'liquid' && typeof a[1] === 'number') return chip(get('liquid', a[0].name), { amount: fmt(a[1]) + (a[2] ? '/s' : '') });
  if (stat === 'ammo' && Array.isArray(a[0])) return ammoTable(e, a[0]);
  if (stat === 'weapons' && Array.isArray(a[0])) return weaponsTable(a[0]);
  if (stat === 'abilities' && Array.isArray(a[0])) return abilityList(a[0]);
  if (stat === 'immunities' && Array.isArray(a[0])) return `<span class="chips">${a[0].map(r => chip(refOf(r))).join('')}</span>`;
  if (a[0] === null && Array.isArray(a[1]) && a[1][0]?.key) { // filtered item lists: input (generators), drill tiers
    return `<span class="chips">${a[1].map(kv => chip(refOf(kv.key))).join('')}</span>`;
  }
  if (stat === 'drillTier' || stat === 'mineTier') {
    const items = [...(rel.entries())].filter(([, v]) => v.minedBy?.has(e)).map(([k]) => byRef.get(k));
    return `<span class="chips">${items.map(i => chip(i)).join('')}</span>`;
  }
  if (typeof a[0] === 'boolean' && a[1]?.$class === 'Attribute') {
    // StatValues.blocks captures the scale for a uniform footprint, including size².
    const [floorsOnly, { name: attr }, floating, scale] = a;
    const value = b => b.fields.attributes?.[attr];
    // SolidPump.canPlaceOn requires positive yield across the footprint.
    const pump = e.classChain.includes('SolidPump');
    const tiles = C.block.filter(b => value(b) && (!pump || e.fields.baseEfficiency + value(b) > 0)
      && (!floorsOnly || b.classChain.includes('Floor'))
      && (floating || !(b.fields.drownTime > 0))).sort((x, y) => value(y) - value(x));
    const label = `${esc(humanize(attr))} tiles`;
    if (!tiles.length) return label;
    const affinity = stat === 'affinities';
    const note = affinity ? ` (full ${e.fields.size}×${e.fields.size} footprint)` : '';
    const chips = tiles.map(tile => {
      const boost = Math.min(e.fields.maxBoost ?? Infinity, value(tile) * scale);
      return chip(tile, { amount: `${affinity && boost > 0 ? '+' : ''}${fmt(boost * 100)}%` });
    });
    return `${label}${note}: <span class="chips tile-chips">${chips.join('')}</span>`;
  }
  if (stat === 'output' && a[0]?.$ref === 'block' && e.fields.results) {
    const total = e.fields.results.reduce((t, s) => t + s.amount, 0);
    return `<span class="chips">${e.fields.results.map(s => chip(get('item', s.item), { amount: fmt(100 * s.amount / total, 1) + '%' })).join('')}</span>`;
  }
  if (stat === 'output' && a[0]?.$ref === 'block' && e.fields.plans) return `<span class="chips">${e.fields.plans.map(p => chip(refOf(p.unit))).join('')}</span>`;
  // generic fallback
  const simple = a.filter(x => x !== null && x !== false && x !== true && !(x?.$ref === e.type && x?.name === e.name));
  if (simple.every(x => typeof x === 'number' || typeof x === 'string' || x?.$ref)) {
    return simple.map(x => x?.$ref ? chip(refOf(x)) : typeof x === 'number' ? fmt(x) : markup(x)).join(' ');
  }
  return '';
}
function statsBlock(e) {
  const cats = new Map();
  for (const s of e.stats) {
    if (['buildCost'].includes(s.stat)) continue;
    let html = s.stat === 'booster' ? boosterFallback(e) : '';
    if (!html) html = s.values.map(v => renderStatValue(e, s.stat, v)).filter(Boolean).join(' ');
    if (!html) continue;
    if (!cats.has(s.catLabel)) cats.set(s.catLabel, []);
    cats.get(s.catLabel).push(`<tr><th>${esc(s.label)}</th><td>${html}</td></tr>`);
  }
  return [...cats].map(([cat, rows]) => `<h3>${esc(cat)}</h3><table class="stats"><tbody>${rows.join('')}</tbody></table>`).join('');
}
function boosterFallback(e) {
  const opt = (e.fields.consumers ?? []).filter(c => c.optional || c.booster);
  const out = [];
  for (const c of opt) {
    if (c.liquid) out.push(chip(refOf(c.liquid), { amount: fmt(c.amount * 60) + '/s' }));
    else if (c.$class === 'ConsumeCoolant' || c.$class === 'ConsumeLiquidFilter') {
      const liqs = C.liquid.filter(l => !l.hidden && (c.$class !== 'ConsumeCoolant' || (l.fields.temperature <= (c.maxTemp ?? 0.5) && l.fields.flammability < (c.maxFlammability ?? 0.1) && !l.fields.gas)) && l.fields.coolant !== false);
      out.push(`<span class="chips">${liqs.map(l => chip(l, { noLabel: true })).join('')}</span> <span class="muted">${fmt(c.amount * 60)}/s coolant</span>`);
    }
  }
  return out.join(' ');
}

// ---------- layout ----------
const NAV = [
  ['/item/', 'Items'], ['/liquid/', 'Liquids'], ['/block/', 'Blocks'], ['/unit/', 'Units'], ['/status/', 'Status'],
  ['/planet/', 'Planets'], ['/tech/', 'Tech Trees'], ['/logic/', 'Logic'], ['/calc/', 'Calculator'], ['/blueprints/', 'Blueprints'], ['/map-library/', 'Maps'], ['/guides/', 'Guides'],
];
function page({ title, body, crumbs = [], desc = '' }) {
  return `<!doctype html><html lang="en"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">
<title>${esc(title)} · Mindustry Wiki</title><meta name="description" content="${esc(desc)}">
<link rel="icon" href="/icons/block/core-shard.png"><link rel="stylesheet" href="${asset('base.css')}"><link rel="stylesheet" href="${asset('style.css')}"></head>
<body><header class="top"><a class="brand" href="/"><img src="/icons/block/core-shard.png" alt="">Mindustry&nbsp;Wiki</a>
<nav>${NAV.map(([h, l]) => `<a href="${h}">${l}</a>`).join('')}<a class="wikis" href="${WIKIS_NAV[0]}">${WIKIS_NAV[1]}</a></nav>
<div class="search"><input id="q" type="search" placeholder="Search…  ( / )" autocomplete="off"><div id="results"></div></div></header>
<main>${crumbs.length ? `<div class="crumbs">${crumbs.map(([h, l]) => h ? `<a href="${h}">${esc(l)}</a>` : `<span>${esc(l)}</span>`).join(' › ')}</div>` : ''}${body}</main>
<footer>Generated from Mindustry <b>${esc(VERSION)}</b> game data · guides from <a href="https://github.com/MindustryGame/wiki">MindustryGame/wiki</a> · ${wikisFooterLink()} · built ${new Date().toISOString().slice(0, 10)}</footer>
<script src="${asset('app.js')}" defer></script></body></html>`;
}
function write(rel, html) {
  const p = path.join(OUT, rel);
  fs.mkdirSync(path.dirname(p), { recursive: true });
  fs.writeFileSync(p, html);
}
const planetBadges = e => planetsOf(e).map(p => `<span class="badge p-${p}">${esc(get('planet', p)?.localizedName ?? p)}</span>`).join('');

// ---------- content pages ----------
const relSection = (e, key, title, render = x => chip(x)) => {
  const s = rel.get(`${e.type}:${e.name}`)?.[key];
  if (!s?.size) return '';
  const list = [...s].filter(Boolean).sort((a, b) => a.id - b.id);
  return `<section><h3>${title}</h3><div class="chips">${list.map(render).join('')}</div></section>`;
};
// Where something becomes available in the campaign. A research node is reachable once its
// parent, every "research X" objective, every sector objective and every material it needs
// are done, so the gating sector is the latest-in-campaign sector among all of those.
const sectorDepth = new Map();
{
  const sdepth = n => { let d = 0; for (let p = n.parent; p; ) { const pn = tech.get(`${p.$ref}:${p.name}`); if (p.$ref === 'sector') d++; p = pn?.parent; } return d; };
  for (const n of data.tech) if (n.content.$ref === 'sector') sectorDepth.set(n.content.name, sdepth(n) + n.objectives.filter(o => o.class === 'SectorComplete').length * 0.01);
}
// A gate is null (from the start), { sector, how } or false (no known way yet).
// Clearing a sector comes just after landing on it.
const gateRank = g => g ? (sectorDepth.get(g.sector) ?? 0) + (g.how === 'clear' ? 0.001 : 0) : 0;
const latest = parts => { let g = null; for (const p of parts) { if (p === false) return false; if (gateRank(p) > gateRank(g)) g = p; } return g; };
const earliest = opts => { let g = false; for (const o of opts) if (o !== false && (g === false || gateRank(o) < gateRank(g))) g = o; return g; };
// Only fixed inputs count; filtered ones (any flammable item, ...) and boosters don't.
// A single ConsumeLiquid stores its liquid as a ref under `liquid`, which walkRefs skips.
const fixedInputs = b => (b.fields.consumers ?? []).filter(c => !c.optional && !c.booster && /^Consume(Items|Liquids?)$/.test(c.$class)).flatMap(c => { const rs = c.liquid?.$ref ? [get('liquid', c.liquid.name)] : []; walkRefs(c, x => x && (x.type === 'item' || x.type === 'liquid') && rs.push(x)); return rs.filter(Boolean); });
// Where something becomes available, counting materials: a node also needs every item its
// research costs, and a block every item it costs to build. An item or liquid is available
// from its earliest source (a researched producer, drill, pump or mining unit, or the core
// unit mining by hand, plus its inputs and an ore or liquid tile to work). Sector depths only compare within a planet, so availability is per planet.
// Cycles (copper → drill → copper) make this a least fixed point, so we start with nothing
// reachable and relax until nothing changes.
let gates = null;
function solveGates() {
  const node = new Map(), have = new Map();
  // Shared content (silicon, graphite, ...) has a node in each planet's tree; references resolve
  // within the referring node's planet first.
  const planetOf = n => n.content.$ref === 'sector' ? get('sector', n.content.name)?.fields.planet?.name ?? ''
    : n.root || data.tech.find(c => c.parent?.$ref === n.content.$ref && c.parent.name === n.content.name && c.root)?.root || '';
  const nodes = new Map(), nodePlanet = new Map();
  for (const n of data.tech) { const P = planetOf(n), k = `${P}|${n.content.$ref}:${n.content.name}`; nodes.set(k, n); nodePlanet.set(k, P); }
  const byContent = new Map();
  for (const k of nodes.keys()) { const c = k.slice(k.indexOf('|') + 1); if (!byContent.has(c)) byContent.set(c, k); }
  const nodeKey = (P, ref, name) => nodes.has(`${P}|${ref}:${name}`) ? `${P}|${ref}:${name}` : byContent.get(`${ref}:${name}`);
  // null is a real answer (from the start), so a missing entry must not read as null
  const got = (m, k) => m.has(k) ? m.get(k) : false;
  const N = (P, ref, name) => { const k = nodeKey(P, ref, name); return k ? got(node, k) : null; };
  const H = (r, P) => r ? got(have, `${P}|${r.type}:${r.name}`) : false;
  // A source only counts once its own planet's tree researches it; hidden blocks never do.
  const S = (P, ref, name) => got(node, `${P}|${ref}:${name}`);
  // The earliest landing on planet P with resource r on the map (floor ores, wall ores or
  // liquids), counting what that sector itself needs. Landing on a first sector is the start.
  const resourceGate = (r, field, P) => earliest([...sectorDepth.keys()].filter(name => {
    const sc = scanByPreset.get(name);
    return sc?.planet === P && sc[field]?.[r.name] > 0;
  }).map(name => latest([S(P, 'sector', name), sectorDepth.get(name) > 0 ? { sector: name, how: 'land on' } : null])));
  // Each core's unit mines by hand: floor or wall ores up to its tier (mineItems only steers the
  // mining AI). That is how Erekir gets the beryllium its first bore costs.
  const coreUnits = C.block.filter(b => b.classChain.includes('CoreBlock') && b.fields.unitType).map(b => ({ core: b, unit: refOf(b.fields.unitType) })).filter(c => c.unit);
  const nodeStep = (key, n, soft) => {
    if (!n.parent) return null; // tree roots (the starting cores) are researched from the start
    const P = nodePlanet.get(key), parts = [], mat = [];
    const e = get(n.content.$ref, n.content.name);
    // The game unlocks an item once it reaches a core or a block makes it, and a liquid once a
    // block outputs it, whatever its tree parent, so these are reached by getting them.
    if (e?.type === 'item' || e?.type === 'liquid') { const h = H(e, P); if (h !== false || !soft) return h; }
    const pg = N(P, n.parent.$ref, n.parent.name); parts.push(pg && pg.sector === n.content.name ? null : pg);
    for (const o of n.objectives ?? []) {
      if (!o.content) continue;
      if (o.class === 'SectorComplete') parts.push({ sector: o.content.name, how: 'clear' });
      else if (o.class === 'OnSector') parts.push({ sector: o.content.name, how: 'land on' });
      else if (o.class === 'Research') parts.push(N(P, o.content.$ref, o.content.name));
      else if (o.class === 'Produce' && (o.content.$ref === 'item' || o.content.$ref === 'liquid')) mat.push(H(get(o.content.$ref, o.content.name), P));
    }
    for (const s of n.requirements ?? []) mat.push(H(get('item', s.item), P));
    if (e?.type === 'block') for (const s of e.fields.requirements ?? []) mat.push(H(get('item', s.item), P));
    // soft: without a known source for a material, fall back to the research order alone
    return latest(soft ? [...parts, ...mat].filter(p => p !== false) : [...parts, ...mat]);
  };
  const haveStep = (r, P) => {
    const R0 = rel.get(`${r.type}:${r.name}`) ?? {};
    const ins = b => fixedInputs(b).filter(x => x !== r).map(x => H(x, P));
    const opts = [];
    for (const b of R0.producedBy ?? []) opts.push(latest([S(P, 'block', b.name), ...ins(b)]));
    for (const m of R0.minedBy ?? []) opts.push(latest([S(P, m.type, m.name), ...(m.type === 'block' ? ins(m) : []), resourceGate(r, 'ores', P)]));
    if (r.type === 'item') for (const { core, unit } of coreUnits) if (r.fields.hardness <= (unit.fields.mineTier ?? -1)) {
      if (unit.fields.mineFloor) opts.push(latest([S(P, 'block', core.name), resourceGate(r, 'ores', P)]));
      if (unit.fields.mineWalls) opts.push(latest([S(P, 'block', core.name), resourceGate(r, 'wallOres', P)]));
    }
    if (r.type === 'item' && wallOreItems.has(r.name)) for (const b of C.block) if (b.classChain.includes('BeamDrill') && r.fields.hardness <= (b.fields.tier ?? -1)) opts.push(latest([S(P, 'block', b.name), ...ins(b), resourceGate(r, 'wallOres', P)]));
    if (r.type === 'liquid') for (const b of C.block) if (b.fields.$class === 'Pump') opts.push(latest([S(P, 'block', b.name), ...ins(b), resourceGate(r, 'liquids', P)]));
    return earliest(opts);
  };
  const planets = [...new Set(nodePlanet.values())].filter(Boolean);
  const same = (a, b) => a === b || (a && b && a.sector === b.sector && a.how === b.how);
  for (let changed = true; changed; ) {
    changed = false;
    for (const [key, n] of nodes) { const g = nodeStep(key, n); if (!same(g, got(node, key))) node.set(key, g), changed = true; }
    for (const P of planets) for (const r of [...C.item, ...C.liquid]) { const k = `${P}|${r.type}:${r.name}`, g = haveStep(r, P); if (!same(g, got(have, k))) have.set(k, g), changed = true; }
  }
  // nodes no source can reach keep the gate their research order alone gives
  const soft = [...nodes.keys()].filter(key => got(node, key) === false);
  for (let changed = true; changed; ) {
    changed = false;
    for (const key of soft) { const g = nodeStep(key, nodes.get(key), true); if (!same(g, node.get(key))) node.set(key, g), changed = true; }
  }
  return node;
}
// [{ planet, gate }] for each planet tree content e appears in, in planet order
function planetGates(e) {
  gates ??= solveGates();
  const key = `${e.type}:${e.name}`;
  return [...gates.entries()].filter(([k]) => k.slice(k.indexOf('|') + 1) === key).map(([k, gate]) => ({ planet: k.slice(0, k.indexOf('|')), gate }))
    .sort((a, b) => planetRank(a.planet) - planetRank(b.planet));
}
function unlockInfo(e) {
  const key = `${e.type}:${e.name}`;
  if (!tech.has(key)) return null;
  const produce = (tech.get(key).objectives ?? []).some(o => o.class === 'Produce');
  const per = planetGates(e);
  // one line when every planet agrees
  const list = per.every(p => p.gate?.sector === per[0].gate?.sector && p.gate?.how === per[0].gate?.how) ? per.slice(0, 1).map(p => ({ ...p, planet: null })) : per;
  return { produce, planets: list.map(p => ({ planet: p.planet, gates: p.gate ? [{ class: p.gate.how === 'land on' ? 'OnSector' : 'SectorComplete', content: { $ref: 'sector', name: p.gate.sector } }] : [] })) };
}
const unlockText = (u, short = false) => {
  if (!u) return '';
  const prod = u.produce ? (short ? ' <span class="muted">+ produce it</span>' : ', once you have produced some (find or make it first)') : '';
  const one = ({ planet, gates: gs }) => {
    const label = planet ? `${esc(get('planet', planet)?.localizedName ?? planet)}: ` : '';
    if (!gs.length) return label + (short ? '<span class="muted">from the start</span>' : planet ? 'from the start' : 'Available from the start of the campaign');
    const g = gs.map(o => `${o.class === 'OnSector' ? 'land on' : 'clear'} ${chip(refOf(o.content))}`).join(short ? ' ' : ' and ');
    return label + (short ? g : planet ? `after you ${g}` : `After you ${g}`);
  };
  return u.planets.map(one).join(short ? '<br>' : '; ') + prod;
};
function techSection(e) {
  const n = tech.get(`${e.type}:${e.name}`);
  const kids = techChildren.get(`${e.type}:${e.name}`) ?? [];
  if (!n && !kids.length) return '';
  let h = '<section><h2>Research</h2><table class="stats"><tbody>';
  const u = unlockInfo(e);
  if (u) h += `<tr><th>Where it unlocks</th><td>${unlockText(u)}</td></tr>`;
  if (n?.parent) h += `<tr><th>Requires</th><td>${chip(refOf(n.parent))}</td></tr>`;
  if (n?.requirements?.length) h += `<tr><th>Research cost</th><td>${stacks(n.requirements)}</td></tr>`;
  const objs = (n?.objectives ?? []).filter(o => o.class !== 'Research');
  const objHtml = o => { const c = refOf(o.content); return c ? `${esc(humanize(o.class))} ${chip(c)}` : esc(plain(o.text).replace(/\?\?\?/g, '').trim() || humanize(o.class)); };
  if (objs.length) h += `<tr><th>Objectives</th><td>${objs.map(objHtml).join('<br>')}</td></tr>`;
  if (kids.length) h += `<tr><th>Unlocks</th><td><div class="chips">${kids.map(k => chip(refOf(k.content))).join('')}</div></td></tr>`;
  return h + '</tbody></table></section>';
}
const RAW_SKIP = new Set(['$class', 'localizedName', 'description', 'details', 'name', 'id']);
function rawFields(e) {
  const rows = Object.entries(e.fields).filter(([k, v]) => !RAW_SKIP.has(k) && (typeof v !== 'object' || v === null || v.$ref)).map(([k, v]) =>
    `<tr><th>${esc(k)}</th><td>${v?.$ref ? chip(refOf(v)) || esc(v.name) : typeof v === 'number' ? fmt(v, 4) : esc(String(v))}</td></tr>`);
  return `<details class="raw"><summary>All properties (${rows.length})</summary><table class="stats mono"><tbody>${rows.join('')}</tbody></table></details>`;
}
function contentPage(e) {
  const f = e.fields;
  const sizeClass = e.type === 'block' ? `s${Math.min(f.size ?? 1, 6)}` : '';
  let body = `<article class="content"><div class="hero"><div class="bigicon ${sizeClass}">${e.hasIcon ? `<img src="/icons/${e.type}/${e.name}.png" alt="">` : ''}</div>
<div><h1>${esc(e.localizedName)}</h1><div class="meta"><code>${esc(e.name)}</code> · ${TYPE_LABEL[e.type]}${e.type === 'block' ? ` · ${esc(BLOCK_CATS.find(c => c[0] === e.kind)?.[1] ?? e.kind)}` : ''} · <span class="muted">${esc(e.class)} #${e.id}</span> ${planetBadges(e)}${e.hidden ? '<span class="badge">hidden</span>' : ''}</div>
${unlockInfo(e) ? `<div class="unlock">🔓 ${unlockText(unlockInfo(e))}</div>` : ''}${e.description ? `<p class="desc">${markup(e.description)}</p>` : ''}${e.details ? `<p class="details">${markup(e.details)}</p>` : ''}</div></div>`;
  const pl = planetsOf(e)[0];
  const pq = pl ? `&p=${pl}` : '';
  if (['item', 'liquid', 'unit'].includes(e.type) && !e.hidden && allRecipes().some(r => r.outputs[e.name] > 0))
    body += `<p><a class="btn" href="${calcUrl([[e.name, 1]], (e.type === 'unit' ? '&u=min' : '') + pq)}">⚙ Calculate a ${esc(e.localizedName)} production chain →</a></p>`;
  if (f.requirements?.length) {
    const total = f.requirements.reduce((t, s) => t + s.amount, 0);
    body += `<section><h2>Build cost</h2>${stacks(f.requirements)} <span class="muted">(${total} items)</span>
<p class="calclinks"><a href="${calcUrl(f.requirements.map(st => [st.item, st.amount]), '&u=min' + pq)}">⚙ Calculate the materials for one ${esc(e.localizedName)} per minute</a></p></section>`;
  }
  if (e.type === 'block') {
    // one link per thing this building makes, set to exactly one building's output
    const mine = allRecipes().filter(r => r.block === e.name);
    const links = [];
    for (const r of mine) for (const [res, rate] of Object.entries(r.outputs)) {
      if (res === 'heat') continue;
      const re = res === 'power' ? null : get(res.startsWith('blk:') ? 'block' : get('item', res) ? 'item' : get('liquid', res) ? 'liquid' : 'unit', res.replace(/^blk:/, ''));
      const per = !!(re && (re.type === 'unit' || res.startsWith('blk:')));
      const label = res === 'power' ? `⚡ Power${r.fuel ? ` (${esc(get('item', r.fuel)?.localizedName ?? r.fuel)})` : ''}` : re ? `${re.hasIcon ? `<img src="/icons/${re.type}/${re.name}.png" alt="">` : ''}${esc(re.localizedName)}` : esc(res);
      links.push(`<a class="calcchip" href="${calcUrl([[res, per ? rate * 60 : rate]], `${per ? '&u=min' : ''}&use.${encodeURIComponent(res)}=${encodeURIComponent(r.key)}${pq}`)}" title="Chain for one ${esc(e.localizedName)} running flat out">${label}</a>`);
    }
    if (links.length) body += `<section><h2>Calculate</h2><p class="muted">Open the calculator with one ${esc(e.localizedName)} running at full speed:</p><div class="chips">${links.join('')}</div></section>`;
  }
  // structured extras
  if (f.plans?.length) body += `<section><h2>Unit plans</h2><table class="data"><thead><tr><th>Unit</th><th>Cost</th><th>Time</th></tr></thead><tbody>${f.plans.map(p => `<tr><td>${chip(refOf(p.unit))}</td><td>${stacks(p.requirements)}</td><td>${fmt(p.time / 60)} s</td></tr>`).join('')}</tbody></table></section>`;
  if (f.upgrades?.length) body += `<section><h2>Upgrades</h2><table class="data"><thead><tr><th>From</th><th></th><th>To</th></tr></thead><tbody>${f.upgrades.map(([a, b]) => `<tr><td>${chip(refOf(a))}</td><td>→</td><td>${chip(refOf(b))}</td></tr>`).join('')}</tbody></table>${f.constructTime ? `<p class="muted">Upgrade time: ${fmt(f.constructTime / 60)} s</p>` : ''}</section>`;
  const statsHtml = statsBlock(e);
  if (statsHtml) body += `<section class="statwrap"><h2>Stats</h2>${statsHtml}</section>`;
  const relHtml = [
    relSection(e, 'producedBy', 'Produced by'), relSection(e, 'minedBy', 'Mined by'), relSection(e, 'foundIn', 'Found in / on'),
    relSection(e, 'consumedBy', 'Consumed by'), relSection(e, 'boosts', 'Optional boost for'), relSection(e, 'ammoFor', 'Ammo for'),
    relSection(e, 'buildMaterialFor', 'Used to build'),
    relSection(e, 'builtIn', 'Built in'), relSection(e, 'upgradedFrom', 'Upgraded from'), relSection(e, 'upgradesTo', 'Upgrades to'),
    relSection(e, 'appliedBy', 'Applied by'), relSection(e, 'immune', 'Units immune'),
  ].join('');
  if (relHtml) body += `<section class="relations"><h2>Relations</h2>${relHtml}</section>`;
  if (e.type === 'status') {
    const opp = (f.opposites ?? []).map(r => chip(refOf(r))).join('');
    const aff = (f.affinities ?? []).map(r => chip(refOf(r))).join('');
    if (opp || aff) body += `<section><h2>Interactions</h2>${aff ? `<p>Reacts with: ${aff}</p>` : ''}${opp ? `<p>Cancels: ${opp}</p>` : ''}</section>`;
  }
  if (e.type === 'planet') {
    const tree = sectorTree(e.name);
    const inTree = new Set(data.tech.filter(n => n.content.$ref === 'sector').map(n => n.content.name));
    const rest = C.sector.filter(s => s.fields.planet?.name === e.name && !inTree.has(s.name));
    if (globeData(e.name)) body += `<section id="globe"><h2>Globe</h2>${globeFigure(e.name)}</section>`;
    if (tree) body += `<section><h2>Sector progression</h2>${tree}</section>`;
    if (rest.length) body += `<section><h2>${tree ? 'Other sectors' : 'Sectors'}</h2><div class="chips">${rest.map(s => chip(s)).join('')}</div></section>`;
  }
  if (e.type === 'sector' && f.planet) body += `<section><h2>Planet</h2>${chip(refOf(f.planet))}${globeLink(scanByPreset.get(e.name))}</section>`;
  if (e.type === 'sector' && scanByPreset.has(e.name)) body += sectorExtras(scanByPreset.get(e.name));
  if (e.type === 'item' || e.type === 'liquid') body += findHtml(e);
  body += techSection(e);
  body += `<section>${rawFields(e)}</section></article>`;
  const crumbs = [['/', 'Home'], [`/${e.type}/`, TYPE_LABEL[e.type] + 's']];
  if (e.type === 'block') crumbs.push([`/block/#${e.kind}`, BLOCK_CATS.find(c => c[0] === e.kind)?.[1] ?? e.kind]);
  crumbs.push([null, e.localizedName]);
  write(`${e.type}/${e.name}/index.html`, page({ title: e.localizedName, body, crumbs, desc: plain(e.description) }));
}

// ---------- sector progression tree ----------
// Sectors hang off the tech tree; each sector's parent is its nearest sector ancestor.
function sectorParent(n) {
  for (let p = n.parent; p; ) {
    if (p.$ref === 'sector') return p.name;
    const pn = tech.get(`${p.$ref}:${p.name}`);
    p = pn?.parent;
  }
  return null;
}
// Lays the sectors out as a top-down graph (like the in-game tech tree): cards on
// depth rows, elbow connectors to children, and dashed links for extra "also clear" prerequisites.
function sectorTree(planet) {
  const nodes = data.tech.filter(n => n.content.$ref === 'sector' && get('sector', n.content.name)?.fields.planet?.name === planet);
  if (!nodes.length) return '';
  // Layout parent: if a sector also needs a sector that itself sits below its tech-tree
  // parent (e.g. Intersect needs Lake, both under Aegis), stack it under that one instead,
  // so the chain reads top to bottom rather than needing a sideways link.
  const byName = new Map(nodes.map(n => [n.content.name, n]));
  const techDepth = x => { let d = 0; for (let p = sectorParent(byName.get(x)); p && byName.has(p); p = sectorParent(byName.get(p))) d++; return d; };
  const under = (x, anc) => { for (let p = x; p && byName.has(p); p = sectorParent(byName.get(p))) if (p === anc) return true; return false; };
  const secReqs = n => n.objectives.filter(o => o.class === 'SectorComplete' && o.content && byName.has(o.content.name)).map(o => o.content.name);
  const lp = new Map();
  for (const n of nodes) {
    const tp = sectorParent(n);
    const deeper = tp ? secReqs(n).filter(o => o !== tp && under(o, tp)) : [];
    lp.set(n.content.name, deeper.length ? deeper.sort((a, b) => techDepth(b) - techDepth(a))[0] : tp);
  }
  const kids = new Map();
  for (const n of nodes) { const p = lp.get(n.content.name); if (!kids.has(p)) kids.set(p, []); kids.get(p).push(n); }
  // Grid layout: every card sits on a column slot, so the gutters between columns and
  // rows stay empty and the extra-prerequisite links can be routed through them.
  const W = 164, H = 98, GX = 36, GY = 56, PAD = GX;
  // Extra prerequisites, minus any already implied by another requirement (transitive reduction).
  const reqs = new Map(nodes.map(n => { const p = lp.get(n.content.name), tp = sectorParent(n); return [n.content.name, { parent: p, also: [...new Set([tp, ...secReqs(n)])].filter(o => o && o !== p) }]; }));
  const ancestors = (x, acc = new Set()) => { const r = reqs.get(x); if (!r) return acc; for (const y of [r.parent, ...r.also]) if (y && !acc.has(y)) { acc.add(y); ancestors(y, acc); } return acc; };
  const drawn = new Map();
  for (const [name, r] of reqs) {
    const all = [r.parent, ...r.also].filter(Boolean);
    drawn.set(name, r.also.filter(o => reqs.has(o) && !all.some(x => x !== o && (x === o || ancestors(x).has(o)))));
  }
  const edges = [...drawn].flatMap(([t, os]) => os.map(o => [o, t]));
  const pos = new Map();
  let slot = 0, maxDepth = 0;
  const place = (n, depth) => {
    maxDepth = Math.max(maxDepth, depth);
    const ch = kids.get(n.content.name) ?? [];
    ch.forEach(c => place(c, depth + 1));
    const col = ch.length ? pos.get(ch[Math.floor((ch.length - 1) / 2)].content.name).col : slot++;
    pos.set(n.content.name, { col, depth, x: PAD + col * (W + GX), y: PAD / 2 + depth * (H + GY), n });
  };
  const layout = () => { pos.clear(); slot = 0; maxDepth = 0; (kids.get(null) ?? []).forEach(r => place(r, 0)); };
  // Reorder siblings so the extra-prerequisite links stay short.
  const cost = () => edges.reduce((t, [o, tg]) => t + Math.abs(pos.get(o).col - pos.get(tg).col) + 0.3 * Math.abs(pos.get(o).depth - pos.get(tg).depth), 0);
  const perms = a => a.length <= 1 ? [a] : a.flatMap((x, i) => perms([...a.slice(0, i), ...a.slice(i + 1)]).map(p => [x, ...p]));
  layout();
  for (let pass = 0; pass < 3; pass++) for (const [k, ch] of kids) {
    if (ch.length < 2 || ch.length > 5) continue;
    let best = ch.slice(), bestCost = Infinity;
    for (const p of perms(ch.slice())) { kids.set(k, p); layout(); const c = cost(); if (c < bestCost - 1e-9) { bestCost = c; best = p; } }
    kids.set(k, best); layout();
  }
  const width = slot * (W + GX) - GX + PAD * 2, height = (maxDepth + 1) * (H + GY) - GY + PAD;
  const lines = [], dashed = [], cards = [];
  // rounded orthogonal polyline
  const route = pts => {
    let d = `M${pts[0][0]} ${pts[0][1]}`;
    for (let i = 1; i < pts.length - 1; i++) {
      const [px, py] = pts[i - 1], [x, y] = pts[i], [nx, ny] = pts[i + 1];
      const r = Math.min(7, Math.hypot(x - px, y - py) / 2, Math.hypot(nx - x, ny - y) / 2);
      const ax = x - Math.sign(x - px) * r, ay = y - Math.sign(y - py) * r, bx = x + Math.sign(nx - x) * r, by = y + Math.sign(ny - y) * r;
      d += `L${ax} ${ay}Q${x} ${y} ${bx} ${by}`;
    }
    const [lx, ly] = pts.at(-1);
    return d + `L${lx} ${ly}`;
  };
  const counter = () => { const m = new Map(); return k => { const v = m.get(k) ?? 0; m.set(k, v + 1); return v; }; };
  const portLane = counter(), rowLane = counter(), colLane = counter();
  const ROW_OFFS = [10, 16, 22, 34, 40, 46]; // tree elbows run at GY/2 = 28
  for (const [name, { x, y, n }] of pos) {
    const parent = sectorParent(n);
    const cx = x + W / 2, top = y;
    for (const c of kids.get(name) ?? []) {
      const cp = pos.get(c.content.name), ccx = cp.x + W / 2;
      lines.push(`<path d="${route([[cx, top + H], [cx, top + H + GY / 2], [ccx, top + H + GY / 2], [ccx, cp.y]])}"/>`);
    }
  }
  for (const [name, t] of pos) {
    t.also = reqs.get(name).also.filter(o => pos.has(o));
    for (const o of drawn.get(name)) {
      const q = pos.get(o);
      // Leave the prerequisite from the side facing the target and enter the target's
      // facing side, so links never use the top/bottom edges the tree lines use.
      const right = q.col <= t.col;            // link travels rightwards (or straight down)
      const exitG = right ? q.col + 1 : q.col; // gutter index g = gap left of column g
      const entryG = q.col === t.col ? q.col + 1 : right ? t.col : t.col + 1;
      const gutterX = (g, lane) => PAD + g * (W + GX) - GX / 2 + (lane % 2 ? 1 : -1) * 5 * Math.ceil((lane % 5) / 2);
      const port = (card, side) => card.y + H / 2 + [0, -14, 14, -28, 28][portLane(`${card.n.content.name}:${side}`) % 5];
      const qx = right ? q.x + W : q.x, sy = port(q, right ? 'R' : 'L');
      const tx = entryG === t.col ? t.x : t.x + W, ty = port(t, entryG === t.col ? 'L' : 'R');
      let pts;
      const lo = Math.min(q.col, t.col), hi = Math.max(q.col, t.col);
      const clearRow = q.depth === t.depth && ![...pos.values()].some(c => c.depth === t.depth && c.col > lo && c.col < hi);
      if (clearRow) {
        const yy = t.y + H / 2;
        pts = [[qx, yy], [tx, yy]];
      } else if (exitG === entryG) {
        const gx = gutterX(exitG, colLane(exitG));
        pts = sy === ty ? [[qx, sy], [tx, ty]] : [[qx, sy], [gx, sy], [gx, ty], [tx, ty]];
      } else {
        // travel sideways in the row gap just above the target (below it when on the same row)
        const gapTop = q.depth === t.depth ? t.y + H : t.y - GY;
        const hy = gapTop + ROW_OFFS[rowLane(gapTop) % ROW_OFFS.length];
        const g1 = gutterX(exitG, colLane(exitG)), g2 = gutterX(entryG, colLane(entryG));
        pts = [[qx, sy], [g1, sy], [g1, hy], [g2, hy], [g2, ty], [tx, ty]];
      }
      dashed.push(`<path data-from="${esc(o)}" data-to="${esc(name)}" marker-end="url(#arr)" d="${route(pts)}"/>`);
    }
  }
  for (const [name, { x, y, n, also }] of pos) {
    const e = get('sector', name), f = e.fields, parent = lp.get(name);
    const shown = drawn.get(name) ?? [];
    const top = y;
    const mode = f.captureWave > 0 ? `${f.captureWave} waves` : 'attack';
    const diff = typeof f.difficulty === 'number' ? `<span class="diff" title="difficulty ${fmt(f.difficulty, 1)}">${'◆'.repeat(Math.max(1, Math.round(f.difficulty / 2)))}</span>` : '';
    const research = n.objectives.filter(o => o.class === 'Research' && o.content).map(o => refOf(o.content)).filter(Boolean);
    const icons = research.slice(0, 6).map(r => `<a href="${url(r)}" title="Research ${esc(r.localizedName)}"><img src="/icons/${r.type}/${r.name}.png" alt="" loading="lazy"></a>`).join('') + (research.length > 6 ? `<span class="more">+${research.length - 6}</span>` : '');
    const alsoTxt = shown.length ? `<div class="also" title="Also requires clearing">+ ${shown.map(o => esc(get('sector', o).localizedName)).join(', ')}</div>` : '';
    cards.push(`<div class="scard" data-name="${esc(name)}" data-req="${esc([parent, ...also].filter(Boolean).join(' '))}" style="left:${x}px;top:${top}px;width:${W}px;height:${H}px">
<a class="shead" href="${url(e)}">${e.hasIcon ? `<img src="/icons/sector/${e.name}.png" alt="">` : ''}<span><b>${esc(e.localizedName)}</b><small>${mode} ${diff}</small></span></a>
${icons ? `<div class="sres">${icons}</div>` : ''}${alsoTxt}</div>`);
  }
  return `<div class="stree-wrap"><div class="stree" style="width:${width}px;height:${height}px">
<svg width="${width}" height="${height}"><defs><marker id="arr" viewBox="0 0 8 8" refX="7" refY="4" markerWidth="7" markerHeight="7" orient="auto"><path d="M0 0L8 4L0 8z" fill="#b8955a"/></marker></defs><g class="links">${lines.join('')}</g><g class="xlinks">${dashed.join('')}</g></svg>${cards.join('')}</div></div>
<p class="muted legend">Solid lines: unlock order. Dashed arrows: extra sectors that must also be cleared (also listed as “+” on the card; anything implied by the lines is left out). Icons: research required. ◆ = difficulty. Hover a sector to highlight everything it requires.</p>`;
}

// ---------- list pages ----------
const statNum = (e, stat) => { for (const v of statVals(e, stat)) { const a = v.args; if (isUnit(a[0]) && typeof a[1] === 'number') return a[1]; } return null; };
function sortable(cols, rows, { cls = '', rowAttrs } = {}) {
  const tdc = c => c.cls ? ` class="${c.cls}"` : '';
  return `<table class="data sortable${cls ? ' ' + cls : ''}"><thead><tr>${cols.map(c => `<th${c.num ? ' data-num' : ''}>${esc(c.label)}</th>`).join('')}</tr></thead><tbody>${rows.map(e =>
    `<tr data-planets="${planetsOf(e).join(' ')}"${rowAttrs ? rowAttrs(e) : ''}>${cols.map(c => { const v = c.get(e); return c.num ? `<td${tdc(c)} data-v="${(c.sortValue ? c.sortValue(v) : v) ?? ''}"${c.title?.(e) ? ` title="${esc(c.title(e))}"` : ''}>${c.render ? c.render(v) : v === null || v === undefined ? '—' : v === Infinity ? 'instant' : fmt(v)}</td>` : `<td${tdc(c)}>${v ?? ''}</td>`; }).join('')}</tr>`).join('')}</tbody></table>`;
}
const nameCol = { label: 'Name', get: e => chip(e) };
const planetCol = { label: 'Planet', get: e => planetBadges(e) };
const unlockCol = { label: 'Unlocks', get: e => unlockText(unlockInfo(e), true) };
const planetFilter = `<div class="filter" data-target="planet">Show: <button data-p="" class="on">All</button><button data-p="serpulo">Serpulo</button><button data-p="erekir">Erekir</button></div>`;
const grid = list => `<div class="grid">${list.map(e => `<a class="tile" data-planets="${planetsOf(e).join(' ')}" href="${url(e)}">${e.hasIcon ? `<img src="/icons/${e.type}/${e.name}.png" alt="" loading="lazy">` : ''}<span>${esc(e.localizedName)}</span></a>`).join('')}</div>`;

// Items per second a distribution block moves. Mass drivers are amortized: a full load
// (itemCapacity) fires once per reload, so that's the long-run rate between two drivers.
function throughput(e) {
  const f = e.fields;
  if (e.class === 'MassDriver' && f.reload > 0) return f.itemCapacity * 60 / f.reload;
  for (const st of ['itemsMoved', 'speed']) for (const v of statVals(e, st)) {
    if (v.args[0] === 'Instant') return Infinity;
    if (isUnit(v.args[0]) && typeof v.args[1] === 'number') return v.args[1];
  }
  if ((e.class === 'Router' || e.class === 'DuctRouter') && f.speed > 0) return 60 / f.speed;
  return null;
}
const throughputCol = { label: 'Throughput /s', num: true, get: throughput, title: e => e.class === 'MassDriver' && e.fields.reload > 0 ? `Amortized: ${e.fields.itemCapacity} items per shot, one shot every ${fmt(e.fields.reload / 60)} s` : '' };
const BLOCK_COLS = {
  distribution: [nameCol, { label: 'Size', num: true, get: e => e.fields.size }, { label: 'Health', num: true, get: e => e.fields.health }, throughputCol, { label: 'Power use /s', num: true, get: e => statNum(e, 'powerUse') }, { label: 'Build cost', get: e => stacks(e.fields.requirements, { compact: true }) }, unlockCol, planetCol],
  _: [nameCol, { label: 'Size', num: true, get: e => e.fields.size }, { label: 'Health', num: true, get: e => e.fields.health }, { label: 'Power use /s', num: true, get: e => statNum(e, 'powerUse') }, { label: 'Build cost', get: e => stacks(e.fields.requirements, { compact: true }) }, unlockCol, planetCol],
  turret: [nameCol, { label: 'Size', num: true, get: e => e.fields.size }, { label: 'Health', num: true, get: e => e.fields.health }, { label: 'Range (blocks)', num: true, get: e => statNum(e, 'shootRange') }, { label: 'Fire rate /s', num: true, cls: 'tfr', get: e => statNum(e, 'reload') }, { label: 'Air', get: e => e.fields.targetAir ? '✓' : '' }, { label: 'Ground', get: e => e.fields.targetGround ? '✓' : '' }, { label: 'Best DPS', num: true, cls: 'tbest', get: e => { const d = turretDps(e); return d.length ? Math.max(...d.map(x => x.dps)) : null; } }, {
    label: 'Dmg / item', num: true, get: turretDmgPerItem,
    sortValue: items => items[0]?.dmg,
    render: items => items.length ? `<span class="dpsammo">${items.map(({ it, dmg }) => {
      const label = esc(it.localizedName);
      const icon = it.hasIcon ? `<img src="/icons/item/${it.name}.png" alt="${label}">` : label;
      return `<span class="da" role="button" tabindex="0" data-ammo="item:${it.name}" data-dmg="${dmg}" title="${label}: ${fmt(dmg, 0)} damage per item (click to sort)">${icon}<b>${fmt(dmg, 0)}</b></span>`;
    }).join('')}</span>` : '—',
  }, { label: 'DPS by ammo', get: e => `<span class="dpsammo">${turretDps(e).sort((a, b) => b.dps - a.dps).map(x => `<span class="da" role="button" tabindex="0" data-ammo="${x.key}" data-dps="${x.dps}" data-base="${x.dps}" title="${esc(x.label)}: ${fmt(x.dps, 0)} damage/s (click to sort by ${esc(x.label)} DPS)">${x.icon ? `<img src="${x.icon}" alt="">` : '⚡'}<b>${fmt(x.dps, 0)}</b></span>`).join('')}</span>` }, { label: 'Build cost', get: e => stacks(e.fields.requirements, { compact: true }) }, unlockCol, planetCol],
  production: [nameCol, { label: 'Size', num: true, get: e => e.fields.size }, { label: 'Tier', num: true, get: e => e.fields.tier }, { label: 'Base speed /s', num: true, get: e => statNum(e, 'drillSpeed') }, { label: 'Power /s', num: true, get: e => statNum(e, 'powerUse') }, { label: 'Build cost', get: e => stacks(e.fields.requirements, { compact: true }) }, unlockCol, planetCol],
  power: [nameCol, { label: 'Size', num: true, get: e => e.fields.size }, { label: 'Generation /s', num: true, get: e => statNum(e, 'basePowerGeneration') }, { label: 'Use /s', num: true, get: e => statNum(e, 'powerUse') }, { label: 'Capacity', num: true, get: e => statNum(e, 'powerCapacity') }, { label: 'Range', num: true, get: e => statNum(e, 'powerRange') }, { label: 'Build cost', get: e => stacks(e.fields.requirements, { compact: true }) }, unlockCol, planetCol],
  defense: [nameCol, { label: 'Size', num: true, get: e => e.fields.size }, { label: 'Health', num: true, get: e => e.fields.health }, { label: 'HP / tile', num: true, get: e => e.fields.health / (e.fields.size ** 2) }, { label: 'Armor', num: true, get: e => e.fields.armor }, { label: 'Build cost', get: e => stacks(e.fields.requirements, { compact: true }) }, unlockCol, planetCol],
  crafting: [nameCol, { label: 'Size', num: true, get: e => e.fields.size }, { label: 'Input', get: e => e.stats.filter(s => s.stat === 'input').flatMap(s => s.values).map(v => renderStatValue(e, 'input', v)).join(' ') }, { label: 'Output', get: e => e.stats.filter(s => s.stat === 'output').flatMap(s => s.values).map(v => renderStatValue(e, 'output', v)).join(' ') }, { label: 'Time (s)', num: true, get: e => statNum(e, 'productionTime') }, { label: 'Power /s', num: true, get: e => statNum(e, 'powerUse') }, unlockCol, planetCol],
};
function listPages() {
  // items
  write('item/index.html', page({ title: 'Items', crumbs: [['/', 'Home'], [null, 'Items']], body: `<h1>Items</h1>${planetFilter}${sortable([nameCol, { label: 'Hardness', num: true, get: e => e.fields.hardness }, { label: 'Cost', num: true, get: e => e.fields.cost }, { label: 'Flammability', num: true, get: e => e.fields.flammability }, { label: 'Explosiveness', num: true, get: e => e.fields.explosiveness }, { label: 'Radioactivity', num: true, get: e => e.fields.radioactivity }, { label: 'Charge', num: true, get: e => e.fields.charge }, unlockCol, planetCol], C.item.filter(isListed))}` }));
  write('liquid/index.html', page({ title: 'Liquids', crumbs: [['/', 'Home'], [null, 'Liquids']], body: `<h1>Liquids</h1>${planetFilter}${sortable([nameCol, { label: 'Gas', get: e => e.fields.gas ? '✓' : '' }, { label: 'Temperature', num: true, get: e => e.fields.temperature }, { label: 'Heat capacity', num: true, get: e => e.fields.heatCapacity }, { label: 'Viscosity', num: true, get: e => e.fields.viscosity }, { label: 'Flammability', num: true, get: e => e.fields.flammability }, { label: 'Explosiveness', num: true, get: e => e.fields.explosiveness }, unlockCol, planetCol], C.liquid.filter(isListed))}` }));
  // blocks overview + per category tables
  let body = `<h1>Blocks</h1>${planetFilter}<p class="toc">${BLOCK_CATS.map(([k, l]) => `<a href="#${k}">${l}</a>`).join(' · ')}</p>`;
  const buildings = C.block.filter(b => b.kind !== 'environment' && b.kind !== 'special')
    .sort((a, b) => b.fields.buildTime - a.fields.buildTime);
  const categories = new Map(BLOCK_CATS);
  body += `<details><summary>All buildings by build time (${buildings.length})</summary>
    <p class="muted">Base times at 1× build speed, longest first. Click Build time to reverse the order.</p>
    ${sortable([nameCol, { label: 'Build time (s)', num: true, get: b => b.fields.buildTime / 60 },
      { label: 'Category', get: b => categories.get(b.kind) }, planetCol], buildings)}</details>`;
  for (const [k, l] of BLOCK_CATS) {
    const list = C.block.filter(b => b.kind === k);
    if (!list.length) continue;
    body += `<h2 id="${k}">${l} <span class="muted">(${list.length})</span></h2>`;
    if (k === 'turret') body += turretBoostBar() + sortable(BLOCK_COLS.turret, list, { cls: 'turrets', rowAttrs: e => ` data-boost="${esc(JSON.stringify(turretBoost(e)))}"` });
    else body += (k === 'environment' || k === 'special') ? grid(list) : sortable(BLOCK_COLS[k] ?? BLOCK_COLS._, list);
  }
  write('block/index.html', page({ title: 'Blocks', crumbs: [['/', 'Home'], [null, 'Blocks']], body }));
  // units by tag
  let ub = `<h1>Units</h1>${planetFilter}<p class="muted">Every unit line from its factory up through the reconstructors (and Erekir's assemblers). Click a unit for its page, or ⚙ to open its full production chain in the calculator.</p>${unitTrees()}<h2 id="compare">Compare all units</h2>`;
  const ucols = [nameCol, { label: 'Health', num: true, get: e => e.fields.health }, { label: 'Armor', num: true, get: e => e.fields.armor }, { label: 'Speed (blocks/s)', num: true, get: e => e.fields.speed * 60 / 8 }, { label: 'DPS est.', num: true, get: e => e.fields.dpsEstimate }, { label: 'Range (blocks)', num: true, get: e => e.fields.maxRange / 8 }, { label: 'Mine tier', num: true, get: e => e.fields.mineTier >= 0 ? e.fields.mineTier : null }, { label: 'Build speed', num: true, get: e => e.fields.buildSpeed > 0 ? e.fields.buildSpeed : null }, { label: 'Items', num: true, get: e => e.fields.itemCapacity }, unlockCol, planetCol];
  for (const [tag, label] of [['unit-ground', 'Ground'], ['unit-air', 'Air'], ['unit-naval', 'Naval']]) {
    const list = C.unit.filter(u => u.fields.databaseTag === tag && isListed(u));
    ub += `<h3>${label} <span class="muted">(${list.length})</span></h3>${sortable(ucols, list)}`;
  }
  const other = C.unit.filter(u => !['unit-ground', 'unit-air', 'unit-naval'].includes(u.fields.databaseTag) || !isListed(u));
  if (other.length) ub += `<h2>Other / internal</h2>${grid(other)}`;
  write('unit/index.html', page({ title: 'Units', crumbs: [['/', 'Home'], [null, 'Units']], body: ub }));
  write('status/index.html', page({ title: 'Status Effects', crumbs: [['/', 'Home'], [null, 'Status Effects']], body: `<h1>Status Effects</h1>${sortable([nameCol, { label: 'Damage /s', num: true, get: e => e.fields.damage ? e.fields.damage * 60 : null }, { label: 'Speed ×', num: true, get: e => e.fields.speedMultiplier }, { label: 'Damage ×', num: true, get: e => e.fields.damageMultiplier }, { label: 'Health ×', num: true, get: e => e.fields.healthMultiplier }, { label: 'Reload ×', num: true, get: e => e.fields.reloadMultiplier }, { label: 'Permanent', get: e => e.fields.permanent ? '✓' : '' }], C.status.filter(isListed))}` }));
  write('planet/index.html', page({ title: 'Planets & Sectors', crumbs: [['/', 'Home'], [null, 'Planets']], body: `<h1>Planets</h1>${grid(C.planet)}${C.planet.map(p => { const t = sectorTree(p.name); if (!t) return ''; const head = `<h2 id="sectors-${p.name}">${esc(p.localizedName)} sectors</h2>`; return globeData(p.name) ? `${head}<div class="sector-views"><div class="view-tabs" role="tablist" aria-label="${esc(p.localizedName)} sector view"><button type="button" role="tab" aria-selected="true" data-view="tree">Tree</button><button type="button" role="tab" aria-selected="false" data-view="globe">Globe</button></div><div class="view-pane" data-view="tree">${t}</div><div class="view-pane" data-view="globe" hidden>${globeFigure(p.name)}</div></div>` : head + t; }).join('')}${(() => { const inTree = new Set(data.tech.filter(n => n.content.$ref === 'sector').map(n => n.content.name)); const rest = C.sector.filter(s => !inTree.has(s.name) && !/^sector-/.test(s.name)); return rest.length ? `<h2>Other named sectors</h2>${grid(rest)}` : ''; })()}${['serpulo', 'erekir'].map(pl => { const list = scanned.filter(s => s.planet === pl); return list.length ? `<h2 id="all-${pl}">All ${esc(get('planet', pl)?.localizedName ?? pl)} sectors <span class="muted">(${list.length})</span></h2><table class="data sortable"><thead><tr><th>Sector</th><th data-num>Threat</th><th>Resources</th><th data-num>Waves</th><th>Base</th></tr></thead><tbody>${list.map(sc => `<tr><td>${sectorChip(sc)}</td><td data-v="${sc.threat}">${esc(threatLabel(sc.threat))}</td><td><span class="chips">${[...Object.keys(sc.ores ?? {}), ...Object.keys(sc.wallOres ?? {}).filter(k => !(sc.ores ?? {})[k])].map(k => chip(get('item', k), { noLabel: true })).join('')}${Object.keys(sc.liquids ?? {}).map(k => chip(get('liquid', k), { noLabel: true })).join('')}</span></td><td data-v="${sc.capture || 0}">${sc.capture || (sc.attack ? 'attack' : '—')}</td><td>${sc.base ? '✓' : ''}</td></tr>`).join('')}</tbody></table>` : ''; }).join('')}<h2>Weather</h2>${grid(C.weather)}` }));
  for (const t of ['weather', 'sector']) write(`${t}/index.html`, page({ title: TYPE_LABEL[t], body: `<h1>${TYPE_LABEL[t]}</h1>${grid(C[t])}` }));
}

// ---------- campaign sectors (named and numbered) ----------
const scanned = [];
for (const [planet, list] of Object.entries(SECTOR_SCAN)) for (const sc of list) {
  const preset = sc.preset ? get('sector', sc.preset) : null;
  scanned.push({ ...sc, planet, preset, url: preset ? url(preset) : `/sector/${planet}-${sc.id}/`, label: preset && !/^sector-/.test(preset.name) ? preset.localizedName : `Sector ${sc.id}` });
}
const scanByPreset = new Map(scanned.filter(s => s.preset).map(s => [s.preset.name, s]));
const threatLabel = t => t < 0.25 ? 'low' : t < 0.5 ? 'medium' : t < 0.75 ? 'high' : t < 0.95 ? 'extreme' : 'eradication';
const sectorChip = sc => `<a class="chip${sc.preset && !/^sector-/.test(sc.preset.name) ? ' named' : ''}" href="${sc.url}">${sc.preset?.hasIcon ? `<img class="ic" src="/icons/sector/${sc.preset.name}.png" alt="">` : ''}<span>${esc(sc.label)}</span></a>`;
function resourcesHtml(sc) {
  const row = (label, obj, type) => { const e = Object.entries(obj ?? {}).sort((a, b) => b[1] - a[1]); return e.length ? `<tr><th>${label}</th><td><div class="chips">${e.map(([k, v]) => chip(get(type, k), { amount: fmt(v, 0) })).join('')}</div></td></tr>` : ''; };
  return `<table class="stats"><tbody>${row('Ores (tiles)', sc.ores, 'item')}${row('Ore in walls (tiles)', sc.wallOres, 'item')}${row('Liquids (tiles)', sc.liquids, 'liquid')}</tbody></table>`;
}
function wavesHtml(sc) {
  if (!sc.hasWaves || !sc.waves?.length) return sc.attack ? '<p>Attack map: destroy the enemy cores. No waves.</p>' : '<p class="muted">No enemy waves.</p>';
  // merge groups of the same unit/shield/effect so each wave reads as one line
  const merged = sc.waves.map(w => { const m = new Map(); for (const [u, c, sh, fx] of w) { const k = `${u}|${sh}|${fx}`; const o = m.get(k); if (o) o[1] += c; else m.set(k, [u, c, sh, fx]); } return [...m.values()]; });
  const rows = merged.map((w, i) => `<tr><td class="n">${i + 1}</td><td class="n">${w.reduce((t, g) => t + g[1], 0)}</td><td><div class="wave">${w.map(([u, c, sh, fx]) => { const ue = get('unit', u); return `<a class="wu${fx === 'boss' ? ' boss' : ''}" href="${ue ? url(ue) : '#'}" title="${esc(ue?.localizedName ?? u)}${sh > 0 ? ` · +${fmt(sh, 0)} shield` : ''}${fx && fx !== 'none' ? ` · ${esc(get('status', fx)?.localizedName ?? fx)}` : ''}"><img src="/icons/unit/${u}.png" alt=""><b>${c}</b>${sh > 0 ? `<small>🛡${fmt(sh, 0)}</small>` : ''}${fx === 'boss' ? '<small>BOSS</small>' : ''}</a>`; }).join('') || '<span class="muted">—</span>'}</div></td></tr>`);
  return `<p>${sc.capture > 0 ? `Survive <b>${sc.capture}</b> waves to capture` : `Showing the first ${sc.waves.length} waves`}${sc.waveSpacing ? ` · a wave every ${fmt(sc.waveSpacing, 0)} s` : ''}${sc.attack ? ' · also has enemy bases' : ''}. Counts are <b>per spawn point</b>: this map has ${sc.groundSpawns} ground spawn${sc.groundSpawns === 1 ? '' : 's'}${sc.flyerSpawns ? ` (air units also come from ${sc.flyerSpawns} flyer spawn${sc.flyerSpawns === 1 ? '' : 's'})` : ''}. 🛡 = extra shield per unit.</p>
<table class="data waves"><thead><tr><th>Wave</th><th>Units</th><th>Enemies</th></tr></thead><tbody>${rows.join('')}</tbody></table>`;
}
// Interactive map data: localize each tile kind and tag the resources it yields, counted as SectorScan does.
const MAP_DIR = path.join(path.dirname(SECTORS), 'maps');
const mapBase = sc => sc.map?.replace(/\.png$/, '');
const mapReady = new Map();
function mapData(sc) {
  const base = mapBase(sc);
  if (!base) return false;
  if (mapReady.has(base)) return mapReady.get(base);
  let raw = null;
  try { raw = JSON.parse(fs.readFileSync(path.join(MAP_DIR, base + '.json'), 'utf8')); } catch {}
  const ok = !!raw && fs.existsSync(path.join(MAP_DIR, base + '.tiles'));
  mapReady.set(base, ok);
  if (!ok) return false;
  fs.copyFileSync(path.join(MAP_DIR, base + '.tiles'), path.join(OUT, 'maps', base + '.tiles'));
  fs.writeFileSync(path.join(OUT, 'maps', base + '.json'), JSON.stringify(MapKinds.enrich(raw, mapEnv())));
  return true;
}
// Block and item names the tile enrichment needs; also published for maps uploaded to the map library.
let mapEnvTable = null;
function mapEnv() {
  if (mapEnvTable) return mapEnvTable;
  mapEnvTable = MapKinds.envTable(C.block, C.item);
  fs.writeFileSync(path.join(OUT, 'maps', 'blocks.json'), JSON.stringify(mapEnvTable));
  return mapEnvTable;
}
// Drill planner data shared by every map: floor drills, the items they mine and the blocks a plan uses.
let drillData = null;
function drillPlannerData() {
  if (drillData) return drillData;
  const usable = b => b.kind !== 'special' && b.kind !== 'environment' && !b.hidden;
  const req = b => Object.fromEntries((b.fields.requirements ?? []).map(st => [st.item, st.amount]));
  const icon = e => e.hasIcon ? `/icons/${e.type}/${e.name}.png` : '';
  const drills = {}, blocks = {}, items = {}, liquids = {};
  for (const b of C.block) {
    if (!usable(b) || !['Drill', 'BurstDrill'].includes(b.fields.$class)) continue;
    const f = b.fields, cons = f.consumers ?? [];
    const liquid = cons.find(c => c.$class === 'ConsumeLiquid' && c.liquid && !c.optional && !c.booster);
    const boost = cons.find(c => c.$class === 'ConsumeLiquid' && c.liquid && (c.optional || c.booster));
    const mult = statVals(b, 'booster')[0]?.args?.[2];
    drills[b.name] = {
      name: b.localizedName, planets: planetsOf(b), size: f.size, tier: f.tier, drillTime: f.drillTime,
      hardnessMul: f.hardnessDrillMultiplier ?? 50, blocked: (f.blockedItems ?? []).map(r => r.name),
      multipliers: Object.fromEntries((f.drillMultipliers ?? []).map(kv => [kv.key.name, kv.value])),
      power: cons.filter(c => c.$class === 'ConsumePower').reduce((t, c) => t + (c.usage ?? 0) * 60, 0),
      liquid: liquid ? { res: liquid.liquid.name, rate: liquid.amount * 60 } : null,
      boost: boost && typeof mult === 'number' ? { res: boost.liquid.name, rate: boost.amount * 60, mult } : null,
      req: req(b), icon: icon(b)
    };
  }
  for (const n of ['bridge-conveyor', 'phase-conveyor', 'conveyor', 'titanium-conveyor', 'duct-bridge', 'duct', 'liquid-router', 'reinforced-liquid-router', 'power-node', 'power-node-large', 'beam-node']) {
    const b = get('block', n);
    const power = (b?.fields.consumers ?? []).filter(c => c.$class === 'ConsumePower').reduce((t, c) => t + (c.usage ?? 0) * 60, 0);
    if (b) blocks[n] = { name: b.localizedName, planets: planetsOf(b), req: req(b), icon: icon(b), laserRange: b.fields.laserRange, maxNodes: b.fields.maxNodes, range: b.fields.range, size: b.fields.size, power };
  }
  for (const it of C.item) items[it.name] = { id: it.id, name: it.localizedName, hardness: it.fields.hardness ?? 0, lowPriority: !!it.fields.lowPriority, icon: icon(it) };
  for (const l of C.liquid) liquids[l.name] = { name: l.localizedName, icon: icon(l) };
  drillData = { drills, blocks, items, liquids };
  fs.writeFileSync(path.join(OUT, 'maps', 'drills.json'), JSON.stringify(drillData));
  return drillData;
}
// One highlight toggle per resource on the map; floor and wall ore of an item share a toggle.
function mapResources(sc) {
  const res = new Map();
  for (const [obj, type] of [[sc.ores, 'item'], [sc.wallOres, 'item'], [sc.liquids, 'liquid']]) for (const [k, v] of Object.entries(obj ?? {})) {
    const e = get(type, k), key = `${type}:${k}`;
    if (e) res.set(key, { e, n: (res.get(key)?.n ?? 0) + v });
  }
  return [...res].sort((a, b) => b[1].n - a[1].n).map(([key, { e, n }]) =>
    `<button type="button" data-res="${key}" aria-pressed="false" title="${fmt(n, 0)} tiles">${e.hasIcon ? `<img src="/icons/${e.type}/${e.name}.png" alt="">` : ''}${esc(e.localizedName)}</button>`).join('');
}
function sectorExtras(sc) {
  const src = `/maps/${encodeURIComponent(sc.map)}`;
  const live = sc.map && mapData(sc);
  if (live) drillPlannerData();
  const map = sc.map ? `<section><h2>Map</h2>
    <figure class="sector-map"${live ? ` data-map="/maps/${encodeURIComponent(mapBase(sc))}" data-label="${esc(sc.label)}" data-planet="${esc(sc.planet)}" data-drills="/maps/drills.json" data-encoder="${asset('blueprint.js')}"` : ''}>
      <div class="smap-stage">
        <a class="sector-map-link" href="${src}" aria-label="Open full-size map of ${esc(sc.label)}">
          <img src="${src}" alt="Map of ${esc(sc.label)}" width="${sc.w}" height="${sc.h}" loading="lazy">
        </a>
      </div>
      <figcaption>
        <div class="sector-map-caption"><span>${sc.w} × ${sc.h} tiles</span>${live ? '<span class="smap-hint">Drag to pan · pinch or Ctrl/⌘ + scroll to zoom · hover or tap a tile to inspect it · click an ore patch to plan drills for it</span>' : ''}<a href="${src}">Open full-size image ↗</a></div>
        ${live ? `<div class="smap-res" role="group" aria-label="Highlight resources"><span class="muted">Highlight</span>${mapResources(sc)}</div>` : ''}
        <ul class="sector-map-legend">
          <li><span class="map-marker" aria-hidden="true"></span>Player core</li>
          <li><span class="map-marker enemy" aria-hidden="true"></span>Enemy core</li>
          <li><span class="map-marker spawn" aria-hidden="true">×</span>Enemy drop zone</li>
        </ul>
        ${sc.hasWaves && sc.flyerSpawns ? '<p class="muted small">Flyers can enter from the map edge or spawn at enemy cores. Crosses mark drop zones, not flight paths.</p>' : ''}
      </figcaption>
    </figure>${live ? `<script src="${asset('drills.js')}" defer></script><script src="${asset('map.js')}" defer></script>` : ''}</section>` : '';
  return `${map}<section><h2>Resources</h2>${resourcesHtml(sc)}</section><section><h2>Threat</h2><p><b>${esc(threatLabel(sc.threat))}</b> <span class="muted">(${fmt(sc.threat * 100, 0)}%)</span>${sc.base ? ' · enemy base' : ''}${sc.map ? '' : ` · map ${sc.w}×${sc.h}`}</p></section><section><h2>Waves</h2>${wavesHtml(sc)}</section>`;
}
function numberedSectorPages() {
  for (const sc of scanned.filter(s => !s.preset)) {
    const pl = get('planet', sc.planet);
    const body = `<article class="content"><div class="hero"><div><h1>${esc(pl?.localizedName ?? sc.planet)} sector ${sc.id}</h1><div class="meta">Generated sector · ${pl ? chip(pl) : ''}${globeLink(sc)}</div></div></div>${sectorExtras(sc)}</article>`;
    write(`sector/${sc.planet}-${sc.id}/index.html`, page({ title: `Sector ${sc.id}`, crumbs: [['/', 'Home'], ['/planet/', 'Planets'], [`/planet/#all-${sc.planet}`, pl?.localizedName ?? sc.planet], [null, `Sector ${sc.id}`]], body }));
  }
}
// ---------- planet globes ----------
// Per planet: the terrain mesh as exported, plus each sector's outline, page and scan summary.
const globeReady = new Map();
function globeData(planet) {
  if (globeReady.has(planet)) return globeReady.get(planet);
  const g = GLOBES[planet];
  globeReady.set(planet, !!g);
  if (!g) return false;
  const scan = new Map(scanned.filter(s => s.planet === planet).map(s => [s.id, s]));
  const res = {};
  const resOf = (obj, type) => Object.entries(obj ?? {}).filter(([k]) => get(type, k)).map(([k, v]) => {
    const e = get(type, k), key = `${type}:${k}`;
    res[key] ??= { name: e.localizedName, icon: e.hasIcon ? `/icons/${type}/${k}.png` : '' };
    return [key, v];
  });
  const sectors = g.sectors.map(s => {
    const sc = scan.get(s.id), preset = s.preset ? get('sector', s.preset) : null;
    const named = preset && !/^sector-/.test(preset.name);
    const out = { id: s.id, c: s.center, o: s.outline, threat: s.threat, base: s.base, land: s.landable, name: named ? preset.localizedName : `Sector ${s.id}` };
    if (named && preset.hasIcon) out.icon = `/icons/sector/${preset.name}.png`;
    if (sc) {
      out.url = sc.url; out.threat = sc.threat; out.base = sc.base;
      out.waves = sc.capture || (sc.attack ? 'attack' : sc.hasWaves ? 'endless' : 0);
      // floor and wall ore of an item share a key; the tooltip lists them apart
      out.ores = resOf(sc.ores, 'item'); out.walls = resOf(sc.wallOres, 'item'); out.liquids = resOf(sc.liquids, 'liquid');
    }
    return out;
  });
  // items before liquids, each alphabetical
  const resources = Object.fromEntries(Object.keys(res).sort().map(k => [k, res[k]]));
  fs.writeFileSync(path.join(OUT, 'maps', `globe-${planet}.json`), JSON.stringify({ atmosphere: g.atmosphere, corners: g.corners, tiles: g.tiles, colors: g.colors, owner: g.owner, sectors, resources }));
  return true;
}
const THREATS = [['low', '#6ee07a'], ['medium', '#f2d75c'], ['high', '#ff9a4a'], ['extreme', '#ff5b5b'], ['eradication', '#d65cff']];
function globeFigure(planet) {
  const pl = get('planet', planet), name = pl?.localizedName ?? planet;
  return `<figure class="globe" data-globe="/maps/globe-${esc(planet)}.json" data-label="${esc(name)}">
  <div class="globe-stage"><p class="globe-fallback muted">The globe needs JavaScript. Every sector is listed in the <a href="/planet/#all-${esc(planet)}">${esc(name)} sector table</a>.</p></div>
  <figcaption>
    <div class="globe-modes" role="group" aria-label="Globe map mode"><span class="muted">Color by</span><button type="button" data-mode="terrain" aria-pressed="true">Terrain</button><button type="button" data-mode="threat" aria-pressed="false">Threat</button><button type="button" data-mode="resource" aria-pressed="false">Resource</button></div>
    <div class="globe-res" role="group" aria-label="Resource to show" hidden></div>
    <ul class="globe-legend" data-for="threat" hidden>${THREATS.map(([l, c]) => `<li><span style="background:${c}"></span>${l}</li>`).join('')}<li><span class="off"></span>can't land</li></ul>
    <div class="sector-map-caption"><span class="globe-hint">Drag to turn · pinch or Ctrl/⌘ + scroll to zoom · hover a sector to inspect it · click to open its page</span></div>
  </figcaption>
</figure><script src="${asset('globe.js')}" defer></script>`;
}
const globeLink = sc => sc && GLOBES[sc.planet] ? ` <a class="globe-link" href="/planet/${esc(sc.planet)}/?sector=${sc.id}#globe">◍ Show on the globe</a>` : '';
// "where to find it" for items and liquids
function findHtml(e) {
  const key = e.type === 'liquid' ? 'liquids' : null;
  const hits = scanned.map(sc => ({ sc, floor: e.type === 'liquid' ? sc.liquids?.[e.name] ?? 0 : sc.ores?.[e.name] ?? 0, wall: e.type === 'item' ? sc.wallOres?.[e.name] ?? 0 : 0 })).filter(h => h.floor + h.wall > 0);
  if (!hits.length) return '';
  const byPlanet = new Map();
  for (const h of hits) { if (!byPlanet.has(h.sc.planet)) byPlanet.set(h.sc.planet, []); byPlanet.get(h.sc.planet).push(h); }
  let out = '<section><h2>Where to find it</h2>';
  for (const [planet, list] of byPlanet) {
    const total = scanned.filter(s => s.planet === planet).length;
    const named = list.filter(h => h.sc.preset && !/^sector-/.test(h.sc.preset.name));
    list.sort((a, b) => (b.floor + b.wall) - (a.floor + a.wall));
    out += `<h3>${esc(get('planet', planet)?.localizedName ?? planet)} <span class="muted">· on ${list.length} of ${total} sectors</span></h3>`;
    if (named.length) out += `<p>Named sectors: <span class="chips">${named.map(h => sectorChip(h.sc)).join('')}</span></p>`;
    out += `<details${list.length <= 12 ? ' open' : ''}><summary>All ${list.length} sectors, most first</summary><table class="data sortable"><thead><tr><th>Sector</th><th data-num>${e.type === 'liquid' ? 'Tiles' : 'Ore tiles'}</th>${e.type === 'item' ? '<th data-num>In walls</th>' : ''}<th data-num>Threat</th><th>Enemy base</th></tr></thead><tbody>${list.map(h => `<tr><td>${sectorChip(h.sc)}</td><td data-v="${h.floor}">${fmt(h.floor, 0)}</td>${e.type === 'item' ? `<td data-v="${h.wall}">${h.wall ? fmt(h.wall, 0) : '—'}</td>` : ''}<td data-v="${h.sc.threat}">${esc(threatLabel(h.sc.threat))}</td><td>${h.sc.base ? '✓' : ''}</td></tr>`).join('')}</tbody></table></details>`;
  }
  return out + '<p class="muted small">Counted by generating every landable sector map with the game itself.</p></section>';
}

// ---------- unit upgrade trees ----------
const calcUrl = (targets, extra = '') => `/calc/#${targets.map(([r, v]) => `${encodeURIComponent(r)}=${+v.toFixed(4)}`).join('&')}${extra}`;
const calcBtn = (u, title) => `<a class="calcbtn" href="${calcUrl([[u.name, 1]], `&u=min&p=${planetsOf(u)[0] ?? 'serpulo'}`)}" title="${esc(title ?? `Production chain for 1 ${u.localizedName} per minute`)}">⚙</a>`;
function unitTrees() {
  const rs = allRecipes().filter(r => r.kind === 'unit');
  const kindOf = r => { const ch = get('block', r.block).classChain; return ch.includes('UnitFactory') ? 'factory' : ch.includes('Reconstructor') ? 'recon' : 'assembler'; };
  const out = r => Object.keys(r.outputs)[0];
  const unitIn = r => Object.keys(r.inputs).filter(k => get('unit', k));
  const upgradeOf = new Map(), madeBy = new Map();
  for (const r of rs) {
    madeBy.set(out(r), r);
    if (kindOf(r) === 'recon') upgradeOf.set(unitIn(r)[0], out(r));
  }
  const assembled = rs.filter(r => kindOf(r) === 'assembler');
  const card = (name, tier) => {
    const u = get('unit', name); if (!u) return '<td class="utd empty"></td>';
    const r = madeBy.get(name), b = r && get('block', r.block);
    const extra = r && kindOf(r) === 'assembler' ? unitIn(r).map(k => `${fmt(r.inputs[k] / r.outputs[name])}× ${esc(get('unit', k).localizedName)}`).join(' + ') : '';
    return `<td class="utd"><div class="ucard"><a class="uhead" href="${url(u)}"><img src="/icons/unit/${u.name}.png" alt="" loading="lazy"><span><b>${esc(u.localizedName)}</b><small>${fmt(u.fields.health, 0)} hp${u.fields.armor ? ` · ${fmt(u.fields.armor, 0)} armor` : ''}</small></span></a>
<div class="uvia">${b ? `<a href="${url(b)}" title="${esc(b.localizedName)}"><img src="/icons/block/${b.name}.png" alt="">${esc(b.localizedName)}</a>` : ''}${calcBtn(u)}</div>${extra ? `<div class="uextra">needs ${extra}</div>` : ''}${unlockInfo(u)?.planets.some(p => p.gates.length) ? `<div class="uunlock">🔓 ${unlockText(unlockInfo(u), true)}</div>` : ''}</div></td>`;
  };
  let html = '';
  const factories = [...new Set(rs.filter(r => kindOf(r) === 'factory').map(r => r.block))];
  for (const planet of ['serpulo', 'erekir']) {
    const fs_ = factories.filter(f => planetsOf(get('block', f)).includes(planet));
    if (!fs_.length) continue;
    html += `<section class="utrees" data-planets="${planet}"><h2>${esc(get('planet', planet)?.localizedName ?? planet)}</h2>`;
    for (const f of fs_) {
      const fb = get('block', f);
      const lines = rs.filter(r => r.block === f).map(r => {
        const row = [out(r)];
        while (upgradeOf.has(row.at(-1)) && row.length < 8) row.push(upgradeOf.get(row.at(-1)));
        // assembler units hang off the line of the unit they consume, in the tiers after it
        for (const a of assembled) if (unitIn(a).some(k => row.includes(k))) {
          const i = (get('block', a.block).fields.plans ?? []).findIndex(p => p.unit?.name === out(a));
          row[3 + Math.max(0, i)] = out(a);
        }
        return row;
      });
      const tiers = Math.max(...lines.map(l => l.length));
      html += `<div class="ufac"><h3><a href="${url(fb)}"><img src="/icons/block/${fb.name}.png" alt="">${esc(fb.localizedName)}</a></h3><div class="uscroll"><table class="utree"><thead><tr>${Array.from({ length: tiers }, (_, i) => `<th>Tier ${i + 1}</th>`).join('')}</tr></thead><tbody>${lines.map(l => `<tr>${Array.from({ length: tiers }, (_, i) => l[i] ? card(l[i], i) : '<td class="utd empty"></td>').join('')}</tr>`).join('')}</tbody></table></div></div>`;
    }
    html += '</section>';
  }
  return html;
}

// ---------- tech tree ----------
// Draws a tree the way the game's research dialog does. The dumper runs the dialog's own layout
// (BranchTreeLayout, 60-unit nodes, 20-unit gaps), so the positions match the game exactly.
// As in ResearchDialog.View: nodes are Tex.buttonOver squares with a 32-unit icon, joined by
// 4-unit lines (Pal.accent once researched) that run straight when the step is a short exact
// diagonal and otherwise go across from the parent and then up or down into the child.
const TT_NODE = 60, TT_PAD = 40;
// Children within one tree. A few items and liquids sit in both planets' trees, so the
// content-keyed techChildren would graft one tree's branches onto the other.
const treeKids = new Map();
for (const n of data.tech) if (n.parent) { const k = `${n.root}|${n.parent.$ref}:${n.parent.name}`; if (!treeKids.has(k)) treeKids.set(k, []); treeKids.get(k).push(n); }
const treeOf = n => n.root || data.tech.find(c => c.parent?.$ref === n.content.$ref && c.parent.name === n.content.name)?.root || '';
const kidsIn = (tree, n) => treeKids.get(`${tree}|${n.content.$ref}:${n.content.name}`) ?? [];
function techDiagram(root) {
  const nodes = [], tree = treeOf(root);
  const walk = n => { nodes.push(n); for (const k of kidsIn(tree, n)) walk(k); };
  walk(root);
  if (nodes.some(n => typeof n.x !== 'number')) return '';
  const h = TT_NODE / 2;
  const minX = Math.min(...nodes.map(n => n.x)) - h - TT_PAD, maxX = Math.max(...nodes.map(n => n.x)) + h + TT_PAD;
  const minY = Math.min(...nodes.map(n => -n.y)) - h - TT_PAD, maxY = Math.max(...nodes.map(n => -n.y)) + h + TT_PAD;
  const W = Math.round(maxX - minX), H = Math.round(maxY - minY);
  const X = n => +(n.x - minX).toFixed(2), Y = n => +(-n.y - minY).toFixed(2); // game y points up
  const lines = [];
  for (const n of nodes) for (const c of kidsIn(tree, n)) {
    const dx = Math.abs(n.x - c.x), dy = Math.abs(n.y - c.y);
    lines.push(Math.abs(dy - dx) <= 1 && dx + dy <= TT_NODE * 3
      ? `M${X(n)} ${Y(n)}L${X(c)} ${Y(c)}`
      : `M${X(n)} ${Y(n)}H${X(c)}V${Y(c)}`);
  }
  const tips = [];
  const cells = nodes.map((n, i) => {
    const e = refOf(n.content);
    const name = e?.localizedName ?? humanize(n.content.name);
    tips.push(`<div data-i="${i}"><b>${esc(name)}</b>${n.requirements?.length ? stacks(n.requirements, { compact: true }) : '<small>Free</small>'}</div>`);
    const ui = e && fs.existsSync(path.join(OUT, 'icons/ui', e.type, e.name + '.png')) ? `/icons/ui/${e.type}/${e.name}.png` : e?.hasIcon ? `/icons/${e.type}/${e.name}.png` : '';
    const img = ui ? `<img src="${ui}" alt="" loading="lazy" draggable="false">` : `<span>${esc(name.slice(0, 2))}</span>`;
    return `<a class="tt-node" data-i="${i}" href="${e ? url(e) : '#'}" style="left:${X(n) - h}px;top:${Y(n) - h}px" aria-label="${esc(name)}">${img}</a>`;
  });
  return `<figure class="ttree"><div class="tt-view" tabindex="0" aria-label="Tech tree diagram">
<div class="tt-world" style="width:${W}px;height:${H}px"><svg width="${W}" height="${H}" viewBox="0 0 ${W} ${H}" aria-hidden="true"><path d="${lines.join('')}"/></svg>${cells.join('')}</div>
<div class="tt-tools"><button type="button" data-z="1" aria-label="Zoom in">+</button><button type="button" data-z="-1" aria-label="Zoom out">−</button><button type="button" data-fit aria-label="Fit the whole tree">⤢</button><button type="button" data-expand aria-label="Full screen">⛶</button></div>
<div class="tt-tip" hidden></div></div>
<figcaption class="muted">Laid out exactly as in the game's research dialog, shown fully researched. Drag to pan; pinch, Ctrl/⌘ + scroll or the buttons to zoom. Hover or focus a node for its research cost; click to open its page.</figcaption>
<div class="tt-tips" hidden>${tips.join('')}</div></figure>`;
}
function techPages() {
  const roots = data.tech.filter(n => !n.parent);
  const renderNode = (n, tree) => {
    const e = refOf(n.content);
    const kids = kidsIn(tree, n);
    return `<li>${chip(e)}${n.requirements?.length ? ` <span class="cost">${stacks(n.requirements, { compact: true })}</span>` : ''}${kids.length ? `<ul>${kids.map(k => renderNode(k, tree)).join('')}</ul>` : ''}</li>`;
  };
  let idx = '<h1>Tech Trees</h1><ul class="cards">';
  for (const r of roots) {
    const e = refOf(r.content);
    const slug = planetsOf(e)[0] ?? r.root ?? e.name;
    const diagram = techDiagram(r);
    const list = `<ul class="tree">${renderNode(r, treeOf(r))}</ul>`;
    write(`tech/${slug}/index.html`, page({ title: `Tech tree: ${slug}`, crumbs: [['/', 'Home'], ['/tech/', 'Tech Trees'], [null, slug]], body: `<h1>Tech tree — ${esc(humanize(slug))}</h1>${diagram ? `${diagram}<details class="tt-list"><summary>List view with research costs</summary>${list}</details><script src="${asset('tech.js')}" defer></script>` : `<p class="muted">Research costs shown next to each node.</p>${list}`}` }));
    idx += `<li><a href="/tech/${slug}/">${e?.hasIcon ? `<img src="/icons/${e.type}/${e.name}.png" alt="">` : ''}${esc(humanize(slug))}</a></li>`;
  }
  write('tech/index.html', page({ title: 'Tech Trees', crumbs: [['/', 'Home'], [null, 'Tech Trees']], body: idx + '</ul>' }));
}

// ---------- logic reference ----------
function logicPage() {
  const L = data.logic;
  let b = `<h1>Logic reference</h1><p>Every processor instruction in ${esc(VERSION)}, with its default text form (what you get when copying code) and in-game description.</p><p class="toc">${L.categories.map(c => `<a href="#cat-${c.name}">${esc(c.label)}</a>`).join(' · ')} · <a href="#ops">Operations</a> · <a href="#sensors">Sensors</a></p>`;
  for (const c of L.categories) {
    const st = L.statements.filter(s => s.category === c.name && !s.hidden);
    if (!st.length) continue;
    b += `<h2 id="cat-${c.name}" style="border-color:${c.color.slice(0, 7)}">${esc(c.label)}</h2><p class="muted">${esc(c.description)}</p>`;
    for (const s of st) b += `<div class="instr" id="i-${s.key}"><h3>${esc(s.name)}${s.privileged ? ' <span class="badge">world processor only</span>' : ''}</h3><pre><code>${esc(s.example)}</code></pre><p>${markup(s.description)}</p></div>`;
  }
  b += `<h2 id="ops">Operations (<code>op</code>)</h2><table class="data"><thead><tr><th>Op</th><th>Symbol</th><th>Description</th></tr></thead><tbody>${L.ops.map(o => `<tr><td><code>${esc(o.name)}</code></td><td><code>${esc(o.symbol)}</code></td><td>${markup(o.description)}</td></tr>`).join('')}</tbody></table>`;
  b += `<h2 id="sensors">Sensors &amp; controls (<code>@…</code>)</h2><table class="data"><thead><tr><th>Name</th><th>Sense</th><th>Control</th><th>Set</th><th>Params</th><th>Description</th></tr></thead><tbody>${L.sensors.map(s => `<tr><td><code>@${esc(s.name)}</code></td><td>${s.senseable ? '✓' : ''}</td><td>${s.controllable ? '✓' : ''}</td><td>${s.settable ? '✓' : ''}</td><td>${(s.params ?? []).map(p => `<code>${esc(p)}</code>`).join(' ')}</td><td>${markup(s.description)}</td></tr>`).join('')}</tbody></table>`;
  b += `<h2>Content IDs (<code>lookup</code>)</h2>`;
  for (const t of ['item', 'liquid', 'unit', 'block']) {
    const list = C[t].filter(e => !e.hidden && (t !== 'block' || e.kind !== 'environment'));
    b += `<details><summary>${TYPE_LABEL[t]}s (${list.length})</summary><table class="data"><tbody>${list.map(e => `<tr><td>${chip(e)}</td><td><code>@${esc(e.name)}</code></td></tr>`).join('')}</tbody></table></details>`;
  }
  write('logic/index.html', page({ title: 'Logic reference', crumbs: [['/', 'Home'], [null, 'Logic']], body: b }));
}

// ---------- guides (official wiki markdown) ----------
function guidePages() {
  if (!fs.existsSync(GUIDES)) return [];
  const out = [];
  const walk = dir => {
    for (const f of fs.readdirSync(dir, { withFileTypes: true })) {
      const p = path.join(dir, f.name);
      if (f.isDirectory()) walk(p);
      else if (f.name.endsWith('.md')) out.push(p);
      else if (/\.(png|gif|jpg|jpeg|webp|svg)$/i.test(f.name)) { const dest = path.join(OUT, 'guides', path.relative(GUIDES, p)); fs.mkdirSync(path.dirname(dest), { recursive: true }); fs.copyFileSync(p, dest); }
    }
  };
  walk(GUIDES);
  const pages = out.sort().map(p => {
    const relp = path.relative(GUIDES, p).replace(/\.md$/, '');
    const slug = relp === 'index' ? '' : relp;
    const md = fs.readFileSync(p, 'utf8')
      .replace(/\$latestReleaseLink/g, `https://github.com/Anuken/Mindustry/releases/tag/v${VERSION}`)
      .replace(/\$latestRelease/g, VERSION)
      .replace(/\$contentTypes/g, Object.keys(TYPE_LABEL).map(t => '`' + t + '`').join(', '))
      .replace(/\$[a-z][A-Za-z]+\b/g, m => `*(auto-generated list \`${m.slice(1)}\` — see the [official wiki](https://mindustrygame.github.io/wiki/${relp === 'index' ? '' : relp + '/'}))*`);
    const title = (md.match(/^#\s+(.+)$/m)?.[1] ?? path.basename(relp).replace(/^\d+-/, '')).trim();
    return { relp, slug, md, title, section: relp.includes('/') ? relp.split('/')[0] : 'general' };
  });
  for (const g of pages) {
    let html = marked.parse(g.md.replace(/\]\(([^)#:]+?)\.md(#[^)]*)?\)/g, (m, link, hash = '') => `](${link}/${hash})`));
    // images and links were relative to the md file; our page lives one dir deeper
    html = html.replace(/(src|href)="\/wiki\//g, '$1="/guides/');
    html = html.replace(/(src|href)="(?!https?:|\/|#|mailto:)([^"]+)"/g, (m, attr, v) => `${attr}="../${v}"`);
    const dest = g.slug ? `guides/${g.slug}/index.html` : 'guides/about/index.html';
    write(dest, page({ title: g.title, crumbs: [['/', 'Home'], ['/guides/', 'Guides'], [null, g.title]], body: `<article class="prose">${html}</article>` }));
  }
  const sections = [...new Set(pages.map(p => p.section))];
  let idx = '<h1>Guides</h1><p>Official guides from the <a href="https://github.com/MindustryGame/wiki">MindustryGame/wiki</a> repository.</p>';
  for (const s of sections) idx += `<h2>${esc(humanize(s))}</h2><ul>${pages.filter(p => p.section === s).map(p => `<li><a href="/guides/${p.slug || 'about'}/">${esc(p.title)}</a></li>`).join('')}</ul>`;
  write('guides/index.html', page({ title: 'Guides', crumbs: [['/', 'Home'], [null, 'Guides']], body: idx }));
  return pages;
}


// ---------- production calculator ----------
// Every recipe is "per building per second": inputs/outputs in items or liquid units per
// second, power in power units per second, heat as a level that heat producers supply.
function recipes() {
  const out = [];
  const usable = b => b.kind !== 'special' && b.kind !== 'environment' && !b.hidden;
  const base = (b, kind) => ({ block: b.name, kind, planets: planetsOf(b), inputs: {}, outputs: {}, power: 0 });
  const addConsumers = (r, b, perCraftTicks) => {
    for (const c of b.fields.consumers ?? []) {
      if (c.optional || c.booster) continue;
      if (c.$class === 'ConsumeItems' && perCraftTicks) for (const st of c.items) r.inputs[st.item] = (r.inputs[st.item] ?? 0) + st.amount * 60 / perCraftTicks;
      else if (c.$class === 'ConsumeLiquid' && c.liquid) r.inputs[c.liquid.name] = (r.inputs[c.liquid.name] ?? 0) + c.amount * 60;
      else if (c.$class === 'ConsumeLiquids') for (const st of c.liquids ?? []) r.inputs[st.liquid] = (r.inputs[st.liquid] ?? 0) + st.amount * 60;
      else if (c.$class === 'ConsumePower') r.power += (c.usage ?? 0) * 60;
    }
  };
  const mineable = b => [...rel.entries()].filter(([, v]) => v.minedBy?.has(b)).map(([k]) => byRef.get(k)).filter(Boolean);
  const mult = (b, it) => (b.fields.drillMultipliers ?? []).find(kv => kv.key?.name === it.name)?.value ?? 1;
  for (const b of C.block) {
    if (!usable(b)) continue;
    const f = b.fields, ch = b.classChain, size = f.size ?? 1;
    if (ch.includes('Drill')) {
      for (const it of mineable(b)) {
        const r = base(b, 'drill');
        r.outputs[it.name] = 60 / (f.drillTime + (f.hardnessDrillMultiplier ?? 50) * it.fields.hardness) * size * size * mult(b, it);
        addConsumers(r, b, null);
        r.tiles = size * size; // output is per drill on full ore; it scales with ore tiles covered
        r.note = 'on a fully covered ore patch';
        out.push(r);
      }
    } else if (ch.includes('BeamDrill')) {
      for (const it of C.item.filter(i => !i.hidden && i.fields.hardness <= f.tier && wallOreItems.has(i.name))) {
        const ip = planetsOf(it), bp = planetsOf(b); if (ip.length && bp.length && !ip.some(p => bp.includes(p))) continue;
        const r = base(b, 'drill');
        r.outputs[it.name] = 60 / f.drillTime * size * mult(b, it);
        addConsumers(r, b, null);
        r.tiles = size;
        r.note = 'facing a full wall of ore';
        out.push(r);
      }
    } else if (ch.includes('WallCrafter') && f.output) {
      const r = base(b, 'drill');
      r.outputs[f.output.name] = 60 / f.drillTime * size;
      addConsumers(r, b, null);
      r.note = `facing ${humanize(f.attribute?.name ?? '')} walls`;
      out.push(r);
    } else if (ch.includes('SolidPump') && f.result) {
      const r = base(b, 'pump');
      r.outputs[f.result.name] = f.pumpAmount * 60;
      r.anywhere = f.baseEfficiency > 0; // water extractors work on any ground
      addConsumers(r, b, ch.includes('Fracker') ? (f.itemUseTime ?? 60) : null);
      if (f.baseEfficiency === 0) r.note = `needs ${humanize(f.attribute?.name ?? '')} tiles`;
      out.push(r);
    } else if (ch.includes('Pump') && f.pumpAmount) {
      for (const [k, v] of rel) {
        if (!k.startsWith('liquid:') || !v.foundIn?.size) continue;
        const lp = planetsOf(get('liquid', k.slice(7))), bp = planetsOf(b); if (lp.length && bp.length && !lp.some(p => bp.includes(p))) continue;
        // Each floor tile pumps pumpAmount × its liquidMultiplier; count tiles of the weakest floor.
        const fl = [...v.foundIn], m = x => x.fields.liquidMultiplier ?? 1, lo = Math.min(...fl.map(m));
        const r = base(b, 'pump');
        r.outputs[k.slice(7)] = f.pumpAmount * 60 * size * size * lo;
        r.tiles = size * size;
        addConsumers(r, b, null);
        const richer = fl.filter(x => m(x) > lo);
        r.note = 'on a full liquid floor' + (richer.length ? `; ${richer.map(x => `${x.localizedName} gives ${m(x) / lo}×`).join(', ')}` : '');
        out.push(r);
      }
    } else if ((ch.includes('GenericCrafter') || ch.includes('Separator')) && f.craftTime > 0) {
      const r = base(b, 'craft');
      r.craftSeconds = f.craftTime / 60;
      if (f.liquidCapacity) r.liquidCapacity = f.liquidCapacity;
      for (const st of f.outputItems ?? (f.outputItem ? [f.outputItem] : [])) r.outputs[st.item] = st.amount * 60 / f.craftTime;
      (f.outputLiquids ?? (f.outputLiquid ? [f.outputLiquid] : [])).forEach((st, i) => {
        r.outputs[st.liquid] = st.amount * 60;
        const dir = f.liquidOutputDirections?.[i];
        if (dir >= 0) (r.liquidDirs ??= {})[st.liquid] = dir;
      });
      if (f.results?.length) { const tot = f.results.reduce((t, x) => t + x.amount, 0); for (const st of f.results) r.outputs[st.item] = st.amount / tot * 60 / f.craftTime; r.random = true; }
      if (ch.includes('HeatProducer') && f.heatOutput > 0) r.outputs.heat = f.heatOutput;
      if (f.heatRequirement > 0) r.inputs.heat = f.heatRequirement;
      addConsumers(r, b, f.craftTime);
      if (!Object.keys(r.outputs).length) continue;
      out.push(r);
    }
  }
  // units: factories, reconstructors (upgrade a unit), assemblers (units + payload blocks)
  const payloadBlocks = new Set();
  for (const b of C.block) {
    if (!usable(b)) continue;
    const f = b.fields, ch = b.classChain;
    const pw = (f.consumers ?? []).filter(c => c.$class === 'ConsumePower').reduce((t, c) => t + (c.usage ?? 0) * 60, 0);
    const liquids = r => { for (const c of f.consumers ?? []) if (c.$class === 'ConsumeLiquid' && c.liquid && !c.optional) r.inputs[c.liquid.name] = (r.inputs[c.liquid.name] ?? 0) + c.amount * 60; };
    if (ch.includes('UnitFactory')) {
      for (const plan of f.plans ?? []) {
        const u = refOf(plan.unit); if (!u || plan.time <= 0) continue;
        const r = base(b, 'unit'); r.power = pw; r.unitMode = 'factory';
        r.outputs[u.name] = 60 / plan.time;
        for (const st of plan.requirements ?? []) r.inputs[st.item] = (r.inputs[st.item] ?? 0) + st.amount * 60 / plan.time;
        liquids(r); r.key = `${b.name}:${u.name}`; out.push(r);
      }
    } else if (ch.includes('Reconstructor') && f.constructTime > 0) {
      const items = (f.consumers ?? []).find(c => c.$class === 'ConsumeItems')?.items ?? [];
      for (const [from, to] of f.upgrades ?? []) {
        const r = base(b, 'unit'); r.power = pw; r.unitMode = 'upgrade';
        r.outputs[to.name] = 60 / f.constructTime;
        r.inputs[from.name] = 60 / f.constructTime;
        for (const st of items) r.inputs[st.item] = (r.inputs[st.item] ?? 0) + st.amount * 60 / f.constructTime;
        liquids(r); r.key = `${b.name}:${to.name}`; out.push(r);
      }
    } else if (ch.includes('UnitAssembler')) {
      (f.plans ?? []).forEach((plan, i) => {
        const u = refOf(plan.unit); if (!u || plan.time <= 0) return;
        const r = base(b, 'unit'); r.power = pw; r.unitMode = 'assembler';
        r.outputs[u.name] = 60 / plan.time;
        for (const st of plan.requirements ?? []) {
          const pl = st.payload; if (!pl) continue;
          const id = pl.$ref === 'block' ? `blk:${pl.name}` : pl.name;
          if (pl.$ref === 'block') payloadBlocks.add(pl.name);
          r.inputs[id] = (r.inputs[id] ?? 0) + st.amount * 60 / plan.time;
        }
        liquids(r);
        if (i > 0) r.note = `needs ${i} assembler module${i > 1 ? 's' : ''}`;
        r.key = `${b.name}:${u.name}`; out.push(r);
      });
    }
  }
  // payload blocks for assemblers, built by (large) constructors from their build cost
  for (const name of payloadBlocks) {
    const pb = get('block', name); if (!pb) continue;
    for (const k of C.block.filter(b => usable(b) && b.classChain.includes('Constructor') && (pb.fields.size ?? 1) >= (b.fields.minBlockSize ?? 1) && (pb.fields.size ?? 1) <= (b.fields.maxBlockSize ?? 99))) {
      const r = base(k, 'payload');
      const per = 60 * (k.fields.buildSpeed ?? 1) / (pb.fields.buildTime || 60); // blocks per second
      r.outputs[`blk:${name}`] = per;
      for (const st of pb.fields.requirements ?? []) r.inputs[st.item] = (r.inputs[st.item] ?? 0) + st.amount * per;
      r.power = (k.fields.consumers ?? []).filter(c => c.$class === 'ConsumePower').reduce((t, c) => t + (c.usage ?? 0) * 60, 0);
      r.key = `${k.name}:${name}`; out.push(r);
    }
  }
  // power generators: one recipe per fuel for generators that burn any qualifying item
  for (const b of C.block) {
    if (!usable(b)) continue;
    const f = b.fields, ch = b.classChain;
    if (!(f.powerProduction > 0) || !ch.includes('PowerGenerator')) continue;
    const pp = f.powerProduction * 60, dur = f.itemDuration ?? 120;
    const mk = (fuel, eff, durMult = 1) => {
      const r = base(b, 'power');
      r.outputs.power = pp * eff;
      for (const c of f.consumers ?? []) {
        if (c.optional || c.booster) continue;
        if (c.$class === 'ConsumeItems') for (const st of c.items) r.inputs[st.item] = (r.inputs[st.item] ?? 0) + st.amount * 60 / dur;
        else if (c.$class === 'ConsumeLiquid' && c.liquid) r.inputs[c.liquid.name] = (r.inputs[c.liquid.name] ?? 0) + c.amount * 60;
        else if (c.$class === 'ConsumeLiquids') for (const st of c.liquids ?? []) r.inputs[st.liquid] = (r.inputs[st.liquid] ?? 0) + st.amount * 60;
        else if (c.$class === 'ConsumePower') r.power += (c.usage ?? 0) * 60;
      }
      if (fuel) { r.inputs[fuel] = (r.inputs[fuel] ?? 0) + 60 / (dur * durMult); r.fuel = fuel; }
      if (ch.includes('SolarGenerator')) r.note = 'in full sunlight';
      else if (ch.includes('ThermalGenerator')) r.note = `at 100% ${humanize(f.attribute?.name ?? '')} (e.g. ${f.attribute?.name === 'steam' ? 'on a vent' : 'fully on hot rock'})`;
      else if (ch.includes('NuclearReactor')) r.note = 'when kept full of fuel';
      else if (ch.includes('VariableReactor')) r.note = 'needs heat input';
      if (r.power) r.note = (r.note ? r.note + '; ' : '') + `uses ${fmt(r.power)}/s itself at normal speed`;
      r.key = fuel ? `${b.name}:${fuel}` : b.name;
      out.push(r);
    };
    const filt = (f.consumers ?? []).find(c => ['ConsumeItemFlammable', 'ConsumeItemRadioactive', 'ConsumeItemExplosive'].includes(c.$class));
    if (filt) {
      const prop = { ConsumeItemFlammable: 'flammability', ConsumeItemRadioactive: 'radioactivity', ConsumeItemExplosive: 'explosiveness' }[filt.$class];
      const min = filt.minFlammability ?? filt.minRadioactivity ?? filt.minExplosiveness ?? 0.01;
      for (const it of C.item.filter(i => !i.hidden && (i.fields[prop] ?? 0) >= Math.max(min, 0.01))) {
        const ip = planetsOf(it), bp = planetsOf(b); if (ip.length && bp.length && !ip.some(p => bp.includes(p))) continue;
        const dm = (filt.itemDurationMultipliers ?? []).find(kv => kv.key?.name === it.name)?.value ?? 1;
        mk(it.name, it.fields[prop], dm);
      }
    } else mk(null, 1);
  }
  // imports: a landing pad takes one landing (itemCapacity items) per arrival + cooldown and
  // needs its water charge refilled for every landing
  for (const b of C.block.filter(b => usable(b) && b.classChain.includes('LandingPad'))) {
    const f = b.fields, cycle = (f.arrivalDuration ?? 150) + (f.cooldownTime ?? 150);
    const water = (f.consumers ?? []).find(c => c.$class === 'ConsumeLiquid' && c.liquid);
    const sender = C.block.find(x => usable(x) && x.classChain.includes('LaunchPad') && planetsOf(x).some(p => planetsOf(b).includes(p)));
    for (const it of C.item.filter(i => !i.hidden && planetsOf(i).some(p => planetsOf(b).includes(p)))) {
      const r = base(b, 'import');
      const perLanding = f.itemCapacity ?? 100, landingsPerSec = 60 / cycle;
      r.outputs[it.name] = perLanding * landingsPerSec;
      if (water) r.inputs[water.liquid.name] = water.amount * landingsPerSec;
      if (sender) r.sendRate = (sender.fields.itemCapacity ?? 100) * 60 / (sender.fields.launchTime ?? 1800), r.sender = sender.name;
      r.note = sender ? `fed by ${sender.localizedName}s in other sectors` : 'fed from other sectors';
      r.key = `${b.name}:${it.name}`;
      out.push(r);
    }
  }
  // optional boosters (water on Serpulo drills, ozone/hydrogen/... on Erekir, graphite for the large cliff crusher)
  for (const r of out) {
    if (r.kind !== 'drill') continue;
    const b = get('block', r.block);
    const st = statVals(b, 'booster')[0]?.args;
    const opt = (b.fields.consumers ?? []).find(c => (c.optional || c.booster) && (c.liquid || c.items));
    if (!st || !opt) continue;
    if (opt.liquid && typeof st[2] === 'number') r.boost = { res: opt.liquid.name, rate: opt.amount * 60, mult: st[2] };
    else if (opt.items && typeof st[3] === 'number' && st[1] > 0) r.boost = { res: opt.items[0].item, rate: opt.items[0].amount * 60 / st[1], mult: st[3] };
  }
  return out.map((r, i) => ({ id: i, key: r.key ?? r.block, ...r }));
}
let _recipes = null;
const allRecipes = () => (_recipes ??= recipes());
function calcPage() {
  const rs = allRecipes();
  const res = {};
  const addRes = (e, type) => { res[e.name] = { id: e.id, name: e.localizedName, type, icon: e.hasIcon ? `/icons/${e.type}/${e.name}.png` : '', url: url(e), planets: planetsOf(e) }; };
  C.item.filter(e => !e.hidden).forEach(e => addRes(e, 'item'));
  C.liquid.filter(e => !e.hidden).forEach(e => addRes(e, 'liquid'));
  const usedRes = new Set(rs.flatMap(r => [...Object.keys(r.outputs), ...Object.keys(r.inputs)]));
  for (const u of C.unit) if (usedRes.has(u.name)) {
    addRes(u, 'unit');
    res[u.name].naval = !!u.fields.naval;
  }
  for (const k of usedRes) if (k.startsWith('blk:')) { const b = get('block', k.slice(4)); res[k] = { name: b.localizedName, type: 'payload', icon: b.hasIcon ? `/icons/block/${b.name}.png` : '', url: url(b), planets: planetsOf(b) }; }
  res.power = { name: 'Power', type: 'power', icon: '/icons/block/battery.png', url: '/block/#power', planets: [] };
  res.heat = { name: 'Heat', type: 'heat', icon: '/icons/block/electric-heater.png', url: '/block/electric-heater/', planets: ['erekir'] };
  const blocks = {};
  const blockPower = b => (b.fields.consumers ?? []).filter(c => c.$class === 'ConsumePower').reduce((t, c) => t + c.usage * 60, 0);
  for (const r of rs) { const b = get('block', r.block); blocks[r.block] = { name: b.localizedName, icon: b.hasIcon ? `/icons/block/${b.name}.png` : '', url: url(b), size: b.fields.size, power: blockPower(b), canOverdrive: b.fields.canOverdrive, req: Object.fromEntries((b.fields.requirements ?? []).map(st => [st.item, st.amount])) }; }
  // overdrive projectors speed up every production building they cover. A pulse
  // lasts reload + 1 ticks, but the charge resets to zero and its heat stays just
  // under 1, so pulses land every reload + 1 ticks and the boost lapses for one
  // tick between them. Size factories by that sustained rate (DomeCheck measured
  // 2.475× for the dome's 2.5× and 2.229× for the phased projector's 2.25×).
  const sustained = (f, mult) => (f.reload * mult + 1) / (f.reload + 1);
  const overdrive = C.block.filter(b => b.kind !== 'special' && !b.hidden && b.classChain.includes('OverdriveProjector')).flatMap(b => {
    const f = b.fields;
    const fuel = optional => Object.fromEntries((f.consumers ?? []).filter(c => c.items && (optional || !c.optional))
      .flatMap(c => c.items).map(st => [st.item, st.amount * 60 / f.useTime]));
    const o = [{ key: b.name, block: b.name, name: b.localizedName, size: f.size, mult: f.speedBoost, effective: sustained(f, f.speedBoost), power: blockPower(b), fuel: fuel(false), range: f.range / 8, planets: planetsOf(b), icon: `/icons/block/${b.name}.png` }];
    if (f.hasBoost && f.speedBoostPhase > 0) o.push({ ...o[0], key: `${b.name}+phase`, name: `${b.localizedName} + phase`, mult: f.speedBoost + f.speedBoostPhase, effective: sustained(f, f.speedBoost + f.speedBoostPhase), fuel: fuel(true), range: (f.range + (f.phaseRangeBoost ?? 0)) / 8, phase: true });
    return o;
  });
  for (const o of overdrive) if (!blocks[o.block]) { const b = get('block', o.block); blocks[o.block] = { name: b.localizedName, icon: o.icon, url: url(b), size: b.fields.size, power: o.power, req: Object.fromEntries((b.fields.requirements ?? []).map(st => [st.item, st.amount])) }; }
  for (const r of rs) if (r.sender && !blocks[r.sender]) { const b = get('block', r.sender); blocks[r.sender] = { name: b.localizedName, icon: `/icons/block/${b.name}.png`, url: url(b), size: b.fields.size, req: {} }; }
  // Prints that are proved or tested, one file for each recipe (see gen/prints/README.md). Only rows with "on" are offered.
  const printDir = path.join(ROOT, 'gen/prints');
  const printFiles = fs.readdirSync(printDir).filter(f => f.endsWith('.json')).sort().map(f => [f, JSON.parse(fs.readFileSync(path.join(printDir, f), 'utf8'))]);
  checkPrints(printFiles);
  const prints = printFiles.flatMap(([, rows]) => rows).filter(p => p.on);
  // logistics blocks used by generated factory blueprints
  for (const n of ['conveyor', 'titanium-conveyor', 'bridge-conveyor', 'underflow-gate', 'overflow-gate', 'inverted-sorter', 'sorter', 'phase-conveyor', 'power-node', 'pulse-conduit', 'bridge-conduit', 'liquid-router',
    'payload-conveyor', 'payload-router', 'vault', 'container', 'unloader',
    'duct', 'armored-duct', 'duct-bridge', 'duct-router', 'underflow-duct', 'beam-node', 'reinforced-conduit', 'reinforced-liquid-router', 'reinforced-bridge-conduit', ...prints.flatMap(p => [...p.print.tiles.map(t => t.block), ...Object.keys(p.without ?? {})])]) { const b = get('block', n); if (b && !blocks[n]) blocks[n] = { name: b.localizedName, icon: `/icons/block/${n}.png`, url: url(b), size: b.fields.size, power: blockPower(b), req: Object.fromEntries((b.fields.requirements ?? []).map(st => [st.item, st.amount])) }; }
  for (const p of prints) {
    const has = test => p.print.tiles.some(t => test(t.block));
    if (has(b => blocks[b]?.power > 0) && !has(b => /^power-node/.test(b))) throw new Error(`gen/prints: ${p.product} up to ${p.upTo} needs power but has no power node of its own`);
  }
  write('calc/data.json', JSON.stringify({ version: VERSION, resources: res, blocks, recipes: rs, overdrive, prints }));
  const body = `<h1>Production calculator</h1>
<p class="muted">Pick what you want to make and how fast. The calculator works back through the whole production chain using the real recipe numbers from v${esc(VERSION)}: how many of each building you need, the raw resources they eat and the total power. Click a recipe to switch which building makes it; tick “supplied” for anything you'll bring in yourself.</p>
<div id="calc" class="calc">
<div class="setup">
  <div class="setup-main"><div class="setup-label">Make</div><div id="c-targets" class="targets"></div>
    <button id="c-add" class="add-out" type="button"><span>＋</span> Add another output</button></div>
  <div class="setup-opts">
    <div class="opt"><span class="opt-lbl">Planet</span><div class="seg" id="c-planet-seg"><button type="button" data-planet="serpulo"><img src="/icons/block/core-shard.png" alt="">Serpulo</button><button type="button" data-planet="erekir"><img src="/icons/block/core-bastion.png" alt="">Erekir</button><button type="button" data-planet="">Any</button></div></div>
    <div class="opt"><span class="opt-lbl">Rates</span><div class="seg" id="c-unit-seg"><button type="button" data-mul="1">per second</button><button type="button" data-mul="60">per minute</button></div></div>
    <div class="opt" id="c-def-drill-wrap"><span class="opt-lbl">Drills</span><select id="c-def-drill" data-def="drill" aria-label="Default drill"></select></div>
    <div class="opt" id="c-def-pump-wrap"><span class="opt-lbl">Pumps</span><select id="c-def-pump" data-def="pump" aria-label="Default pump"></select></div>
    <label class="switch"><input id="c-boost" type="checkbox"><span class="track"></span><span class="sw-text">Boost all drills<small>water, ozone, …</small></span></label>
    <div class="opt" id="c-od-wrap"><span class="opt-lbl">Overdrive</span><div class="seg" id="c-od-seg"></div></div>
    <label class="switch" id="c-odfuel-wrap" hidden><input id="c-odfuel" type="checkbox"><span class="track"></span><span class="sw-text">Make overdrive fuel<small>blueprints feed projectors from their own machines</small></span></label>
    <label class="switch" id="c-scrap-wrap"><input id="c-scrap" type="checkbox"><span class="track"></span><span class="sw-text">From scrap<small>pulverizers, melters, separators</small></span></label>
    <label class="switch" id="c-selfpower-wrap"><input id="c-selfpower" type="checkbox"><span class="track"></span><span class="sw-text"><span id="c-selfpower-label">Make our own power</span><small id="c-selfpower-hint">add generators</small></span></label>
  </div>
  <!-- below the options: it hides on planets without landing pads, and mustn't shift the planet picker -->
  <div class="setup-imp" id="c-import-wrap"><span class="opt-lbl">Import via landing pads</span><div id="c-imp-list" class="imp-list"></div></div>
</div>
<div id="c-pop" class="pop" hidden><div class="pop-search"><input id="c-pop-q" type="search" placeholder="Search items, liquids, units…" autocomplete="off"></div><div id="c-pop-list" class="pop-list"></div></div>
<div id="c-out"></div></div>`;
  const workerFiles = ['blueprint-worker.js', 'blueprint-wasm.js', 'calc.js'].map(f => fs.readFileSync(path.join(ROOT, 'gen', f)));
  const wasm = path.join(ROOT, 'packages/blueprint/target/wasm32-unknown-unknown/release/blueprint.wasm');
  if (fs.existsSync(wasm)) workerFiles.push(fs.readFileSync(wasm));
  const workerVersion = crypto.createHash('sha1').update(Buffer.concat(workerFiles)).digest('hex').slice(0, 10);
  write('calc/index.html', page({ title: 'Production calculator', crumbs: [['/', 'Home'], [null, 'Calculator']], body: body + `<script src="${asset('calc.js')}" data-blueprint-worker="/assets/blueprint-worker.js?v=${workerVersion}" defer></script>` }));
}

// ---------- blueprint viewer ----------
function blueprintsPage() {
  const icon = e => e.hasIcon ? `/icons/${e.type}/${e.name}.png` : '';
  const blocks = {};
  for (const b of C.block) {
    const f = b.fields;
    blocks[b.name] = { n: b.localizedName, s: f.size ?? 1, r: f.rotate && f.rotateDraw !== false ? 1 : 0, i: b.hasIcon ? 1 : 0, u: url(b), req: Object.fromEntries((f.requirements ?? []).map(st => [st.item, st.amount])), p: statNum(b, 'powerUse') ?? 0 };
  }
  const items = {};
  for (const it of C.item) items[it.name] = { n: it.localizedName, i: icon(it), u: url(it), o: it.id };
  // content configs (sorter items, unloader items, ...) are stored as type + id
  const content = {};
  for (const t of ['item', 'liquid', 'unit', 'block', 'status']) { content[t] = {}; for (const e of C[t]) content[t][e.id] = { n: e.localizedName, i: icon(e) }; }
  // the icon picker lists content in unlock order: Serpulo first, then Erekir, each by the sector that
  // unlocks it and then tech-tree order; content outside the tech trees (floors, ores, ...) comes last
  const PLANETS = ['serpulo', 'erekir'], treeIndex = new Map(data.tech.map((n, i) => [`${n.content.$ref}:${n.content.name}`, i]));
  const glyphRank = e => {
    const per = planetGates(e).filter(p => p.gate !== false && PLANETS.includes(p.planet)).sort((a, b) => PLANETS.indexOf(a.planet) - PLANETS.indexOf(b.planet));
    const tree = treeIndex.get(`${e.type}:${e.name}`);
    // the rest by kind: items, liquids, blocks, units, status effects, then floors and other environment
    if (!per.length || tree === undefined) return [9, ['item', 'liquid', 'block', 'unit', 'status'].indexOf(e.type) + (e.kind === 'environment' ? 9 : 0), e.id ?? 0];
    return [PLANETS.indexOf(per[0].planet), gateRank(per[0].gate), tree];
  };
  // schematic tags use the game's content glyphs (Private Use Area chars from icons/icons.properties: "63601=impact-reactor|block-impact-reactor-ui")
  const glyphs = {};
  for (const line of fs.readFileSync(path.join(ROOT, 'vendor/assets/icons/icons.properties'), 'utf8').split('\n')) {
    const m = /^(\d+)=([^|]+)\|(item|liquid|unit|block|status)-/.exec(line.trim());
    const e = m && C[m[3]].find(x => x.name === m[2]);
    if (e) glyphs[m[1]] = { n: e.localizedName, i: icon(e), o: glyphRank(e) };
  }
  write('blueprints/data.json', JSON.stringify({ version: VERSION, blocks, items, content, glyphs }));
  const body = `<h1>Blueprints</h1>
<p class="muted">Paste a schematic (in game: Schematics → pick one → Export → Copy to clipboard) or drop a <code>.msch</code> file to see what it looks like, what it costs and which blocks it uses. Copy it back out with one click: in game, Schematics → Import → Import from clipboard. Add the good ones to the shared library below so everyone can use them.</p>
<div id="bpv" class="bpv">
<div class="bpv-in"><textarea id="bpv-in" rows="3" placeholder="Paste a schematic string here (bXNjaAF4…)" spellcheck="false" autocomplete="off"></textarea>
<div class="bp-actions"><button type="button" id="bpv-paste">Paste from clipboard</button><button type="button" id="bpv-show">Show</button><label class="bpv-file">Open .msch file<input type="file" id="bpv-file" accept=".msch,application/octet-stream"></label><span class="muted small">or drop a file here</span></div>
<p id="bpv-err" class="bpv-err" role="alert"></p></div>
<div id="bpv-out" hidden></div>
<section id="bpv-lib-wrap"><h2>Blueprint library</h2><p class="muted small">Everyone who opens this page sees these. Add one with “Add to the library”; the browser that added a blueprint and site admins can edit or remove it.</p><div id="bpv-tags" class="bp-actions" role="group" aria-label="Filter by all selected tags" hidden></div>
<p id="bpv-no-match" class="muted" hidden>No blueprints match all selected tags.</p>
<div id="bpv-lib" class="bpv-lib"></div><p id="bpv-lib-empty" class="muted" hidden>Nothing here yet. Paste a blueprint above and add it.</p></section>
</div>`;
  write('blueprints/index.html', page({ title: 'Blueprints', desc: 'View, check and copy Mindustry schematics', crumbs: [['/', 'Home'], [null, 'Blueprints']], body: body + `<script src="${asset('blueprints.js')}" defer></script>` }));
}

// ---------- map library: maps people upload, with the same interactive map and drill planner as sectors ----------
function mapLibraryPage() {
  drillPlannerData(); mapEnv();
  const body = `<div id="ml" class="ml" data-drills="/maps/drills.json" data-blocks="/maps/blocks.json" data-encoder="${asset('blueprint.js')}">
<h1>Map library</h1>
<p class="muted">Upload a map to explore it like a campaign sector: pan and zoom, highlight ores, and click an ore patch to plan drills for it. Everyone who opens this page sees the maps added here, and can download them.</p>
<section id="ml-view" hidden></section>
<section id="ml-add" class="ml-add"><h2>Add a map</h2>
<p class="muted small">Any <code>.msav</code> map file works. In game: Custom maps (or the map editor) → pick a map → Export. Steam Workshop maps you subscribe to are in <code>steamapps/workshop/content/1127400/</code>, one folder per map. Up to 8 MB.</p>
<div class="bp-actions"><label class="bpv-file">Choose .msav file<input type="file" id="ml-file" accept=".msav,application/octet-stream"></label><span class="muted small">or drop one anywhere on this page</span></div>
<p id="ml-status" class="ml-status" role="status"></p></section>
<section><h2>Shared maps</h2><div class="ml-tools"><input id="ml-q" type="search" placeholder="Filter by name or author" aria-label="Filter maps by name or author"><div class="filter" id="ml-planet">Show: <button data-p="" class="on">All</button><button data-p="serpulo">Serpulo</button><button data-p="erekir">Erekir</button></div></div>
<div id="ml-list" class="ml-list"></div><p id="ml-empty" class="muted" hidden>No maps yet. Add the first one above.</p></section>
<noscript><p>The map library needs JavaScript.</p></noscript>
</div>`;
  const scripts = ['drills.js', 'mapkinds.js', 'map.js', 'maplib.js'].map(f => `<script src="${asset(f)}" defer></script>`).join('');
  write('map-library/index.html', page({ title: 'Map library', desc: 'Upload Mindustry maps, explore them and plan drills on their ore patches', crumbs: [['/', 'Home'], [null, 'Map library']], body: body + scripts }));
}

// ---------- home + search ----------
function home(guides) {
  const card = (h, label, count, icon) => `<a class="card" href="${h}">${icon ? `<img src="${icon}" alt="">` : ''}<b>${label}</b><span>${count}</span></a>`;
  const cnt = t => C[t].filter(isListed).length;
  const body = `<section class="welcome"><h1>Mindustry Wiki</h1><p>Complete, ad-free reference generated directly from the game's own data for <b>v${esc(VERSION)}</b>: every block, unit, item, recipe and research cost, plus the official guides. More wikis: <a href="/wikis/">Factorio, shapez, Space Engineers, Elden Ring Nightreign and more</a>.</p>
<input id="bigq" type="search" placeholder="Search blocks, units, items, logic…" autofocus></section>
<div class="cards">${card('/item/', 'Items', cnt('item'), '/icons/item/copper.png')}${card('/liquid/', 'Liquids', cnt('liquid'), '/icons/liquid/water.png')}${card('/block/', 'Blocks', C.block.filter(b => b.kind !== 'environment' && b.kind !== 'special').length, '/icons/block/duo.png')}${card('/block/#environment', 'Environment', C.block.filter(b => b.kind === 'environment').length, '/icons/block/ore-copper.png')}${card('/unit/', 'Units', cnt('unit'), '/icons/unit/dagger.png')}${card('/status/', 'Status effects', cnt('status'), '/icons/status/burning.png')}${card('/planet/', 'Planets & sectors', C.planet.length + C.sector.length, '')}${card('/tech/', 'Tech trees', data.tech.filter(n => !n.parent).length, '/icons/block/core-foundation.png')}${card('/calc/', 'Calculator', 'chains', '/icons/block/silicon-smelter.png')}${card('/blueprints/', 'Blueprints', 'viewer', '/icons/block/conveyor.png')}${card('/map-library/', 'Map library', 'upload', '/icons/block/mechanical-drill.png')}${card('/logic/', 'Logic reference', data.logic.statements.length + ' instr.', '/icons/block/micro-processor.png')}${card('/guides/', 'Guides', guides.length, '/icons/block/logic-display.png')}</div>
<h2>Block categories</h2><div class="cards small">${BLOCK_CATS.filter(c => c[0] !== 'special' && c[0] !== 'environment').map(([k, l]) => { const ex = C.block.find(b => b.kind === k && b.hasIcon); return card(`/block/#${k}`, l, C.block.filter(b => b.kind === k).length, ex ? `/icons/block/${ex.name}.png` : ''); }).join('')}</div>`;
  write('index.html', page({ title: 'Home', body }));
  const idx = [];
  for (const e of byRef.values()) {
    if (e.type === 'block' && e.kind === 'special' && !e.hasIcon) continue;
    idx.push({ n: e.localizedName, i: e.name, t: e.type === 'block' ? (BLOCK_CATS.find(c => c[0] === e.kind)?.[1] ?? 'Block') : TYPE_LABEL[e.type], u: url(e), ic: e.hasIcon ? `/icons/${e.type}/${e.name}.png` : '', h: e.hidden || (e.type === 'block' && (e.kind === 'special')) ? 1 : 0 });
  }
  for (const s of data.logic.statements) if (!s.hidden) idx.push({ n: s.name, i: s.key, t: 'Logic instruction', u: `/logic/#i-${s.key}`, ic: '/icons/block/micro-processor.png', h: 0 });
  idx.push({ n: 'Blueprint viewer', i: 'blueprints schematics', t: 'Tool', u: '/blueprints/', ic: '/icons/block/conveyor.png', h: 0 });
  idx.push({ n: 'Map library', i: 'maps upload custom workshop msav drill planner', t: 'Tool', u: '/map-library/', ic: '/icons/block/mechanical-drill.png', h: 0 });
  idx.push({ n: 'Production calculator', i: 'calculator', t: 'Tool', u: '/calc/', ic: '/icons/block/silicon-smelter.png', h: 0 });
  for (const g of guides) idx.push({ n: g.title, i: g.slug, t: 'Guide', u: `/guides/${g.slug || 'about'}/`, ic: '', h: 0 });
  write('search.json', JSON.stringify(idx));
}

// ---------- run ----------
fs.mkdirSync(path.join(OUT, 'maps'), { recursive: true });
for (const { map } of scanned) {
  if (map) fs.copyFileSync(path.join(path.dirname(SECTORS), 'maps', map), path.join(OUT, 'maps', map));
}
fs.mkdirSync(path.join(OUT, 'assets'), { recursive: true });
for (const f of ['base.css', 'style.css', 'app.js', 'map.js', 'globe.js', 'drills.js', 'tech.js', 'calc.js', 'blueprint.js', 'blueprint-wasm.js', 'blueprint-worker.js', 'blueprints.js', 'mapkinds.js', 'maplib.js']) fs.copyFileSync(path.join(ROOT, 'gen', f), path.join(OUT, 'assets', f));
const wasmSrc = path.join(ROOT, 'packages/nn_packer/target/wasm32-unknown-unknown/release/nn_packer.wasm');
if (fs.existsSync(wasmSrc)) fs.copyFileSync(wasmSrc, path.join(OUT, 'assets/nn_packer.wasm'));
const blueprintWasm = path.join(ROOT, 'packages/blueprint/target/wasm32-unknown-unknown/release/blueprint.wasm');
if (fs.existsSync(blueprintWasm)) fs.copyFileSync(blueprintWasm, path.join(OUT, 'assets/blueprint.wasm'));
let n = 0;
for (const e of byRef.values()) { contentPage(e); n++; }
numberedSectorPages();
listPages();
techPages();
logicPage();
calcPage();
blueprintsPage();
mapLibraryPage();
const guides = guidePages();
home(guides);
write('wikis/index.html', page({ title: 'Wikis', desc: 'The other self-hosted game wikis', crumbs: [['/', 'Home'], [null, 'Wikis']], body: wikisBody('mindustry') }));
write('404.html', page({ title: 'Not found', body: '<section class="notfound"><h1>Not found</h1><p>Try the search box above.</p></section>' }));
console.log(`generated ${n} content pages, ${guides.length} guides → ${OUT}`);
