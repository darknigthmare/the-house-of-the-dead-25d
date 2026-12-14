# Correctif CI84 — bornes visibles des marches Motion

Date : 14 décembre 2026, Europe/Paris. Base distante : `35cb00410d12feda975c38efaa458d104361298c`.

## Cause et correction

La CI84 échouait sur deux assertions du smoke Saga : `Registered body excludes transparent margins: kate_soiree_walk1` et `kate_soiree_walk2`. Le résultat historique était **854 contrôles, 2 échecs**, avec Godot 4.7.1. Le log complet est conservé dans `qa_logs/ci84-failure-historical.log`.

Les nouvelles textures étaient bien choisies par le registre Motion. Toutefois, `load_textures()` enregistrait leurs pivots, émetteurs et hauteurs anatomiques sans enregistrer leurs rectangles de silhouette dans `visible_rects`. `visible_bounds()` retournait donc le canvas entier pour ces nouveaux chemins. Les PNG possédaient déjà des marges transparentes et des mesures revues correctes.

Le correctif dans `presentation.gd` enregistre désormais les bornes par le chemin normalisé de chaque entrée Motion. La priorité est `review_bbox_alpha_gt16`, puis `visible_bbox` pour les collections plus anciennes, puis `alpha_bbox`. Chaque candidat est vérifié indépendamment : coordonnées numériques finies, aire positive, rectangle entièrement contenu dans les dimensions natives. Un candidat invalide laisse essayer le suivant. Les coordonnées zéro et les extrémités égales aux dimensions sont acceptées. Les bornes Motion sont stockées en gauche/haut/droite/bas ; leur conversion en position/largeur/hauteur est explicite.

**Le smoke et son assertion sont inchangés, octet pour octet par rapport à la base.** Le dessin du combattant, les hauteurs `standing_height_px`, les pivots et les émetteurs sont également inchangés. Les rectangles visibles ne remplacent pas la calibration anatomique utilisée par les poses Motion.

## Vérification des pixels et de l'historique

Le test Motion ajoute 26 contrôles. Il lit indépendamment les octets PNG de la ressource réellement sélectionnée, décode leur alpha et mesure les bornes :

- les deux nouvelles marches de Kate réception, au seuil alpha supérieur à 16 ;
- les quatre marches historiques de Kate et Kate réception, par leurs chemins conservés explicites, au même seuil ;
- une pose de la première collection Motion, au seuil visible enregistré dans cette collection.

Les contrôles vérifient aussi la priorité des mesures et les replis face à des bornes négatives, hors canvas, inversées, vides, non numériques ou non finies. Le traitement des bords exacts du canvas est couvert. Les tests existants de marche réelle, de géométrie, de pivot au sol et d'orientation restent présents.

Un premier passage Motion donnait déjà 341/0, mais `Image.load_from_file(res://...)` émettait sept avertissements sur l'utilisation de cette API dans un export. Ce log est conservé. Le lecteur de validation utilise maintenant explicitement `FileAccess.get_file_as_bytes()` et `Image.load_png_from_buffer()`. Le passage final donne **341/0 sans diagnostic**, sans désactiver les avertissements.

## Résultats courants

| Vérification | Contrôles | Échecs | Diagnostics |
|---|---:|---:|---|
| Smoke Saga, inchangé | 854 | 0 | Aucun |
| Expansion | 1 029 | 0 | Aucun |
| Galerie | 64 | 0 | Aucun |
| Motion, avec les nouvelles vérifications | 341 | 0 | Aucun |
| Boss Rush | 74 | 0 | Aucun |
| Atelier technique | 229, couvrant 72 exercices | 0 | Six objets ObjectDB signalés à l'arrêt |
| HUD | 140 | 0 | Aucun |

Les sept processus retournent zéro : **2 731 contrôles fonctionnels, zéro échec**. L'avertissement de fermeture de l'Atelier est consigné séparément. Son script n'a pas changé ; sa cause n'est pas diagnostiquée dans ce correctif et aucune comparaison avec une exécution de base n'est revendiquée.

La copie `/tmp/hotd-support-gallery-yptacn90` et ses imports existants ont été réutilisés sous Godot 4.7.2. Aucun import, aucune nouvelle copie du projet ni export n'ont été réalisés. Seuls `presentation.gd` et `tests/test_saga_motion.gd` ont été actualisés dans cette copie. Les 305 empreintes enregistrées correspondent aux fichiers du checkout après exécution. Les 13 PNG du lot8 conservent leurs SHA-256 du manifeste.

## Empreintes du correctif

| Fichier | SHA-256 courant |
|---|---|
| `src/dossier_curien/presentation.gd` | `3e2f2194427f624ace023bfb4ba944193fdcac47091dd2a787597a44dac53423` |
| `tests/test_saga_motion.gd` | `aea9959b15d4472bf2636aca9c5d1804f3ed0e8525a0393f0b3c943ab270e8df` |
| `scripts/smoke_dossier_saga.gd` | `f380c022d2fe1f5e6bac265b683839d1e9ec8b0cd4892654bf46d89e034712fb` |

La relecture indépendante d'audit_repo n'a relevé aucun défaut concret dans l'enregistrement, les replis, les conversions de coordonnées ou la conservation de la calibration.

`VALIDATION.json` contient les résultats, commandes, durées et empreintes des journaux ; `TESTED_INPUTS.json` contient l'instantané final. `INITIAL_TESTED_INPUTS.json` conserve l'instantané avant l'ajustement du lecteur PNG de test. Les reçus initiaux du lot8 restent historiques : leurs anciennes empreintes ne doivent pas être présentées comme celles de ce correctif. La nouvelle CI distante reste à consulter après publication.
