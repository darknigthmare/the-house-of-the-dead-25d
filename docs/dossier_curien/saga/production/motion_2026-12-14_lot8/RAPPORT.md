# Lot8 — poses natives, corrections de Kate réception et intégration réelle

Date : 14 décembre 2026, Europe/Paris. Base du travail : `711a432cacdb28c7d91e95ad20411faa040a0259`.

## Résultat

Le lot ajoute **13 PNG natifs distincts, 13 354 322 octets**. Sept visuels corrigent des états déjà disponibles : six poses de combat de Kate réception et son portrait de sélection. Les six autres résolvent des états effectivement absents. La matrice passe donc de **260 à 254 poses nommées manquantes** ; les corrections ne sont pas comptées comme nouvelles résolutions.

Le registre Motion contient maintenant **60 visuels dans quatre collections : 59 poses de combat et un portrait de sélection**. Les trois collections historiques restent inchangées. Aucun personnage ni comportement d'arme supplémentaire n'est ajouté par ce lot.

## Contenu et calibration

| Identifiant | Nature de l'ajout | Canvas natif | Pivot en pixels | Hauteur debout équivalente, px source |
|---|---|---:|---:|---:|
| `kate_soiree_guard` | Pose corrigée | 1199 × 1312 | 600, 1267 | 1206.667 |
| `kate_soiree_windup` | Pose corrigée | 1254 × 1254 | 570, 1212 | 1311.327 |
| `kate_soiree_contact` | Pose corrigée | 1254 × 1254 | 560, 1221 | 1108.163 |
| `kate_soiree_recoil` | Pose corrigée | 1199 × 1312 | 675, 1289 | 1194.354 |
| `kate_soiree_walk1` | Pose corrigée | 1199 × 1312 | 590, 1243 | 1175.884 |
| `kate_soiree_walk2` | Pose corrigée | 1024 × 1536 | 435, 1498 | 1372.891 |
| `kate_soiree_select` | Portrait corrigé | 1254 × 1254 | 630, 1233 | Sans effet UI |
| `kate_soiree_recovery` | Manque résolu | 1024 × 1536 | 480, 1500 | 1323.639 |
| `kate_soiree_crouch_guard` | Manque résolu | 1234 × 1275 | 600, 1236 | 1760.748 |
| `g_walk1` | Manque résolu | 1254 × 1254 | 600, 1163 | 1127.769 |
| `g_walk2` | Manque résolu | 1254 × 1254 | 565, 1166 | 1113.846 |
| `g_crouch` | Manque résolu | 1254 × 1254 | 560, 1139 | 1559.385 |
| `chariot_block` | Manque résolu | 1254 × 1254 | 540, 1221 | 1072.363 |

Chaque image a été inspectée individuellement. Les mesures de silhouette, les points anatomiques et les appuis sont conservés dans `calibration.json`, avec une incertitude manuelle de quatre pixels. La hauteur équivalente est calculée depuis le sommet de la tête jusqu'au menton ou au bas du masque, rapportée à la référence historique calibrée à 905 pixels source. La lame de Chariot et la hauteur totale d'une silhouette agenouillée ne déterminent pas l'échelle anatomique. La garde basse de Kate s'appuie sur le bas de la jupe repliée, légèrement plus bas que les semelles.

Les boîtes utiles sont mesurées à alpha supérieur à 127, accompagnées d'une boîte de revue à alpha supérieur à 16. Aucun pixel opaque ne touche un bord du canvas. Deux sources, `kate_soiree_walk2` et `kate_soiree_recovery`, ont un alpha maximum de 254 : leur contenu reste valide. La couleur RGB de pixels d'alpha zéro explique certains halos dans les aperçus ; elle ne constitue pas un fond visible. Le builder accepte un alpha maximum d'au moins 240 et ne réécrit aucun pixel.

Les 13 copies ont été comparées par SHA-256 aux sorties natives de génération et aux reçus `generation_inputs.json`. Elles sont restées identiques après l'import dans la copie de validation. Aucun recadrage, redimensionnement ou réencodage du PNG source n'a été appliqué. Les paramètres et fichiers générés par l'import Godot sont distincts des PNG natifs.

Le portrait de sélection représente un buste sans arme. Il harmonise le visage, le col ouvert et le bijou avec les nouvelles références ; il ne corrige pas une ancienne arme visible. Sa présentation utilise le cadre de sélection existant. Les métadonnées de pivot et de hauteur anatomique, imposées par le schéma commun, ne pilotent pas ce cadrage.

## Priorité des collections et préservation de l'historique

Les sept anciens fichiers Kate sont conservés sous `assets/dossier_curien/saga/`. Leurs chemins et leurs SHA-256 complets figurent dans `selection_plan.json` et dans `legacy_replacement` pour chaque entrée. Le contrôle final confirme leurs empreintes inchangées.

Ces anciens visuels provenaient du chargement historique de secours, pas des collections Motion précédentes. Le nouveau lot peut donc les prendre en charge sans remplacer une entrée enregistrée dans un ancien manifeste. La règle **première entrée acceptée gagnante** reste inchangée et les doublons entre collections restent refusés par le validateur. Le costume conserve `fighter_id=kate` et `art_id=kate_soiree` ; les nouvelles poses ne se propagent pas à la tenue de base.

