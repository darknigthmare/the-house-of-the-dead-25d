#!/usr/bin/env python3
"""Describe native support PNGs without editing or re-encoding their pixels."""

import argparse
import hashlib
import json
from collections import Counter
from pathlib import Path

from PIL import Image


ROOT = Path(__file__).resolve().parents[5]
PRODUCTION = Path("docs/dossier_curien/saga/production/support_2026-12-14_lot7")
ART_ROOT = Path("assets/dossier_curien/support_2026-12-14_lot7")
MANIFEST = Path("data/assets/dossier_curien_support_2026-12-14_lot7.json")
INTEGRATION = Path("docs/dossier_curien/saga/production/support_hud_2026-12-14_lot8/integration.json")
EXPECTED = {
    "scarlet_dawn_drake_dagger": ("projectile_asset", "scarlet_dawn"),
    "hotd2_bullet_round": ("hud_asset", "hotd2"),
    "hotd2_chamber_plus2": ("item_asset", "hotd2"),
    "hotd2_gem": ("item_asset", "hotd2"),
    "hotd2_life_flame": ("hud_asset", "hotd2"),
    "scarlet_dawn_life_case": ("item_asset", "scarlet_dawn"),
}
COMMON_LIMITATIONS = [
    "Archives visuelles uniquement : aucun effet, projectile hostile, objet ramassable ou remplacement du HUD actif ajouté.",
    "Aucune nouvelle identité jouable, tenue sélectionnable ou animation complète ajoutée par ces visuels.",
    "La fidélité canonique 1:1 n’est pas certifiée ; les réserves propres à chaque référence restent ouvertes.",
    "PNG natif conservé octet pour octet : aucune découpe, retouche, mise à l’échelle ni réencodage.",
]


def sha256(data):
    return hashlib.sha256(data).hexdigest()


def local_path(value):
    path = Path(value)
    if path.is_absolute() or ".." in path.parts or "\\" in value:
        raise ValueError(f"Expected a safe repository-relative path: {value}")
    resolved = (ROOT / path).resolve(strict=True)
    if not resolved.is_relative_to(ROOT) or not resolved.is_file():
        raise ValueError(f"Path does not resolve to a repository file: {value}")
    return resolved


def metrics(path):
    data = path.read_bytes()
    with Image.open(path) as image:
        if image.format != "PNG" or image.mode != "RGBA":
            raise ValueError(f"Native RGBA PNG required: {path}")
        alpha = image.getchannel("A")
        extrema = alpha.getextrema()
        histogram = alpha.histogram()
        visible = alpha.point(lambda value: 255 if value > 127 else 0)
        if extrema[0] != 0 or extrema[1] <= 127 or visible.getbbox() is None:
            raise ValueError(f"True transparency and visible art required: {path}")
        edge_max = max(
            alpha.crop((0, 0, image.width, 1)).getextrema()[1],
            alpha.crop((0, image.height - 1, image.width, image.height)).getextrema()[1],
            alpha.crop((0, 0, 1, image.height)).getextrema()[1],
            alpha.crop((image.width - 1, 0, image.width, image.height)).getextrema()[1],
        )
        return {
            "bytes": len(data), "sha256": sha256(data), "format": "PNG", "mode": "RGBA",
            "dimensions": list(image.size), "alpha_extrema": list(extrema),
            "alpha_bbox": list(alpha.getbbox()), "visible_bbox": list(visible.getbbox()),
            "alpha_above_16_bbox": list(alpha.point(lambda value: 255 if value > 16 else 0).getbbox()),
            "alpha_zero_pixels": histogram[0], "alpha_1_to_16_pixels": sum(histogram[1:17]),
            "visible_alpha_threshold": 127, "maximum_alpha_on_canvas_edges": edge_max,
        }


