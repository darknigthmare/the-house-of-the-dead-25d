# Cartouches du HUD HOTD2 — raccord du lot 8

La cartouche native du lot 7 est maintenant utilisée par le **compteur de munitions existant de James et Gary dans les duels du dossier HOTD2**. Six emplacements suivent leurs tirs et leurs recharges ; les emplacements vides sont atténués. Le compteur numérique reste lisible. Aucun PNG supplémentaire, combattant, bonus, projectile hostile ou comportement de combat n’est ajouté.

Le filtre exige le dossier `hotd2`, aucune variante d’édition, une identité `james` ou `gary` et une capacité de six cartouches. Les autres dossiers, les invités et les épreuves Typing, Pinball, Return ou Remake conservent leur affichage. Le module dessine le PNG entier en conservant ses proportions ; il n’écrit ni image découpée, ni atlas, ni nouvelle version du fichier. Cette disposition adapte l’interface au duel 2D et ne certifie pas un écran original reproduit à l’identique.

La fiche Cartouche décrit cet usage effectif. Les métadonnées distinguent **un affichage HUD actif** de **cinq supports uniquement archivés**, avec `gameplay_enabled:false` pour les six : aucun effet d’objet ni changement de règles. La galerie conserve **99 fiches, dont 93 historiques et six supports**.

## Consommateurs et blocages relevés

| Support | Situation actuelle | Suite nécessaire |
|---|---|---|
| Cartouche HOTD2 | Raccordée au compteur réel des duels HOTD2, pour James et Gary. | Disposition adaptée au combat 2D ; l’écran d’origine reste distinct. |
| Flamme de vie HOTD2 | Le duel utilise une barre de 100 PV et des manches, pas des vies d’arcade. | Un contexte HOTD2 avec vies discrètes et des références pour les états de la flamme. |
| Gemme HOTD2 | Aucun ramassage de gemme dans la route de duels ; le rail actif ne déclare que `life`, `frog` et `medal`. | Type de récompense, valeur attestée et événements de collecte du bon épisode. |
| Chamber +2 | Aucun mode Original ni équipement de ce bonus dans les consommateurs inspectés. | Inventaire, équipement et capacité de chargeur propre au mode Original. |
| Coffret de soin Scarlet Dawn | La route Scarlet est une suite de duels, sans ramassage de ce coffret. | Consommateur de soin et événements propres à Scarlet Dawn. |
| Couteau de Drake Scarlet Dawn | Le Drake actif `drake_e2` appartient au parcours du manoir ; ce n’est pas le consommateur Scarlet Dawn. | Acteur et lancer Scarlet Dawn attestés avant d’activer cette arme. |

La campagne rail chargée par le jeu reste le parcours Model 2 du manoir, avec un manifeste HUD/objets commun sans sélection d’épisode. Remplacer ses textures par celles de HOTD2 ou Scarlet Dawn mélangerait les jeux. Le nom de dossier `scarlet` et l’identifiant d’archives `scarlet_dawn` devront être reliés explicitement dans toute future intégration.

Pour un futur projectile utile immédiatement, Parlor possède déjà un consommateur `laser_dagger`, aujourd’hui associé à `thrown_dagger`. Il faut d’abord une référence visuelle propre à Parlor ; le couteau Scarlet Dawn ne résout pas ce manque.

Sources du constat : [routes des Chroniques](../../../../../src/dossier_curien/saga.gd), [HUD du duel](../../../../../src/dossier_curien/presentation.gd), [campagne rail](../../../../../data/runtime/campaign_timeline.json), [HUD et manifeste du rail](../../../../../src/gameplay/gameplay_runtime_base.gd), [ramassages et projectiles](../../../../../src/gameplay/gameplay_runtime_combat.gd), [association du projectile de Parlor](../../../../../src/gameplay/enemy_profile_library.gd).

## Vérifications exécutées

| Contrôle ciblé | Résultat |
|---|---|
| HUD natif : commandes réelles, recharge, exclusions, géométrie des deux côtés et fiches | **140 contrôles, 0 échec**, aucune alerte |
| Fixtures de chargement des archives | 64 contrôles, 0 échec |
| Vérificateur Node sur les PNG réels | 7 collections, 59 ajouts non jouables vérifiés |
| Cas Node de validation, dont restrictions du HUD et reçu d’intégration | 54 cas réussis |
| Reconstruction du manifeste et trois scripts de paquet | Vérification du manifeste et syntaxe réussies ; aucun paquet construit |
| Conservation des sources et images | 13 fichiers utiles identiques à la copie testée ; les six PNG identiques au lot 7 |

Une comparaison de dictionnaires Godot distinguait initialement la capacité JSON `6.0` de l’entier `6`. Le chargeur compare désormais chaque champ tout en imposant l’ensemble exact de clés. Le premier échec est conservé dans les journaux ; le test natif final est entièrement réussi.

Les listes des builders autonome et compatibilité incluent aussi le manifeste motion du lot 8. Elles exigent le nouveau module HUD dans le vérificateur de paquet. Cela prépare les exports futurs sans prétendre en avoir produit un.

## Diagnostic de fermeture audio

Le test motion historique reproduisait **276 contrôles réussis, zéro échec**, puis conservait un `AudioStreamWAV` et trois `AudioStreamPlaybackWAV`. L’essai comparatif ajoute une attente de 100 ms après `stop()`, `queue_free()` et l’attente de frame déjà présentes : **276/0 sans avertissement ni instance conservée signalée**. Le script de la copie temporaire a ensuite été restauré ; l’agent responsable du motion intègre le nettoyage dans son test du lot 8. Les deux sorties `--verbose` sont conservées dans `qa_logs/`.

## Portée et reproduction

Les preuves détaillées et empreintes figurent dans [VALIDATION.json](VALIDATION.json). Le [reçu d’intégration](integration.json) est distinct des sources de génération du lot 7. Le manifeste se reconstruit avec `python3 docs/dossier_curien/saga/production/support_2026-12-14_lot7/build_manifest.py --manifest-only` ; `--check` vérifie sa concordance sans écriture.

Aucun import global, QA globale, export, capture graphique ou session manuelle n’a été effectué pour ce raccord. Les imports natifs déjà disponibles ont été réutilisés. Les nouvelles images motion du lot 8 relèvent de leur validation séparée ; les anciens résultats du lot 7 restent un état historique.
