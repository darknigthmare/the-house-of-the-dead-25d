# Archives visuelles — objets, projectiles et interface, lot 7

> État historique du lot 7. Le [raccord HUD du lot 8](../support_hud_2026-12-14_lot8/RAPPORT.md) utilise depuis la cartouche dans le compteur de James et Gary, uniquement dans les duels HOTD2 classiques. Les cinq autres supports restent archivés. Le reçu et les contrôles ci-dessous décrivent la livraison initiale ; les preuves de l’usage actuel figurent dans le rapport du lot 8.

Six PNG natifs indépendants rejoignent les archives de Dossier Curien : **trois objets, deux éléments d’interface et un projectile**.

Les **93 fiches historiques** restent présentes. Les six nouvelles archives portent le total à **99 fiches**, sans nouvel ajout de personnage, combattant ou costume sélectionnable. Les **24 profils jouables et 33 arènes** restent ceux de la base.

## Contenu livré

| Élément | Épisode | Catégorie | Dimensions | Statut |
|---|---|---|---|---|
| Cartouche | The House of the Dead 2 | Interface | 1312 × 1199 | Références examinées, réserves conservées |
| Chamber +2 | The House of the Dead 2 | Objet | 1312 × 1199 | Références examinées, réserves conservées |
| Gemme bonus | The House of the Dead 2 | Objet | 1536 × 1024 | Références examinées, réserves conservées |
| Flamme de vie | The House of the Dead 2 | Interface | 1774 × 887 | Références examinées, réserves conservées |
| Couteau de Drake | House of the Dead: Scarlet Dawn | Projectile | 1536 × 1024 | Références examinées, réserves conservées |
| Coffret de soin | House of the Dead: Scarlet Dawn | Objet | 1448 × 1086 | Références examinées, réserves conservées |

## Consultation et portée

Le menu **Bestiaire & personnages** ouvre désormais l’écran **Archives visuelles**. Le filtre par épisode, les fiches précédente/suivante et la navigation clavier/manette restent disponibles. Chaque objet indique sa catégorie, son épisode et son statut de référence. Aucun bouton Jouer n’est proposé pour ces éléments.

Les nouvelles illustrations sont consultables dans les archives. Aucun objet ramassable, bonus Original Mode, projectile hostile ou affichage du HUD en partie n’est activé par ce lot. Le projectile livré est le couteau de Drake de Scarlet Dawn. Le projectile propre à Parlor dans HOTD1 reste une lacune distincte, sans nouvelle illustration validée dans ce lot.

Les images natives restent intactes. Le manifeste décrit leurs dimensions, alpha et empreintes SHA-256. Le rendu de la galerie conserve le rapport d’aspect et n’écrit pas de nouvelle version du PNG.

Les listes des builders autonome et compatibilité, ainsi que du vérificateur de paquet, incluent les nouveaux manifestes motion et support. Cette préparation ne constitue pas un nouvel export web ni un PCK reconstruit.

## Références et réserves

### Cartouche

- Une icône de munition isolée ; le groupe de six cartouches, son placement et les états vide/recharge de l’interface restent à relier au HUD actif.
- La taille native générée est une reconstruction agrandie et ne constitue pas un pixel match de la capture.

- [Source 1](https://www.k-triggerhappy.com/hod2/chapter6-7.jpg)
- [Source 2](https://www.k-triggerhappy.com/hod2/chapter6.html)

### Chamber +2

- L’icône correspond à Original Mode ; aucune capacité de chargeur supplémentaire ni mode Original n’est activé dans le jeu par cet ajout.
- Les gravures et microdétails du chargeur sont interprétés depuis une petite capture.

- [Source 1](https://www.k-triggerhappy.com/hod2/item-original-C.jpg)
- [Source 2](https://www.k-triggerhappy.com/hod2/items.html)

### Gemme bonus

- La petite capture ne fournit ni modèle 3D ni atlas natif. Les facettes internes sont reconstruites ; rotation et animation du ramassage non mesurées.

- [Source 1](https://www.k-triggerhappy.com/hod2/chapter6-7.jpg)
- [Source 2](https://www.k-triggerhappy.com/hod2/chapter6.html)

### Flamme de vie

- Une forme statique de la flamme, reconstruite à partir d’une petite capture ; aucun cycle animé d’origine relevé.
- La répétition des vies, l’extinction, l’ajout de vie et le placement de l’indicateur 1P restent à intégrer.

- [Source 1](https://www.k-triggerhappy.com/hod2/chapter6-7.jpg)
- [Source 2](https://www.k-triggerhappy.com/hod2/chapter6.html)

### Couteau de Drake

- Le rendu officiel valide le dessin de l’arme tenue. Les parties de poignée masquées par la main sont interprétées.
- Trajectoire, rotation, cadence, hitbox, destruction et éventuels VFX en vol ne sont pas attestés par cette image statique et ne sont pas activés.
- Ce couteau ne remplace pas le projectile de Parlor dans HOTD1.

- [Source 1](https://hod.sega.jp/images/top/chara_creature_img/drake.png)
- [Source 2](https://hod.sega.jp/)

### Coffret de soin

- Cette variante appartient à Scarlet Dawn. Elle ne remplace pas la caisse H LIFE de HOTD2.
- Les petites pièces du coffret sont reconstituées depuis le rendu officiel de faible taille ; effet de soin et animation de collecte non ajoutés.

- [Source 1](https://hod.sega.jp/images/faq/faq-image3.png)
- [Source 2](https://hod.sega.jp/faq/)

## Validation

Le manifeste contient **6 PNG distincts, 4,681,512 octets**. Les contrôles techniques du builder lisent les fichiers et leurs références sans les modifier.

Les résultats des commandes réellement exécutées sont consignés dans [VALIDATION.json](VALIDATION.json). Les vérifications moteur sans affichage ne constituent ni une session de jeu manuelle ni une certification de fidélité canonique 1:1.

Reconstruction du manifeste : `python3 docs/dossier_curien/saga/production/support_2026-12-14_lot7/build_manifest.py`.

## Résultats effectivement exécutés

| Contrôle | Résultat |
|---|---|
| Reconstruction du manifeste et identité des PNG natifs | 6 fichiers distincts, 4 681 512 octets ; copies identiques aux sorties générées |
| Validation Node des collections | 7 collections, 59 ajouts non jouables vérifiés |
| Import Godot isolé | 453 PNG réels importés, aucune erreur |
| Test moteur avec les textures réelles | **1 029 contrôles, 0 échec** ; 99 fiches, dont 93 historiques et 6 supports |
| Sidecars du nouveau lot support | 6 fichiers non vides recopiés depuis l’import réussi |

Les sources, données, tests et PNG utilisés dans la copie isolée ont été rapprochés de leurs empreintes avant la clôture du contrôle : aucune différence. Les journaux sont conservés dans `qa_logs/`. Les tests de fixtures antérieurs à l’interruption avaient également réussi : 42 cas Node et 64 contrôles Godot ; ils restent distingués du test des images réelles.

Le contrôle complet `qa:curien-assets` et la suite globale du dépôt ne sont pas déclarés validés par ce rapport. Les résultats ci-dessus portent sur le périmètre galerie/support.