def build(inputs_path):
    input_bytes = local_path(inputs_path).read_bytes()
    inputs = json.loads(input_bytes)
    rows = inputs.get("assets", [])
    if len(rows) != len(EXPECTED) or {row.get("id") for row in rows} != set(EXPECTED):
        raise ValueError("Generation input must describe exactly the six planned support assets")
    integration_bytes = local_path(INTEGRATION.as_posix()).read_bytes()
    integration = json.loads(integration_bytes)
    bindings = integration.get("assets", [])
    if len(bindings) != 1 or bindings[0].get("id") != "hotd2_bullet_round":
        raise ValueError("Only the reviewed HOTD2 ammunition display has a runtime binding")
    binding = bindings[0]
    if set(binding) != {"id", "runtime_role", "gameplay_enabled", "hud_enabled", "integration_status", "hud_binding", "limitations"}:
        raise ValueError("The runtime receipt may update usage metadata, not generated artwork")
    if binding["gameplay_enabled"] is not False or binding["hud_enabled"] is not True:
        raise ValueError("The HOTD2 binding is a display-only use, without gameplay effects")
    assets = []
    for row in sorted(rows, key=lambda value: value["id"]):
        identity = row["id"]
        category, game = EXPECTED[identity]
        expected_path = (ART_ROOT / f"{identity}.png").as_posix()
        if row.get("path") != expected_path or row.get("category") != category or row.get("game") != game:
            raise ValueError(f"Path, category or episode does not match the planned asset: {identity}")
        source_records = row.get("sources", [])
        sources = [source["url"] if isinstance(source, dict) else source for source in source_records]
        references = row.get("references", [])
        if not sources or not references or not row.get("prompt") or not row.get("limitations"):
            raise ValueError(f"Source, saved reference, prompt and limitations are required: {identity}")
        reference_inputs = []
        for value in references:
            data = local_path(value).read_bytes()
            reference_inputs.append({"path": value, "sha256": sha256(data), "bytes": len(data)})
        asset = {
            "id": identity, "name": row["name"], "game": game, "game_label": row["game_label"],
            "category": category, "status": row["status"], "path": expected_path,
            "gallery": True, "playable": False, "animation_complete": False,
            "runtime_role": "bestiary", "gameplay_enabled": False, "integration_status": "archive_only",
            "sources": sources, "source_records": source_records, "references": references,
            "reference_inputs": reference_inputs, "prompts": [row["prompt"]],
            "prompt_sha256": [sha256(row["prompt"].encode("utf-8"))],
            "provenance": inputs_path, "generation_inputs_sha256": sha256(input_bytes),
            "limitations": list(dict.fromkeys(row["limitations"] + COMMON_LIMITATIONS)),
            **metrics(local_path(expected_path)),
        }
        for key in ["edition_scope", "source_notes", "visually_observed_features", "interpreted_or_unresolved_features", "generation", "qa"]:
            if key in row:
                value = row[key]
                asset[key] = [value] if key == "source_notes" and isinstance(value, str) else value
        if identity == binding["id"]:
            asset.update({key: value for key, value in binding.items() if key != "limitations"})
            asset["limitations"] = binding["limitations"] + COMMON_LIMITATIONS[1:]
            asset["integration_provenance"] = INTEGRATION.as_posix()
            asset["integration_sha256"] = sha256(integration_bytes)
        assets.append(asset)
    if len({asset["sha256"] for asset in assets}) != len(assets):
        raise ValueError("The six support assets must have distinct native PNG bytes")
    actual_pngs = {path.relative_to(ROOT).as_posix() for path in (ROOT / ART_ROOT).rglob("*.png")}
    if actual_pngs != {asset["path"] for asset in assets}:
        raise ValueError("Every PNG in the support collection must have exactly one input row")
    summary = {
        "assets": len(assets), "gallery_entries": len(assets), "support_entries": len(assets),
        "bytes": sum(asset["bytes"] for asset in assets), "characters_added": 0,
        "playable_added": 0, "animation_complete": 0, "gameplay_assets_added": 0,
        "hud_assets_enabled": sum(asset.get("hud_enabled", False) is True for asset in assets),
        "archive_only_entries": sum(asset["integration_status"] == "archive_only" for asset in assets),
        "by_game": dict(Counter(asset["game"] for asset in assets)),
        "by_category": dict(Counter(asset["category"] for asset in assets)),
        "by_status": dict(Counter(asset["status"] for asset in assets)),
    }
    manifest = {
        "schema_version": 1, "date": "2026-12-14", "timezone": "Europe/Paris",
        "batch": "support_2026-12-14_lot7", "summary": summary,
        "scope": "Six native PNGs in visual archives; one also displays existing HOTD2 ammunition for James/Gary. Combat rules remain unchanged.",
        "source_baseline_commit": "d09741d5cd731762c28ee3f8383fee621d32c376",
        "historical_gallery_cards_preserved": 93, "total_gallery_cards_after": 99,
        "production_input": {"path": inputs_path, "sha256": sha256(input_bytes)}, "assets": assets,
        "runtime_revision": "support_hud_2026-12-14_lot8",
        "runtime_input": {"path": INTEGRATION.as_posix(), "sha256": sha256(integration_bytes)},
    }
    return manifest


