import assert from 'node:assert/strict';
import { createHash } from 'node:crypto';
import { existsSync, mkdirSync, mkdtempSync, readFileSync, readdirSync, realpathSync, rmSync, statSync, writeFileSync } from 'node:fs';
import { tmpdir } from 'node:os';
import { dirname, isAbsolute, join, resolve, sep } from 'node:path';
import { fileURLToPath } from 'node:url';
import { inflateSync } from 'node:zlib';

const ROOT = resolve(dirname(fileURLToPath(import.meta.url)), '..');
const MANIFEST = 'data/assets/dossier_curien_motion.json';
const ART_ROOT = 'assets/dossier_curien/motion_2026-11-19';
const COLLECTIONS = [
  { manifest: MANIFEST, artRoot: ART_ROOT },
  { manifest: 'data/assets/dossier_curien_motion_2026-11-20_lot6.json', artRoot: 'assets/dossier_curien/motion_2026-11-20_lot6' },
  { manifest: 'data/assets/dossier_curien_motion_2026-12-14_lot7.json', artRoot: 'assets/dossier_curien/motion_2026-12-14_lot7' },
  { manifest: 'data/assets/dossier_curien_motion_2026-12-14_lot8.json', artRoot: 'assets/dossier_curien/motion_2026-12-14_lot8' },
  { manifest: 'data/assets/dossier_curien_motion_2026-12-14_lot9.json', artRoot: 'assets/dossier_curien/motion_2026-12-14_lot9' },
  { manifest: 'data/assets/dossier_curien_motion_2026-12-14_lot10.json', artRoot: 'assets/dossier_curien/motion_2026-12-14_lot10' },
  { manifest: 'data/assets/dossier_curien_motion_2026-12-14_lot11.json', artRoot: 'assets/dossier_curien/motion_2026-12-14_lot11' },
];
const PNG_SIGNATURE = Buffer.from([137, 80, 78, 71, 13, 10, 26, 10]);
const ensure = (condition, message) => { if (!condition) throw new Error(message); };
const record = value => value !== null && typeof value === 'object' && !Array.isArray(value);
const text = value => typeof value === 'string' && value.trim().length > 0;
const hash = data => createHash('sha256').update(data).digest('hex');
const equal = (a, b) => JSON.stringify(a) === JSON.stringify(b);

function checkedPath(root, value, label, prefix = '') {
  ensure(text(value) && !isAbsolute(value) && !value.includes('\\') && !value.includes('\0')
    && !/^[A-Za-z][A-Za-z0-9+.-]*:/.test(value), `${label}: expected a repository-relative path`);
  ensure(value.split('/').every(part => part && part !== '.' && part !== '..'), `${label}: unsafe path segment`);
  if (prefix) ensure(value.startsWith(prefix + '/'), `${label}: path must stay inside ${prefix}`);
  const path = resolve(root, value);
  ensure(path.startsWith(root + sep), `${label}: path escapes repository`);
  ensure(existsSync(path), `${label}: missing file ${value}`);
  const real = realpathSync(path);
  const boundary = resolve(root, prefix);
  ensure(real.startsWith(boundary + sep), `${label}: symbolic link escapes allowed directory`);
  ensure(statSync(path).isFile(), `${label}: expected a file ${value}`);
  return path;
}

function pngFiles(root, directory = ART_ROOT) {
  const base = resolve(root, directory);
  ensure(existsSync(base), `Missing motion art directory: ${directory}`);
  const result = [];
  for (const entry of readdirSync(base, { withFileTypes: true })) {
    const path = directory + '/' + entry.name;
    ensure(!entry.isSymbolicLink(), `Motion art must be a regular file/directory: ${path}`);
    if (entry.isDirectory()) result.push(...pngFiles(root, path));
    else if (entry.name.toLowerCase().endsWith('.png')) result.push(path);
  }
  return result.sort();
}

function stringArray(value, label, optional = false) {
  if (optional && value === undefined) return [];
  ensure(Array.isArray(value) && value.every(text), `${label}: expected an array of nonempty strings`);
  return value;
}

