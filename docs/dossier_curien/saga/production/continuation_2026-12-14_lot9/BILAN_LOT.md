# House of the Dead 2.5D — Dossier Curien, lot 9

Date : 14 décembre 2026, Europe/Paris. Base de continuation : `359cdff8c7a3140cee22d6dfb43582a1c17189eb`. Livraison prévue dans la [PR nº 9](https://github.com/darknigthmare/the-house-of-the-dead-25d/pull/9).

## Résultat du lot

**14 PNG natifs indépendants, 17 399 366 octets** : douze poses auparavant absentes et deux révisions vestimentaires de Kate réception. Les douze ajouts font passer la matrice minimale de **254 à 242 poses manquantes**. Les deux révisions corrigent des états déjà présents et ne réduisent pas ce compteur.

| Personnage / tenue | Dessins livrés | Nombre | Nature |
| --- | --- | ---: | --- |
| James Taylor, HOTD2 | Récupération, rechargement, accroupissement | 3 | Poses absentes ; cheveux et pistolet rapprochés du rendu SEGA |
| Gary Stewart, HOTD2 | Récupération, rechargement, accroupissement | 3 | Poses absentes ; cheveux, costume et pistolet rapprochés du rendu SEGA |
| Agent G | Blocage debout, garde accroupie | 2 | Poses absentes |
| Chariot | Accroupissement, garde accroupie avec hallebarde | 2 | Poses absentes |
| Magician | Deux phases de déplacement flottant | 2 | Dessins adaptés aux emplacements `walk1` / `walk2` du mode 2D |
| Kate Green, réception | Rechargement, accroupissement | 2 | Révision du col et du bijou de deux poses du lot 7 |

Les dessins sont regroupés sous `assets/dossier_curien/motion_2026-12-14_lot9/`. Le [manifeste](../../../../../data/assets/dossier_curien_motion_2026-12-14_lot9.json), la [provenance](../motion_2026-12-14_lot9/generation_inputs.json), les [contrôles des PNG natifs](../motion_2026-12-14_lot9/NATIVE_CHECKS.json) et la [calibration](../motion_2026-12-14_lot9/calibration.json) documentent chaque entrée.

## Références et corrections visuelles

Les nouveaux James suivent le costume gris clair, les cheveux courts brun très sombre et le pistolet argenté à poignée sombre du rendu promotionnel SEGA de HOTD2. Les nouveaux Gary reprennent les cheveux châtains ondulés, le costume bleu marine, les chaussures brun rouge et le pistolet argenté. Les deux références couleur sont hébergées par Game Watch dans sa présentation de HOTD2 & 3 Return de 2008 ; leur provenance distingue l’auteur des pixels et l’hébergeur.

Les six anciennes poses de chaque personnage (`guard`, `windup`, `contact`, `recoil`, `walk1`, `walk2`) demandent encore ces corrections. Les nouveaux dessins ne ferment pas cette dette de cohérence. L’aspect métallique du pistolet est documenté ; son modèle exact n’est pas déclaré certifié.

Les deux révisions de Kate rapprochent l’ouverture sous le col et le bijou argenté du gros plan officiel Scarlet Dawn. Elles conservent le geste, les deux manches en dentelle et le MP7 des poses précédentes. Les motifs et les gestes ne sont pas certifiés image par image. La tentative initiale du rechargement a été refusée par le générateur ; la sortie conservée provient d’une retouche limitée au vêtement et au bijou, dont le prompt exact est enregistré.

Pour Magician, une capture réelle du premier jeu sur Windows apporte une référence indépendante de silhouette. Sa résolution et son éclairage ne suffisent pas à certifier les détails de l’anatomie, la palette neutre ou l’identité avec le maillage arcade. Les deux phases flottantes complètent le déplacement du mode 2D à partir de l’illustration du projet ; elles ne sont pas présentées comme des frames arcade relevées. Elles n’ajoutent aucun vol physique, changement de collision ou nouvelle règle de déplacement.

Voir la [grille de fidélité et les trois références natives](../../../sources_art/references-2026-12-14/FIDELITE_LOT9.md).

## Intégration et conservation des versions

Le registre Motion contient **74 entrées sources conservées et 72 visuels actifs**, dont 71 poses de combat et un portrait. Les deux entrées historiques de Kate restent dans leurs anciens manifestes, avec leurs PNG inchangés.

Une révision déclare explicitement `replaces: {path, sha256}` et `counts_as_named_pose_resolution: false`. Le chargeur exige que cette cible soit précisément l’entrée encore active pour le même personnage, le même costume et la même pose. Une cible absente ou périmée, une empreinte différente, des métadonnées invalides ou une texture indisponible préservent le dessin précédent. Les doublons ordinaires gardent la priorité de la première entrée valide. Le validateur Node contrôle les octets réels des sources et la chaîne de révision avant toute publication.

Les pivots et l’échelle reposent sur des repères anatomiques mesurés. Les silhouettes agenouillées, la hallebarde de Chariot et les cornes de Magician ne servent pas à définir la stature. Le rendu conserve les canevas natifs entiers ; aucun PNG n’a été découpé, recoloré, redimensionné ou réencodé localement. Les aperçus RGB de certaines sorties montrent une couleur cachée sous leur alpha nul : les contrôles portent sur le canal alpha réel.

Les nouveaux états utilisent les commandes et les compteurs existants : récupération de l’action, recharge au dernier tic, entrée accroupie, garde basse, réaction de blocage et alternance des deux phases de déplacement. Aucun nouveau flash, projectile peint, coût en munitions ou durée d’action n’est introduit.

## Packs, Atelier et supports

Les listes des trois scripts de pack/compatibilité incluent le lot 9. Le vérificateur distingue les sources conservées des poses actives et des révisions déclarées. Le builder accepte maintenant la cartouche HOTD2 avec son contrat HUD exact, partagé avec `saga_hud.gd` ; son ancien garde limité aux archives aurait refusé cette entrée activée au lot 8.

Le test de l’Atelier attend 100 ms après l’arrêt et la libération de son lecteur audio. Le diagnostic avant/après conserve les mêmes 229 contrôles et 72 exercices ; les deux ressources WAV et les quatre lectures encore actives à la fermeture sont libérées. Les tests d’ouverture Curien et de Boss Rush laissent également la libération audio se terminer avant leur sortie ; leur dernier passage ne signale plus d’objets conservés. Le [rapport pack / Atelier](../pack_lab_2026-12-14_lot9/RAPPORT.md) et les [preuves de continuation](VALIDATION.json) conservent les diagnostics antérieurs et les résultats finaux.

Le HUD HOTD2 continue de lire les six munitions de James et Gary dans le dossier classique. La galerie conserve 99 fiches. La gemme, Chamber +2, la flamme de vie HOTD2, le coffret LIFE Scarlet Dawn et le couteau Drake Scarlet Dawn restent des supports archivés en attente de leurs consommateurs propres à l’épisode concerné. Aucun de ces cinq raccordements n’est déclaré terminé par ce lot.

## Validation

Les suites Godot qui exposent un compteur totalisent **2 835 contrôles, aucun échec**. Les huit étapes générales et le test Motion final sortent tous avec le code 0, sans erreur, avertissement ni instance conservée signalée.

| Vérification exécutée | Résultat |
| --- | --- |
| Motion : sélection, géométrie, révisions et commandes réelles | **445 contrôles, 0 échec** |
| Smoke de la saga | **854 contrôles, 0 échec** |
| Extension / galerie réelle | **1 029 contrôles, 0 échec** |
| Galerie, fixtures | **64 contrôles, 0 échec** |
| HUD HOTD2 | **140 contrôles, 0 échec** |
| Boss Rush | **74 contrôles, 0 échec** |
| Atelier | **229 contrôles, 72 exercices, 0 erreur** |
| Archives | **29 exercices, 0 échec** |
| Ouverture et parcours Curien depuis le menu principal | **0 échec** |
| Validateur Motion Node | **74 sources / 72 actifs / 2 révisions**, puis **34 cas de validation réussis** |
| Contrat HUD chargé par chemin absolu comme dans le builder | **4 contrôles, 0 échec** ; vraie cartouche acceptée, flamme refusée |
| Parse des trois scripts pack | **3 succès**, aucun diagnostic |

Les contrôles natifs confirment 14 PNG RGBA distincts, un cadrage entier avec marges transparentes et l’identité des octets avec les sorties du générateur. **786 empreintes d’entrée** de la suite générale correspondent à la copie exécutée et au checkout final. Le reçu Motion conserve son instantané propre ; les deux tests de fermeture corrigés ensuite sont explicitement distingués de ses dépendances et sont couverts par la suite de continuation.

L’import réutilise la copie existante : 14 nouveaux PNG, puis le seul rechargement Kate après sa dernière retouche. Le contrôle d’ouverture demandait aussi trois fonds historiques absents de cette copie allégée ; ils ont été récupérés sans modification depuis le commit de base et importés uniquement dans la copie de test. Les premiers diagnostics et cette préparation sont conservés dans les reçus ; aucun import global du checkout principal n’a été exécuté.

Le test HUD rejoint également la boucle de contrôle GitHub existante. Les [preuves Motion](../motion_2026-12-14_lot9/VALIDATION.json), les [preuves de continuation](VALIDATION.json) et la [relecture visuelle indépendante](VISUAL_REVIEW.json) décrivent précisément ce qui a été exécuté. La vérification GitHub du commit publié reste à lire après l’envoi de la PR.

## Compteurs et suite

Le dossier d’assets Curien passe de **466 à 480 PNG**. Les lots 7, 8 et 9 réunis ajoutent **41 PNG de jeu, 42 026 892 octets** dans la même PR, avec une progression cumulée de la matrice minimale **268 → 242**.

Il reste **242 poses nommées** dans la [matrice actualisée](../motion_2026-12-14_lot9/MANQUANTS.json), auxquelles s’ajoutent les révisions de fidélité et les animations complètes. Ce compteur mesure les poses nommées du mode de combat ; il ne représente pas tous les sprites, huit directions, objets, projectiles ou écrans de la franchise.

Aucun nouvel export PCK/web, nouvelle session graphique interactive ni déploiement n’est inclus. La fidélité canonique 1:1, les timings originaux et la fluidité d’un clip complet restent des vérifications distinctes des contrôles de chargement, de sélection et de géométrie.