def report(manifest):
    lines = [
        "# Archives visuelles — objets, projectiles et interface, lot 7", "",
        "Six PNG natifs indépendants rejoignent les archives de Dossier Curien : **trois objets, deux éléments d’interface et un projectile**.", "",
        "Les **93 fiches historiques** restent présentes. Les six nouvelles archives portent le total à **99 fiches**, sans nouvel ajout de personnage, combattant ou costume sélectionnable. Les **24 profils jouables et 33 arènes** restent ceux de la base.", "",
        "## Contenu livré", "", "| Élément | Épisode | Catégorie | Dimensions | Statut |",
        "|---|---|---|---|---|",
    ]
    labels = {"item_asset": "Objet", "hud_asset": "Interface", "projectile_asset": "Projectile"}
    for asset in manifest["assets"]:
        status = "Références examinées, réserves conservées"
        for marker, label in [("needs_visual", "Référence visuelle à confirmer"), ("provenance_review", "Provenance à vérifier"), ("framing", "Cadrage à affiner"), ("alpha_cleanup", "Transparence à affiner")]:
            if marker in asset["status"]:
                status = label
        lines.append(f"| {asset['name']} | {asset['game_label']} | {labels[asset['category']]} | {asset['dimensions'][0]} × {asset['dimensions'][1]} | {status} |")
    lines += [
        "", "## Consultation et portée", "",
        "Le menu **Bestiaire & personnages** ouvre désormais l’écran **Archives visuelles**. Le filtre par épisode, les fiches précédente/suivante et la navigation clavier/manette restent disponibles. Chaque objet indique sa catégorie, son épisode et son statut de référence. Aucun bouton Jouer n’est proposé pour ces éléments.", "",
        "Les six illustrations restent consultables dans les archives. Le raccord du lot 8 utilise aussi la cartouche dans le compteur existant de James et Gary, uniquement dans les duels du dossier HOTD2 sans variante d’édition. Les cinq autres supports restent archivés ; aucun objet ramassable, bonus Original Mode ou projectile hostile n’est activé. Le projectile livré est le couteau de Drake de Scarlet Dawn. Le projectile propre à Parlor dans HOTD1 reste une lacune distincte.", "",
        "Les images natives restent intactes. Le manifeste décrit leurs dimensions, alpha et empreintes SHA-256. Le rendu de la galerie conserve le rapport d’aspect et n’écrit pas de nouvelle version du PNG.", "",
        "Les listes des builders autonome et compatibilité, ainsi que du vérificateur de paquet, incluent les nouveaux manifestes motion et support. Cette préparation ne constitue pas un nouvel export web ni un PCK reconstruit.", "",
        "## Références et réserves", "",
    ]
    for asset in manifest["assets"]:
        lines += [f"### {asset['name']}", ""]
        lines.extend(f"- {value}" for value in asset["limitations"] if value not in COMMON_LIMITATIONS)
        lines += [""]
        lines.extend(f"- [Source {index + 1}]({url})" for index, url in enumerate(asset["sources"]))
        lines += [""]
    lines += [
        "## Validation", "",
        f"Le manifeste contient **{manifest['summary']['assets']} PNG distincts, {manifest['summary']['bytes']:,} octets**. Les contrôles techniques du builder lisent les fichiers et leurs références sans les modifier.", "",
        "Les résultats des commandes réellement exécutées sont consignés dans [VALIDATION.json](VALIDATION.json). Les vérifications moteur sans affichage ne constituent ni une session de jeu manuelle ni une certification de fidélité canonique 1:1.", "",
        "Reconstruction du manifeste : `python3 docs/dossier_curien/saga/production/support_2026-12-14_lot7/build_manifest.py`.", "",
    ]
    return "\n".join(lines)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--inputs", default=(PRODUCTION / "generation_inputs.json").as_posix())
    parser.add_argument("--check", action="store_true", help="Check the manifest against its inputs without writing files")
    parser.add_argument("--manifest-only", action="store_true", help="Refresh metadata while preserving the original lot 7 execution report")
    args = parser.parse_args()
    manifest = build(args.inputs)
    encoded = json.dumps(manifest, ensure_ascii=False, indent=2) + "\n"
    if args.check:
        if (ROOT / MANIFEST).read_text(encoding="utf-8") != encoded:
            raise ValueError("Support manifest differs from the native files or generation inputs")
    else:
        (ROOT / MANIFEST).write_text(encoded, encoding="utf-8")
        if not args.manifest_only:
            (ROOT / PRODUCTION / "RAPPORT.md").write_text(report(manifest), encoding="utf-8")
    print(json.dumps({"manifest": MANIFEST.as_posix(), "checked_only": args.check, **manifest["summary"]}, ensure_ascii=False))


if __name__ == "__main__":
    main()
