#!/usr/bin/env python3
"""Catalogue native lot-8 pixels; separate legacy corrections from real pose gaps."""
import hashlib
import json
from collections import Counter, defaultdict
from pathlib import Path

from PIL import Image

ROOT = Path(__file__).resolve().parents[5]
DOC = Path(__file__).resolve().parent
DOC_REL = DOC.relative_to(ROOT)
ART = Path("assets/dossier_curien/motion_2026-12-14_lot8")
MANIFEST = Path("data/assets/dossier_curien_motion_2026-12-14_lot8.json")
CONSUMPTION = {
    "guard": "Default standing combat art and legacy neutral fallback for this costume.",
    "windup": "Special action before its existing first contact tick.",
    "contact": "Existing special pulse contact windows; measured MP7 muzzle supplies the drawn flash/trace origin.",
    "recoil": "Positive stun timer takes precedence over ordinary action art.",
    "recovery": "Special recovery outside pulse-contact windows, until the existing action ends.",
    "walk1": "Grounded movement with both walk drawings available; first authored slot of the existing gait.",
    "walk2": "Grounded movement with both walk drawings available; second authored slot of the existing gait.",
    "crouch": "Grounded down input without action; reused for low guard if dedicated low-guard art is absent.",
    "crouch_guard": "Grounded down-back input without action; dedicated low-guard drawing.",
    "block": "Existing standing blocked-impact timer, or stationary standing guard.",
    "select": "Selection illustration for Kate reception, fitted into the existing portrait frame; never selected as combat action art.",
}


def read(path):
    return json.loads((ROOT / path).read_text(encoding="utf-8"))


