# Audit des supports et consommateurs — 16 décembre 2026

| Famille | ID | Chemin | Statut déclaré |
|---|---|---|---|
| projectiles | thrown_axe | res://assets/gameplay_v2/projectiles/thrown_axe.png | déclaré |
| projectiles | thrown_dagger | res://assets/gameplay_v2/projectiles/thrown_dagger.png | déclaré |
| projectiles | thrown_barrel | res://assets/gameplay_v2/projectiles/thrown_barrel.png | déclaré |
| projectiles | organic_spit | res://assets/gameplay_v2/projectiles/organic_spit.png | déclaré |
| projectiles | iron_claw | res://assets/gameplay_v2/projectiles/iron_claw.png | déclaré |
| projectiles | hermit_web_ball | res://assets/gameplay_v2/projectiles/hermit_web_ball.png | déclaré |
| projectiles | magician_fireball | res://assets/gameplay_v2/projectiles/magician_fireball.png | déclaré |
| pickups | medal | res://assets/sprites/items/gold-coin.png | déclaré |
| pickups | frog | res://assets/sprites/items/golden-frog.png | déclaré |
| pickups | life | res://assets/sprites/items/medical-kit.png | déclaré |
| ui | bullet_round | res://assets/gameplay_v2/ui/bullet_round.png | déclaré |
| ui | reload_offscreen_icon | res://assets/gameplay_v2/ui/reload_offscreen_icon.png | déclaré |
| ui | life_torch | res://assets/gameplay_v2/ui/life_torch.png | déclaré |
| weakpoints | weakpoint_chariot | res://assets/gameplay_v2/weakpoints/weakpoint_chariot.png | déclaré |
| weakpoints | weakpoint_hangedman | res://assets/gameplay_v2/weakpoints/weakpoint_hangedman.png | déclaré |
| weakpoints | weakpoint_hermit | res://assets/gameplay_v2/weakpoints/weakpoint_hermit.png | déclaré |
| weakpoints | weakpoint_magician | res://assets/gameplay_v2/weakpoints/weakpoint_magician.png | déclaré |
| hud_asset | hotd2_bullet_round | assets/dossier_curien/support_2026-12-14_lot7/hotd2_bullet_round.png | episode_hud |
| item_asset | hotd2_chamber_plus2 | assets/dossier_curien/support_2026-12-14_lot7/hotd2_chamber_plus2.png | archive_only |
| item_asset | hotd2_gem | assets/dossier_curien/support_2026-12-14_lot7/hotd2_gem.png | archive_only |
| hud_asset | hotd2_life_flame | assets/dossier_curien/support_2026-12-14_lot7/hotd2_life_flame.png | archive_only |
| projectile_asset | scarlet_dawn_drake_dagger | assets/dossier_curien/support_2026-12-14_lot7/scarlet_dawn_drake_dagger.png | archive_only |
| item_asset | scarlet_dawn_life_case | assets/dossier_curien/support_2026-12-14_lot7/scarlet_dawn_life_case.png | archive_only |

## Contrôles restants
- Vérifier consommateur runtime, collision, état et référence de chaque support.
- Séparer les alias de projectiles des dessins propres.
- Vérifier pièces mobiles : chaîne/boulet Harris, griffe Moody, générateur Parlor, armes des autres épisodes.
- Les supports archivés ne sont pas des objets jouables.
- Reawakened : armes, HUD et projectiles non documentés.

Sources :
- data/assets/gameplay_support_manifest.json : 6bcac22097c25090bed6b604b1442ca175d2b40b
- data/assets/dossier_curien_support_2026-12-14_lot7.json : 72ab6b888ac7b1c11fc0d7741f3fd1f7cfbdeea9
- data/assets/dossier_curien_additions.json : 01f54197f36168589b77c2807956d57abc098e8c

Aucun test ni génération.
