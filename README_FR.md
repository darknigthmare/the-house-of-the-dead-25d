# The House of the Dead 2.5D

Recréation fan-made originale du rail shooter d'arcade de 1997, construite avec Godot 4.7.1. Les acteurs organiques sont des sprites animés placés dans un monde 3D réel : perspective, occultation, rails de caméra, hitboxes corporelles et collisions restent tridimensionnels.

Le socle V2 fournit 38 atlas directionnels uniques de 2048×2048 RGBA, avec huit vues et huit états sémantiques par acteur. Sam A1 possède désormais un profil V3 atomique réellement animé : cinq feuilles séparées (`idle`, locomotion, attaque, recul, mort), chacune avec huit directions indépendamment dessinées et huit images chronologiques, sans miroir gauche/droite. Les 37 autres profils restent en V2 : la couverture V3 réelle est donc **1/38**, pas une conversion prétendue de tout le casting.

Le projet propose une campagne jouable en quatre chapitres avec embranchements, scientifiques à sauver, objets destructibles, Chariot, Hangedman, Hermit, Magician, les rematchs du dernier chapitre, trois fins, crédits, score, vies, munitions, continues et coopération locale à deux joueurs. Entraînement, Boss Rush, sélection de chapitre et classement local sont également accessibles depuis le menu; une partie non-démo terminée demande trois initiales avant d'enregistrer son score.

## Marée noire — campagne originale

Campagne en cinq actes (8 à 9 lieux par parcours et par acte) accessible depuis le menu (1 ou 2 joueurs) : histoire, personnages, créatures, boss, niveaux et dessins propres à ce projet. Données : `data/runtime/black_tide_timeline.json`. Dessins : `node scripts/build_black_tide_art.cjs`. Test : `scripts/smoke_original_campaigns.gd`.

Les 54 lieux sont de vrais décors 3D construits au chargement : `src/scenery/black_tide_sets.gd`, `black_tide_town.gd` et `black_tide_station.gd` (un lieu par fonction), `scenery_props.gd` (maisons, bateaux, phare, machines…) et `scenery_kit.gd` (formes, matières, lumières, regroupement des maillages).

L'action est continue à l'intérieur d'un acte : la caméra traverse le lieu, passe une porte et ressort dans le suivant, sans panneau ni fondu. Une sortie se déclare avec `gate(...)` dans la fonction du lieu.

Chaque lieu enchaîne plusieurs vagues, déclarées dans `waves` : assauts de côté ou dans le dos, pannes de lumière, survivants, caisses de soin, mini-boss et dangers à détruire avant l'impact. Le chemin dépend de leviers, d'interrupteurs, de sauvetages ou de ces dangers. Code : `src/gameplay/gameplay_runtime_events.gd`.

## Campagnes de la saga — un hommage par jeu

Menu « Campagnes de la saga » : six campagnes de plus, une par jeu (*The House of the Dead 2*, *III*, *4*, *Overkill*, *Scarlet Dawn* et *Zombie Revenge*), chacune en cinq actes et 40 lieux, avec deux embranchements par acte. Elles reprennent les héros, créatures, boss et ambiances du jeu concerné. **Les niveaux, les dialogues et les intrigues sont écrits pour ce projet : ce ne sont pas des copies des campagnes d'origine.** Le premier jeu garde sa campagne arcade en quatre chapitres.

- Contenu (histoires, lieux, textes) : `scripts/saga_campaigns_content.py`. Combats et trajets : `python3 scripts/build_saga_campaigns.py`, qui écrit `data/runtime/saga_*_timeline.json`.
- Décors : `src/scenery/saga_sets.gd` compose chaque lieu à partir de sa ligne `place`.
- Sprites : `python3 scripts/build_saga_sprites.py`, à partir des dessins déjà présents dans le dépôt.
- Test : `scripts/smoke_original_campaigns.gd -- --campaign=saga_2 --act=1 --route=failure`.

## Armurerie, skins et rendu

Menu **Armurerie** : six armes spéciales (magnum, fusil à pompe, mitraillette, arbalète, lance-grenades, bobine Tesla) et douze finitions par joueur. En jeu, **E** ou la **molette** dégaine l'arme spéciale (joueur 2 : **H**, manette : **Y**). Ses chargeurs sont limités, rendus à chaque acte ; une médaille en donne un de plus. Sans arme spéciale, les règles arcade ne changent pas.