def write(path, value):
    (ROOT / path).write_text(json.dumps(value, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")


def digest(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()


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
        edges = dict(zip(["top", "right", "bottom", "left"],
                         [sum(visible.crop(box).histogram()[128:]) for box in boxes]))
        assert all(not count or name in allowed_edges for name, count in edges.items()), f"{path}: unexpected opaque edge contact"
        return {"dimensions": list(image.size), "mode": image.mode, "alpha_extrema": [minimum, maximum],
                "alpha_bbox": list(alpha.getbbox()), "visible_bbox": list(visible.getbbox()),
                "visible_alpha_threshold": 127, "review_bbox_alpha_gt16": list(review.getbbox()),
                "opaque_edge_pixels": edges, "intentional_portrait_edge_contacts": allowed_edges}


def main():
    plan = read(DOC_REL / "selection_plan.json")
    calibration = read(DOC_REL / "calibration.json")
    receipts = read(DOC_REL / "generation_inputs.json")
    selections = plan["corrections"] + plan["new_named_poses"]
    expected = {item["id"] for item in selections}
    corrections = {item["id"]: item for item in plan["corrections"]}
    by_id = {item["id"]: item for item in receipts["assets"]}
    assert len(expected) == 13 and len(corrections) == 7
    assert set(calibration["poses"]) == expected, "Every selected drawing needs reviewed calibration"
    assert expected <= by_id.keys(), "Every selected drawing needs generation provenance"
    assert {path.stem for path in (ROOT / ART).glob("*.png")} == expected, "Missing or unregistered lot-8 PNG"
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
        native = ROOT / path
        native_hash = digest(native)
        assert native_hash == receipt["qa"]["sha256"], f"{identity}: generation receipt hash differs"
        assert native.stat().st_size == receipt["qa"]["native_bytes"], f"{identity}: generation receipt byte count differs"
        source = Path(receipt["source_generation_path"])
        compared = source.is_file()
        if compared:
            assert digest(source) == native_hash, f"{identity}: generated pixels changed"
        span = pose["chin_y_px"] - pose["head_crown_y_px"]
        assert span > 0
        height = round(reference["standing_height_px"] * span / reference["head_landmark_span_px"], 3)
        is_selection = selected["pose"] == "select"
        allowed_edges = pose.get("intentional_portrait_edge_contacts", [])
        assert not allowed_edges or (is_selection and set(allowed_edges) <= {"bottom"})
        entry = {
            "id": identity, "fighter_id": selected["fighter_id"], "art_id": selected["art_id"], "pose": selected["pose"],
            "path": path.as_posix(), **metrics(path, allowed_edges), "bytes": native.stat().st_size, "sha256": native_hash,
            "pivot_px": pose["pivot_px"], "standing_height_px": height, "anchors_px": pose["anchors_px"],
            "runtime_role": "selection_illustration" if is_selection else "fighter_pose",
            "change_kind": "legacy_fidelity_correction" if identity in corrections else "missing_named_pose",
            "counts_as_named_pose_resolution": selected["counts_as_named_pose_resolution"],
            "calibration_used_by_runtime": not is_selection,
            "calibration_notes": "Selection layout fits the native canvas into its existing frame; body-scale and pivot metadata do not drive this portrait." if is_selection else f"Manual crown-to-chin/mask span {span} px versus reference {reference['head_landmark_span_px']} px. Standing-equivalent scale excludes weapon extents and low-pose silhouette height.",
            "calibration_provenance": (DOC_REL / "calibration.json").as_posix(),
            "provenance": (DOC_REL / "generation_inputs.json").as_posix(), "provenance_asset_id": identity,
            "references": list(dict.fromkeys([reference["path"], *receipt["references"]])),
            "origin": "generated_imagegen_native", "native_source_compared": compared,
            "native_output_copied_without_pixel_changes": compared,
            "animation_complete": False, "canonical_1_to_1_certified": False,
            "status": "native_pixels_visually_reviewed_runtime_calibration",
            "runtime_consumption": {"selector": "src/dossier_curien/presentation.gd:" + ("illustration" if is_selection else "pose_suffix"), "condition": CONSUMPTION[selected["pose"]]},
        }
        if identity in corrections:
            prior = corrections[identity]
            assert digest(ROOT / prior["legacy_path"]) == prior["legacy_sha256"], f"{identity}: historical source changed"
            entry["legacy_replacement"] = {"path": prior["legacy_path"], "sha256": prior["legacy_sha256"], "reason": prior["reason"]}
        if selected["pose"] == "contact":
            assert "emitter_px" in pose, "MP7 contact requires a measured native muzzle"
            entry["emitter_px"] = pose["emitter_px"]
        else:
            assert "emitter_px" not in pose, "Only firing contact introduces an emitter"
        assets.append(entry)
    assert len({asset["sha256"] for asset in assets}) == len(assets), "Each state requires distinct native art"
    manifest = {
        "schema_version": 1, "date": "2026-12-14", "repository": "darknigthmare/the-house-of-the-dead-25d",
        "source_commit": plan["source_baseline_commit"],
        "scope": "Seven corrected legacy Kate reception visuals (six combat states plus selection portrait), and six genuinely missing combat poses. Preserved historical source pixels; no new fighter or complete animation.",
        "provisional": calibration["provisional"] or not all(asset["native_source_compared"] for asset in assets),
        "summary": {"assets": len(assets), "bytes": sum(asset["bytes"] for asset in assets), "unique_sha256": len(assets),
                    "corrected_existing_visuals": len(corrections), "resolved_named_pose_gaps": 6,
                    "selection_illustrations": 1, "by_origin": {"generated_imagegen_native": len(assets)}},
        "assets": assets,
    }
    write(MANIFEST, manifest)

    baseline = Path(plan["source_gap_matrix"])
    gaps = read(baseline)
    before = gaps["remaining_named_pose_gaps"]
    by_art = defaultdict(dict)
    for asset in assets:
        by_art[asset["art_id"]][asset["pose"]] = asset
    resolved = []
    correction_records = []
    for character in gaps["characters"]:
        additions = by_art.get(character["id"], {})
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
                assert pose == "select" and character["portrait_present"] or pose in character["present_poses"], f"{asset['id']}: correction must identify existing art"
                correction_records.append({"id": asset["id"], "runtime_path": asset["path"], **asset["legacy_replacement"], "counts_as_named_pose_resolution": False})
            if pose == "select":
                character["selection_portrait_path"] = asset["path"]
            else:
                character.setdefault("motion_pose_paths", {})[pose] = asset["path"]
        character["missing_poses"] = [item for item in character["missing_poses"] if item["pose"] not in new_poses]
        character["present_poses"] = sorted(set(character["present_poses"]) | new_poses)
        character["two_walk_drawings"] = {"walk1", "walk2"} <= set(character["present_poses"])
        if character["id"] in ["g", "kate_soiree"]:
            character["two_walk_contacts"] = False
            character["walk_review_note"] = "Two distinct walking drawings are available: a leading-foot stride and a raised-knee passing pose. A second opposite heel-strike and full intermediate gait are not certified by these two frames."
        character["named_pose_matrix_complete"] = not character["missing_poses"]
        character["animation_complete"] = False
    assert len(resolved) == 6 and len(correction_records) == 7
    for followup in gaps.get("fidelity_followups", []):
        if followup.get("art_id") == "kate_soiree" and followup.get("status") == "open":
            followup["status"] = "addressed_for_listed_poses"
            followup["addressed_by_lot"] = MANIFEST.as_posix()
            followup["addressed_entries"] = [item["id"] for item in plan["corrections"] if item["pose"] != "select"]
            followup["resolution_note"] = "The six listed legacy states now have dated corrected runtime drawings; original PNGs remain preserved. This closes the listed continuity task, not a canonical 1:1 certification or full animation audit."
    gaps.setdefault("fidelity_followups", []).append({
        "art_id": "kate_soiree", "status": "open", "counted_as_named_pose_gap": False,
        "existing_poses_to_review": ["reload", "crouch"],
        "source_collection": "data/assets/dossier_curien_motion_2026-12-14_lot7.json",
        "reason": "These two lot-7 drawings already carry the MP7 but retain the closed collar and compact necklace from the earlier adaptation. Align the collar opening and silver jewellery with the newly reviewed official-reference details. They are preserved unchanged in lot 8 and are not counted as new missing poses.",
    })
    counter = Counter(item["pose"] for character in gaps["characters"] for item in character["missing_poses"])
    gaps.update({
        "date": "2026-12-14", "source_baseline": baseline.as_posix(), "source_baseline_sha256": digest(ROOT / baseline),
        "prior_remaining_named_pose_gaps": before, "remaining_named_pose_gaps": sum(counter.values()),
        "resolved_named_pose_gaps": gaps["resolved_named_pose_gaps"] + len(resolved),
        "resolved_this_lot": resolved, "corrections_this_lot": correction_records,
        "by_pose": dict(sorted(counter.items())), "delta": {"before": before, "after": sum(counter.values()), "resolved": len(resolved)},
        "scope_note": "Six new named combat poses resolve six historical gaps. Seven corrected existing visuals, including one selection portrait, are counted separately and resolve no missing-pose slot. Intermediate frames, full walking cycles, directional rail-shooter clips and canonical-fidelity verification remain separate.",
    })
    gaps["resolved"].extend(resolved)
    assert gaps["delta"] == {"before": 260, "after": 254, "resolved": 6}
    write(DOC_REL / "MANQUANTS.json", gaps)
    print(json.dumps({"assets": len(assets), "corrections": 7, "new_poses": 6, "bytes": manifest["summary"]["bytes"], "gaps": gaps["delta"], "provisional": manifest["provisional"]}))


if __name__ == "__main__":
    main()
