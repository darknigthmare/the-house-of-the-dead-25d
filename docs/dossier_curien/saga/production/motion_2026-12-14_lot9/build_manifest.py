#!/usr/bin/env python3
"""Catalogue unchanged native PNGs with exact registered-revision targets."""
import hashlib
import json
from collections import Counter, defaultdict
from pathlib import Path

from PIL import Image

ROOT = Path(__file__).resolve().parents[5]
DOC = Path(__file__).resolve().parent
DOC_REL = DOC.relative_to(ROOT)
ART = Path("assets/dossier_curien/motion_2026-12-14_lot9")
MANIFEST = Path("data/assets/dossier_curien_motion_2026-12-14_lot9.json")
HISTORY = [
    Path("data/assets/dossier_curien_motion.json"),
    Path("data/assets/dossier_curien_motion_2026-11-20_lot6.json"),
    Path("data/assets/dossier_curien_motion_2026-12-14_lot7.json"),
    Path("data/assets/dossier_curien_motion_2026-12-14_lot8.json"),
]
CONSUMPTION = {
    "recovery": "Existing special recovery outside contact windows; no change to ammunition or action duration.",
    "reload": "Existing reload action until its final timing tick; no early ammunition refill.",
    "crouch": "Grounded down input without action, using anatomical standing-equivalent scale.",
    "crouch_guard": "Grounded down-back input without action; dedicated low guard.",
    "block": "Existing standing blocked-impact timer, or stationary standing guard.",
    "walk1": "First authored walking slot during grounded movement.",
    "walk2": "Second authored walking slot during grounded movement.",
}


def read(path):
    return json.loads((ROOT / path).read_text(encoding="utf-8"))


