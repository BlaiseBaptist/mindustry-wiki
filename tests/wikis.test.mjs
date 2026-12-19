// Guards the shared list of wikis (gen/wikis.mjs). Identical in every wiki repo (scripts/sync-shared.sh).
import test from 'node:test';
import assert from 'node:assert/strict';
import { WIKIS, WIKIS_NAV, wikisBody, wikisFooterLink } from '../gen/wikis.mjs';

test('every wiki has a unique id, a tailnet URL and a source repo', () => {
  assert.equal(new Set(WIKIS.map(w => w.id)).size, WIKIS.length);
  for (const w of WIKIS) {
    assert.match(w.url, new RegExp(`^https://${w.id}\\.tail2b35ba\\.ts\\.net/$`), w.id);
    assert.match(w.source, /^https:\/\/github\.com\/BlaiseBaptist\/[a-z0-9-]+-wiki$/, w.id);
    assert.ok(w.name && w.about, w.id);
  }
});

test('the wikis page lists every other wiki and marks the current one', () => {
  for (const cur of WIKIS) {
    const html = wikisBody(cur.id);
    for (const w of WIKIS) {
      if (w.id === cur.id) assert.ok(!html.includes(`href="${w.url}"`), `${cur.id} links to itself`);
      else assert.ok(html.includes(`href="${w.url}"`), `${cur.id} misses ${w.id}`);
    }
    assert.equal(html.match(/You are here/g).length, 1);
  }
  assert.throws(() => wikisBody('nope'));
});

test('header and footer point at the wikis page', () => {
  assert.equal(WIKIS_NAV[0], '/wikis/');
  assert.match(wikisFooterLink(), /href="\/wikis\/"/);
});