Le registre accepte désormais explicitement `select`. Le validateur exige alors le rôle `selection_illustration`, aucune résolution de manque de combat et aucun émetteur. Il vérifie aussi la séparation entre `legacy_fidelity_correction` et `missing_named_pose`, les sources historiques conservées et les totaux correspondants.

## Consommation par le jeu

La sélection utilisait déjà `saga_texture()` et bénéficie de la priorité Motion. Aucun nouveau parcours UI n'a été introduit. Un ancien traitement propre aux marches de Kate écrasait toutefois la taille et le pivot fournis par Motion. Il est maintenant limité aux illustrations historiques dépourvues d'entrée Motion. Le test appelle réellement `illustration()` et `draw_fighter()` avec les textures importées, et enregistre leurs rectangles et transformations.

La nouvelle bouche du MP7 de contact est mesurée à **`emitter_px = [1041, 253]`**, sur le bord avant du canon. Le PNG ne contient pas de flash peint. Les contrôles suivent une véritable rafale de Kate dans les deux orientations : préparation, neuf ticks de contact répartis sur trois impulsions, récupération, coût de trois cartouches et retour au neutre. Ils rapprochent l'origine du flash dessiné avec le point mesuré, transformé par le rectangle et la transformation effectivement utilisés pour dessiner le corps.

Les commandes réelles de marche de G et de Kate consomment les deux nouveaux dessins dans les deux orientations. Le pivot est vérifié sur le sol et la taille dessinée reste celle du registre. Les commandes bas et bas-arrière consomment l'accroupissement de G et la garde basse de Kate. Un impact réel déclenche le recul corrigé de Kate ; un impact réellement bloqué déclenche la parade de Chariot sans modifier ses règles de dégâts.

## Validation obtenue

| Vérification | Résultat observé |
|---|---|
| Builder des métadonnées | 13 images, 7 corrections, 6 résolutions ; provisoire faux ; delta 260 → 254 |
| Validateur Node réel | 60 visuels, 62 606 977 octets, quatre collections ; sortie 0 |
| Auto-tests Node | 21 cas réussis ; sortie 0 |
| Import incrémental Godot 4.7.2 | Seulement 13 nouveaux PNG, copie temporaire existante ; sortie 0 en 11,119 s |
| Test Godot Motion | **315 contrôles, 0 échec**, sortie 0 en 7,245 s ; aucun diagnostic d'erreur, d'avertissement ou de fuite |
| Intégrité finale | 13 PNG natifs et 7 anciens PNG inchangés ; 323 empreintes de fichiers de la copie testée rapprochées du checkout |

Le test historique signalait quatre objets audio encore détenus lors de l'arrêt immédiat. Le diagnostic A/B conservé dans le dossier `support_hud_2026-12-14_lot8` identifie un flux WAV et trois lectures WAV. Le nettoyage du test attend maintenant 100 ms après l'arrêt et la suppression de l'arène, afin que le mélangeur audio libère ces lectures. Aucun son n'est désactivé et aucun timing de combat n'est modifié. L'exécution du lot8 ne produit plus ce signalement.

Aucun import du checkout principal n'a été lancé. Le cache déjà prêt de `/tmp/hotd-support-gallery-yptacn90` a été réutilisé. Les 13 nouveaux fichiers `.png.import` et les deux nouveaux `.gd.uid` du raccord HUD ont été recopiés tels quels depuis cette copie. Les logs bruts sont sauvegardés dans `qa_logs/`, les commandes et résultats dans `VALIDATION.json`, les empreintes des fichiers testés dans `TESTED_INPUTS.json` et les preuves natives/sidecars dans `NATIVE_CHECKS.json`.

## Limites et suite exacte

La matrice atteint 45 résolutions sur les 299 manques nommés du relevé initial, avec 254 encore ouverts. Elle ne mesure pas les images intermédiaires ni l'exhaustivité des animations. G et Kate possèdent chacun une marche en appui avant et une phase de passage avec genou relevé : cela fournit deux dessins distincts, sans certifier deux contacts de talons opposés ni un cycle complet. La matrice distingue désormais `two_walk_drawings` de cette affirmation de contacts.

Les nouvelles références corrigent le MP7 et les détails du col et du bijou de Kate dans les états livrés. **Les poses `reload` et `crouch` du lot7 conservent encore le col fermé et le bijou compact**. Leur harmonisation reste ouverte dans `MANQUANTS.json` comme suivi de fidélité, sans modifier le nombre de manques nommés et sans remplacer implicitement leurs anciennes entrées Motion.

L'échelle issue des repères anatomiques conserve la taille de tête ; elle ne supprime pas les différences de proportions présentes dans les dessins natifs. La configuration exacte de l'arme, chaque motif de dentelle et les transitions ne sont pas attestés image par image. Aucune animation complète ni fidélité canonique 1:1 n'est certifiée. Cette validation porte sur le routage, la géométrie de dessin et les états de jeu en exécution sans affichage ; elle ne constitue pas une capture graphique, une session manette, un nouvel export ou la validation globale du projet.
