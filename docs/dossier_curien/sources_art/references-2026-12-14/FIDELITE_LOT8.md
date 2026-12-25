# Fidélité du lot 8 — Kate, tenue de réception

Revue du 14 décembre 2026. Cette grille accompagne l'harmonisation des six poses `guard`, `windup`, `contact`, `recoil`, `walk1` et `walk2`. Elle distingue les détails observés dans les sources des choix nécessaires à une adaptation en sprites. Elle ne constitue pas une certification 1:1 des poses ni des animations.

## Sources et portée

| Référence | Ce qu'elle établit | Limites |
| --- | --- | --- |
| [Rendu officiel SEGA de Kate](https://hod.sega.jp/images/top/chara_player_img/01.png), fichier `kate_scarlet_official.png` déjà présent | Silhouette entière, robe rouge, dentelle, coiffure, chaussures à brides et arme tenue vers le bas. | Une seule pose ; certaines surfaces du costume et de l'arme sont cachées. |
| [Gros plan officiel SEGA](https://hod.sega.jp/images/top/chara_player_bg/01.jpg), fichier `kate_scarlet_official_background.jpg` | Deux manches en dentelle, motifs floraux asymétriques, col, ouverture sous le col, bijoux clairs et ongles rouges. | Aucune arme visible ; pas de vue complète du dos ni de la robe. |
| [MP7 du fabricant](https://www.heckler-koch.com/_assets/thumbnail/1335/product-stage/webp), fichier `mp7_manufacturer_stage.webp` ; [page de contexte](https://www.heckler-koch.com/en/Products/Military%20and%20Law%20Enforcement/Submachine%20guns/MP7) | Anatomie extérieure générale du MP7 : boîtier, rail, poignée, logement du chargeur, poignée avant pliante et crosse. | Source primaire du fabricant, **pas une source primaire de Scarlet Dawn**. La configuration exacte du jeu reste à établir. |

Les deux nouveaux fichiers sont conservés sans transformation. Leurs URL, tailles et empreintes SHA-256 figurent dans `source_index.json`. Les poses générées du lot 7 servent à la cohérence du projet ; elles ne remplacent pas les sources primaires.

## Grille de contrôle

| Élément | Attendu pour le lot 8 | Réserve explicite |
| --- | --- | --- |
| Arme des six anciennes poses | Remplacer la silhouette Uzi actuelle par un MP7 cohérent d'une pose à l'autre : boîtier allongé bas et rail supérieur continu. | Le rendu SEGA confirme une arme tenue vers le bas ; les vues de tir et de marche restent adaptées. |
| Poignée et chargeur | Chargeur dans l'axe de la poignée principale ; poignée avant distincte, avec une articulation et une silhouette plausibles. | La longueur exacte du chargeur du jeu n'est pas établie par le visuel du fabricant. |
| Crosse et avant de l'arme | Même configuration choisie dans les six poses. Harmoniser le cache-flamme court, qui diffère légèrement entre les deux poses du lot 7. | Crosse et poignée avant repliées sur le visuel du fabricant ; cela ne prouve pas leur position dans Scarlet Dawn. |
| Dentelle et robe | Deux manches en dentelle noire, col rouge/noir, satin rouge, motifs floraux présents sur les deux côtés du buste et répartis de façon asymétrique. Conserver cette asymétrie lors des changements de pose. | Le dessin exact des surfaces cachées ne peut pas être certifié avec ces deux vues. |
| Bijou sous le col | Préserver l'ouverture en goutte/losange et l'aspect argenté du bijou étalé. | Les poses actuelles, y compris le lot 7, simplifient ce détail en bouquet de perles sur tissu plein : écart vestimentaire identifié, à signaler si la retouche ne porte que sur l'arme. |
| Accessoires et visage | Cheveux blonds relevés, mèches libres, bijoux d'oreille et de poignet clairs, ongles rouges, chaussures noires à brides croisées. | Nombre de rangs des bracelets et détails fins des bijoux non établis. |
| Direction et mouvement | Maintenir la direction vers la droite et la fonction de chaque pose dans la série existante. | Rechargement, recul, marche, mouvements de tissu et effets de tir non validés image par image par le jeu. |

## Portrait de sélection et statut

`assets/dossier_curien/saga/kate_soiree_select.png` est un **portrait sans arme**. Il n'entre pas dans les six remplacements de MP7. Les contrôles de coiffure, dentelle, col et bijou lui restent applicables ; son absence d'arme n'est pas un manque.

La revue des références et cette grille ne valident pas à elles seules les sorties du lot 8. Elles n'attestent pas non plus de nouvelles poses de G, Rogan ou Chariot. Les fichiers sources ont été archivés et documentés sans génération d'images ni modification d'un manifeste de production.
