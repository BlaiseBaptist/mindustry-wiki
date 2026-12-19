// The sister wikis, shared by all of them. CANONICAL COPY: mindustry-wiki/gen/wikis.mjs.
// Every sister repo carries a byte-identical copy (scripts/sync-shared.sh); never edit the copies by hand.
//
// Each wiki is its own Tailscale node on this tailnet. Pages link only to their own /wikis/ page,
// which lists every wiki from this table.

export const WIKIS = [
  { id: 'mindustry', name: 'Mindustry', url: 'https://mindustry.tail2b35ba.ts.net/', source: 'https://github.com/BlaiseBaptist/mindustry-wiki',
    about: 'Every block, unit, item and research cost, sector maps, a production calculator, blueprints and a drill planner.' },
  { id: 'factorio', name: 'Factorio', url: 'https://factorio.tail2b35ba.ts.net/', source: 'https://github.com/BlaiseBaptist/factorio-wiki',
    about: 'Base game and Space Age: items, recipes, technologies, buildings, planets and a production calculator.' },
  { id: 'shapez', name: 'shapez.io', url: 'https://shapez.tail2b35ba.ts.net/', source: 'https://github.com/BlaiseBaptist/shapez-wiki',
    about: 'Buildings, levels, upgrades, the shape code reference and a Shape Lab.' },
  { id: 'shapez2', name: 'shapez 2', url: 'https://shapez2.tail2b35ba.ts.net/', source: 'https://github.com/BlaiseBaptist/shapez2-wiki', soon: true,
    about: 'Waiting on game data.' },
  { id: 'space-engineers', name: 'Space Engineers', url: 'https://space-engineers.tail2b35ba.ts.net/', source: 'https://github.com/BlaiseBaptist/space-engineers-wiki',
    about: 'Blocks for large and small grids, components, ores, refining and assembly, ammunition and tools.' },
  { id: 'space-engineers-2', name: 'Space Engineers 2', url: 'https://space-engineers-2.tail2b35ba.ts.net/', source: 'https://github.com/BlaiseBaptist/space-engineers-2-wiki', soon: true,
    about: 'Waiting on game data.' },
  { id: 'nightreign', name: 'Elden Ring Nightreign', url: 'https://nightreign.tail2b35ba.ts.net/', source: 'https://github.com/BlaiseBaptist/nightreign-wiki', soon: true,
    about: 'Waiting on game data.' },
];

const esc = s => String(s).replace(/[&<>"']/g, c => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;' })[c]);

// The nav entry every wiki adds to its header, and the footer link.
export const WIKIS_NAV = ['/wikis/', 'Wikis'];
export const wikisFooterLink = () => '<a href="/wikis/">Other wikis</a>';

// Body of the /wikis/ page for the wiki whose id is `current`.
export function wikisBody(current) {
  if (!WIKIS.some(w => w.id === current)) throw new Error(`unknown wiki id: ${current}`);
  const card = w => `<li class="wiki${w.id === current ? ' here' : ''}${w.soon ? ' soon' : ''}">`
    + (w.id === current ? `<b>${esc(w.name)} Wiki</b><span class="tag">You are here</span>` : `<a href="${esc(w.url)}" rel="noopener"><b>${esc(w.name)} Wiki</b></a>${w.soon ? '<span class="tag">Coming soon</span>' : ''}`)
    + `<p>${esc(w.about)}</p><a class="src" href="${esc(w.source)}" rel="noopener">Source</a></li>`;
  return `<section class="welcome"><h1>Wikis</h1><p>Self-hosted, ad-free wikis generated from each game's own data. They share one look, search and table style.</p></section>
<ul class="wikis">${WIKIS.map(card).join('')}</ul>`;
}
