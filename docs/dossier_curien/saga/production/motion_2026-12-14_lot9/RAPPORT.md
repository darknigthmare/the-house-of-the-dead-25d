# Lot9 — révisions explicites et douze poses manquantes

Date : 14 décembre 2026, Europe/Paris. Base : `359cdff8c7a3140cee22d6dfb43582a1c17189eb`.

## Résultat exact

Le lot ajoute **14 PNG natifs distincts, 17 399 366 octets**. Deux révisent des poses déjà enregistrées de Kate réception : `reload` et `crouch`. Les douze autres résolvent des états effectivement absents : récupération, recharge et accroupissement de James et Gary ; deux phases de déplacement de Magician ; parade debout et garde basse de G ; accroupissement et garde basse de Chariot.

La matrice passe de **254 à 242 poses nommées manquantes**, avec **57 résolutions sur les 299 du relevé initial**. Les deux révisions Kate n'ajoutent aucune résolution de manque.

Les cinq collections conservent **74 entrées physiques et leurs 74 PNG**. Après les deux révisions déclarées, le chargeur propose **72 visuels actifs : 71 poses de combat et un portrait de sélection**. Les sources natives conservées totalisent **80 006 343 octets** ; les sources des entrées actives, **77 122 131 octets**. Aucun combattant, mécanisme d'arme ou compteur supplémentaire n'est introduit.

## Réviser une pose sans effacer l'historique

Une entrée peut désormais déclarer une révision avec `change_kind: registered_fidelity_revision`, le booléen `counts_as_named_pose_resolution: false` et un objet `replaces` contenant exactement l'ancien chemin relatif et son SHA-256. Le combattant, l'identité artistique et la pose doivent correspondre à l'entrée déjà acceptée. Le nouveau chemin doit être distinct.

Le validateur Node compare les empreintes des fichiers natifs. Le chargeur compare la déclaration à l'entrée actuellement acceptée, puis valide la nouvelle ressource et ses dimensions avant de remplacer cette seule entrée en mémoire. Une cible absente ou périmée, une mauvaise empreinte, une identité différente, une déclaration malformée, une ressource absente ou une calibration invalide laissent l'ancienne entrée active. Une révision isolée peut réussir sans augmenter le nombre d'identités actives.

Les doublons ordinaires gardent la priorité à la première entrée acceptée. Une collection n'accepte pas deux fois la même identité. Aucun réordre global implicite des anciens manifestes n'est appliqué. Les deux déclarations sont :

| Pose | Source conservée | SHA-256 de la cible historique |
|---|---|---|
| `kate_soiree_reload` | `motion_2026-12-14_lot7/kate_soiree_reload.png` | `acaba497e56d073a4057aee59d3d46495084d62010f2792e9befe7f2c82c2dfa` |
| `kate_soiree_crouch` | `motion_2026-12-14_lot7/kate_soiree_crouch.png` | `45e6a1a8b04d504aba5d1d5104228d60f74743ebe9a0e54bb8c5b98f152f7bd0` |

Ces chemins sont relatifs à `assets/dossier_curien/`. Les quatre manifestes précédents correspondent toujours octet pour octet à la base du travail. Le test charge aussi directement les huit sources du lot7, afin que les deux révisions ne fassent pas disparaître le contrôle de leurs anciens fichiers. Il distingue les six sources toujours sélectionnées de leurs deux remplaçantes déclarées.

## Pixels et calibration

| Identifiant | Nature | Canvas natif | Pivot en pixels | Hauteur debout équivalente, px source |
|---|---|---:|---:|---:|
| `kate_soiree_reload` | Révision enregistrée | 1024 × 1536 | 480, 1485 | 1335.953 |
| `kate_soiree_crouch` | Révision enregistrée | 1254 × 1254 | 540, 1145 | 1539.116 |
| `james_recovery` | Manque résolu | 1024 × 1536 | 490, 1462 | 1249.762 |
| `james_reload` | Manque résolu | 1024 × 1536 | 495, 1500 | 1274.388 |
| `james_crouch` | Manque résolu | 1225 × 1284 | 570, 1190 | 1459.082 |
| `gary_recovery` | Manque résolu | 1086 × 1448 | 530, 1385 | 1245.925 |
| `gary_reload` | Manque résolu | 1086 × 1448 | 535, 1387 | 1252.123 |
| `gary_crouch` | Manque résolu | 1377 × 1142 | 645, 1103 | 1524.863 |
| `magician_walk1` | Manque résolu | 1024 × 1536 | 520, 1450 | 1406.685 |
| `magician_walk2` | Manque résolu | 1024 × 1536 | 520, 1450 | 1406.685 |
| `g_block` | Manque résolu | 1199 × 1312 | 560, 1267 | 1448.000 |
| `g_crouch_guard` | Manque résolu | 1254 × 1254 | 545, 1110 | 1517.615 |
| `chariot_crouch` | Manque résolu | 1536 × 1024 | 620, 1003 | 1252.123 |
| `chariot_crouch_guard` | Manque résolu | 1536 × 1024 | 655, 987 | 1190.137 |

Chaque image a été inspectée individuellement. Les points anatomiques et appuis figurent dans `calibration.json`, avec une incertitude manuelle de quatre pixels. La hauteur équivalente suit le rapport sommet de tête–menton ou casque–bas du masque à la référence debout. La silhouette d'une pose agenouillée et la lame de Chariot ne déterminent pas cette échelle : les poses basses ne sont donc pas agrandies jusqu'à une hauteur debout.