Des créatures rares (dorées, ardentes, gelées, toxiques, spectrales, sanglantes, du néant) valent le double dans les sept campagnes originales. Les combattants du Dossier Curien ont dix skins, dans l'écran des tenues.

La campagne arcade utilise maintenant les décors 3D dans ses 43 lieux. Reflets et brouillard volumétrique se coupent seuls si la machine est trop lente ; l'option « Rendu avancé » les désactive.

## Dossier Curien — sources du 20 novembre 2026, lots 1 à 6

Le mode de combat 2D propose **24 combattants, 26 parcours Histoire, 33 arènes et 29 épreuves d’archives**. Le sixième lot ajoute **Sous-sols AMS — Escape**, **Annexe — Scarlet Dawn**, **Manoir — Papa’s Palace of Pain** et **Égouts industriels — Zombie Revenge**, chacun avec trois plans peints. Le [rapport des quatre lieux](docs/dossier_curien/saga/production/stages_2026-11-20_lot6/RAPPORT.md) précise les captures examinées et les décisions d’adaptation. Les quatre arènes représentent un secteur de leur lieu ; les autres salles et parcours restent au listing.

La galerie contient **93 fiches : 40 entrées historiques, puis 9, 12, 8, 9, 11 et 4 ajouts dans six lots**. Le filtre **The House of the Dead — Saturn/PC Mode** réunit Rogan2, G2, Sophie et la chercheuse DBR. Ces études de costume s’appuient surtout sur les modèles du PC Mode Windows ; leur concordance visuelle précise avec Saturn reste ouverte sur les quatre fiches. Elles sont statiques et non jouables. Le [reçu des costumes](docs/dossier_curien/saga/production/catalogue_2026-11-20_lot6/COSTUMES.md) et le [manifeste de galerie](data/assets/dossier_curien_gallery_2026-11-20_lot6.json) conservent les détails observés et ceux qui sont interprétés. Les deux tenues alternatives sélectionnables de Kate et Ryan appartiennent au système de combat existant.

**Neuf nouvelles poses de Rikiya sont intégrées au rendu de combat** : montée et descente du saut, accroupissement, garde accroupie, blocage, projection, victoire, provocation et finition. Elles possèdent leurs propres images, dimensions, pivots et hauteur anatomique de référence. Le [rapport motion](docs/dossier_curien/saga/production/motion_2026-11-20_lot6/RAPPORT.md) et son [inventaire dérivé](docs/dossier_curien/saga/production/motion_2026-11-20_lot6/MANQUANTS.json) documentent la réduction de **277 à 268 poses minimales manquantes**. Des images intermédiaires restent nécessaires pour obtenir des animations complètes.

Le [bilan du sixième lot](docs/dossier_curien/saga/production/catalogue_2026-11-20_lot6/BILAN_LOT.md), le [catalogue courant des personnages et tenues](docs/dossier_curien/saga/production/catalogue_2026-11-20_lot6/PERSONNAGES_TENUES.md) et le [listing des stages](docs/dossier_curien/saga/production/catalogue_2026-11-20_lot6/STAGES_MANQUANTS.md) poursuivent les manques. Les **53 illustrations** des six lots conservent **18 réserves explicites de référence visuelle**. Les familles de tenues partiellement couvertes, la forme boss de Mother et les **204 masters historiques non récupérés** restent suivis séparément. Le [cinquième lot](docs/dossier_curien/saga/production/catalogue_2026-11-20_lot5/BILAN_LOT.md) garde son périmètre daté.

**Ces lots se jouent depuis les sources. Les PCK Godot 4.7/4.6.3 et les fichiers web antérieurs n’ont pas été reconstruits pour les ajouts du 20 novembre.** Les [instructions courantes](docs/dossier_curien/JOUER.md) précisent le lancement et le contenu de chaque distribution ; la [bible](docs/dossier_curien/saga/BIBLE_SAGA.md) et le [reçu de validation](docs/dossier_curien/saga/production/catalogue_2026-11-20_lot6/VALIDATION.md) détaillent l’intégration et ses limites. Les preuves de release des sections suivantes restent rattachées à leurs révisions d’origine.

## Développement après v0.5.0 — continuité connectée

