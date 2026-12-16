#!/usr/bin/env python3
"""Catalogue coherent Lisa/Isaac drawings with nine distinct missing-pose resolutions."""
import hashlib
import json
import math
from collections import Counter, defaultdict
from pathlib import Path

from PIL import Image

ROOT = Path(__file__).resolve().parents[5]
DOC = Path(__file__).resolve().parent
DOC_REL = DOC.relative_to(ROOT)
ART = Path("assets/dossier_curien/motion_2026-12-14_lot11")
MANIFEST = Path("data/assets/dossier_curien_motion_2026-12-14_lot11.json")
HISTORY = [
    Path("data/assets/dossier_curien_motion.json"),
    Path("data/assets/dossier_curien_motion_2026-11-20_lot6.json"),
    Path("data/assets/dossier_curien_motion_2026-12-14_lot7.json"),
    Path("data/assets/dossier_curien_motion_2026-12-14_lot8.json"),
    Path("data/assets/dossier_curien_motion_2026-12-14_lot9.json"),
    Path("data/assets/dossier_curien_motion_2026-12-14_lot10.json"),
]
LEGACY_BY_CHARACTER = {
    "lisa": {"guard", "windup", "contact", "recoil", "walk1", "walk2", "select"},
    "isaac": {"guard", "windup", "contact", "recoil", "select"},
}
NEW_BY_CHARACTER = {
    "lisa": {"recovery", "reload", "crouch", "block", "crouch_guard"},
    "isaac": {"recovery", "walk1", "walk2", "reload"},
}
EMITTER_IDS = {"lisa_contact", "isaac_contact"}
CONSUMPTION = {
    "guard": "Default standing combat art and neutral fallback for this HOTD3/Overkill character.",
    "windup": "Existing special-action preparation before its contact window.",
    "contact": "Existing firing/contact window; the measured firearm muzzle anchors the separate runtime flash without changing action timing or ammunition.",
    "recoil": "Positive stun timer takes precedence over ordinary action art.",
    "recovery": "Existing special-action recovery after the contact window and before the unchanged action duration ends.",
    "reload": "Existing grounded reload action; Lisa inserts one shell at tick 18, Isaac refills at tick 34, with no change to ammunition rules.",
    "crouch": "Grounded down input without action or guard; a dedicated low drawing uses standing-equivalent anatomical scale.",
    "walk1": "Grounded movement with both authored walk drawings available; first existing gait slot.",
    "walk2": "Grounded movement with both authored walk drawings available; second existing gait slot.",
    "block": "Existing standing blocked-impact timer, or stationary standing guard.",
    "crouch_guard": "Grounded down-back input without action; dedicated low-guard drawing.",
    "select": "Selection illustration for this HOTD3/Overkill character, fitted into the existing portrait frame; never selected as combat action art.",
}


def read(path):
    return json.loads((ROOT / path).read_text(encoding="utf-8"))


