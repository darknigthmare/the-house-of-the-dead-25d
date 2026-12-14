# HOTD2 — cohérence James / Gary, lot 10

Revue du 14 décembre 2026, Europe/Paris. Base publiée : `064520290fe779cffc47926ff12feae013cd3f51`, arbre identique au snapshot local du lot 9 `a5c06f9780fc76eeabb3d397a6db161df7929b81`.

## Références employées

Les deux rendus de personnages SEGA conservés dans ce répertoire proviennent de la [présentation de *The House of the Dead 2 & 3 Return* publiée par Game Watch le 10 mars 2008](https://game.watch.impress.co.jp/docs/20080310/hod.htm). Les pixels sont crédités SEGA ; la presse héberge les images. Il s’agit des personnages de HOTD2 original, et non de leurs versions Remake ou de James dans HOTD4.

| Personnage | Référence native | Détails qui guident les corrections |
| --- | --- | --- |
| James Taylor | [Rendu SEGA James](https://game.watch.impress.co.jp/docs/20080310/hod02.jpg), `hotd2_james_sega_press.jpg` | Cheveux courts brun très sombre avec petites mèches au front, costume gris clair, chemise blanche, cravate gris-vert sourd, chaussures très sombres, pistolet métallique argenté à poignée sombre. |
| Gary Stewart | [Rendu SEGA Gary](https://game.watch.impress.co.jp/docs/20080310/hod03.jpg), `hotd2_gary_sega_press.jpg` | Cheveux châtains ondulés, costume marine sombre, chemise blanche, cravate gris-vert sombre, chaussures brun rouge, pistolet métallique argenté à poignée sombre. |

Les anciennes poses fournissent le geste et la mise en scène du mode 2D. Les dessins corrigés du lot 9 fournissent la continuité graphique. Ils ne constituent pas une deuxième preuve indépendante de l’apparence officielle.

## Dix-huit dessins, trois usages

Les six états historiques `guard`, `windup`, `contact`, `recoil`, `walk1` et `walk2` de chaque personnage reçoivent un dessin daté. Les douze PNG précédents restent intacts dans `assets/dossier_curien/saga/`. Les deux portraits de sélection sont également corrigés après inspection de leurs anciennes coiffures et palettes : James conserve son buste armé, Gary son portrait sans arme.

Les quatre nouveaux dessins `block` et `crouch_guard` de James et Gary représentent des défenses adaptées au mode de combat 2D : bras protégeant le front debout, puis sur un genou. Ils sont distincts des gardes d’attente et des accroupissements déjà présents. Ces gestes ne sont pas déclarés extraits des animations arcade.

| Usage | Dessins | Comptage |
| --- | ---: | --- |
| Correction des poses de combat historiques | 12 | Aucun nouveau manque résolu |
| Correction des portraits de sélection | 2 | Aucun nouveau personnage, costume ou manque de pose résolu |
| Gardes dédiées auparavant absentes | 4 | Matrice des poses : 242 → 238 |

## Revue des images et de leur intégration

Chaque image est une sortie native indépendante d’Imagegen, copiée sans découpage, redimensionnement, recoloration ou réencodage local. Les prompts exacts et les empreintes des références, sorties natives et fichiers intégrés sont enregistrés dans la [provenance du lot](../../saga/production/motion_2026-12-14_lot10/generation_inputs.json).

Les seize dessins de combat montrent le corps et l’équipement entiers. Les deux portraits gardent une coupe volontaire du buste ; leur échelle anatomique et leur pivot ne pilotent pas le placement en combat. Aucun contour d’alpha supérieur à 16 ne touche les bords des dix-huit canevas. Quelques valeurs alpha très faibles et des couleurs RGB sous alpha nul subsistent dans certains natifs ; elles ne sont pas assimilées à un fond visible ni à une découpe anatomique.

Les deux contacts ne contiennent aucun flash, projectile ou fumée peints. Leurs émetteurs se situent à la bouche visible du canon : James `[1183, 238]`, Gary `[1145, 234]`. Le rendu existant transforme ces coordonnées avec le sprite et la scène pour afficher le flash séparément. La présence d’un pistolet dans le portrait de James n’autorise pas un émetteur de combat sur ce portrait.

La stature des poses basses ne vient ni de la boîte englobante ni de la longueur de l’arme. Les reculs emploient une mesure de tête inclinée entre deux points anatomiques ; leur projection verticale seule ferait varier artificiellement la taille du corps. Les points et leur incertitude sont conservés dans la [calibration](../../saga/production/motion_2026-12-14_lot10/calibration.json).

Les [neuf James](../../saga/production/motion_2026-12-14_lot10/james_independent_visual_review.json) et les [huit poses Gary](../../saga/production/motion_2026-12-14_lot10/review_gary_independent.json) ont fait l’objet d’une relecture indépendante. Le [portrait et les autres dessins Gary](../../saga/production/motion_2026-12-14_lot10/gary_review.json) ont aussi été inspectés avec leurs fichiers natifs. Aucun défaut visuel bloquant n’a été observé pour les corrections visées.

## Limites conservées

Cette livraison rapproche les coiffures, vêtements et armes des références documentées. Elle ne certifie pas une fidélité canonique 1:1, un visage identique au modèle 3D original ou une palette numérique exacte. La référence ne permet pas de nommer avec certitude le modèle mécanique des pistolets.

Les dessins restent des poses clés. Les deux longues foulées de James conservent une proximité héritée des anciennes images ; celles de Gary présentent une foulée et une phase de passage plus distinctes. Ni ces paires ni les nouveaux gestes défensifs ne démontrent un cycle arcade complet, ses intermédiaires, ses timings ou toutes ses vues directionnelles.

Les résultats de lecture, de sélection et de combat sont décrits dans le [reçu de validation du lot](../../saga/production/motion_2026-12-14_lot10/VALIDATION.json). La revue d’image et les tests techniques restent deux preuves distinctes.
