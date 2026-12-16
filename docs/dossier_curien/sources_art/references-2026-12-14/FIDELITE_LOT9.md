# Fidélité lot 9 — James, Gary et Magician

Revue du 14 décembre 2026. Lecture visuelle des douze anciennes poses de James/Gary et de `assets/dossier_curien/magician_guard.png`. Cette revue fournit des corrections de modèle et des réserves ; elle ne certifie pas des animations 1:1.

## Références et portée

| Référence native conservée | Provenance | Ce qu'elle permet de vérifier |
| --- | --- | --- |
| `hotd2_james_sega_press.jpg` | [Rendu James](https://game.watch.impress.co.jp/docs/20080310/hod02.jpg), publié dans [l'article Game Watch du 10 mars 2008](https://game.watch.impress.co.jp/docs/20080310/hod.htm), crédit SEGA, pour *The House of the Dead 2 & 3 Return*. | Costume, cheveux et arme en couleur. Même pose que le rendu présent dans le manuel Dreamcast original. |
| `hotd2_gary_sega_press.jpg` | [Rendu Gary](https://game.watch.impress.co.jp/docs/20080310/hod03.jpg), même publication et crédit. | Costume, cheveux, chaussures et arme en couleur. Même pose que le rendu présent dans le manuel Dreamcast original. |
| `hotd1_magician_windows_gameplay.jpg` | [Capture native](https://cdn.mobygames.com/screenshots/10094181-the-house-of-the-dead-windows-curien-activates-his-masterpiece-t.jpg) du premier jeu, port Windows, [page MobyGames](https://www.mobygames.com/game/1218/the-house-of-the-dead/screenshots/windows/6345/). | Silhouette générale du Magician original, plaques et répartition asymétrique des zones claires/sombres. |

Les deux premières images sont des œuvres promotionnelles SEGA hébergées par la presse, et non des images hébergées directement par SEGA. Leur publication concerne le portage de HOTD2 dans la compilation de 2008. Elles ne représentent ni James dans HOTD4, ni le remake de HOTD2. Le filigrane de l'hébergeur est conservé. Le manuel Dreamcast reste utile pour corroborer les silhouettes, mais sa page locale en niveaux de gris ne tranche pas les couleurs : `../references-2026-11-20_lot2/costumes/hotd2_manual_jamesgary_page_2_3.png`.

## Détails à conserver et corrections nécessaires

| Modèle | Détails corroborés par la source | Corrections sur les anciennes poses |
| --- | --- | --- |
| James — HOTD2 | Costume gris clair, chemise blanche, cravate gris-vert sourd, chaussures très sombres ; cheveux courts brun très sombre avec de petites mèches au front ; pistolet métallique clair/argenté et poignée sombre. | Le pistolet est actuellement presque entièrement noir. La chevelure actuelle est plus longue et plus claire, avec une grande vague de côté proche de celle de Gary : raccourcir, assombrir et reprendre la silhouette du rendu James. Préserver la distinction entre son costume clair et celui de Gary. |
| Gary — HOTD2 | Costume bleu marine sombre, chemise blanche, cravate gris-vert sombre, chaussures brun rouge ; cheveux châtains ondulés, plus longs que ceux de James ; pistolet métallique clair/argenté et poignée sombre. | Remplacer le blond doré par le châtain de la source, éclaircir les parties métalliques du pistolet en conservant la poignée sombre, rapprocher le costume du marine de la source plutôt que du bleu royal saturé actuel. Préserver les chaussures brunes. |
| Magician — premier HOTD | Deux cornes sombres, plaques pâles segmentées, épaules anguleuses, torse partiellement sombre et régions asymétriques sur les membres. | Le guard actuel reprend ces grands traits. La source disponible ne permet pas de confirmer ses grandes oreilles, la forme exacte des cornes, la découpe des plaques, les marques du visage, les doigts, ni sa palette violette/verte. Pas de correction anatomique précise à imposer à partir de cette seule capture. |

### Dette explicite des douze anciennes poses

Toutes les images suivantes ont été inspectées. Les corrections James et Gary du tableau précédent s'appliquent à chacune, y compris les poses où l'arme est baissée. La création de nouvelles poses corrigées ne résout pas cette dette sur les anciennes.

| Action | Ancienne pose James à réviser | Ancienne pose Gary à réviser |
| --- | --- | --- |
| Garde | `assets/dossier_curien/saga/james_guard.png` | `assets/dossier_curien/saga/gary_guard.png` |
| Préparation | `assets/dossier_curien/saga/james_windup.png` | `assets/dossier_curien/saga/gary_windup.png` |
| Contact / tir | `assets/dossier_curien/saga/james_contact.png` | `assets/dossier_curien/saga/gary_contact.png` |
| Recul | `assets/dossier_curien/saga/james_recoil.png` | `assets/dossier_curien/saga/gary_recoil.png` |
| Marche 1 | `assets/dossier_curien/saga/james_walk1.png` | `assets/dossier_curien/saga/gary_walk1.png` |
| Marche 2 | `assets/dossier_curien/saga/james_walk2.png` | `assets/dossier_curien/saga/gary_walk2.png` |

## Incertitudes à garder visibles

- Les rendus James/Gary ne suffisent pas à nommer avec certitude le modèle réel de pistolet, à reconstruire ses faces cachées ou à mesurer les temps de rechargement. Conserver sa géométrie visible et son contraste argenté/sombre sans ajouter de marquage ou d'accessoire non visible.
- Les teintes dépendent de l'éclairage et de la compression JPEG. Les écarts de famille chromatique sont observables ; une palette numérique exacte ne l'est pas.
- La capture Magician est un original de 640 × 480 pixels, mais le personnage n'occupe qu'une petite partie de l'image. Le port Windows n'établit pas l'identité de son maillage avec le modèle arcade Model 2. L'éclairage cyan empêche de fixer une couleur neutre fiable.
- `sources_art/vol-01/magician_guard.png` reprend l'illustration déjà utilisée par le projet ; ce n'est pas une référence indépendante du jeu. Le guard peut servir à la continuité graphique, mais pas à certifier des marches 1:1. Les nouvelles marches restent des adaptations tant que les frames et timings originaux ne sont pas examinés.
- La grande illustration bleue en cuve de la jaquette japonaise Saturn consultée n'est pas une vue du modèle final en combat ; elle n'a pas été ajoutée aux références de production. Aucun modèle de HOTD2, 4 Special ou d'un remake n'a été utilisé pour valider le Magician du premier épisode.

Les fichiers natifs, leur taille et leur SHA-256 sont inscrits dans `source_index.json`. Aucun sprite, manifest de production ou timing d'animation n'a été modifié dans ce sous-travail.