function rgbaMetrics(data, label, visibleThreshold) {
  ensure(data.length >= 45 && data.subarray(0, 8).equals(PNG_SIGNATURE), `${label}: invalid PNG signature/header`);
  ensure(data.toString('ascii', 12, 16) === 'IHDR' && data.readUInt32BE(8) === 13, `${label}: invalid IHDR`);
  const width = data.readUInt32BE(16), height = data.readUInt32BE(20);
  ensure(width > 0 && height > 0 && width * height <= 32_000_000, `${label}: invalid or excessive image dimensions`);
  ensure(data[24] === 8 && data[25] === 6 && data[26] === 0 && data[27] === 0 && data[28] === 0,
    `${label}: expected non-interlaced 8-bit RGBA PNG`);
  const compressed = [];
  let ended = false;
  for (let offset = 8; offset < data.length;) {
    ensure(offset + 12 <= data.length, `${label}: truncated PNG chunk`);
    const length = data.readUInt32BE(offset);
    ensure(offset + length + 12 <= data.length, `${label}: PNG chunk exceeds file size`);
    const type = data.toString('ascii', offset + 4, offset + 8);
    if (type === 'IDAT') compressed.push(data.subarray(offset + 8, offset + 8 + length));
    offset += length + 12;
    if (type === 'IEND') { ended = true; break; }
  }
  ensure(ended && compressed.length > 0, `${label}: incomplete PNG image data`);
  const stride = width * 4, expected = (stride + 1) * height;
  const raw = inflateSync(Buffer.concat(compressed), { maxOutputLength: expected });
  ensure(raw.length === expected, `${label}: unexpected inflated PNG size`);
  let previous = Buffer.alloc(stride), current = Buffer.alloc(stride), offset = 0;
  let transparent = 0, alphaMin = 255, alphaMax = 0;
  const bounds = [1, visibleThreshold + 1].map(() => [width, height, -1, -1]);
  const paeth = (a, b, c) => {
    const p = a + b - c, pa = Math.abs(p - a), pb = Math.abs(p - b), pc = Math.abs(p - c);
    return pa <= pb && pa <= pc ? a : pb <= pc ? b : c;
  };
  for (let y = 0; y < height; y++) {
    const filter = raw[offset++];
    ensure(filter <= 4, `${label}: invalid PNG row filter`);
    for (let i = 0; i < stride; i++) {
      const left = i >= 4 ? current[i - 4] : 0, above = previous[i], upperLeft = i >= 4 ? previous[i - 4] : 0;
      const add = filter === 0 ? 0 : filter === 1 ? left : filter === 2 ? above : filter === 3 ? ((left + above) >> 1) : paeth(left, above, upperLeft);
      current[i] = (raw[offset++] + add) & 255;
    }
    for (let x = 0; x < width; x++) {
      const alpha = current[x * 4 + 3];
      alphaMin = Math.min(alphaMin, alpha); alphaMax = Math.max(alphaMax, alpha);
      if (alpha === 0) transparent++;
      for (let index = 0; index < bounds.length; index++) {
        if (alpha < (index === 0 ? 1 : visibleThreshold + 1)) continue;
        const box = bounds[index];
        box[0] = Math.min(box[0], x); box[1] = Math.min(box[1], y);
        box[2] = Math.max(box[2], x + 1); box[3] = Math.max(box[3], y + 1);
      }
    }
    [previous, current] = [current, previous];
  }
  ensure(transparent > 0 && alphaMax > visibleThreshold, `${label}: expected visible artwork and true transparency`);
  return { dimensions: [width, height], alpha_extrema: [alphaMin, alphaMax], alpha_bbox: bounds[0], visible_bbox: bounds[1] };
}

const POSES = new Set(['guard','windup','contact','recoil','recovery','jump_rise','jump_fall','crouch','crouch_guard','block','throw','victory','taunt','finish','reload','walk1','walk2','slide_contact','select']);
const point = value => Array.isArray(value) && value.length === 2 && value.every(Number.isFinite);
const within = (value, dimensions) => point(value) && value.every((n,i) => n >= 0 && n <= dimensions[i]);