Magician utilise deux phases flottantes adaptées aux identifiants `walk1` et `walk2`. Les cornes et oreilles ne servent pas à mesurer sa tête. Son pivot `[520, 1450]` est une origine virtuelle sous les griffes, qui conserve environ 10–11 pixels de suspension à sa hauteur de profil. Il ne représente pas un contact de pied. Les règles de déplacement, d'altitude, de saut et de collision restent celles du sélecteur existant ; aucun cycle original de vol complet n'est certifié.

Les boîtes utiles sont mesurées à alpha supérieur à 127, accompagnées des boîtes de revue à alpha supérieur à 16. Les alpha maximums de 254 restent valides. La couleur RGB sous des pixels d'alpha zéro ne constitue pas un fond visible, même lorsque certains aperçus montrent un halo. Aucun recadrage, redimensionnement ou réencodage du PNG source n'a été appliqué.

## Révision finale des détails de Kate

Une revue indépendante de la première proposition de `kate_soiree_reload` a identifié une ouverture sous le col trop courte et une boucle d'oreille absente. La proposition initiale est conservée dans `review_sources/kate_soiree_reload_candidate1.png`, hors des assets actifs. La version finale affiche l'ouverture allongée et la boucle d'oreille ; le geste, le format 1024 × 1536 et les appuis sont conservés. Le sommet de tête mesuré passe de 69 à 68 pixels ; les autres repères anatomiques restent cohérents.

Le premier test à 445/0 précède cette retouche. Après remplacement du seul PNG, le builder et le validateur ont été relancés, puis **ce seul fichier a été réimporté** et le test réel a de nouveau obtenu **445/0 sans diagnostic**. L'instantané préliminaire reste séparé de l'instantané final. `generation_inputs.json` et `NATIVE_CHECKS.json`, fournis par la tâche principale, conservent la provenance exacte des générations et des copies.

## Consommation par le jeu et validation

Les tests appellent les véritables commandes de combat et les fonctions de présentation avec les textures importées. James et Gary passent réellement par leur récupération après leur spécial, sans flash de tir pendant cette pose. James, Gary et Kate utilisent leur nouvelle recharge jusqu'à l'avant-dernier tick ; les munitions se remplissent au tick final habituel. Les entrées bas et bas-arrière consomment les nouvelles poses basses ; un impact réellement bloqué consomme la parade de G sans dégâts. Les deux orientations du déplacement de Magician utilisent les deux phases et leur géométrie enregistrée.

Le registre, les rectangles de silhouette, les pivots dessinés, l'échelle anatomique, le portrait existant, les émetteurs de contact, les ressources historiques et les règles de temps et de munitions sont couverts.

| Vérification finale | Résultat observé |
|---|---|
| Builder | 14 images, 2 révisions, 12 résolutions ; 74 entrées / 72 actifs ; provisoire faux |
| Validateur Node réel | 74 sources conservées, 72 actifs, 2 sources remplacées ; sortie 0 |
| Auto-tests Node | **34 cas réussis** |
| Import | 14 nouvelles sources dans la copie existante, puis 1 réimport pour la retouche finale ; sorties 0 |
| Test Godot Motion 4.7.2 final | **445 contrôles, 0 échec**, sortie 0 en **13,483 s** ; aucun avertissement, erreur ou fuite signalée |
| Intégrité | 14 PNG finaux identiques dans la copie ; 14 caches liés au bon MD5 source ; 2 cibles historiques inchangées |
| Empreintes | 322 fichiers enregistrés rapprochés du checkout après le test final |
| Relecture indépendante du contrat | Aucun défaut concret relevé par audit_repo |

Les 14 fichiers `.png.import` finaux ont été recopiés depuis la copie temporaire. Aucun import du checkout principal, nouvelle copie complète du projet, export ou paquet n'a été effectué par ce travail Motion. La tâche principale vérifie séparément le reste de la suite Saga/HUD.

Les commandes, durées et empreintes des logs figurent dans `VALIDATION.json`. `TESTED_INPUTS.json` enregistre l’état du projet au moment du test final ; `PRELIMINARY_TESTED_INPUTS.json` garde la version antérieure à la retouche. Cet instantané de 322 fichiers est plus large que les dépendances réellement chargées par Motion et ne prouve pas l’exécution de chacun des scripts enregistrés. La tâche principale a ensuite ajusté le nettoyage audio de `scripts/smoke_dossier_curien.gd` et `tests/test_saga_rush.gd`, deux tests que Motion n’exécute pas. Leurs empreintes historiques restent dans l’instantané ; leurs versions finales et leurs résultats relèvent du reçu séparé de continuation. Le runtime et les entrées effectivement exercées par les 445 contrôles Motion sont inchangés. `IMPORT_CHECKS.json` contient les preuves des sidecars et caches. Les journaux bruts sont conservés dans `qa_logs/`.

## Fidélité restant ouverte

Les deux retouches vestimentaires Kate suivies depuis le lot8 sont traitées pour les poses livrées. Cela ne certifie pas chaque motif, proportion ou transition de son costume à 1:1.

Les nouveaux dessins de James et Gary suivent les références fournies : pistolets argentés, coiffure plus courte et sombre de James, cheveux bruns et costume marine de Gary. **Leurs six anciennes poses de combat respectives restent à harmoniser** : garde, préparation, contact, recul et les deux marches. Ces douze corrections de fidélité sont suivies séparément dans `MANQUANTS.json` ; elles ne sont pas décomptées des douze nouveaux états résolus ici.

Les poses nommées, les images intermédiaires, les cycles complets et la fidélité canonique sont des mesures différentes. Ce lot ne certifie ni une animation complète ni une reconstruction canonique 1:1. Il ne constitue pas une session graphique/manette, une capture de rendu ou une nouvelle publication exportée.