def write(path, value):
    (ROOT / path).write_text(json.dumps(value, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")


def digest(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()


def metrics(path):
    with Image.open(ROOT / path) as image:
        assert image.mode == "RGBA", f"{path}: requires native RGBA"
        alpha = image.getchannel("A")
        visible = alpha.point(lambda value: 255 if value > 127 else 0)
        review = alpha.point(lambda value: 255 if value > 16 else 0)
        minimum, maximum = alpha.getextrema()
        assert minimum == 0 and maximum >= 240 and visible.getbbox(), f"{path}: invalid transparency"
        boxes = [(0, 0, image.width, 1), (image.width - 1, 0, image.width, image.height),
                 (0, image.height - 1, image.width, image.height), (0, 0, 1, image.height)]
        edges = dict(zip(["top", "right", "bottom", "left"],
                         [sum(visible.crop(box).histogram()[128:]) for box in boxes]))
        assert not any(edges.values()), f"{path}: unexpected opaque edge contact"
        return {"dimensions": list(image.size), "mode": image.mode, "alpha_extrema": [minimum, maximum],
                "alpha_bbox": list(alpha.getbbox()), "visible_bbox": list(visible.getbbox()),
                "visible_alpha_threshold": 127, "review_bbox_alpha_gt16": list(review.getbbox()),
                "opaque_edge_pixels": edges}


def main():
    plan = read(DOC_REL / "selection_plan.json")
    calibration = read(DOC_REL / "calibration.json")
    receipts = read(DOC_REL / "generation_inputs.json")
    selections = plan["revisions"] + plan["new_named_poses"]
    expected = {item["id"] for item in selections}
    revisions = {item["id"]: item for item in plan["revisions"]}
    by_id = {item["id"]: item for item in receipts["assets"]}
    assert len(expected) == 14 and len(revisions) == 2
    assert set(calibration["poses"]) == expected, "Every native drawing needs reviewed calibration"
    assert set(by_id) == expected and len(receipts["assets"]) == 14, "Provenance must cover exactly the selected drawings"
    assert {path.stem for path in (ROOT / ART).glob("*.png")} == expected, "Missing or unregistered lot-9 PNG"
    active = {}
    historical = []
    for collection in HISTORY:
        historical.append({"path": collection.as_posix(), "sha256": digest(ROOT / collection)})
        for item in read(collection)["assets"]:
            key = item.get("art_id", item["fighter_id"]) + "_" + item["pose"]
            assert key not in active, "This baseline predates registered revisions"
            active[key] = item
    assert len(active) == 60
    for reference in calibration["references"].values():
        assert digest(ROOT / reference["path"]) == reference["sha256"], "Calibration reference changed"
    assets = []
    for selected in selections:
        identity = selected["id"]
        pose = calibration["poses"][identity]
        receipt = by_id[identity]
        reference = calibration["references"][pose["reference_id"]]
        path = ART / (identity + ".png")
        for field in ["fighter_id", "art_id", "pose"]:
            assert selected[field] == pose[field] == receipt[field], f"{identity}: inconsistent {field}"
        assert receipt["path"] == path.as_posix()
        assert receipt["change_kind"] == selected["change_kind"]
        assert receipt["counts_as_named_pose_resolution"] == selected["counts_as_named_pose_resolution"]
        native = ROOT / path
        native_hash = digest(native)
        assert native_hash == receipt["qa"]["sha256"] and native.stat().st_size == receipt["qa"]["native_bytes"], f"{identity}: receipt differs from native PNG"
        source = Path(receipt["source_generation_path"])
        compared = source.is_file()
        if compared:
            assert digest(source) == native_hash, f"{identity}: generation pixels changed"
        span = pose["chin_y_px"] - pose["head_crown_y_px"]
        assert span > 0
        height = round(reference["standing_height_px"] * span / reference["head_landmark_span_px"], 3)
        entry = {
            "id": identity, "fighter_id": selected["fighter_id"], "art_id": selected["art_id"], "pose": selected["pose"],
            "path": path.as_posix(), **metrics(path), "bytes": native.stat().st_size, "sha256": native_hash,
            "pivot_px": pose["pivot_px"], "standing_height_px": height, "anchors_px": pose["anchors_px"],
            "runtime_role": "fighter_pose", "change_kind": selected["change_kind"],
            "counts_as_named_pose_resolution": selected["counts_as_named_pose_resolution"],
            "calibration_used_by_runtime": True,
            "calibration_notes": f"Manual crown-to-chin/mask span {span} px versus reference {reference['head_landmark_span_px']} px. Low silhouettes, weapons and projecting horns do not define standing-equivalent scale.",
            "calibration_provenance": (DOC_REL / "calibration.json").as_posix(),
            "provenance": (DOC_REL / "generation_inputs.json").as_posix(), "provenance_asset_id": identity,
            "references": list(dict.fromkeys([reference["path"], *receipt["references"]])),
            "origin": "generated_imagegen_native", "native_source_compared": compared,
            "native_output_copied_without_pixel_changes": compared,
            "animation_complete": False, "canonical_1_to_1_certified": False,
            "status": "native_pixels_visually_reviewed_runtime_calibration",
            "runtime_consumption": {"selector": "src/dossier_curien/presentation.gd:pose_suffix", "condition": CONSUMPTION[selected["pose"]]},
        }
        assert "emitter_px" not in pose, "This lot adds no firing contact or emitter"
        if entry["art_id"] == "magician":
            entry["movement_adaptation"] = "Floating movement phase mapped to the existing walk1/walk2 selector; no change to altitude, jump or collision rules."
            entry["runtime_consumption"]["condition"] += " The drawing depicts an adapted floating phase, not a certified original ground-contact frame."
        if identity in revisions:
            target = revisions[identity]["replaces"]
            prior = active[identity]
            assert set(target) == {"path", "sha256"}
            assert target["path"] == prior["path"] and target["sha256"] == prior["sha256"]
            assert prior["fighter_id"] == entry["fighter_id"] and prior.get("art_id", prior["fighter_id"]) == entry["art_id"] and prior["pose"] == entry["pose"]
            assert digest(ROOT / target["path"]) == target["sha256"], f"{identity}: preserved source changed"
            assert entry["path"] != target["path"] and entry["sha256"] != target["sha256"], "Fidelity revision needs a distinct reviewed drawing"
            entry["replaces"] = target
            entry["revision_reason"] = revisions[identity]["reason"]
        else:
            assert identity not in active, f"{identity}: cannot label existing registered art as a new missing pose"
        assets.append(entry)
        active[identity] = entry
    assert len({asset["sha256"] for asset in assets}) == 14
    assert len(active) == 72 and sum(item["pose"] == "select" for item in active.values()) == 1
    manifest = {
        "schema_version": 1, "date": "2026-12-14", "repository": "darknigthmare/the-house-of-the-dead-25d",
        "source_commit": plan["source_baseline_commit"], "historical_manifests": historical,
        "scope": "Two explicit revisions of registered Kate reception poses and twelve genuinely missing combat poses. All historical PNGs and manifests remain unchanged.",
        "provisional": calibration["provisional"] or not all(asset["native_source_compared"] for asset in assets),
        "summary": {"assets": 14, "bytes": sum(asset["bytes"] for asset in assets), "unique_sha256": 14,
                    "corrected_existing_visuals": 2, "revised_registered_visuals": 2,
                    "resolved_named_pose_gaps": 12, "selection_illustrations": 0,
                    "by_origin": {"generated_imagegen_native": 14}},
        "assets": assets,
    }

    baseline = Path(plan["source_gap_matrix"])
    gaps = read(baseline)
    before = gaps["remaining_named_pose_gaps"]
    by_art = defaultdict(dict)
    for asset in assets:
        by_art[asset["art_id"]][asset["pose"]] = asset
    resolved = []
    revised = []
    for character in gaps["characters"]:
        prior_missing = {item["pose"]: item for item in character["missing_poses"]}
        new_poses = set()
        for pose, asset in by_art.get(character["id"], {}).items():
            if asset["counts_as_named_pose_resolution"]:
                assert pose in prior_missing, f"{asset['id']}: cannot resolve an already-present state"
                new_poses.add(pose)
                resolved.append({"fighter_id": asset["fighter_id"], "art_id": asset["art_id"], "pose": pose,
                                 "legacy_path": prior_missing[pose]["path"], "runtime_path": asset["path"],
                                 "runtime_condition": asset["runtime_consumption"]["condition"], "provenance": asset["provenance"]})
            else:
                assert pose in character["present_poses"]
                revised.append({"id": asset["id"], "runtime_path": asset["path"], "replaces": asset["replaces"],
                                "change_kind": "registered_fidelity_revision", "counts_as_named_pose_resolution": False})
            character.setdefault("motion_pose_paths", {})[pose] = asset["path"]
        character["missing_poses"] = [item for item in character["missing_poses"] if item["pose"] not in new_poses]
        character["present_poses"] = sorted(set(character["present_poses"]) | new_poses)
        character["two_walk_drawings"] = {"walk1", "walk2"} <= set(character["present_poses"])
        if character["id"] == "magician":
            character["two_walk_contacts"] = False
            character["walk_review_note"] = "Two adapted floating-movement drawings occupy the walk1/walk2 selector slots. Ground-contact steps, a complete original flight clip and a full locomotion cycle are not certified by this inventory."
        character["named_pose_matrix_complete"] = not character["missing_poses"]
        character["animation_complete"] = False
    assert len(resolved) == 12 and len(revised) == 2
    for followup in gaps.get("fidelity_followups", []):
        if followup.get("art_id") == "kate_soiree" and followup.get("status") == "open" and set(followup.get("existing_poses_to_review", [])) == {"reload", "crouch"}:
            followup.update({"status": "addressed_for_listed_poses", "addressed_by_lot": MANIFEST.as_posix(),
                             "addressed_entries": list(revisions),
                             "resolution_note": "Exact path/hash revisions supply the reviewed collar opening and necklace. Historical sources remain unchanged; this is not canonical 1:1 certification."})
    gaps.setdefault("fidelity_followups", []).extend(plan["fidelity_followups_to_open"])
    counter = Counter(item["pose"] for character in gaps["characters"] for item in character["missing_poses"])
    gaps.update({
        "date": "2026-12-14", "source_baseline": baseline.as_posix(), "source_baseline_sha256": digest(ROOT / baseline),
        "prior_remaining_named_pose_gaps": before, "remaining_named_pose_gaps": sum(counter.values()),
        "resolved_named_pose_gaps": gaps["resolved_named_pose_gaps"] + len(resolved),
        "resolved_this_lot": resolved, "corrections_this_lot": revised,
        "by_pose": dict(sorted(counter.items())), "delta": {"before": before, "after": sum(counter.values()), "resolved": len(resolved)},
        "scope_note": "Twelve new named poses resolve twelve gaps. Two registered revisions replace only their exact declared active sources and resolve no gap. The resolved list retains resolution history; each character's motion_pose_paths records current runtime paths. Full animation and canonical fidelity remain separate.",
    })
    gaps["resolved"].extend(resolved)
    assert gaps["delta"] == {"before": 254, "after": 242, "resolved": 12}
    write(MANIFEST, manifest)
    write(DOC_REL / "MANQUANTS.json", gaps)
    print(json.dumps({"assets": 14, "registered_revisions": 2, "new_poses": 12,
                      "bytes": manifest["summary"]["bytes"], "raw_entries": 74, "active_visuals": len(active),
                      "gaps": gaps["delta"], "provisional": manifest["provisional"]}))


if __name__ == "__main__":
    main()
