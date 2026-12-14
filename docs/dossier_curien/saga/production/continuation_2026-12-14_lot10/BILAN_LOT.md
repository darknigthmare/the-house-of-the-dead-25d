# House of the Dead 2.5D — Dossier Curien, lot 10

Date : 14 décembre 2026, Europe/Paris. Base publiée : `064520290fe779cffc47926ff12feae013cd3f51`, équivalente par arbre au snapshot local `a5c06f9780fc76eeabb3d397a6db161df7929b81`. Livraison dans la [PR nº 9](https://github.com/darknigthmare/the-house-of-the-dead-25d/pull/9).

## Résultat

**18 PNG natifs indépendants, 15 935 526 octets** : douze corrections de poses James/Gary, deux portraits de sélection harmonisés et quatre gardes auparavant absentes. Les quatre nouveaux états font passer la matrice minimale de **242 à 238 poses manquantes**. Les quatorze corrections ne sont pas comptées comme de nouvelles poses ou de nouveaux personnages.

| Personnage | Poses de combat corrigées | Portrait | Poses auparavant absentes | Total |
| --- | --- | ---: | --- | ---: |
| James Taylor, HOTD2 | Garde, préparation, contact, recul, marche 1, marche 2 | 1 | Blocage debout, garde accroupie | 9 |
| Gary Stewart, HOTD2 | Garde, préparation, contact, recul, marche 1, marche 2 | 1 | Blocage debout, garde accroupie | 9 |

Les dessins sont dans `assets/dossier_curien/motion_2026-12-14_lot10/`. Le [manifeste](../../../../../data/assets/dossier_curien_motion_2026-12-14_lot10.json), la [provenance des générations](../motion_2026-12-14_lot10/generation_inputs.json), les [contrôles natifs](../motion_2026-12-14_lot10/NATIVE_CHECKS.json) et la [calibration](../motion_2026-12-14_lot10/calibration.json) documentent chaque entrée.

## Continuité visuelle

Les six anciennes poses de chaque personnage formaient la dette de fidélité explicitement ouverte au lot 9. James reprend les cheveux plus courts et sombres, le costume gris clair, la cravate sourde et l’arme argentée du rendu SEGA utilisé comme référence. Gary reprend les cheveux châtains, le costume marine, les chaussures brun rouge et l’arme argentée.

L’inspection des portraits a révélé les mêmes écarts de modèle : leurs deux corrections ont été ajoutées avant la validation finale. James conserve le buste armé de son ancien portrait ; Gary conserve un buste sans arme. Les illustrations de sélection restent distinctes des poses utilisées pour combattre.

Les références sont des rendus promotionnels SEGA publiés par Game Watch pour *HOTD2 & 3 Return* en 2008. La [revue de fidélité](../../../sources_art/references-2026-12-14/FIDELITE_LOT10.md) précise leur provenance, leurs limites et les détails retenus. Les 18 dessins ont été inspectés ; les relectures indépendantes de [James](../motion_2026-12-14_lot10/james_independent_visual_review.json) et des [poses Gary](../motion_2026-12-14_lot10/review_gary_independent.json) ne signalent aucun défaut bloquant pour cette intégration. Le [portrait Gary](../motion_2026-12-14_lot10/gary_review.json) a également été relu.

## Intégration dans le jeu

Le registre Motion contient maintenant **92 sources conservées et 90 visuels actifs : 87 poses de combat et 3 portraits**. Les deux révisions historiques de Kate restent conservées. Les 18 entrées du lot 10 n’ajoutent aucune nouvelle révision de source Motion enregistrée : les quatorze corrections remplacent des replis historiques, identifiés chacun par leur chemin et leur SHA-256, et les quatre gardes comblent de véritables absences.

Les sprites corrigés sont sélectionnés pendant les attaques, réactions et déplacements existants. Les commandes de garde et les impacts bloqués sélectionnent les nouveaux `block` et `crouch_guard`. L’écran de sélection utilise `james_select` et `gary_select` ; le combat utilise leurs dessins de garde et d’action. Les portraits ne fournissent aucun émetteur de tir et ne deviennent pas des poses de combat.

Les deux contacts ne contiennent plus de flash peint. Le rendu existant place son effet séparé à la bouche du canon mesurée dans chaque PNG, avec le même miroir et la même transformation que le personnage. Le test vérifie ce point dans les deux orientations, pour les deux côtés du duel et avec une transformation de scène non identité.

Les pivots reposent sur les appuis du dessin. L’échelle des poses basses reste anatomique. Pour les deux reculs, le builder calcule la longueur de l’axe incliné de la tête au lieu d’utiliser sa seule hauteur verticale. Cette distinction évite de grossir artificiellement un personnage lorsque sa tête se renverse. Les repères manuels et leurs incertitudes sont visibles dans la calibration.

Les listes des trois outils de pack et de compatibilité incluent le lot 10. Les anciens PNG et manifestes restent conservés avec leurs empreintes ; les compteurs distinguent les sources, les visuels actifs, les portraits, les corrections et les nouvelles poses.

## Validation

Les trois suites Godot ciblées totalisent **1 562 contrôles, aucun échec**. Le [reçu de validation](../motion_2026-12-14_lot10/VALIDATION.json), les journaux et l’[instantané des entrées testées](../motion_2026-12-14_lot10/TESTED_INPUTS.json) rattachent les résultats aux fichiers effectivement chargés.

| Vérification exécutée | Résultat |
| --- | --- |
| Motion Godot : poses, portraits, géométrie, gardes et tirs réels | **568 contrôles, 0 échec** |
| Smoke de la saga, dont les bornes graphiques enregistrées | **854 contrôles, 0 échec** |
| HUD HOTD2, tir/recharge et exclusions | **140 contrôles, 0 échec** |
| Validateur Motion Node de livraison | **92 sources / 90 actifs / 2 sources remplacées** |
| Cas de validation Node | **34 cas réussis** |
| Import incrémental des seize sprites, puis des deux portraits | **16 + 2 PNG importés**, sorties 0 |
| Contrôle des fichiers natifs | **18 SHA-256 distincts**, copies identiques aux sorties du générateur |

Les commandes de combat testées conservent leurs fenêtres de tir, les dégâts et les munitions : James produit ses deux impacts prévus, Gary son impact et son recul existants. Les tests contrôlent aussi les sorties de garde, la marche avant/arrière, le miroir et l’absence d’effet de tir résiduel pendant les autres poses.

L’import utilise la copie Godot légère déjà disponible, avec Godot 4.7.2. Les deux étapes d’import conservent les caches antérieurs et ne réencodent pas les PNG sources. Les deux portraits ont été ajoutés avant l’exécution des suites finales ; aucun résultat limité aux seize premiers dessins n’est présenté comme la validation du lot complet.

## Compteurs et suite

Le dossier d’assets Curien compte désormais **498 PNG**. Les lots 7 à 10 réunis ajoutent **59 PNG de jeu, 57 962 418 octets**, dans la même PR. Le suivi minimal passe de **268 à 238 manques** depuis le début de cette PR ; la référence historique de la matrice reste 299 absences initiales, dont 61 ont maintenant une pose identifiée.

La matrice des personnages conserve le même périmètre. Les nouveaux portraits ne créent aucune entrée `select` dans les listes de poses présentes ou manquantes ; leur chemin actif est suivi séparément. La présence de deux dessins de marche ne vaut pas validation d’un cycle complet ni de ses appuis opposés.

Les prochains manques au sol identifiés restent notamment les gardes de Rogan et les états récupération/rechargement/accroupissement de Lisa. Les phases de saut de G et les déplacements/rechargement d’Isaac restent aussi ouverts. Le catalogue de décors conserve ses arènes à traiter ; aucun nouveau stage n’est compté dans ce lot.

Les dessins livrés rapprochent les détails visuels des références, mais ne certifient pas une fidélité canonique 1:1 ou des animations complètes. Les cinq supports encore archivés au lot 9 conservent leurs raccordements à réaliser. Cette livraison concerne les sources, les assets et les outils de pack ; aucun nouvel export PCK/web n’est revendiqué par les vérifications de sources.