function validate(data, root, allowProvisional = false, artRoot = ART_ROOT) {
  ensure(record(data) && data.schema_version === 1 && Array.isArray(data.assets) && data.assets.length, 'Motion manifest must contain nonempty schema-1 assets');
  ensure(allowProvisional || data.provisional !== true, 'Provisional motion manifest is not a release validation');
  const keys = new Set(), paths = new Set();
  let totalBytes = 0, correctedExisting = 0, revisedRegistered = 0, namedResolutions = 0, selectionIllustrations = 0;
  for (const asset of data.assets) {
    ensure(record(asset), 'Motion asset must be an object');
    ensure(allowProvisional || asset.provenance_pending !== true, 'Pending provenance cannot pass the release gate');
    const artId = asset.art_id ?? asset.fighter_id;
    ensure(/^[a-z0-9_]+$/.test(asset.fighter_id ?? '') && /^[a-z0-9_]+$/.test(artId ?? '') && POSES.has(asset.pose), 'Invalid fighter, art identity or pose');
    const key = artId + '_' + asset.pose;
    if (asset.pose === 'select') {
      ensure(asset.runtime_role === 'selection_illustration' && asset.counts_as_named_pose_resolution === false && asset.emitter_px === undefined,
        `${key}: selection illustration must stay outside combat-pose resolutions and emitters`);
      selectionIllustrations++;
    }
    ensure(asset.replaces === undefined || asset.change_kind === 'registered_fidelity_revision', `${key}: replacement requires an explicit registered revision`);
    if (asset.change_kind !== undefined) {
      ensure(['legacy_fidelity_correction', 'registered_fidelity_revision', 'missing_named_pose'].includes(asset.change_kind), `${key}: unknown motion change kind`);
      const correction = asset.change_kind !== 'missing_named_pose';
      ensure(asset.counts_as_named_pose_resolution === !correction, `${key}: correction cannot count as a newly resolved pose`);
      if (asset.change_kind === 'legacy_fidelity_correction') {
        ensure(record(asset.legacy_replacement) && asset.legacy_replacement.path !== asset.path, `${key}: correction requires its preserved legacy drawing`);
        const legacy = readFileSync(checkedPath(root, asset.legacy_replacement.path, `${key} legacy reference`, 'assets/dossier_curien'));
        ensure(hash(legacy) === asset.legacy_replacement.sha256, `${key}: legacy drawing SHA-256 mismatch`);
        correctedExisting++;
      } else if (asset.change_kind === 'registered_fidelity_revision') {
        ensure(record(asset.replaces) && equal(Object.keys(asset.replaces).sort(), ['path','sha256']), `${key}: revision requires an exact path/SHA-256 declaration`);
        ensure(asset.replaces.path !== asset.path && COLLECTIONS.some(collection => typeof asset.replaces.path === 'string' && asset.replaces.path.startsWith(collection.artRoot + '/')), `${key}: revision must target a distinct registered Motion source`);
        const previous = readFileSync(checkedPath(root, asset.replaces.path, `${key} revision target`, 'assets/dossier_curien'));
        ensure(typeof asset.replaces.sha256 === 'string' && /^[a-f0-9]{64}$/.test(asset.replaces.sha256) && hash(previous) === asset.replaces.sha256, `${key}: revision target SHA-256 mismatch`);
        correctedExisting++; revisedRegistered++;
      } else namedResolutions++;
    }
    ensure(!keys.has(key), `Duplicate pose: ${key}`); keys.add(key);
    ensure(!paths.has(asset.path), `Duplicate path: ${asset.path}`); paths.add(asset.path);
    ensure(typeof asset.path === 'string' && asset.path.endsWith('.png'), `${key}: expected PNG path`);
    const bytes = readFileSync(checkedPath(root, asset.path, key, artRoot));
    ensure(Number.isSafeInteger(asset.bytes) && asset.bytes === bytes.length, `${key}: byte count mismatch`);
    ensure(typeof asset.sha256 === 'string' && /^[a-f0-9]{64}$/.test(asset.sha256) && hash(bytes) === asset.sha256, `${key}: SHA-256 mismatch`);
    const metrics = rgbaMetrics(bytes, key, 127);
    ensure(point(asset.dimensions) && asset.dimensions.every((n,i) => n === metrics.dimensions[i]), `${key}: dimensions mismatch`);
    ensure(within(asset.pivot_px, asset.dimensions), `${key}: pivot outside image`);
    ensure(Number.isFinite(asset.standing_height_px) && asset.standing_height_px > 0, `${key}: invalid standing anatomical height`);
    if (asset.emitter_px !== undefined) ensure(within(asset.emitter_px, asset.dimensions), `${key}: emitter outside image`);
    if (asset.anchors_px !== undefined) {
      ensure(record(asset.anchors_px), `${key}: anchors must be an object`);
      for (const [name, value] of Object.entries(asset.anchors_px)) ensure(within(value, asset.dimensions), `${key}: anchor ${name} outside image`);
    }
    for (const field of ['visible_bbox','alpha_extrema']) if (asset[field] !== undefined) ensure(equal(asset[field], metrics[field]), `${key}: stale ${field}`);
    if (asset.provenance !== undefined) checkedPath(root, asset.provenance, `${key} provenance`);
    if (asset.references !== undefined) {
      ensure(Array.isArray(asset.references), `${key}: references must be an array`);
      for (const reference of asset.references) checkedPath(root, reference, `${key} reference`);
    }
    totalBytes += bytes.length;
  }
  const actual = pngFiles(root, artRoot);
  ensure(actual.length === paths.size && actual.every(path => paths.has(path)), 'Uncatalogued motion PNG or stale manifest count');
  if (data.summary?.assets !== undefined) ensure(data.summary.assets === keys.size, 'Stale summary.assets');
  if (data.summary?.bytes !== undefined) ensure(data.summary.bytes === totalBytes, 'Stale summary.bytes');
  if (data.summary?.corrected_existing_visuals !== undefined) ensure(data.summary.corrected_existing_visuals === correctedExisting, 'Stale summary.corrected_existing_visuals');
  if (data.summary?.revised_registered_visuals !== undefined) ensure(data.summary.revised_registered_visuals === revisedRegistered, 'Stale summary.revised_registered_visuals');
  if (data.summary?.resolved_named_pose_gaps !== undefined) ensure(data.summary.resolved_named_pose_gaps === namedResolutions, 'Stale summary.resolved_named_pose_gaps');
  if (data.summary?.selection_illustrations !== undefined) ensure(data.summary.selection_illustrations === selectionIllustrations, 'Stale summary.selection_illustrations');
  return { assets: keys.size, bytes: totalBytes };
}