L’arbre de travail relie désormais les rails consécutifs par des origines spatiales communes et un raccord planaire exact de **9 mètres**. Un `connector_root` physique temporaire fournit sol, parois, arche, collisions et deux moitiés utilisant les matériaux des anciens et nouveaux décors. Le masque commence à **0,79**, avant l’intersection connue du mur Steel Door. Le chapitre 2 suit maintenant `raised_bridge`/`lower_stairs` -> `corridor_cache` -> `roof_approach` -> `roof_rescue` -> Hangedman.

La séquence Curien précède réellement Magician : le tir et les dégâts du boss restent verrouillés pendant **7,13 secondes**, puis le combat dynamique commence; une défaite de boss conserve l’image **0,50 seconde** avant la route suivante. Les 7,13 secondes sont un repère `internal_sync_only_tbd_authorized_build`, pas un timing arcade certifié. Le lanceur QA échoue désormais sur les diagnostics Godot de script, parsing, compilation ou chargement même si le processus retourne zéro.

La QA complète V3 passe **328/328**, avec cœur déterministe **1 281 assertions** et finale Curien **60 assertions**. Elle inclut les tests de chargeur atomique (**67 assertions**), lecteur directionnel (**97**) et manifeste de production (**30**), plus les smokes directionnel et gameplay exécutés directement depuis le PCK exporté. `npm test` passe avec la QA de données **307/307** et l’audit atteint **905 contrôles / 6 avertissements / 0 erreur**. Le Web V3 repatché passe `qa:web` **311/311** et `verify:web`; il mesure **128 928 010 octets** sur neuf fichiers, dont un PCK de **89 083 616 octets** (`9246e5bf…`). Le commit contenu `780cda2`, la [CI 33287894719](https://github.com/darknigthmare/the-house-of-the-dead-25d/actions/runs/33287894719) et Vercel `dpl_DjHWcdSNUbY6xL9isCzVjounPzS3` sont publiés sur [la production](https://the-house-of-the-dead-25d.vercel.app), avec SHA-256 publics identiques. Les limites restent explicites : aucun build/timestamp de référence autorisé (`TBD-AUTH`), décors reconstruits par nœud, 37 profils encore en V2, pas de QA visuelle navigateur pour cette vague et aucun nouveau tag de release.

## Release publique v0.5.0 — poursuite, collisions et rythme des routes

La [release GitHub v0.5.0](https://github.com/darknigthmare/the-house-of-the-dead-25d/releases/tag/v0.5.0) est publiée depuis le tag immuable `v0.5.0`, au commit exact [`6d84764`](https://github.com/darknigthmare/the-house-of-the-dead-25d/commit/6d84764745102b95e22b2462eeaa364103678c0b). Les [contrôles de release](https://github.com/darknigthmare/the-house-of-the-dead-25d/actions/runs/33136431022) sont verts et le build Web vérifié est disponible sur [Vercel](https://the-house-of-the-dead-25d.vercel.app). Les ennemis de mêlée convergent sur X/Z, restent devant la caméra et répètent approche, anticipation, attaque et récupération. Les volumes OBB bloquent acteurs et projectiles visibles. Un connecteur par interpolation d’Hermite relie les poses caméra entre deux nœuds et un solveur générique maintient les acteurs sur les surfaces praticables détectées.

En coopération locale, une menace choisit un joueur vivant et un projectile lancé conserve ce destinataire au lieu de basculer silencieusement vers le survivant ; une menace assignée à un civil ne se rabat jamais sur un joueur. Chaque attaque de boss exige un télégraphe entièrement visible et continu de 0,90 seconde, réinitialisé après toute perte de visibilité. Les acteurs morts quittent immédiatement la collection active, tandis que leur disparition visible reste suivie séparément jusqu’au nettoyage différé ; les acteurs sans sprite et le nettoyage global suivent la même retraite garantie.

La campagne v0.5.0 contient **43 nœuds**, **53 arêtes** et **8/4/8/2 routes** dans les chapitres 1 à 4. Elle déclare **98 apparitions ordinaires**, dont **68 à 71** suivant le parcours, **20 civils placés / 15 rencontrés**, **34 rencontres multi-vagues**, **14 profils de props / 105 placements / 9 événements d’état**, huit destructibles et quatre vies cachées. La dernière vague d’une rencontre multi-vagues commence à au moins **82 %** de son budget. Les budgets fixes hors boss dynamiques sont **106,5 / 97,4 / 93,1 / 40,4 secondes** pour les chapitres 1 à 4 : ils ne représentent pas la durée murale de la campagne.

Les preuves de release sont : `npm test` **295/295**, cœur déterministe Godot **975 assertions**, orchestration QA **313/313**, QA Web **299/299**, vérificateur d’environnement **1 977 assertions**, audit de contenu **889 contrôles / 6 avertissements connus / 0 erreur**. Windows mesure **191 497 768 octets** (`b1411c67ae6c9636bd00ac6557c4fbe8f6206cff2a23ec843bce57d4015ea280`) et est resté actif après neuf secondes de démarrage ; Linux mesure **155 862 360 octets** (`1e39c76ec8c168f6cc922683f8020123621c7b0384285f3c4ef38e80f4bc511b`). Le Web contient **9 fichiers / 122 236 534 octets**, dont un PCK de **82 392 140** (`b85a0d00b07178efe07bcd3b8fec872fe66e735d6c48a1ff9edbbd5d4e2ca7f3`), un WASM de **39 513 091** (`35116f68540ac41acf7d71ea457added91b5e960a9cca3e2acc72918eaf01277`) et un HTML de **5 590 octets** (`e9cb46807cdf85ceeb0c40e0dfbbf87232b5a7c7ccb3c427fe881f2b76fc6c1f`). L’archive source publique extraite repasse indépendamment la même suite du dépôt, 295/295.

La QA navigateur publique fraîche charge le menu puis une vraie partie à 1280×720 avec `crossOriginIsolated=true`, un unique canvas 1280×720 `role=main` portant le bon libellé accessible, toutes les ressources en HTTP 200, aucune erreur de page ni overlay, et uniquement les logs d’information Godot/WebGL normaux. Le raccord Hermite ne rend pas le monde persistant : le décor est encore reconstruit entre les nœuds, et le solveur de sol reste générique. Les décisions #2/#6 sont des substituts inexacts; #3/#4/#9 restent provisoires. Les 38 atlas fournissent 2 432 cellules, mais seulement huit états sémantiques par direction et plusieurs vues droites miroitées. Trois variantes ennemies restent non arcade-exactes. Sans `licensed_assets/` ni `reference_build/`, aucune fidélité Sega exacte n’est certifiée.

## Release publique v0.4.0 — intégrité des routes et des composants

La [release GitHub v0.4.0](https://github.com/darknigthmare/the-house-of-the-dead-25d/releases/tag/v0.4.0) est publiée depuis le commit exact [`b3b8b3b`](https://github.com/darknigthmare/the-house-of-the-dead-25d/commit/b3b8b3b37a027189a83afaa21e6e959debbd99a5), validé par la CI. Cette vague aligne les graphes de routes sur la timeline jouable, exige l’identifiant exact de l’objet détruit pour les embranchements associés, active les contrôleurs dédiés des pickups, destructibles, scientifiques et apparitions ennemies, et stabilise les changements de direction des sprites par hystérésis. La production Vercel vérifiée est disponible sur [the-house-of-the-dead-25d.vercel.app](https://the-house-of-the-dead-25d.vercel.app).

## Release précédente — v0.3.0, lisibilité des attaques et contenu d’environnement

La release v0.3.0 corrige les dégâts qui pouvaient sembler invisibles. Une attaque de mêlée ordinaire ou de soutien de boss doit désormais être visible, terminer sa préparation et atteindre un vrai contact 3D. L’ancien chemin basé uniquement sur la profondeur a été supprimé. Les attaques à distance utilisent des projectiles visibles, destructibles et tirables, avec une distance minimale de trajet à l’écran avant tout impact. Chariot et Hangedman avancent physiquement lors de leurs frappes; Hermit et Magician lancent leurs projectiles dédiés.

Les proportions des props ont été recalibrées. La lampe de jardin possède des états allumé/éteint lisibles, et les résidus blancs des transparences ont été nettoyés sur la lampe, la grille du domaine, le lustre et l’applique murale. La grille, les portes et les réservoirs de laboratoire changent maintenant d’état via des événements runtime; un sauvetage de scientifique ne peut plus être confondu avec la destruction d’un objet.

La salle bonus du chapitre final contient désormais douze collectibles réels dans le monde 3D — quatre vies, trois grenouilles dorées et cinq médailles — sans ennemi ni caisse de substitution. Les 25 profils ennemis disposent d’un chemin runtime et les sept familles de projectiles sont atteignables. Trois placements de variantes (`sam_a1`, `kenfis_f1`, `name_g2`) restent volontairement marqués comme provisoires jusqu’à comparaison avec une référence arcade autorisée.

Quatre effets décoratifs originaux OpenAI, chacun en bande RGBA de huit images, sont intégrés : gouttes, écoulement d’eau, arc électrique et balayage de moniteur. La finale Curien/Magician comprend aussi une attaque visible, le recul, la chute et le maintien au sol de Curien. La QA locale complète passe 282/282 après les régressions de lisibilité des attaques; le ZIP source public extrait repasse 272/272 sans les rapports privés optionnels.

Le commit/tag exact [`8add70a`](https://github.com/darknigthmare/the-house-of-the-dead-25d/commit/8add70a31a751928ea12c247ca584d8b030b2139) est publié dans la [release GitHub v0.3.0](https://github.com/darknigthmare/the-house-of-the-dead-25d/releases/tag/v0.3.0), dont les cinq assets distants correspondent aux tailles et SHA-256 locaux. La production Vercel `dpl_KUcS7Xh1NEMU2GRJTki2Hc4kwPuy` est `Ready` sur [the-house-of-the-dead-25d.vercel.app](https://the-house-of-the-dead-25d.vercel.app); racine, PCK et WASM sont octet pour octet identiques au build vérifié et Chromium public ne remonte aucune erreur de page.

## Démarrage rapide

1. Ouvrir `project.godot` avec Godot 4.7.1 stable.
2. Lancer la scène principale.
3. Choisir Arcade Authentique, Coop locale, Entraînement ou Boss Rush.

- Joueur 1 : souris, clic gauche pour tirer, clic droit ou `R` pour recharger.
- Joueur 2 : flèches, `F` pour tirer, `G` pour recharger.
- Manettes : stick droit, A pour tirer, B pour recharger, Start pour rejoindre.
- `1`/`2` : rejoindre; `Échap` : pause.
- En cadrage 4:3, tirer dans une barre latérale recharge hors écran.

## Architecture et construction

La campagne est pilotée par `data/runtime/campaign_timeline.json`, les graphes par `data/routes/`, le fallback V2 par `data/assets/sprite_manifest.json` et les profils V3 atomiques par `data/assets/sprite_manifest_v3.json`. Les systèmes spécialisés sont sous `src/core`, `src/rail`, `src/gameplay` et `src/tools`. Les ressources commerciales absentes sont consignées dans `docs/MISSING_LICENSED_ASSETS.md`.

```powershell
npm.cmd test
npm.cmd run qa
& '.tools\godot-4.7.1\Godot_v4.7.1-stable_win64_console.exe' --headless --path . --export-release 'Windows Desktop'
& '.tools\godot-4.7.1\Godot_v4.7.1-stable_win64_console.exe' --headless --path . --export-release 'Linux'
& '.tools\godot-4.7.1\Godot_v4.7.1-stable_win64_console.exe' --headless --path . --export-release 'Web'
npm run fix:web-accessibility
npm.cmd run qa:web
npm.cmd run verify:web
```

## Correctif de distribution v0.2.1 — 25 août 2026

La v0.2.1 corrige l’autovalidation du ZIP source public : les rapports ImageGen privés restent volontairement ignorés, tandis que les manifestes et provenances suivis par Git restent obligatoirement vérifiés. Elle corrige aussi les séparateurs de chemins Windows qui bloquaient le vérificateur de décors sous Linux.

Le run GitHub Actions final [`32784226344`](https://github.com/darknigthmare/the-house-of-the-dead-25d/actions/runs/32784226344) passe `npm test`, `qa:web` et `verify:web` sur un checkout Linux propre. Le contenu de jeu et les binaires exportés sont identiques à v0.2.0; la [release v0.2.1](https://github.com/darknigthmare/the-house-of-the-dead-25d/releases/tag/v0.2.1) devient la distribution source recommandée sans déplacer ni réécrire v0.2.0.

La release pointe sur le commit/tag exact `c13d525d63dc9ef4e92d30c0ab5851047fa76f66`; le run final [`32784226344`](https://github.com/darknigthmare/the-house-of-the-dead-25d/actions/runs/32784226344) est vert. Les cinq fichiers GitHub sont `uploaded` : Source 227 864 129 octets (`1c402e67…`), Windows 90 978 140 (`17c0b671…`), Linux 81 014 969 (`69bec7bf…`), Web 62 151 092 (`8c559faf…`) et manifeste 421 octets. Le déploiement Vercel `dpl_3f4W7BXUfgMjeFjVh5wGd8N4xuzs` est `Ready`; racine/PCK/WASM répondent 200 et Chromium public reste sans erreur avec isolation active.

## Release publique v0.2.0 — 24 août 2026

La vague v0.2.0 fournit 38 atlas directionnels/2 432 cellules, 25 profils ennemis uniques, 20 matériaux de décor individuels, 33 nœuds d’environnement, six destructibles, 14 props, sept projectiles, trois familles HUD, quatre diagrammes de point faible et 28 cues audio procéduraux originaux. `npm.cmd test` passe 271/271 et l’orchestration complète `npm.cmd run qa` passe 280/280.

Les smokes sans avertissement de fuite valident deux joueurs, quatre chapitres, six tirs, le rechargement hors écran, les projectiles destructibles ou non, les visées manette indépendantes, les scores `+120`/`-100`, les initiales `COD` et la campagne complète : Chariot, Hangedman, Hermit, les deux rematchs, Magician, 15/15 scientifiques, fin et crédits.

Les exports v0.2.0 mesurent 161 321 616 octets sous Windows, 125 686 208 octets sous Linux et 92 060 382 octets pour neuf fichiers Web. Le PCK mesure 52 215 988 octets et le WASM 39 513 091 octets. Le build Windows est resté actif pendant le smoke de démarrage de huit secondes; `qa:web` passe 275/275 et `verify:web` est OK.

La QA Chromium locale, servie par Vercel avec les en-têtes de production, exécute Godot 4.7.1 WebGL2 mono-thread avec `crossOriginIsolated=true`. Elle a révélé puis fait corriger l’usage de `FileAccess` pour des textures importées; les loaders utilisent désormais `ResourceLoader`. Après réexport, la console reste sans erreur, le canvas accessible mesure 1258×622, et le menu, le démarrage P1, les décors, le HUD, le continue et la pause sont visibles. Aucune ressource réseau n’est bloquée.

La v0.2.0 est publiée au commit exact [`d79f86a`](https://github.com/darknigthmare/the-house-of-the-dead-25d/commit/d79f86ac9f1e3f990ff6fdc9535d165a2ca7db21) via le [tag et la release GitHub v0.2.0](https://github.com/darknigthmare/the-house-of-the-dead-25d/releases/tag/v0.2.0). Les archives Source (227 860 921 octets), Windows (90 978 140), Linux (81 014 969) et Web (62 151 092) sont téléversées; leurs SHA-256 distants concordent avec les fichiers locaux. Le déploiement Vercel `dpl_548ttUkKWa3tHvBQzkDDQzmNgx6Z` est `Ready` sur [the-house-of-the-dead-25d.vercel.app](https://the-house-of-the-dead-25d.vercel.app) : racine, PCK et WASM répondent en HTTP 200, le WASM utilise `application/wasm`, et COOP/COEP sont présents. La QA Chromium publique confirme `crossOriginIsolated=true`, un canvas 1258×622, le menu, le démarrage P1, le gameplay et le continue visibles, sans erreur console ni page.

Le cycle compact de huit états par direction est une base détaillée et jouable, pas une bibliothèque complète des animations licenciées de la borne. Restent hors validation actuelle : l'installation sur une machine Windows physique propre, les pistolets lumineux physiques, le profilage approfondi sur matériel nommé et la comparaison exacte avec une version de référence sous licence.

## Statut légal

Le dépôt ne contient ni ROM, ni extraction de la borne, ni musique, voix, logo ou géométrie commerciale. Les visuels livrés sont des créations fan-made originales OpenAI ImageGen ou des ressources appartenant au même utilisateur. Le projet n'est pas affilié à Sega.
