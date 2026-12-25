# Audit des niveaux et environnements — 15 décembre 2026

Inventaire dérivé des données de la branche PR 9. Présence déclarée, pas certification visuelle.

## TRAGEDY — 15 zones

| ID | Style | Spawns | Boss | Environnement | Sorties |
|---|---|---:|---|---|---|
| garden_rescue | garden | 4 | — | déclaré | mansion_entrance, under_bridge |
| mansion_entrance | garden | 5 | — | déclaré | foyer_choice |
| under_bridge | sewer | 3 | — | déclaré | foyer_choice |
| foyer_choice | mansion | 3 | — | déclaré | upper_stairs, ground_hall |
| upper_stairs | mansion | 2 | — | déclaré | wall_passage_impact |
| ground_hall | mansion | 3 | — | déclaré | painting_corridor_impact |
| wall_passage_impact | mansion | 2 | — | déclaré | wall_passage_high, wall_passage_fall |
| wall_passage_high | mansion | 2 | — | déclaré | sophie_antechamber |
| wall_passage_fall | sewer | 2 | — | déclaré | sophie_antechamber |
| painting_corridor_impact | mansion | 2 | — | déclaré | painting_gallery_high, painting_floor_fall |
| painting_gallery_high | mansion | 2 | — | déclaré | sophie_antechamber |
| painting_floor_fall | sewer | 2 | — | déclaré | sophie_antechamber |
| sophie_antechamber | mansion | 3 | — | déclaré | sophie_corridor |
| sophie_corridor | mansion | 2 | — | déclaré | chariot_battle |
| chariot_battle | mansion | 0 | chariot | déclaré | chapter_complete |

## REVENGE — 10 zones

| ID | Style | Spawns | Boss | Environnement | Sorties |
|---|---|---:|---|---|---|
| chain_plate | mansion | 3 | — | déclaré | underground_passage, great_doors |
| underground_passage | sewer | 3 | — | déclaré | library_rescue |
| great_doors | mansion | 3 | — | déclaré | library_rescue |
| library_rescue | mansion | 3 | — | déclaré | raised_bridge, lower_stairs |
| raised_bridge | mansion | 3 | — | déclaré | corridor_cache |
| lower_stairs | sewer | 3 | — | déclaré | corridor_cache |
| roof_approach | roof | 3 | — | déclaré | roof_rescue |
| corridor_cache | mansion | 5 | — | déclaré | roof_approach |
| roof_rescue | roof | 3 | — | déclaré | hangedman_battle |
| hangedman_battle | roof | 0 | hangedman | déclaré | chapter_complete |

## TRUTH — 11 zones

| ID | Style | Spawns | Boss | Environnement | Sorties |
|---|---|---:|---|---|---|
| elevator_switch | laboratory | 3 | — | déclaré | left_elevator, right_elevator |
| left_elevator | laboratory | 3 | — | déclaré | back_attack_rescue |
| right_elevator | sewer | 3 | — | déclaré | back_attack_rescue |
| back_attack_rescue | laboratory | 3 | — | déclaré | security_door, vent_key_route |
| security_door | laboratory | 3 | — | déclaré | steel_door_choice |
| vent_key_route | sewer | 3 | — | déclaré | steel_door_choice |
| steel_door_choice | laboratory | 0 | — | déclaré | steel_door_upper_route, steel_door_lower_route |
| steel_door_upper_route | laboratory | 2 | — | déclaré | curien_tunnel |
| steel_door_lower_route | sewer | 2 | — | déclaré | curien_tunnel |
| curien_tunnel | laboratory | 3 | — | déclaré | hermit_battle |
| hermit_battle | sewer | 0 | hermit | déclaré | chapter_complete |

## THE HOUSE OF THE DEAD — 7 zones

| ID | Style | Spawns | Boss | Environnement | Sorties |
|---|---|---:|---|---|---|
| chariot_rematch | laboratory | 0 | chariot | déclaré | hangedman_rematch |
| hangedman_rematch | roof | 0 | hangedman | déclaré | bonus_gate |
| bonus_gate | laboratory | 0 | — | déclaré | bonus_room, final_waves |
| bonus_room | laboratory | 0 | — | déclaré | final_waves |
| final_waves | laboratory | 5 | — | déclaré | curien_confrontation |
| curien_confrontation | laboratory | 2 | — | déclaré | magician_battle |
| magician_battle | laboratory | 0 | magician | déclaré | chapter_complete |

## materials (20)

- `garden_mud_moss`
- `garden_flagstone`
- `estate_weathered_stone`
- `mansion_damp_plaster`
- `mansion_dark_wood_panel`
- `mansion_marble_floor`
- `mansion_worn_red_carpet`
- `mansion_oak_door`
- `library_dark_oak_shelf`
- `sewer_wet_brick`
- `sewer_slick_stone`
- `sewer_rusted_iron`
- `roof_weathered_slate`
- `roof_gothic_stone`
- `lab_painted_metal`
- `lab_grated_floor`
- `lab_rusted_pipe`
- `lab_grimy_glass`
- `lab_bio_machine_panel`
- `hermit_web_membrane`

## styles (5)

- `garden`
- `mansion`
- `sewer`
- `roof`
- `laboratory`

## destructibles (8)

- `c01_foyer_door_lock`
- `c01_water_barrel`
- `c01_chariot_antechamber_barrels`
- `c02_chained_hatch_plate`
- `c02_corridor_crates`
- `c03_elevator_route_switch`
- `c03_vent_key_container`
- `c03_unlocked_room_crates`

## props (14)

- `mansion_chandelier`
- `mansion_sconce`
- `mansion_double_door`
- `library_bookcase`
- `mansion_portrait`
- `lab_control_console`
- `estate_gate`
- `garden_lamp`
- `dead_tree`
- `stone_bridge_arch`
- `roof_gargoyle`
- `lab_specimen_tank`
- `lab_pipe_cluster`
- `lab_vent_fan`

## animated_effects (4)

- `drips`
- `water_flow`
- `electrical_arc`
- `monitor_scan`

## Cibles de campagne hors HOTD1 (à corroborer par édition)

- HOTD2 : Prelude, Muddy, Darkness, Despair, Dawn, Original Sin.
- HOTDIII : Reminiscence, Chasing Shadows, Bewilderment, Sensory Chaos, Ultimate Challenge, Wheel of Fate.
- HOTD4 : Escape, Lost, Emptiness, Despair, Reunion, Hope.
- HOTD4 Special : deux secteurs de campagne à détailler.
- Scarlet Dawn : cinq chapitres, dont trois routes intermédiaires sélectionnables ; intitulés et sous-zones à vérifier.
- Overkill : neuf chapitres (Extended Cut inclus), voir audit Overkill.
- Zombie Revenge : sept stages à détailler par édition.

Aucune absence de niveau complet hors HOTD1 n'est certifiée par cette seule timeline. Les arènes de combat ne valent pas une campagne.

## Sources internes

- data/runtime/campaign_timeline.json : 9aeb6f3ea30d83746db348ec31cf408ec4307592
- data/assets/environment_manifest.json : 402ba4cfda4a7af70144e343275fa54b9dc194f5
- docs/ROUTE_GRAPH.md : 009804ef832869741307367af110ba4302fe279e
