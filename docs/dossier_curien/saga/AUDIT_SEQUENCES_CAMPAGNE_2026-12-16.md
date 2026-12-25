# Audit des séquences de campagne — 16 décembre 2026

Inventaire statique des 43 nœuds. Les compteurs décrivent les champs directs, pas les événements réellement exécutés.

| Chapitre | Nœud | Objectif | Style | Spawns | Civil | Destructible | Boss | Sorties |
|---|---|---|---|---:|---|---|---|---|
| chapter_01 | garden_rescue | SAVE THE SCIENTIST | garden | 4 | true | false | — | mansion_entrance / under_bridge |
| chapter_01 | mansion_entrance | CLEAR THE MAIN ENTRANCE | garden | 5 | true | false | — | foyer_choice |
| chapter_01 | under_bridge | ESCAPE THE WATERWAY | sewer | 3 | true | true | — | foyer_choice |
| chapter_01 | foyer_choice | BREAK THE DOOR LOCK | mansion | 3 | true | true | — | upper_stairs / ground_hall |
| chapter_01 | upper_stairs | PROTECT THE UPPER LANDING | mansion | 2 | true | false | — | wall_passage_impact |
| chapter_01 | ground_hall | CROSS THE COLLAPSING HALL | mansion | 3 | true | false | — | painting_corridor_impact |
| chapter_01 | wall_passage_impact | STOP THE ATTACK BEFORE THE FLOOR GIVES WAY | mansion | 2 | false | false | — | wall_passage_high / wall_passage_fall |
| chapter_01 | wall_passage_high | HOLD THE UPPER PASSAGE | mansion | 2 | false | false | — | sophie_antechamber |
| chapter_01 | wall_passage_fall | RECOVER IN THE LOWER PASSAGE | sewer | 2 | false | false | — | sophie_antechamber |
| chapter_01 | painting_corridor_impact | INTERCEPT THE VISIBLE PROJECTILE | mansion | 2 | false | false | — | painting_gallery_high / painting_floor_fall |
| chapter_01 | painting_gallery_high | CLEAR THE PORTRAIT GALLERY | mansion | 2 | false | false | — | sophie_antechamber |
| chapter_01 | painting_floor_fall | ESCAPE THE COLLAPSED LOWER FLOOR | sewer | 2 | false | false | — | sophie_antechamber |
| chapter_01 | sophie_antechamber | SAVE THE RESEARCHER | mansion | 3 | true | true | — | sophie_corridor |
| chapter_01 | sophie_corridor | REACH SOPHIE | mansion | 2 | true | false | — | chariot_battle |
| chapter_01 | chariot_battle | DESTROY CHARIOT | mansion | 0 | false | false | chariot | chapter_complete |
| chapter_02 | chain_plate | SHOOT THE CHAINED HATCH | mansion | 3 | true | true | — | underground_passage / great_doors |
| chapter_02 | underground_passage | CLEAR THE UNDERGROUND ROUTE | sewer | 3 | true | false | — | library_rescue |
| chapter_02 | great_doors | DEFEND THE GREAT DOORS | mansion | 3 | true | false | — | library_rescue |
| chapter_02 | library_rescue | SAVE THE LIBRARIAN | mansion | 3 | true | false | — | raised_bridge / lower_stairs |
| chapter_02 | raised_bridge | CROSS THE RAISED BRIDGE | mansion | 3 | true | false | — | corridor_cache |
| chapter_02 | lower_stairs | FIGHT THROUGH THE LOWER STAIRS | sewer | 3 | true | false | — | corridor_cache |
| chapter_02 | roof_approach | REACH THE ROOFTOP | roof | 3 | true | false | — | roof_rescue |
| chapter_02 | corridor_cache | CLEAR THE WEST CORRIDOR | mansion | 5 | false | true | — | roof_approach |
| chapter_02 | roof_rescue | SAVE THE ROOFTOP SCIENTIST | roof | 3 | true | false | — | hangedman_battle |
| chapter_02 | hangedman_battle | DESTROY HANGEDMAN | roof | 0 | false | false | hangedman | chapter_complete |
| chapter_03 | elevator_switch | CHOOSE AN ELEVATOR | laboratory | 3 | false | true | — | left_elevator / right_elevator |
| chapter_03 | left_elevator | SECURE THE UPPER LAB | laboratory | 3 | true | false | — | back_attack_rescue |
| chapter_03 | right_elevator | SECURE THE SERVICE LEVEL | sewer | 3 | true | false | — | back_attack_rescue |
| chapter_03 | back_attack_rescue | SAVE THE SCIENTIST | laboratory | 3 | true | true | — | security_door / vent_key_route |
| chapter_03 | security_door | CROSS THE HIGH BRIDGE | laboratory | 3 | false | false | — | steel_door_choice |
| chapter_03 | vent_key_route | FIND THE ACCESS KEY | sewer | 3 | false | true | — | steel_door_choice |
| chapter_03 | steel_door_choice | SHOOT ONE OF THE TWO STEEL DOORS | laboratory | 0 | false | false | — | steel_door_upper_route / steel_door_lower_route |
| chapter_03 | steel_door_upper_route | CROSS THE UPPER STEEL GANTRY | laboratory | 2 | false | false | — | curien_tunnel |
| chapter_03 | steel_door_lower_route | CROSS THE LOWER STEEL CONDUIT | sewer | 2 | false | false | — | curien_tunnel |
| chapter_03 | curien_tunnel | PURSUE CURIEN | laboratory | 3 | true | false | — | hermit_battle |
| chapter_03 | hermit_battle | DESTROY HERMIT | sewer | 0 | false | false | hermit | chapter_complete |
| chapter_04 | chariot_rematch | DESTROY CHARIOT — REMATCH | laboratory | 0 | false | false | chariot | hangedman_rematch |
| chapter_04 | hangedman_rematch | DESTROY HANGEDMAN — REMATCH | roof | 0 | false | false | hangedman | bonus_gate |
| chapter_04 | bonus_gate | SECURE THE FINAL SUPPLY ROUTE | laboratory | 0 | false | false | — | bonus_room / final_waves |
| chapter_04 | bonus_room | COLLECT THE HIDDEN SUPPLIES | laboratory | 0 | false | false | — | final_waves |
| chapter_04 | final_waves | SURVIVE THE FINAL HORDE | laboratory | 5 | false | false | — | curien_confrontation |
| chapter_04 | curien_confrontation | CONFRONT CURIEN | laboratory | 2 | false | false | — | magician_battle |
| chapter_04 | magician_battle | DESTROY MAGICIAN | laboratory | 0 | false | false | magician | chapter_complete |

Contrôles ouverts : routes et embranchements canoniques, placements, sauvetages, dialogues, timings, transitions et fins. Aucun test moteur ni génération.
Source : data/runtime/campaign_timeline.json, blob 9aeb6f3ea30d83746db348ec31cf408ec4307592