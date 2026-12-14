#!/usr/bin/env python3
"""Record native lot-7 drawings and reconcile real pose gaps without editing pixels."""
import hashlib
import json
from collections import Counter, defaultdict
from pathlib import Path

from PIL import Image


ROOT = Path(__file__).resolve().parents[5]
DOC = Path(__file__).resolve().parent
DOC_REL = DOC.relative_to(ROOT)
ART = Path("assets/dossier_curien/motion_2026-12-14_lot7")
BASELINE = Path("docs/dossier_curien/saga/production/motion_2026-11-20_lot6/MANQUANTS.json")
MANIFEST = Path("data/assets/dossier_curien_motion_2026-12-14_lot7.json")
EXPECTED_IDS = {
    "rogan_walk1", "rogan_walk2", "rogan_reload", "g_reload",
    "chariot_walk1", "chariot_walk2", "kate_soiree_reload", "kate_soiree_crouch",
}
CONSUMPTION = {
    "walk1": "action empty; moving and grounded; both walk poses available; first authored slot in existing four-slot gait (reversed when guarding)",
    "walk2": "action empty; moving and grounded; both walk poses available; second authored slot in existing four-slot gait (reversed when guarding)",
    "reload": "action == reload; dedicated drawing precedes the generic action fallback; original ammunition and reload timing retained",
    "crouch": "action empty; grounded and crouching; also used by low guard while its dedicated crouch_guard drawing is absent",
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
        review_visible = alpha.point(lambda value: 255 if value > 16 else 0)
        alpha_min, alpha_max = alpha.getextrema()
        assert alpha_min == 0 and alpha_max >= 240, f"{path}: missing true transparency or sufficiently opaque body"
        assert visible.getbbox(), f"{path}: empty visible artwork"
        boxes = [(0, 0, image.width, 1), (image.width - 1, 0, image.width, image.height),
                 (0, image.height - 1, image.width, image.height), (0, 0, 1, image.height)]
        edges = [sum(visible.crop(box).histogram()[128:]) for box in boxes]
        assert not any(edges), f"{path}: opaque clipping at canvas edge"
        return {"dimensions": list(image.size), "mode": image.mode,
                "alpha_extrema": list(alpha.getextrema()), "alpha_bbox": list(alpha.getbbox()),
                "visible_bbox": list(visible.getbbox()), "visible_alpha_threshold": 127,
                "review_bbox_alpha_gt16": list(review_visible.getbbox()),
                "opaque_edge_pixels": edges}


def main():
    calibration = read(DOC_REL / "calibration.json")
    receipts = read(DOC_REL / "generation_inputs.json")
    receipts_by_id = {item["id"]: item for item in receipts["assets"]}
    assert EXPECTED_IDS == set(calibration["poses"]), "Calibration must cover the selected eight poses"
    assert EXPECTED_IDS.issubset(receipts_by_id), "Each pose requires generation provenance"
    assert {path.stem for path in (ROOT / ART).glob("*.png")} == EXPECTED_IDS, "Missing or unregistered lot-7 PNG"
    assets = []
    for identity, pose in calibration["poses"].items():
        reference = calibration["references"][pose["reference_id"]]
        receipt = receipts_by_id[identity]
        path = ART / (identity + ".png")
        assert receipt["path"] == path.as_posix(), f"{identity}: receipt points to another delivery"
        for field in ["fighter_id", "art_id", "pose"]:
            assert receipt[field] == pose[field], f"{identity}: receipt and calibration disagree on {field}"
        native = ROOT / path
        raw = native.read_bytes()
        native_hash = hashlib.sha256(raw).hexdigest()
        source_value = receipt.get("source_generation_path")
        assert source_value, f"{identity}: missing original generation path"
        source = Path(source_value)
        source_compared = source.is_file()
        if source_compared:
            assert digest(source) == native_hash, f"{identity}: generated pixels were changed"
        span = pose["chin_y_px"] - pose["head_crown_y_px"]
        assert span > 0 and reference["head_landmark_span_px"] > 0
        standing_height = round(reference["standing_height_px"] * span / reference["head_landmark_span_px"], 3)
        asset = {
            "id": identity, "fighter_id": pose["fighter_id"], "art_id": pose["art_id"], "pose": pose["pose"],
            "path": path.as_posix(), **metrics(path), "bytes": len(raw), "sha256": native_hash,
            "pivot_px": pose["pivot_px"], "standing_height_px": standing_height,
            "anchors_px": pose["anchors_px"],
            "calibration_notes": f"Manual crown-to-chin span {span} px versus reference {reference['head_landmark_span_px']} px. Standing-equivalent scale preserves the reference renderer's head scale; weapon extents and crouch silhouette height are excluded. Anchors are review landmarks; these non-firing poses add no projectile emitter.",
            "calibration_provenance": (DOC_REL / "calibration.json").as_posix(),
            "provenance": (DOC_REL / "generation_inputs.json").as_posix(), "provenance_asset_id": identity,
            "references": list(dict.fromkeys([reference["path"], *receipt["references"]])),
            "origin": "generated_imagegen_native", "native_source_compared": source_compared,
            "native_output_copied_without_pixel_changes": source_compared,
            "animation_complete": False, "canonical_1_to_1_certified": False,
            "status": "native_pixels_visually_reviewed_runtime_calibration",
            "runtime_consumption": {"selector": "src/dossier_curien/presentation.gd:pose_suffix", "condition": CONSUMPTION[pose["pose"]]},
        }
        assets.append(asset)
    assert len({asset["sha256"] for asset in assets}) == len(assets), "Independent poses require distinct native drawings"
    manifest = {
        "schema_version": 1, "date": "2026-12-14", "repository": "darknigthmare/the-house-of-the-dead-25d",
        "source_commit": "d09741d5cd731762c28ee3f8383fee621d32c376",
        "scope": "Eight additional named key poses: two walking drawings each for Rogan and Chariot, Rogan/G reload, and Kate reception reload/crouch. Consumed by existing movement/reload/low-state selection. No new combatant, moves, complete animation or canonical certification.",
        "provisional": calibration["provisional"],
        "summary": {"assets": len(assets), "bytes": sum(asset["bytes"] for asset in assets),
                    "unique_sha256": len(assets), "by_origin": {"generated_imagegen_native": len(assets)}},
        "assets": assets,
    }
    write(MANIFEST, manifest)

    gaps = read(BASELINE)
    before = gaps["remaining_named_pose_gaps"]
    by_art = defaultdict(dict)
    for asset in assets:
        by_art[asset["art_id"]][asset["pose"]] = asset
    resolved = []
    for character in gaps["characters"]:
        additions = by_art.get(character["id"], {})
        if not additions:
            continue
        if character["id"] == "kate_soiree" and character["game"] == "hotd4":
            gaps.setdefault("metadata_corrections", []).append({
                "art_id": "kate_soiree", "field": "game", "from": "hotd4", "to": "scarlet_dawn",
                "reason": "The reception costume belongs to Scarlet Dawn; fighter_id remains kate in combat and art_id remains kate_soiree.",
            })
            character["game"] = "scarlet_dawn"
        prior = {item["pose"]: item for item in character["missing_poses"]}
        assert additions.keys() <= prior.keys(), f"{character['id']}: only recorded baseline gaps may be closed"
        for pose, asset in additions.items():
            resolved.append({"fighter_id": asset["fighter_id"], "art_id": asset["art_id"], "pose": pose,
                             "legacy_path": prior[pose]["path"], "runtime_path": asset["path"],
                             "runtime_condition": asset["runtime_consumption"]["condition"],
                             "provenance": asset["provenance"]})
            character.setdefault("motion_pose_paths", {})[pose] = asset["path"]
        character["missing_poses"] = [pose for pose in character["missing_poses"] if pose["pose"] not in additions]
        character["present_poses"] = sorted(set(character["present_poses"]) | additions.keys())
        character["two_walk_contacts"] = {"walk1", "walk2"} <= set(character["present_poses"])
        character["named_pose_matrix_complete"] = not character["missing_poses"]
        character["animation_complete"] = False
    assert len(resolved) == len(assets), "Every generated pose must resolve a recorded entry"
    counter = Counter(pose["pose"] for character in gaps["characters"] for pose in character["missing_poses"])
    if "extension_from_initial_lot6" in gaps:
        gaps.setdefault("historical_source_metadata", {})["extension_from_initial_lot6"] = gaps.pop("extension_from_initial_lot6")
    gaps.update({
        "date": "2026-12-14", "source_baseline": BASELINE.as_posix(), "source_baseline_sha256": digest(ROOT / BASELINE),
        "prior_remaining_named_pose_gaps": before, "remaining_named_pose_gaps": sum(counter.values()),
        "resolved_named_pose_gaps": gaps["resolved_named_pose_gaps"] + len(resolved),
        "resolved_this_lot": resolved, "by_pose": dict(sorted(counter.items())),
        "delta": {"before": before, "after": sum(counter.values()), "resolved": len(resolved)},
        "scope_note": "Minimum named combat-pose gaps only. Eight independent drawings resolve eight recorded slots by costume/art identity and reachable existing state. The two walking drawings still alternate with existing guard art; the raised-knee second drawings do not constitute a complete opposite-heel gait. Intermediate frames, other poses, rail-shooter directional clips, source-fidelity corrections and unverified costumes remain separate.",
    })
    gaps.setdefault("fidelity_followups", []).append({
        "art_id": "kate_soiree", "status": "open", "counted_as_named_pose_gap": False,
        "existing_poses_to_review": ["guard", "windup", "contact", "recoil", "walk1", "walk2"],
        "reason": "Only the new reload and crouch drawings use the corrected Scarlet Dawn MP7 reference. Historical guard, attacks and walking art remain unchanged and require continuity review; the complete costume is not declared corrected.",
    })
    gaps["resolved"].extend(resolved)
    assert gaps["delta"] == {"before": 268, "after": 260, "resolved": 8}
    write(DOC_REL / "MANQUANTS.json", gaps)
    print(json.dumps({"assets": len(assets), "bytes": manifest["summary"]["bytes"], "gaps": gaps["delta"], "provisional": manifest["provisional"]}))


if __name__ == "__main__":
    main()
