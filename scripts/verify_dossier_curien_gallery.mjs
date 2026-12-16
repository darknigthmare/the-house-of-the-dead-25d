import assert from 'node:assert/strict';
import { createHash } from 'node:crypto';
import { mkdirSync, mkdtempSync, readFileSync, rmSync, writeFileSync } from 'node:fs';
import { tmpdir } from 'node:os';
import { dirname, join, resolve } from 'node:path';
import { fileURLToPath } from 'node:url';
import { isDeepStrictEqual } from 'node:util';
import { validate } from './verify_dossier_curien_expansion.mjs';

const ROOT = resolve(dirname(fileURLToPath(import.meta.url)), '..');
const BASE_MANIFEST = 'data/assets/dossier_curien_expansion.json';
const ART_ROOT = 'assets/dossier_curien/gallery_2026-11-20';
const LOT2_ART_ROOT = 'assets/dossier_curien/gallery_2026-11-20_lot2';
const LOT3_ART_ROOT = 'assets/dossier_curien/gallery_2026-11-20_lot3';
const LOT4_ART_ROOT = 'assets/dossier_curien/gallery_2026-11-20_lot4';
const LOT5_ART_ROOT = 'assets/dossier_curien/gallery_2026-11-20_lot5';
const LOT6_ART_ROOT = 'assets/dossier_curien/gallery_2026-11-20_lot6';
const SUPPORT_ART_ROOT = 'assets/dossier_curien/support_2026-12-14_lot7';
const SUPPORT_CATEGORIES = new Set(['projectile_asset', 'item_asset', 'hud_asset']);
const COLLECTIONS = [
  { path: 'data/assets/dossier_curien_gallery_2026-11-20.json', artRoot: ART_ROOT },
  { path: 'data/assets/dossier_curien_gallery_2026-11-20_lot2.json', artRoot: LOT2_ART_ROOT },
  { path: 'data/assets/dossier_curien_gallery_2026-11-20_lot3.json', artRoot: LOT3_ART_ROOT },
  { path: 'data/assets/dossier_curien_gallery_2026-11-20_lot4.json', artRoot: LOT4_ART_ROOT },
  { path: 'data/assets/dossier_curien_gallery_2026-11-20_lot5.json', artRoot: LOT5_ART_ROOT },
  { path: 'data/assets/dossier_curien_gallery_2026-11-20_lot6.json', artRoot: LOT6_ART_ROOT },
  { path: 'data/assets/dossier_curien_support_2026-12-14_lot7.json', artRoot: SUPPORT_ART_ROOT },
];
const CATEGORIES = new Set(['character_base', 'npc_base', 'costume_variant', 'character_form', 'boss_base', 'enemy_base', 'dialogue_portrait', ...SUPPORT_CATEGORIES]);
const GAMES = new Set(['hotd', 'hotd1_saturn', 'hotd2', 'hotd3', 'hotd4', 'hotd4_special', 'overkill', 'scarlet_dawn', 'zombie_revenge', 'hotd_ex', 'typing', 'typing2', 'english', 'pinball']);
const ensure = (condition, message) => { if (!condition) throw new Error(message); };
const HUD_BINDING = {
  consumer: 'dossier_curien_ammunition', case_id: 'hotd2', edition_id: '', fighter_ids: ['james', 'gary'], capacity: 6,
};
const HUD_INTEGRATION = 'docs/dossier_curien/saga/production/support_hud_2026-12-14_lot8/integration.json';

function isEpisodeHud(asset) {
  return asset.id === 'hotd2_bullet_round' && asset.path === SUPPORT_ART_ROOT + '/hotd2_bullet_round.png'
    && asset.game === 'hotd2' && asset.category === 'hud_asset'
    && asset.runtime_role === 'bestiary_and_episode_hud' && asset.hud_enabled === true
    && asset.gameplay_enabled === false && asset.integration_status === 'episode_hud'
    && isDeepStrictEqual(asset.hud_binding, HUD_BINDING);
}