function validateCollections(root, allowProvisional = false) {
  const active = new Map(), paths = new Set(), collections = [];
  let assets = 0, bytes = 0;
  for (const collection of COLLECTIONS) {
    const data = JSON.parse(readFileSync(join(root, collection.manifest), 'utf8'));
    const result = validate(data, root, allowProvisional, collection.artRoot);
    for (const asset of data.assets) {
      const key = (asset.art_id ?? asset.fighter_id) + '_' + asset.pose;
      const previous = active.get(key);
      if (asset.replaces !== undefined) {
        ensure(previous, `Revision target is not active: ${key}`);
        ensure(previous.fighter_id === asset.fighter_id && (previous.art_id ?? previous.fighter_id) === (asset.art_id ?? asset.fighter_id) && previous.pose === asset.pose,
          `Revision changes fighter/art identity or pose: ${key}`);
        ensure(previous.path === asset.replaces.path && previous.sha256 === asset.replaces.sha256, `Revision target is stale or mismatched: ${key}`);
      } else ensure(!previous, `Duplicate pose across motion collections: ${key}`);
      ensure(!paths.has(asset.path), `Duplicate path across motion collections: ${asset.path}`);
      active.set(key, asset); paths.add(asset.path);
    }
    assets += result.assets; bytes += result.bytes;
    collections.push({ manifest: collection.manifest, ...result });
  }
  const activeBytes = [...active.values()].reduce((total, asset) => total + asset.bytes, 0);
  return { assets, active_assets: active.size, superseded_assets: assets-active.size, bytes, active_bytes: activeBytes, collections };
}

