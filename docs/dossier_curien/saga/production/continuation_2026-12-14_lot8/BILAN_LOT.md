# House of the Dead 2.5D — Dossier Curien, lot 8

Date : 14 décembre 2026, Europe/Paris. Base de continuation : `711a432cacdb28c7d91e95ad20411faa040a0259`. Livraison dans la [PR nº 9](https://github.com/darknigthmare/the-house-of-the-dead-25d/pull/9).

## Résultat

Ce lot ajoute **13 PNG natifs indépendants, 13 354 322 octets**. Sept dessins reprennent des visuels déjà présents ; six comblent des poses nommées réellement absentes. Le suivi passe de **260 à 254 manques**. Les sept corrections sont distinguées des six résolutions de manques.

Le registre Motion passe de **47 à 60 visuels** : 59 poses de combat et un portrait de sélection. Le répertoire Dossier Curien contient désormais **466 PNG**, contre 453 avant ce lot. Les deux nouvelles références officielles/de fabricant sont conservées séparément des dessins de jeu.

## Dessins intégrés

| Personnage / tenue | Dessins | Nombre | Nature |
| --- | --- | ---: | --- |
| Kate Green, réception | Garde, anticipation, tir, réaction au coup, marche 1, marche 2 | 6 | Correction de poses existantes : silhouette du MP7 et détails vestimentaires |
| Kate Green, réception | Portrait de sélection | 1 | Harmonisation du visage et du costume ; ce portrait ne contenait pas d’arme |
| Kate Green, réception | Récupération après le tir, garde accroupie | 2 | Poses auparavant absentes |
| Agent G | Marche 1, marche 2, position accroupie | 3 | Poses auparavant absentes |
| Chariot | Blocage avec la hallebarde | 1 | Pose auparavant absente |

Les treize fichiers sont regroupés sous `assets/dossier_curien/motion_2026-12-14_lot8/`. Le [manifeste](../../../../../data/assets/dossier_curien_motion_2026-12-14_lot8.json), la [provenance de génération](../motion_2026-12-14_lot8/generation_inputs.json) et la [calibration](../motion_2026-12-14_lot8/calibration.json) précisent chaque source, prompt, empreinte, point d’appui et utilisation.

Les sept PNG historiques restent conservés à leur emplacement et leurs SHA-256 sont vérifiés. Les dessins corrigés sont sélectionnés par le registre Motion avant le repli vers les anciennes illustrations. Les collections historiques déjà enregistrées gardent leur priorité ; aucun remplacement implicite de leurs entrées n’est introduit.

## Rendu et fidélité

Le MP7 de Kate possède une silhouette cohérente dans les six états de combat repris. Le nouveau dessin de contact ne contient aucun flash peint : le rendu utilise un point de sortie mesuré sur le canon, dans les deux orientations du combattant. L’ancienne normalisation des marches de Kate n’écrase plus les dimensions et points d’appui de ses nouvelles poses.

Le rendu officiel SEGA et son gros plan de réception apportent les détails du col, de l’ouverture sous le col, du bijou argenté et des deux manches en dentelle. Le visuel Heckler & Koch documente la forme extérieure du MP7 ; il ne certifie pas la configuration exacte de l’arme dans chaque action de Scarlet Dawn. Voir la [grille de fidélité et ses sources](../../../sources_art/references-2026-12-14/FIDELITE_LOT8.md).

Les fichiers générés sont copiés sans découpe, recoloration, redimensionnement ni réencodage local. Les dimensions et l’alpha sont lus pour établir les métadonnées. Deux sorties possèdent un alpha maximal de 254 et des couleurs de fond cachées sous un alpha nul : elles restent transparentes ; aucune correction destructive n’a été appliquée pour modifier leur aperçu.

Les nouvelles marches distinguent un appui et une phase de passage. Ce sont des poses clés dessinées pour le mode de combat, pas des cycles complets ni un relevé des frames originales.

## HUD HOTD2 utilisé en partie

La cartouche HOTD2 du lot 7 alimente maintenant **six emplacements de munitions pour James et Gary**, uniquement dans le dossier HOTD2 classique, sans variante d’édition.

L’affichage lit le compteur réel du combattant : il suit la consommation des tirs et se remplit à la fin réelle du rechargement. Il ne modifie ni les munitions, ni les dégâts, ni les règles de combat. Le compteur numérique demeure disponible.

Les métadonnées et la fiche de la cartouche déclarent cet usage. La galerie conserve **99 fiches**, dont six supports : une cartouche raccordée au HUD et cinq supports consultables dans les archives.

| Support encore archivé | Travail nécessaire pour son utilisation en partie |
| --- | --- |
| Flamme de vie HOTD2 | Un compteur de vies correspondant ; les duels utilisent actuellement des PV et des manches |
| Gemme HOTD2 | Un événement de ramassage et sa récompense dans un parcours HOTD2 adapté |
| Chamber +2 | Un système d’équipement ou un mode Original consommant ce bonus |
| Coffret LIFE Scarlet Dawn | Un événement de ramassage correspondant dans le dossier Scarlet |
| Couteau de Drake Scarlet Dawn | Le consommateur du Drake de cet épisode et ses phases ; le Drake du parcours du manoir est un autre profil |

Le [rapport HUD](../support_hud_2026-12-14_lot8/RAPPORT.md) décrit les exclusions et les points d’intégration constatés. Cette rangée de cartouches est une adaptation du HUD du mode 2D ; elle ne vaut pas reproduction complète de l’écran arcade.

## Vérification initiale au commit 35cb004

| Contrôle ciblé | Résultat |
| --- | --- |
| Motion, PNG réels via Node | 60 visuels, 62 606 977 octets validés |
| Motion, cas de validation Node | 21 cas réussis |
| Motion dans Godot 4.7.2 | **315 contrôles, 0 échec**, sortie 0 |
| Import incrémental | 13 nouveaux PNG, sortie 0, sans diagnostic |
| HUD, texture native et commandes réelles | **140 contrôles, 0 échec** |
| Galerie, fixtures Godot | **64 contrôles, 0 échec** |
| Galerie, données réelles via Node | 7 collections et 59 ajouts non jouables vérifiés |
| Galerie, cas de validation Node | 54 cas réussis |
| Images natives | 13 SHA-256 identiques aux sorties générées ; références présentes |
| Supports du lot 7 | Six PNG inchangés |

Le test Motion contrôle notamment le portrait, les trois contacts du MP7 et leurs origines de flash, le dessin des marches, les postures basses et le blocage de Chariot. Sa fermeture laisse désormais le temps aux lectures audio de terminer après leur arrêt : le dernier passage ne signale plus d’instance ObjectDB conservée, d’erreur ni d’avertissement.

Les journaux et empreintes de cette première intégration sont conservés dans les [preuves Motion](../motion_2026-12-14_lot8/VALIDATION.json) et les [preuves HUD](../support_hud_2026-12-14_lot8/VALIDATION.json), explicitement associées au commit `35cb004`. Les 323 empreintes d’entrée Motion et les 13 empreintes d’entrée HUD correspondent à cette version. Le correctif du contrôle général de CI possède un reçu distinct, qui précise les fichiers et les résultats de la version suivante. La validation réutilise le projet temporaire déjà importé, sans import global du dépôt.

## Correctif du contrôle général de CI

La [CI nº 84](https://github.com/darknigthmare/the-house-of-the-dead-25d/actions/runs/49280166266) a validé les données, le web, le cœur déterministe et les contrôles V3, puis signalé deux échecs dans le smoke de la saga. Le sélecteur utilisait les nouvelles marches de Kate, mais le catalogue générique des marges ne contenait que leurs anciens chemins. Il renvoyait donc le canevas entier pour les nouveaux fichiers.

Le correctif enregistre les bornes Motion dans ce catalogue. Il privilégie les bornes revues à alpha > 16, puis les bornes visibles ou alpha des anciens manifestes, après validation des nombres, dimensions et limites. La conversion du rectangle conserve le format position/taille attendu. L’échelle anatomique, les pivots, les points d’émission et l’assertion du smoke restent inchangés.

Les nouveaux contrôles comparent les bornes aux pixels natifs des deux marches actives, des quatre marches historiques et d’une ancienne collection Motion. La lecture des PNG dans le test utilise explicitement leurs octets pour éviter les avertissements de chargement de ressources ; aucun fichier image n’est modifié.

| Vérification après correction | Résultat |
| --- | --- |
| Smoke de la saga, assertion conservée | **854 contrôles, 0 échec** |
| Motion et bornes réelles | **341 contrôles, 0 échec**, sans diagnostic |
| Extension / galerie réelle | **1 029 contrôles, 0 échec** |
| Fixtures de galerie | **64 contrôles, 0 échec** |
| HUD | **140 contrôles, 0 échec** |
| Boss Rush | **74 contrôles, 0 échec** |
| Atelier technique | **72 exercices, 229 contrôles, 0 erreur** ; six instances ObjectDB signalées à la fermeture de ce test distinct |

Le [reçu final du correctif](../ci_fix_2026-12-14_lot8/VALIDATION.json) et ses journaux documentent cette validation. Les six instances signalées par le test Atelier ne sont pas assimilées à un échec fonctionnel, ni masquées par le bilan sans diagnostic du test Motion. Le correctif ne relance aucun import et conserve les treize PNG natifs.

## Travail restant et portée

- **254 poses nommées restent ouvertes** dans la [matrice actualisée](../motion_2026-12-14_lot8/MANQUANTS.json).
- Les deux poses de Kate ajoutées au lot 7, `reload` et `crouch`, conservent le col fermé et le bijou compact de l’adaptation précédente. Ces deux retouches vestimentaires restent identifiées séparément ; elles ne sont pas des poses absentes.
- Les transitions intermédiaires, cycles complets et animations directionnelles du rail shooter restent à produire.
- Les cinq supports ci-dessus attendent leur consommation propre à l’épisode concerné.
- La fidélité canonique 1:1 n’est pas certifiée : les références disponibles ne permettent pas de vérifier chaque frame, accessoire caché, motif ou cadence d’origine.
- Aucun export PCK/web, nouvelle session graphique interactive ni déploiement n’est inclus dans ce lot. Les contrôles ciblés locaux ne remplacent pas ces étapes.

Le lot 7 reste dans la même PR. Les deux lots totalisent **27 nouveaux PNG de jeu, 24 627 526 octets**, avec une évolution cumulée des poses manquantes **268 → 254**.