function validateGallery(manifest, root, existingIds, artRoot = ART_ROOT) {
  ensure(manifest && Array.isArray(manifest.assets), 'Gallery assets must be an array');
  for (const asset of manifest.assets) {
    ensure(asset && typeof asset === 'object', 'Gallery entry must be an object');
    const label = String(asset.id ?? '(unnamed)');
    ensure(!existingIds.has(asset.id), `${label}: identity already belongs to an earlier collection`);
    ensure(asset.gallery === true, `${label}: gallery-only entry must explicitly use gallery:true`);
    ensure(asset.playable === false, `${label}: static gallery art cannot add a playable fighter or costume`);
    ensure(asset.animation_complete === false, `${label}: static gallery art cannot claim complete animation`);
    const episodeHud = isEpisodeHud(asset);
    ensure(asset.runtime_role === 'bestiary' || episodeHud, `${label}: static gallery art must use the bestiary runtime role or the exact reviewed episode HUD binding`);
    const supportAsset = SUPPORT_CATEGORIES.has(asset.category);
    ensure(artRoot !== SUPPORT_ART_ROOT || supportAsset, `${label}: support collection must contain objects, projectiles or HUD art`);
    if (supportAsset) {
      ensure(artRoot === SUPPORT_ART_ROOT, `${label}: support art must use its own collection`);
      ensure(asset.gameplay_enabled === false && (episodeHud || (asset.integration_status === 'archive_only' && asset.hud_enabled !== true)), `${label}: support art must remain archive-only unless its exact read-only HUD binding is reviewed`);
    }
  }
  const result = validate(manifest, root, { artRoot, categories: CATEGORIES, games: GAMES });
  ensure(manifest.summary && typeof manifest.summary === 'object', 'Gallery summary is required');
  for (const [key, expected] of Object.entries({ assets: result.assets, gallery_entries: result.gallery, bytes: result.bytes, playable_added: 0, animation_complete: 0 })) {
    ensure(manifest.summary[key] === expected, `Gallery summary.${key} is missing or stale`);
  }
  if (artRoot === SUPPORT_ART_ROOT) {
    ensure(manifest.summary.support_entries === result.gallery && manifest.summary.characters_added === 0 && manifest.summary.gameplay_assets_added === 0, 'Support summary must separate archival art from characters and active gameplay');
    const hudCount = manifest.assets.filter(isEpisodeHud).length;
    ensure(manifest.summary.hud_assets_enabled === hudCount && manifest.summary.archive_only_entries === result.gallery - hudCount, 'Support summary must distinguish the active HUD display from archive-only entries');
    if (hudCount > 0) {
      ensure(manifest.runtime_input?.path === HUD_INTEGRATION, 'Support runtime receipt must use its reviewed integration record');
      const bytes = readFileSync(join(root, HUD_INTEGRATION));
      const sha = createHash('sha256').update(bytes).digest('hex');
      ensure(manifest.runtime_input.sha256 === sha, 'Support runtime receipt SHA-256 mismatch');
      const receipt = JSON.parse(bytes.toString('utf8'));
      ensure(receipt.schema_version === 1 && Array.isArray(receipt.assets) && receipt.assets.length === 1, 'Support runtime receipt must bind exactly one reviewed HUD asset');
      const bound = manifest.assets.find(isEpisodeHud);
      ensure(bound.integration_provenance === HUD_INTEGRATION && bound.integration_sha256 === sha, 'Support HUD provenance does not match the reviewed receipt');
      for (const field of ['id', 'runtime_role', 'gameplay_enabled', 'hud_enabled', 'integration_status', 'hud_binding']) {
        ensure(isDeepStrictEqual(receipt.assets[0][field], bound[field]), `Support runtime receipt differs on ${field}`);
      }
    }
  }
  if (manifest.production_receipts !== undefined) {
    ensure(Array.isArray(manifest.production_receipts) && manifest.production_receipts.length > 0, 'Gallery production receipts must be a nonempty array');
    const provenance = new Set(manifest.assets.map(asset => asset.provenance));
    const declared = new Map(manifest.assets.map(asset => [asset.id, asset]));
    const covered = new Set();
    for (const receipt of manifest.production_receipts) {
      // validate() already checked every declared provenance path and real path.
      ensure(receipt && provenance.has(receipt.path), 'Gallery receipt must identify a declared production source');
      const bytes = readFileSync(join(root, receipt.path));
      ensure(createHash('sha256').update(bytes).digest('hex') === receipt.sha256, `Gallery receipt SHA-256 mismatch: ${receipt.path}`);
      const source = JSON.parse(bytes.toString('utf8'));
      ensure(source && Array.isArray(source.assets) && source.assets.length > 0 && receipt.assets === source.assets.length, `Gallery receipt asset count is invalid: ${receipt.path}`);
      for (const asset of source.assets) {
        ensure(asset && !covered.has(asset.id) && declared.get(asset.id)?.provenance === receipt.path && isDeepStrictEqual(declared.get(asset.id), asset), `Gallery receipt row differs from the delivered subject: ${String(asset?.id)}`);
        covered.add(asset.id);
      }
    }
    ensure(covered.size === manifest.assets.length, 'Gallery production receipts must cover every delivered subject');
  }
  return result;
}