def write(path, value):
    destination = ROOT / path
    temporary = destination.with_name(destination.name + ".tmp")
    temporary.write_text(json.dumps(value, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    temporary.replace(destination)


def digest(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()


def number(value):
    return isinstance(value, (int, float)) and not isinstance(value, bool) and math.isfinite(value)


def point_inside(point, dimensions, label):
    assert isinstance(point, list) and len(point) == 2, f"{label}: expected two coordinates"
    assert all(number(value) for value in point), f"{label}: non-finite coordinate"
    assert all(0 <= point[axis] <= dimensions[axis] for axis in (0, 1)), f"{label}: point outside native canvas"


def metrics(path, allowed_edges):
    with Image.open(ROOT / path) as image:
        assert image.mode == "RGBA", f"{path}: requires native RGBA"
        alpha = image.getchannel("A")
        visible = alpha.point(lambda value: 255 if value > 127 else 0)
        review = alpha.point(lambda value: 255 if value > 16 else 0)
        minimum, maximum = alpha.getextrema()
        assert minimum == 0 and maximum >= 240 and visible.getbbox(), f"{path}: invalid transparency"
        boxes = [(0, 0, image.width, 1), (image.width - 1, 0, image.width, image.height),
                 (0, image.height - 1, image.width, image.height), (0, 0, 1, image.height)]
        edge_names = ["top", "right", "bottom", "left"]
        edges = dict(zip(edge_names, [sum(visible.crop(box).histogram()[128:]) for box in boxes]))
        review_edges = dict(zip(edge_names, [sum(review.crop(box).histogram()[128:]) for box in boxes]))
        assert all(not count or name in allowed_edges for name, count in edges.items()), f"{path}: unexpected opaque edge contact"
        assert all(not count or name in allowed_edges for name, count in review_edges.items()), f"{path}: reviewed alpha>16 silhouette touches an undeclared edge"
        return {"dimensions": list(image.size), "mode": image.mode, "alpha_extrema": [minimum, maximum],
                "alpha_bbox": list(alpha.getbbox()), "visible_bbox": list(visible.getbbox()),
                "visible_alpha_threshold": 127, "review_bbox_alpha_gt16": list(review.getbbox()),
                "opaque_edge_pixels": edges, "review_edge_pixels_alpha_gt16": review_edges,
                "intentional_portrait_edge_contacts": allowed_edges}


def anatomical_span(pose, dimensions, identity):
    for field in ("head_crown_y_px", "chin_y_px"):
        assert number(pose[field]) and 0 <= pose[field] <= dimensions[1], f"{identity}: invalid {field}"
    if "head_axis_px" in pose:
        axis = pose["head_axis_px"]
        assert isinstance(axis, list) and len(axis) == 2, f"{identity}: head axis requires crown and chin points"
        for index, point in enumerate(axis):
            point_inside(point, dimensions, f"{identity} head axis point {index}")
        span = math.hypot(axis[1][0] - axis[0][0], axis[1][1] - axis[0][1])
        method = "euclidean_head_axis"
    else:
        span = pose["chin_y_px"] - pose["head_crown_y_px"]
        method = "vertical_crown_to_chin"
    assert number(span) and span > 0, f"{identity}: head-landmark span must be positive"
    return span, method


def historical_registry(plan):
    expected = {item["path"]: item["sha256"] for item in plan["historical_manifests"]}
    assert set(expected) == {path.as_posix() for path in HISTORY}, "Unexpected baseline Motion collections"
    active, historical = {}, []
    raw_count = revisions = 0
    for collection in HISTORY:
        collection_hash = digest(ROOT / collection)
        assert collection_hash == expected[collection.as_posix()], f"{collection}: baseline manifest changed"
        historical.append({"path": collection.as_posix(), "sha256": collection_hash})
        for item in read(collection)["assets"]:
            raw_count += 1
            key = item.get("art_id", item["fighter_id"]) + "_" + item["pose"]
            assert digest(ROOT / item["path"]) == item["sha256"], f"{key}: historical native pixels changed"
            if "replaces" in item:
                target = item["replaces"]
                prior = active.get(key)
                assert prior is not None, f"{key}: historical revision has no active target"
                assert item["change_kind"] == "registered_fidelity_revision" and item["counts_as_named_pose_resolution"] is False
                assert set(target) == {"path", "sha256"}
                assert target == {"path": prior["path"], "sha256": prior["sha256"]}, f"{key}: stale historical revision"
                assert item["fighter_id"] == prior["fighter_id"]
                assert item.get("art_id", item["fighter_id"]) == prior.get("art_id", prior["fighter_id"])
                assert item["pose"] == prior["pose"] and item["path"] != prior["path"]
                revisions += 1
            else:
                assert key not in active, f"{key}: undeclared historical Motion duplicate"
            active[key] = item
    assert raw_count == 92 and len(active) == 90 and revisions == 2, "Unexpected pre-lot-11 registry"
    return active, historical, raw_count, revisions



def fidelity_followups(plan):
    sources = {Path(item["path"]).name: item for item in plan["fidelity_followup_sources"]}
    assert set(sources) == {"ROGAN_G_FIDELITY_FOLLOWUP.json", "NARRATIVE_FIDELITE_FOLLOWUPS.json"}
    reviews = {}
    for name, source in sources.items():
        assert digest(ROOT / source["path"]) == source["sha256"], f"{name}: fidelity review changed"
        reviews[name] = read(source["path"])
        assert reviews[name]["source_baseline_commit"] == plan["source_baseline_commit"]
    model = reviews["ROGAN_G_FIDELITY_FOLLOWUP.json"]
    assert model["new_named_pose_resolutions"] == 0 and model["generated_png_count"] == 0
    result = []
    for art_id in ("rogan", "g"):
        targets = [item for item in model["active_inventory"] if item["fighter_id"] == art_id]
        combat = [item for item in targets if item["role"] == "combat_pose"]
        assert len(combat) == (10 if art_id == "rogan" else 11)
        for item in targets:
            assert digest(ROOT / item["path"]) == item["sha256"], f"{item['id']}: audited active source changed"
        result.append({
            "id": art_id + "_base_model_fidelity", "art_id": art_id, "status": "open",
            "category": "base_character_model_fidelity", "counted_as_named_pose_gap": False,
            "source_review": sources["ROGAN_G_FIDELITY_FOLLOWUP.json"],
            "scope": "Review the entire active HOTD1 base model coherently: combat poses, selection portrait and any listed narrative or conditional atlas resources. Do not mix the arcade costume with another release variant.",
            "existing_poses_to_review": sorted(item["pose"] for item in combat),
            "review_targets": targets,
            "conditional_atlas_fallbacks": [item for item in model["conditional_atlas_fallbacks"] if item["fighter_id"] == art_id],
            "observations": [item for item in model["differences"] if item["fighter_id"] in (art_id, "rogan_and_g")],
            "review_limitations": model["review_limitations"],
            "canonical_1_to_1_certified": False,
        })
    narrative = reviews["NARRATIVE_FIDELITE_FOLLOWUPS.json"]
    assert narrative["named_pose_gap_delta"] == 0
    expected_targets = {"lisa": {"hotd3_intro", "hotd3_ending"},
                        "isaac": {"overkill_intro", "overkill_rival", "overkill_ending"}}
    for art_id in ("lisa", "isaac"):
        inspected = [item for item in narrative["entries"] if item["fighter_id"] == art_id]
        targets = [item for item in inspected if item["status"] != "target_character_not_depicted"]
        excluded = [item for item in inspected if item["status"] == "target_character_not_depicted"]
        assert {item["id"] for item in targets} == expected_targets[art_id]
        assert {item["id"] for item in excluded} == ({"hotd3_rival"} if art_id == "lisa" else set())
        for item in inspected:
            assert item["visually_inspected"] is True and item["modified"] is False
            assert item["counts_as_named_pose_resolution"] is False
            assert digest(ROOT / item["path"]) == item["sha256"], f"{item['id']}: audited narrative source changed"
        result.append({
            "id": art_id + "_narrative_fidelity", "art_id": art_id, "status": "open",
            "category": "narrative_illustration_fidelity", "counted_as_named_pose_gap": False,
            "source_review": sources["NARRATIVE_FIDELITE_FOLLOWUPS.json"],
            "scope": "Lisa's existing HOTD3 intro and ending illustrations only; she is absent from the rival image." if art_id == "lisa" else "Isaac's existing Overkill intro, rival and ending illustrations, limited to the details actually visible in each scene.",
            "review_targets": targets, "excluded_reviewed_images": excluded,
            "runtime_selector": narrative["runtime_evidence"]["selector"],
            "later_work": narrative["later_work"],
            "limitations": "The lot-11 combat/selection correction does not update narrative images. Per-image findings restrict which clothing, accessory or firearm mismatches are claimed; no unseen detail or boss fidelity is certified.",
            "canonical_1_to_1_certified": False,
        })
    assert len(result) == 4 and len({item["id"] for item in result}) == 4
    return result


def main():
    plan = read(DOC_REL / "selection_plan.json")
    calibration = read(DOC_REL / "calibration.json")
    receipts = read(DOC_REL / "generation_inputs.json")
    selections = plan["corrections"] + plan["new_named_poses"]
    expected = {item["id"] for item in selections}
    corrections = {item["id"]: item for item in plan["corrections"]}
    by_id = {item["id"]: item for item in receipts["assets"]}
    assert len(selections) == len(expected) == 21 and len(corrections) == 12
    assert expected == {f"{fighter}_{pose}" for fighter in LEGACY_BY_CHARACTER
                        for pose in LEGACY_BY_CHARACTER[fighter] | NEW_BY_CHARACTER[fighter]}
    assert set(corrections) == {f"{fighter}_{pose}" for fighter, poses in LEGACY_BY_CHARACTER.items() for pose in poses}
    assert set(calibration["poses"]) == expected, "Every native drawing needs reviewed calibration"
    assert set(by_id) == expected and len(receipts["assets"]) == 21, "Provenance must cover exactly the selected drawings"
    assert receipts["source_baseline_commit"] == plan["source_baseline_commit"], "Provenance baseline differs from selection plan"
    assert {path.stem for path in (ROOT / ART).glob("*.png")} == expected, "Missing or unregistered lot-11 PNG"
    active, historical, raw_count, registered_revisions = historical_registry(plan)
    assert not expected.intersection(active), "Lot 11 must not silently replace a registered Motion entry"

    reference_source = plan["anatomical_reference_source"]
    assert digest(ROOT / reference_source["path"]) == reference_source["sha256"], "Anatomical reference calibration changed"
    reference_document = read(reference_source["path"])
    reference_baseline = reference_document["references"]
    runtime_source = reference_document["runtime_scale_source"]
    assert digest(ROOT / runtime_source["path"]) == runtime_source["sha256"], "Historical runtime display-scale source changed"
    assert {"lisa", "isaac"} == calibration["references"].keys()
    for reference_id, reference in calibration["references"].items():
        assert digest(ROOT / reference["path"]) == reference["sha256"], f"{reference_id}: calibration reference pixels changed"
        if reference_id in ("lisa", "isaac"):
            for field in ("path", "sha256", "dimensions", "standing_height_px", "head_crown_y_px", "chin_y_px", "head_landmark_span_px"):
                assert reference[field] == reference_baseline[reference_id][field], f"{reference_id}: altered baseline anatomical {field}"
        assert number(reference["head_landmark_span_px"]) and reference["head_landmark_span_px"] > 0
        assert number(reference["standing_height_px"]) and reference["standing_height_px"] > 0
        with Image.open(ROOT / reference["path"]) as image:
            assert list(image.size) == reference["dimensions"], f"{reference_id}: reference dimensions changed"

    assets = []
    for selected in selections:
        identity = selected["id"]
        pose = calibration["poses"][identity]
        receipt = by_id[identity]
        assert "replaces" not in selected and "replaces" not in receipt, f"{identity}: no registered revision in lot 11"
        for field in ("fighter_id", "art_id", "pose"):
            assert selected[field] == pose[field] == receipt[field], f"{identity}: inconsistent {field}"
        assert pose["reference_id"] == selected["art_id"], f"{identity}: use this character's anatomical reference"
        reference = calibration["references"][pose["reference_id"]]
        path = ART / (identity + ".png")
        assert receipt["path"] == path.as_posix()
        assert receipt["change_kind"] == selected["change_kind"]
        assert receipt["counts_as_named_pose_resolution"] is selected["counts_as_named_pose_resolution"]
        snapshots = receipt["generation"]["reference_snapshots"]
        assert set(receipt["references"]) <= {item["preserved_path"] for item in snapshots}, f"{identity}: unrecorded reference"
        for snapshot in snapshots:
            assert digest(ROOT / snapshot["preserved_path"]) == snapshot["sha256"], f"{identity}: generation reference changed"
        native = ROOT / path
        native_hash = digest(native)
        assert native_hash == receipt["qa"]["sha256"] and native.stat().st_size == receipt["qa"]["native_bytes"], f"{identity}: receipt differs from native PNG"
        assert receipt["qa"]["visual_inspection_completed"] is True, f"{identity}: visual review not recorded"
        source = Path(receipt["source_generation_path"])
        compared = source.is_file()
        if compared:
            assert digest(source) == native_hash, f"{identity}: generation pixels changed"
        is_selection = selected["pose"] == "select"
        allowed_edges = pose.get("intentional_portrait_edge_contacts", [])
        assert isinstance(allowed_edges, list) and len(allowed_edges) == len(set(allowed_edges)), f"{identity}: invalid edge declaration"
        assert not allowed_edges or (is_selection and set(allowed_edges) <= {"bottom"}), f"{identity}: only a selection bust may declare a bottom crop"
        if not is_selection:
            assert receipt["qa"]["framing"] == "full_body_and_equipment_inside_canvas", f"{identity}: combat art must retain the full body and equipment"
        measurements = metrics(path, allowed_edges)
        assert measurements["dimensions"] == receipt["qa"]["dimensions"], f"{identity}: native dimensions differ from receipt"
        point_inside(pose["pivot_px"], measurements["dimensions"], f"{identity} pivot")
        assert isinstance(pose["anchors_px"], dict), f"{identity}: expected named anchors"
        for name, point in pose["anchors_px"].items():
            point_inside(point, measurements["dimensions"], f"{identity} anchor {name}")
        span, method = anatomical_span(pose, measurements["dimensions"], identity)
        height = round(reference["standing_height_px"] * span / reference["head_landmark_span_px"], 3)
        assert height > 0
        entry = {
            "id": identity, "fighter_id": selected["fighter_id"], "art_id": selected["art_id"], "pose": selected["pose"],
            "path": path.as_posix(), **measurements, "bytes": native.stat().st_size, "sha256": native_hash,
            "pivot_px": pose["pivot_px"], "standing_height_px": height, "anchors_px": pose["anchors_px"],
            "reference_id": pose["reference_id"], "head_crown_y_px": pose["head_crown_y_px"], "chin_y_px": pose["chin_y_px"],
            "measured_head_landmark_span_px": span, "head_span_method": method,
            "runtime_role": "selection_illustration" if is_selection else "fighter_pose", "change_kind": selected["change_kind"],
            "counts_as_named_pose_resolution": selected["counts_as_named_pose_resolution"],
            "framing": receipt["qa"]["framing"],
            "calibration_used_by_runtime": not is_selection,
            "calibration_notes": "Selection layout fits the native canvas into its existing frame; anatomical scale, pivot and anchors are retained as review data and do not drive portrait layout." if is_selection else f"Reviewed {method} span {span:.3f} px versus the preserved display-scale reference {reference['head_landmark_span_px']} px. Low silhouettes, weapons and canvas bounds do not define standing-equivalent scale.",
            "calibration_provenance": (DOC_REL / "calibration.json").as_posix(),
            "provenance": (DOC_REL / "generation_inputs.json").as_posix(), "provenance_asset_id": identity,
            "references": list(dict.fromkeys([reference["path"], *receipt["references"]])),
            "origin": "generated_imagegen_native", "native_source_compared": compared,
            "native_output_copied_without_pixel_changes": compared,
            "animation_complete": False, "canonical_1_to_1_certified": False,
            "status": "native_pixels_visually_reviewed_runtime_calibration",
            "runtime_consumption": {"selector": "src/dossier_curien/presentation.gd:" + ("illustration" if is_selection else "pose_suffix"), "condition": CONSUMPTION[selected["pose"]]},
        }
        if "head_axis_px" in pose:
            entry["head_axis_px"] = pose["head_axis_px"]
        if "measurement_note" in pose:
            entry["measurement_note"] = pose["measurement_note"]
        if identity in corrections:
            prior = corrections[identity]
            assert selected["change_kind"] == "legacy_fidelity_correction" and selected["counts_as_named_pose_resolution"] is False
            assert selected["pose"] in LEGACY_BY_CHARACTER[selected["art_id"]] and prior["legacy_path"] == f"assets/dossier_curien/saga/{identity}.png"
            legacy = ROOT / prior["legacy_path"]
            assert digest(legacy) == prior["legacy_sha256"] and legacy.stat().st_size == prior["legacy_bytes"], f"{identity}: historical source changed"
            assert path.as_posix() != prior["legacy_path"] and native_hash != prior["legacy_sha256"], f"{identity}: correction requires distinct native art"
            entry["legacy_replacement"] = {"path": prior["legacy_path"], "sha256": prior["legacy_sha256"], "reason": prior["reason"]}
            if "legacy_replacement" in receipt:
                for field in ("path", "sha256"):
                    assert receipt["legacy_replacement"][field] == entry["legacy_replacement"][field], f"{identity}: receipt legacy target differs"
        else:
            assert selected["change_kind"] == "missing_named_pose" and selected["counts_as_named_pose_resolution"] is True
            assert selected["pose"] in NEW_BY_CHARACTER[selected["art_id"]]
        if identity in EMITTER_IDS:
            assert "emitter_px" in pose, f"{identity}: firing contact requires a measured native muzzle"
            point_inside(pose["emitter_px"], measurements["dimensions"], f"{identity} emitter")
            entry["emitter_px"] = pose["emitter_px"]
        else:
            assert "emitter_px" not in pose, f"{identity}: only Lisa/Isaac contact introduces an emitter"
        assets.append(entry)
        active[identity] = entry
    assert len({asset["sha256"] for asset in assets}) == 21, "Each state requires distinct native art"
    portraits = sum(item["pose"] == "select" for item in active.values())
    assert raw_count + len(assets) == 113 and len(active) == 111 and portraits == 5 and registered_revisions == 2
    manifest = {
        "schema_version": 1, "date": "2026-12-14", "repository": "darknigthmare/the-house-of-the-dead-25d",
        "source_commit": plan["source_baseline_commit"], "historical_manifests": historical,
        "scope": "Ten corrected legacy Lisa/Isaac combat drawings, two corrected selection portraits, and nine missing named combat poses. Rogan/G proposals remain deferred. Historical PNGs and manifests remain unchanged; no new fighter or complete animation.",
        "provisional": calibration["provisional"] or not all(asset["native_source_compared"] for asset in assets),
        "summary": {"assets": 21, "bytes": sum(asset["bytes"] for asset in assets), "unique_sha256": 21,
                    "corrected_existing_visuals": 12, "combat_corrections": 10, "selection_portrait_corrections": 2,
                    "revised_registered_visuals": 0, "resolved_named_pose_gaps": 9, "selection_illustrations": 2,
                    "by_origin": {"generated_imagegen_native": 21}},
        "registry_after_lot": {"source_entries": 113, "active_visuals": 111, "registered_revisions": 2,
                               "active_combat_poses": 106, "active_selection_portraits": 5},
        "assets": assets,
    }

    baseline = Path(plan["source_gap_matrix"])
    assert digest(ROOT / baseline) == plan["source_gap_matrix_sha256"], "Baseline gap matrix changed"
    gaps = read(baseline)
    before = gaps["remaining_named_pose_gaps"]
    by_art = defaultdict(dict)
    for asset in assets:
        by_art[asset["art_id"]][asset["pose"]] = asset
    resolved, corrected, seen_characters = [], [], set()
    for character in gaps["characters"]:
        additions = by_art.get(character["id"], {})
        if additions:
            seen_characters.add(character["id"])
        prior_missing = {item["pose"]: item for item in character["missing_poses"]}
        new_poses = set()
        for pose, asset in additions.items():
            if asset["counts_as_named_pose_resolution"]:
                assert pose in prior_missing, f"{asset['id']}: cannot resolve an already-present state"
                new_poses.add(pose)
                resolved.append({"fighter_id": asset["fighter_id"], "art_id": asset["art_id"], "pose": pose,
                                 "legacy_path": prior_missing[pose]["path"], "runtime_path": asset["path"],
                                 "runtime_condition": asset["runtime_consumption"]["condition"], "provenance": asset["provenance"]})
            else:
                assert (pose == "select" and character["portrait_present"]) or (pose in character["present_poses"] and pose not in prior_missing), f"{asset['id']}: correction must identify existing art"
                corrected.append({"id": asset["id"], "fighter_id": asset["fighter_id"], "art_id": asset["art_id"], "pose": pose,
                                  "runtime_path": asset["path"], "legacy_replacement": asset["legacy_replacement"],
                                  "change_kind": "legacy_fidelity_correction", "counts_as_named_pose_resolution": False})
            if pose == "select":
                character["selection_portrait_path"] = asset["path"]
            else:
                character.setdefault("motion_pose_paths", {})[pose] = asset["path"]
        character["missing_poses"] = [item for item in character["missing_poses"] if item["pose"] not in new_poses]
        character["present_poses"] = sorted(set(character["present_poses"]) | new_poses)
        character["two_walk_drawings"] = {"walk1", "walk2"} <= set(character["present_poses"])
        if additions:
            character["two_walk_contacts"] = False
            character["walk_review_note"] = "Two authored gait drawings occupy walk1/walk2: corrected Lisa sources and newly supplied Isaac slots. Opposite foot-contact pairing, intermediate frames and a complete original locomotion clip are not certified by this inventory."
        character["named_pose_matrix_complete"] = not character["missing_poses"]
        character["animation_complete"] = False
    assert seen_characters == {"lisa", "isaac"} and len(resolved) == 9 and len(corrected) == 12
    assert sum(item["pose"] == "select" for item in corrected) == 2
    # Preserve the four historical closures exactly and append the current
    # audits without changing any named-pose presence or resolution count.
    historical_followups = json.loads(json.dumps(gaps.get("fidelity_followups", [])))
    assert len(historical_followups) == 4
    assert all(item["status"] == "addressed_for_listed_poses" for item in historical_followups)
    added_followups = fidelity_followups(plan)
    gaps["fidelity_followups"] = historical_followups + added_followups
    gaps["fidelity_followups_opened_this_lot"] = added_followups
    assert gaps["fidelity_followups"][:4] == read(baseline)["fidelity_followups"]
    assert all(item["counted_as_named_pose_gap"] is False for item in added_followups)
    for deferred in plan["deferred_named_poses"]:
        art_id, pose = deferred.split("_", 1)
        character = next(item for item in gaps["characters"] if item["id"] == art_id)
        assert pose in {item["pose"] for item in character["missing_poses"]}, f"{deferred}: deferred gap was incorrectly closed"
    counter = Counter(item["pose"] for character in gaps["characters"] for item in character["missing_poses"])
    gaps.update({
        "date": "2026-12-14", "source_baseline": baseline.as_posix(), "source_baseline_sha256": digest(ROOT / baseline),
        "prior_remaining_named_pose_gaps": before, "remaining_named_pose_gaps": sum(counter.values()),
        "resolved_named_pose_gaps": gaps["resolved_named_pose_gaps"] + len(resolved),
        "resolved_this_lot": resolved, "corrections_this_lot": corrected,
        "by_pose": dict(sorted(counter.items())), "delta": {"before": before, "after": sum(counter.values()), "resolved": len(resolved)},
        "scope_note": "Nine new Lisa/Isaac combat poses resolve nine historical gaps. Ten legacy combat corrections and two selection-portrait corrections have exact preserved path/hash targets and resolve no gap. The five deferred Rogan/G proposals remain missing. Selection portraits never enter present_poses or the named-pose matrix. No registered Motion entry is replaced by this lot; the two historical Kate revisions and their preserved superseded sources remain recorded. Each character's motion_pose_paths records combat drawings and selection_portrait_path records its selection illustration. Four separately recorded open fidelity tasks cover the Rogan/G base models and the remaining Lisa/Isaac narratives; they do not alter named-pose gap counts. Full animation and canonical fidelity remain separate.",
    })
    gaps["resolved"].extend(resolved)
    assert gaps["delta"] == {"before": 238, "after": 229, "resolved": 9}
    assert gaps["baseline_named_pose_gaps"] == gaps["remaining_named_pose_gaps"] + gaps["resolved_named_pose_gaps"]
    write(MANIFEST, manifest)
    write(DOC_REL / "MANQUANTS.json", gaps)
    print(json.dumps({"assets": 21, "legacy_corrections": 12, "selection_portrait_corrections": 2, "new_poses": 9,
                      "bytes": manifest["summary"]["bytes"], "raw_entries": raw_count + len(assets),
                      "active_visuals": len(active), "registered_revisions": registered_revisions,
                      "gaps": gaps["delta"], "provisional": manifest["provisional"]}))


if __name__ == "__main__":
    main()