function selfTest() {
  const fixture = mkdtempSync(join(tmpdir(), 'hotd-motion-'));
  const path = ART_ROOT + '/linda_block.png';
  const sample = readFileSync(join(ROOT, 'assets/dossier_curien/expansion/zombie_revenge_characters/linda_rotta_base.png'));
  const metrics = rgbaMetrics(sample, 'fixture', 127);
  mkdirSync(join(fixture, ART_ROOT), { recursive: true }); writeFileSync(join(fixture, path), sample);
  const valid = { schema_version: 1, assets: [{ fighter_id:'linda', pose:'block', path, bytes:sample.length, sha256:hash(sample), dimensions:metrics.dimensions, pivot_px:[500,1000], standing_height_px:1000 }] };
  let cases = 0;
  const rejects = (mutate, pattern) => { const candidate = structuredClone(valid); mutate(candidate); assert.throws(() => validate(candidate, fixture), pattern); cases++; };
  try {
    assert.equal(validate(valid, fixture).assets, 1); cases++;
    rejects(data => { data.assets[0].path = ART_ROOT + '/../escape.png'; }, /unsafe path segment/);
    rejects(data => { data.assets[0].sha256 = '0'.repeat(64); }, /SHA-256 mismatch/);
    rejects(data => { data.assets[0].dimensions = [1,1]; }, /dimensions mismatch/);
    rejects(data => { data.assets[0].pivot_px = [-1,1]; }, /pivot outside/);
    rejects(data => { data.assets[0].standing_height_px = 0; }, /anatomical height/);
    rejects(data => { data.assets[0].emitter_px = [0,-1]; }, /emitter outside/);
    rejects(data => { data.assets.push(structuredClone(data.assets[0])); }, /Duplicate pose/);
    rejects(data => { data.provisional = true; }, /Provisional motion manifest/);
    rejects(data => { data.assets[0].provenance_pending = true; }, /Pending provenance/);
    const portrait = structuredClone(valid);
    Object.assign(portrait.assets[0], { pose: 'select', runtime_role: 'selection_illustration', counts_as_named_pose_resolution: false });
    assert.equal(validate(portrait, fixture).assets, 1); cases++;
    portrait.assets[0].counts_as_named_pose_resolution = true;
    assert.throws(() => validate(portrait, fixture), /selection illustration/); cases++;
    const legacyPath = 'assets/dossier_curien/saga/linda_block.png';
    mkdirSync(join(fixture, dirname(legacyPath)), { recursive: true });
    writeFileSync(join(fixture, legacyPath), sample);
    const correction = structuredClone(valid);
    Object.assign(correction.assets[0], { change_kind: 'legacy_fidelity_correction', counts_as_named_pose_resolution: false, legacy_replacement: { path: legacyPath, sha256: hash(sample) } });
    correction.summary = { corrected_existing_visuals: 1, resolved_named_pose_gaps: 0 };
    assert.equal(validate(correction, fixture).assets, 1); cases++;
    for (const [mutate, expected] of [
      [data => { data.assets[0].legacy_replacement.sha256 = '0'.repeat(64); }, /legacy drawing SHA-256 mismatch/],
      [data => { data.assets[0].counts_as_named_pose_resolution = true; }, /correction cannot count/],
      [data => { data.summary.resolved_named_pose_gaps = 1; }, /Stale summary.resolved_named_pose_gaps/],
    ]) {
      const candidate = structuredClone(correction); mutate(candidate);
      assert.throws(() => validate(candidate, fixture), expected); cases++;
    }
    writeFileSync(join(fixture, ART_ROOT, 'undeclared.png'), sample);
    assert.throws(() => validate(valid, fixture), /Uncatalogued motion PNG/); cases++;
    rmSync(join(fixture, ART_ROOT, 'undeclared.png'));
    const addition = structuredClone(valid);
    addition.assets[0].fighter_id = 'rikiya'; addition.assets[0].pose = 'crouch';
    addition.assets[0].path = COLLECTIONS[1].artRoot + '/rikiya_crouch.png';
    mkdirSync(join(fixture, COLLECTIONS[1].artRoot), { recursive: true });
    writeFileSync(join(fixture, addition.assets[0].path), sample);
    assert.throws(() => validate(addition, fixture), /path must stay inside/); cases++;
    assert.equal(validate(addition, fixture, false, COLLECTIONS[1].artRoot).assets, 1); cases++;
    mkdirSync(join(fixture, dirname(MANIFEST)), { recursive: true });
    writeFileSync(join(fixture, MANIFEST), JSON.stringify(valid));
    writeFileSync(join(fixture, COLLECTIONS[1].manifest), JSON.stringify(addition));
    // Future dated collections must participate in both release validation and
    // this fixture; the test must not silently assume only two manifests.
    for (let index = 2; index < COLLECTIONS.length; index++) {
      const collection = COLLECTIONS[index], next = structuredClone(valid);
      next.assets[0].fighter_id = `fixture_${index}`;
      next.assets[0].pose = 'reload';
      next.assets[0].path = collection.artRoot + `/fixture_${index}_reload.png`;
      mkdirSync(join(fixture, collection.artRoot), { recursive: true });
      writeFileSync(join(fixture, next.assets[0].path), sample);
      writeFileSync(join(fixture, collection.manifest), JSON.stringify(next));
    }
    assert.equal(validateCollections(fixture).assets, COLLECTIONS.length); cases++;
    addition.assets[0].fighter_id = 'linda'; addition.assets[0].pose = 'block';
    writeFileSync(join(fixture, COLLECTIONS[1].manifest), JSON.stringify(addition));
    assert.throws(() => validateCollections(fixture), /Duplicate pose across motion collections/); cases++;
    const revision = structuredClone(addition);
    Object.assign(revision.assets[0], { change_kind: 'registered_fidelity_revision', counts_as_named_pose_resolution: false,
      replaces: { path, sha256: hash(sample) } });
    revision.summary = { corrected_existing_visuals: 1, revised_registered_visuals: 1, resolved_named_pose_gaps: 0 };
    const saveRevision = candidate => writeFileSync(join(fixture, COLLECTIONS[1].manifest), JSON.stringify(candidate));
    saveRevision(revision);
    const revised = validateCollections(fixture);
    assert.equal(revised.assets, COLLECTIONS.length);
    assert.equal(revised.active_assets, COLLECTIONS.length-1);
    assert.equal(revised.superseded_assets, 1);
    assert.equal(revised.active_bytes, (COLLECTIONS.length-1)*sample.length); cases++;
    for (const [mutate, pattern] of [
      [data => { data.assets[0].replaces.sha256 = '0'.repeat(64); }, /revision target SHA-256 mismatch/],
      [data => { data.assets[0].replaces.extra = true; }, /exact path\/SHA-256 declaration/],
      [data => { delete data.assets[0].change_kind; }, /explicit registered revision/],
      [data => { delete data.assets[0].replaces; }, /exact path\/SHA-256 declaration/],
      [data => { data.assets[0].counts_as_named_pose_resolution = true; }, /correction cannot count/],
      [data => { data.assets[0].art_id = 'missing_target'; }, /Revision target is not active/],
      [data => { data.assets[0].art_id = 'linda'; data.assets[0].fighter_id = 'other_fighter'; }, /Revision changes fighter\/art identity/],
      [data => { data.assets[0].replaces.path = data.assets[0].path; }, /distinct registered Motion source/],
      [data => { data.assets[0].replaces.path = COLLECTIONS[2].artRoot + '/fixture_2_reload.png'; }, /Revision target is stale or mismatched/],
      [data => { data.summary.revised_registered_visuals = 0; }, /Stale summary.revised_registered_visuals/],
    ]) {
      const candidate = structuredClone(revision); mutate(candidate); saveRevision(candidate);
      assert.throws(() => validateCollections(fixture), pattern); cases++;
    }
    saveRevision(revision);
    // A later revision must target the currently accepted revision, not an
    // older source that still exists on disk with an otherwise valid hash.
    const thirdPath = join(fixture, COLLECTIONS[2].manifest);
    const third = readFileSync(thirdPath);
    const stale = structuredClone(revision);
    stale.assets[0].path = COLLECTIONS[2].artRoot + '/fixture_2_reload.png';
    writeFileSync(thirdPath, JSON.stringify(stale));
    assert.throws(() => validateCollections(fixture), /Revision target is stale or mismatched/); cases++;
    stale.assets[0].replaces = { path: revision.assets[0].path, sha256: revision.assets[0].sha256 };
    writeFileSync(thirdPath, JSON.stringify(stale));
    assert.equal(validateCollections(fixture).superseded_assets, 2); cases++;
    writeFileSync(thirdPath, third);
  } finally { rmSync(fixture, { recursive: true, force: true }); }
  console.log(`SAGA MOTION MANIFEST SELF-TEST: ${cases} cases passed.`);
}

const args = process.argv.slice(2);
ensure(args.length === 0 || (args.length === 1 && ['--self-test','--preview'].includes(args[0])), 'Usage: node scripts/verify_dossier_curien_motion.mjs [--self-test | --preview]');
if (args[0] === '--self-test') selfTest();
else console.log((args[0] === '--preview' ? 'SAGA MOTION DEVELOPMENT PREVIEW (not a release gate): ' : 'SAGA MOTION MANIFEST: ') + JSON.stringify(validateCollections(ROOT, args[0] === '--preview')));