function validateCollections(collections, root, existingIds) {
  const ids = new Set(existingIds);
  return collections.map(({ manifest, artRoot }) => {
    const result = validateGallery(manifest, root, ids, artRoot);
    for (const asset of manifest.assets) ids.add(asset.id);
    return result;
  });
}

function selfTest() {
  const base = JSON.parse(readFileSync(join(ROOT, BASE_MANIFEST), 'utf8'));
  const original = base.assets.find(asset => asset.id === 'linda_rotta');
  const sample = readFileSync(join(ROOT, original.path));
  const fixture = mkdtempSync(join(tmpdir(), 'hotd-gallery-'));
  const asset = structuredClone(original);
  Object.assign(asset, {
    id: 'test_gallery_npc', name: 'Test PNJ', game: 'overkill', game_label: 'The House of the Dead: Overkill',
    category: 'npc_base', path: ART_ROOT + '/test_gallery_npc.png', gallery: true,
    playable: false, animation_complete: false, runtime_role: 'bestiary',
    provenance: 'proof/production.json', references: ['proof/reference.png'],
  });
  mkdirSync(join(fixture, ART_ROOT), { recursive: true });
  mkdirSync(join(fixture, 'proof'));
  writeFileSync(join(fixture, asset.path), sample);
  writeFileSync(join(fixture, asset.references[0]), sample);
  writeFileSync(join(fixture, asset.provenance), '{}\n');
  const existingIds = new Set(base.assets.map(entry => entry.id));
  const valid = { schema_version: 1, assets: [asset], summary: { assets: 1, gallery_entries: 1, bytes: sample.length, playable_added: 0, animation_complete: 0 } };
  let cases = 0;
  const rejects = (name, mutate, expected) => {
    const candidate = structuredClone(valid);
    mutate(candidate);
    assert.throws(() => validateGallery(candidate, fixture, existingIds), expected, name);
    cases++;
  };
  try {
    assert.equal(validateGallery(valid, fixture, existingIds).gallery, 1); cases++;
    const costume = structuredClone(valid);
    costume.assets[0].category = 'costume_variant'; costume.assets[0].game = 'hotd3';
    assert.equal(validateGallery(costume, fixture, existingIds).gallery, 1); cases++;
    rejects('existing gallery identity', data => { data.assets[0].id = 'linda_rotta'; }, /already belongs/);
    rejects('playable static image', data => { data.assets[0].playable = true; }, /cannot add a playable/);
    rejects('unmarked gallery image', data => { delete data.assets[0].gallery; }, /gallery:true/);
    rejects('false complete animation', data => { data.assets[0].animation_complete = true; }, /cannot claim complete/);
    rejects('combat runtime role', data => { data.assets[0].runtime_role = 'fighter'; }, /bestiary runtime role/);
    rejects('unsafe image path', data => { data.assets[0].path = ART_ROOT + '/../escape.png'; }, /unsafe path segment/);
    rejects('foreign art collection', data => { data.assets[0].path = original.path; }, /path must stay inside/);
    rejects('unknown game', data => { data.assets[0].game = 'invented_game'; }, /unsupported gallery game/);
    rejects('stale gallery total', data => { data.summary.gallery_entries = 2; }, /gallery_entries/);
    rejects('false playable summary', data => { data.summary.playable_added = 1; }, /playable_added/);
    rejects('changed image bytes', data => { data.assets[0].sha256 = '0'.repeat(64); }, /SHA-256 mismatch/);
    rejects('missing production receipt', data => { data.assets[0].provenance = 'proof/missing.json'; }, /missing file/);
    const later = structuredClone(valid);
    Object.assign(later.assets[0], { id: 'later_gallery_costume', category: 'costume_variant', game: 'typing', path: LOT2_ART_ROOT + '/later_gallery_costume.png' });
    mkdirSync(join(fixture, LOT2_ART_ROOT), { recursive: true });
    writeFileSync(join(fixture, later.assets[0].path), sample);
    const newest = structuredClone(valid);
    Object.assign(newest.assets[0], { id: 'newest_gallery_costume', category: 'costume_variant', game: 'hotd4_special', path: LOT3_ART_ROOT + '/newest_gallery_costume.png' });
    mkdirSync(join(fixture, LOT3_ART_ROOT), { recursive: true });
    writeFileSync(join(fixture, newest.assets[0].path), sample);
    const fourth = structuredClone(valid);
    Object.assign(fourth.assets[0], { id: 'fourth_gallery_form', category: 'character_form', game: 'overkill', path: LOT4_ART_ROOT + '/fourth_gallery_form.png' });
    mkdirSync(join(fixture, LOT4_ART_ROOT), { recursive: true });
    writeFileSync(join(fixture, fourth.assets[0].path), sample);
    const fifth = structuredClone(valid);
    Object.assign(fifth.assets[0], { id: 'fifth_gallery_costume', category: 'costume_variant', game: 'typing2', path: LOT5_ART_ROOT + '/fifth_gallery_costume.png' });
    mkdirSync(join(fixture, LOT5_ART_ROOT), { recursive: true });
    writeFileSync(join(fixture, fifth.assets[0].path), sample);
    const sixth = structuredClone(valid);
    Object.assign(sixth.assets[0], { id: 'sixth_gallery_costume', category: 'costume_variant', game: 'hotd1_saturn', path: LOT6_ART_ROOT + '/sixth_gallery_costume.png' });
    mkdirSync(join(fixture, LOT6_ART_ROOT), { recursive: true });
    writeFileSync(join(fixture, sixth.assets[0].path), sample);
    const batches = [{ manifest: valid, artRoot: ART_ROOT }, { manifest: later, artRoot: LOT2_ART_ROOT }, { manifest: newest, artRoot: LOT3_ART_ROOT }, { manifest: fourth, artRoot: LOT4_ART_ROOT }, { manifest: fifth, artRoot: LOT5_ART_ROOT }, { manifest: sixth, artRoot: LOT6_ART_ROOT }];
    assert.equal(validateCollections(batches, fixture, existingIds).reduce((sum, result) => sum + result.gallery, 0), 6); cases++;
    const collision = structuredClone(batches);
    collision[1].manifest.assets[0].id = valid.assets[0].id;
    assert.throws(() => validateCollections(collision, fixture, existingIds), /already belongs/, 'Duplicate across successive gallery batches'); cases++;
    const wrongRoot = structuredClone(batches);
    wrongRoot[1].manifest.assets[0].path = valid.assets[0].path;
    assert.throws(() => validateCollections(wrongRoot, fixture, existingIds), /path must stay inside/, 'Later batch cannot borrow a previous art root'); cases++;
    const newestCollision = structuredClone(batches);
    newestCollision[2].manifest.assets[0].id = later.assets[0].id;
    assert.throws(() => validateCollections(newestCollision, fixture, existingIds), /already belongs/, 'Third batch cannot replace an identity from the second batch'); cases++;
    const newestWrongRoot = structuredClone(batches);
    newestWrongRoot[2].manifest.assets[0].path = later.assets[0].path;
    assert.throws(() => validateCollections(newestWrongRoot, fixture, existingIds), /path must stay inside/, 'Third batch cannot borrow the second batch art root'); cases++;
    const newestPlayable = structuredClone(batches);
    newestPlayable[2].manifest.assets[0].playable = true;
    assert.throws(() => validateCollections(newestPlayable, fixture, existingIds), /cannot add a playable/, 'Later costume remains a static gallery card'); cases++;
    const fourthCollision = structuredClone(batches);
    fourthCollision[3].manifest.assets[0].id = newest.assets[0].id;
    assert.throws(() => validateCollections(fourthCollision, fixture, existingIds), /already belongs/, 'Fourth batch cannot replace an identity from the third batch'); cases++;
    const fourthWrongRoot = structuredClone(batches);
    fourthWrongRoot[3].manifest.assets[0].path = newest.assets[0].path;
    assert.throws(() => validateCollections(fourthWrongRoot, fixture, existingIds), /path must stay inside/, 'Fourth batch cannot borrow the third batch art root'); cases++;
    const fourthPlayable = structuredClone(batches);
    fourthPlayable[3].manifest.assets[0].playable = true;
    assert.throws(() => validateCollections(fourthPlayable, fixture, existingIds), /cannot add a playable/, 'A character form remains a static gallery card'); cases++;
    const fifthCollision = structuredClone(batches);
    fifthCollision[4].manifest.assets[0].id = fourth.assets[0].id;
    assert.throws(() => validateCollections(fifthCollision, fixture, existingIds), /already belongs/, 'Fifth batch cannot replace an identity from the fourth batch'); cases++;
    const fifthWrongRoot = structuredClone(batches);
    fifthWrongRoot[4].manifest.assets[0].path = fourth.assets[0].path;
    assert.throws(() => validateCollections(fifthWrongRoot, fixture, existingIds), /path must stay inside/, 'Fifth batch cannot borrow the fourth batch art root'); cases++;
    const fifthPlayable = structuredClone(batches);
    fifthPlayable[4].manifest.assets[0].playable = true;
    assert.throws(() => validateCollections(fifthPlayable, fixture, existingIds), /cannot add a playable/, 'A later equipment study remains a static gallery card'); cases++;
    const sixthCollision = structuredClone(batches);
    sixthCollision[5].manifest.assets[0].id = fifth.assets[0].id;
    assert.throws(() => validateCollections(sixthCollision, fixture, existingIds), /already belongs/, 'Sixth batch cannot replace an identity from the fifth batch'); cases++;
    const sixthWrongRoot = structuredClone(batches);
    sixthWrongRoot[5].manifest.assets[0].path = fifth.assets[0].path;
    assert.throws(() => validateCollections(sixthWrongRoot, fixture, existingIds), /path must stay inside/, 'Sixth batch cannot borrow the fifth batch art root'); cases++;
    const sixthPlayable = structuredClone(batches);
    sixthPlayable[5].manifest.assets[0].playable = true;
    assert.throws(() => validateCollections(sixthPlayable, fixture, existingIds), /cannot add a playable/, 'A Saturn Mode gallery study does not become an equipped costume'); cases++;
    const support = structuredClone(valid);
    Object.assign(support.assets[0], { id: 'test_support_item', category: 'item_asset', game: 'hotd2', path: SUPPORT_ART_ROOT + '/test_support_item.png', gameplay_enabled: false, integration_status: 'archive_only' });
    Object.assign(support.summary, { support_entries: 1, characters_added: 0, gameplay_assets_added: 0, hud_assets_enabled: 0, archive_only_entries: 1 });
    mkdirSync(join(fixture, SUPPORT_ART_ROOT), { recursive: true });
    writeFileSync(join(fixture, support.assets[0].path), sample);
    for (const category of SUPPORT_CATEGORIES) {
      const candidate = structuredClone(support);
      candidate.assets[0].category = category;
      assert.equal(validateCollections([...batches, { manifest: candidate, artRoot: SUPPORT_ART_ROOT }], fixture, existingIds).at(-1).gallery, 1, 'Support categories append to historical gallery collections'); cases++;
    }
    for (const [name, mutate, expected] of [
      ['active support art', data => { data.assets[0].gameplay_enabled = true; }, /archive-only/],
      ['implicit support integration', data => { delete data.assets[0].integration_status; }, /archive-only/],
      ['support counted as a character', data => { data.summary.characters_added = 1; }, /Support summary/],
      ['character hidden in support collection', data => { data.assets[0].category = 'character_base'; }, /support collection/],
      ['support replaces historical subject', data => { data.assets[0].id = valid.assets[0].id; }, /already belongs/],
      ['support borrows historical artwork', data => { data.assets[0].path = valid.assets[0].path; }, /path must stay inside/],
    ]) {
      const candidate = structuredClone(support);
      mutate(candidate);
      assert.throws(() => validateCollections([...batches, { manifest: candidate, artRoot: SUPPORT_ART_ROOT }], fixture, existingIds), expected, name); cases++;
    }
    const hud = structuredClone(support);
    Object.assign(hud.assets[0], {
      id: 'hotd2_bullet_round', category: 'hud_asset', path: SUPPORT_ART_ROOT + '/hotd2_bullet_round.png',
      runtime_role: 'bestiary_and_episode_hud', integration_status: 'episode_hud', hud_enabled: true, hud_binding: HUD_BINDING,
    });
    Object.assign(hud.summary, { hud_assets_enabled: 1, archive_only_entries: 0 });
    const hudReceipt = Buffer.from(JSON.stringify({ schema_version: 1, assets: [hud.assets[0]] }));
    const hudReceiptSha = createHash('sha256').update(hudReceipt).digest('hex');
    hud.runtime_input = { path: HUD_INTEGRATION, sha256: hudReceiptSha };
    Object.assign(hud.assets[0], { integration_provenance: HUD_INTEGRATION, integration_sha256: hudReceiptSha });
    mkdirSync(dirname(join(fixture, HUD_INTEGRATION)), { recursive: true });
    writeFileSync(join(fixture, HUD_INTEGRATION), hudReceipt);
    rmSync(join(fixture, support.assets[0].path));
    writeFileSync(join(fixture, hud.assets[0].path), sample);
    assert.equal(validateCollections([...batches, { manifest: hud, artRoot: SUPPORT_ART_ROOT }], fixture, existingIds).at(-1).gallery, 1, 'The reviewed HOTD2 ammo binding remains a non-playable gallery card'); cases++;
    for (const [name, mutate] of [
      ['different episode', data => { data.assets[0].hud_binding.case_id = 'scarlet'; }],
      ['derived edition', data => { data.assets[0].hud_binding.edition_id = 'remake2'; }],
      ['guest fighter', data => { data.assets[0].hud_binding.fighter_ids.push('rogan'); }],
      ['Original Mode capacity', data => { data.assets[0].hud_binding.capacity = 8; }],
      ['unknown consumer', data => { data.assets[0].hud_binding.consumer = 'rail_shooter'; }],
      ['other support identity', data => { data.assets[0].id = 'hotd2_life_flame'; }],
      ['unreviewed role', data => { data.assets[0].runtime_role = 'bestiary'; }],
      ['active item effects', data => { data.assets[0].gameplay_enabled = true; }],
      ['missing explicit HUD enable', data => { delete data.assets[0].hud_enabled; }],
      ['stale active HUD summary', data => { data.summary.hud_assets_enabled = 0; }],
      ['stale integration receipt', data => { data.runtime_input.sha256 = '0'.repeat(64); }],
    ]) {
      const candidate = structuredClone(hud);
      mutate(candidate);
      assert.throws(() => validateCollections([...batches, { manifest: candidate, artRoot: SUPPORT_ART_ROOT }], fixture, existingIds), /runtime role|archive-only|Support summary|receipt/, name); cases++;
    }
    const proof = Buffer.from(JSON.stringify({ assets: valid.assets }));
    writeFileSync(join(fixture, asset.provenance), proof);
    const withReceipt = structuredClone(valid);
    withReceipt.production_receipts = [{ path: asset.provenance, sha256: createHash('sha256').update(proof).digest('hex'), assets: 1 }];
    assert.equal(validateGallery(withReceipt, fixture, existingIds).gallery, 1); cases++;
    const staleReceipt = structuredClone(withReceipt);
    staleReceipt.production_receipts[0].sha256 = '0'.repeat(64);
    assert.throws(() => validateGallery(staleReceipt, fixture, existingIds), /receipt SHA-256 mismatch/, 'Changed production receipt bytes'); cases++;
    const divergentSubject = structuredClone(withReceipt);
    divergentSubject.assets[0].name = 'Different delivered identity';
    assert.throws(() => validateGallery(divergentSubject, fixture, existingIds), /receipt row differs/, 'Merged manifest must preserve the source receipt row'); cases++;
    writeFileSync(join(fixture, ART_ROOT, 'uncatalogued.png'), sample);
    assert.throws(() => validateGallery(valid, fixture, existingIds), /Uncatalogued expansion PNG/); cases++;
  } finally {
    rmSync(fixture, { recursive: true, force: true });
  }
  console.log(`DOSSIER CURIEN GALLERY SELF-TEST: ${cases} cases passed.`);
}

const args = process.argv.slice(2);
ensure(args.length === 0 || (args.length === 1 && args[0] === '--self-test'), 'Usage: node scripts/verify_dossier_curien_gallery.mjs [--self-test]');
if (args[0] === '--self-test') selfTest();
else {
  const existing = JSON.parse(readFileSync(join(ROOT, BASE_MANIFEST), 'utf8'));
  const collections = COLLECTIONS.map(({ path, artRoot }) => ({ manifest: JSON.parse(readFileSync(join(ROOT, path), 'utf8')), artRoot }));
  const results = validateCollections(collections, ROOT, new Set(existing.assets.map(asset => asset.id)));
  for (let index = 0; index < results.length; index++) {
    const result = results[index];
    console.log(`DOSSIER CURIEN GALLERY VERIFIED (${COLLECTIONS[index].path}): ${result.assets} PNGs, ${result.gallery} non-playable gallery entries, ${result.bytes} bytes; hashes, RGBA bounds, provenance, distinct identities and paths verified.`);
  }
  console.log(`DOSSIER CURIEN GALLERY COLLECTIONS: ${results.length} batches, ${results.reduce((sum, result) => sum + result.gallery, 0)} distinct non-playable entries.`);
}
