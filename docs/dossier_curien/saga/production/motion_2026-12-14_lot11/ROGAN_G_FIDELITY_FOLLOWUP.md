# Rogan et G — correction de fidélité à préparer

Instantané : `334de2ade179ce40946988e4ff0b470afdb9cafc` (lot 10). Audit du 14 décembre 2026. **Aucune pose produite ni intégrée.**

Les cinq poses initialement envisagées pour le lot 11 restent manquantes : `rogan_block`, `rogan_crouch_guard`, `rogan_jump_fall`, `g_jump_rise`, `g_jump_fall`. Elles ont été retirées du plan publié afin de corriger les modèles complets sans changement de costume entre deux actions. Cet audit ne réduit aucun compteur : le registre de référence conserve **238 poses nommées manquantes**.

## Écarts observés

| Élément | Source originale | Modèle du projet | Suite concrète |
|---|---|---|---|
| rogan_hair | Cheveux courts redressés, front découvert. Le manuel indique blond ; le rendu couleur donne un brun sombre sous un éclairage chaud. | Mèche longue et ondulée balayée sur le côté, volume châtain/cuivré. | Corriger la coupe partout. Recouper la nuance sur une seconde source couleur d’époque avant de la figer ; ne pas traduire automatiquement le mot blond en jaune vif. |
| rogan_undercoat | Manteau brun long ouvert sur une veste de costume grise à longs pans, chemise blanche, cravate sombre et pantalon gris. | Manteau brun sur gilet court gris à rangée de petits boutons et pointes à la taille. | Restituer les couches, revers et longueur de veste ; préserver le manteau propre à l’apparence arcade, sans le confondre avec la variante Saturn en veste courte. |
| g_coat | Longue veste/manteau marine à pans descendant jusqu’aux genoux ; chemise bleue et cravate sombre. | Veste de costume courte arrêtée aux hanches. | Corriger le vêtement dans tous les états actifs, y compris marche, accroupi, garde et portraits. Prévoir des pans lisibles sans changer l’anatomie ni les appuis. |
| g_hair_face | Cheveux noirs courts et plaqués, faible hauteur ; visage long et anguleux. | Coiffure volumineuse en banane, traits rajeunis et plus compacts. | Réduire le volume de coiffure et retrouver les proportions du visage, en conservant la lisibilité du rendu 2D. |
| weapons | Pistolets noirs spécifiques aux rendus et silhouettes distinctes suivant le personnage et la source. | Les générations antérieures ont surtout copié le pistolet noir générique de la garde. | Comparer directement profils, culasse, pontet et poignée aux images originales ; ne pas affirmer un modèle réel exact depuis ces petits rendus. Retirer tout flash peint uniquement via génération si confirmé lors de la revue. |

## Sources préservées et limites

- [Manuel SEGA Saturn, pages imprimées 14–15](https://oldgamesdownload.com/wp-content/uploads/manuals/the-house-of-the-dead_saturn_manual_en_b2o.pdf). PDF original téléchargé, SHA-256 `bcdf0154808b99aa10cc406ab363a216706b7813f11f637f894f554093e9a1aa`. Pages complètes rendues à l’échelle 0,6 dans `docs/dossier_curien/sources_art/references-2026-12-14_lot11/rogan_g/hotd1_manual_p14.png` et `hotd1_manual_p15.png`. Le scan est monochrome ; aucune palette de vêtements n’en est déduite.
- Rendus SEGA reproduits sur [la page du premier HOTD](https://www.imfdb.org/wiki/House_of_the_Dead%2C_The_%28VG%29) : [Rogan](https://www.imfdb.org/images/4/48/Hod2_glock2.jpg) et [G](https://www.imfdb.org/images/6/6e/Hod2_m1911-1.jpg). Fichiers natifs conservés sans réencodage dans le même dossier. Le nom des fichiers du site contient « Hod2 », mais la page et ses légendes les présentent comme les personnages du premier épisode ; coiffures et visages sont recoupés avec le manuel.
- [Brochure sur le site SEGA](https://www.sega.jp/history/arcade/product/9038/) : [JPEG natif](https://www.sega.jp/history/arcade/uploads/2019-01-04_br01_1997_hod.jpg). Elle montre un zombie, sans les agents ; elle confirme seulement le contexte du premier épisode.

Les hashes, dimensions, URLs, rôle et limites de chaque référence figurent dans le JSON compagnon. Le PDF natif est également conservé sous `/workspace/scratch/eaf7c0681a0b/references/hotd1_saturn_manual_lot11.pdf`. La nuance des cheveux de Rogan reste à recouper : le manuel écrit « blond », mais le rendu couleur est sombre et fortement éclairé. La coupe courte est, elle, corroborée. Aucune certification canonique 1:1 n’est donnée.

## Inventaire complet des ressources de base actives

**21 poses de combat, 2 portraits de sélection et 3 illustrations narratives de Rogan : 26 PNG.** Les registres Motion sont prioritaires, puis `classic_art` charge les fichiers historiques à la racine. Le tableau est un périmètre de révision cohérente ; il ne signifie pas que chaque image a déjà fait l’objet d’une revue visuelle.

| Identifiant | Usage | Chemin actif |
|---|---|---|
| `rogan_contact` | combat_pose | `assets/dossier_curien/rogan_contact.png` |
| `rogan_crouch` | combat_pose | `assets/dossier_curien/motion_2026-11-19/rogan_crouch.png` |
| `rogan_guard` | combat_pose | `assets/dossier_curien/rogan_guard.png` |
| `rogan_jump_rise` | combat_pose | `assets/dossier_curien/motion_2026-11-19/rogan_jump_rise.png` |
| `rogan_recoil` | combat_pose | `assets/dossier_curien/rogan_recoil.png` |
| `rogan_recovery` | combat_pose | `assets/dossier_curien/rogan_recovery.png` |
| `rogan_reload` | combat_pose | `assets/dossier_curien/motion_2026-12-14_lot7/rogan_reload.png` |
| `rogan_walk1` | combat_pose | `assets/dossier_curien/motion_2026-12-14_lot7/rogan_walk1.png` |
| `rogan_walk2` | combat_pose | `assets/dossier_curien/motion_2026-12-14_lot7/rogan_walk2.png` |
| `rogan_windup` | combat_pose | `assets/dossier_curien/rogan_windup.png` |
| `rogan_select` | selection_illustration | `assets/dossier_curien/rogan_select.png` |
| `g_block` | combat_pose | `assets/dossier_curien/motion_2026-12-14_lot9/g_block.png` |
| `g_contact` | combat_pose | `assets/dossier_curien/g_contact.png` |
| `g_crouch` | combat_pose | `assets/dossier_curien/motion_2026-12-14_lot8/g_crouch.png` |
| `g_crouch_guard` | combat_pose | `assets/dossier_curien/motion_2026-12-14_lot9/g_crouch_guard.png` |
| `g_guard` | combat_pose | `assets/dossier_curien/g_guard.png` |
| `g_recoil` | combat_pose | `assets/dossier_curien/g_recoil.png` |
| `g_recovery` | combat_pose | `assets/dossier_curien/g_recovery.png` |
| `g_reload` | combat_pose | `assets/dossier_curien/motion_2026-12-14_lot7/g_reload.png` |
| `g_walk1` | combat_pose | `assets/dossier_curien/motion_2026-12-14_lot8/g_walk1.png` |
| `g_walk2` | combat_pose | `assets/dossier_curien/motion_2026-12-14_lot8/g_walk2.png` |
| `g_windup` | combat_pose | `assets/dossier_curien/g_windup.png` |
| `g_select` | selection_illustration | `assets/dossier_curien/g_select.png` |
| `rogan_intro` | story_illustration | `assets/dossier_curien/rogan_intro.png` |
| `rogan_rival` | story_illustration | `assets/dossier_curien/rogan_rival.png` |
| `rogan_ending` | story_illustration | `assets/dossier_curien/rogan_ending.png` |

Deux chemins d’atlas apparaissent aussi dans le secours conditionnel de `draw_fighter`, suivis dans Git mais absents du checkout partiel local (empreintes lues depuis le commit de référence). Vérifier leur portée effective dans le jeu distribué ; ils ne sont pas comptés dans les 26 PNG présents ni comme nouvelles poses nommées :

- `assets/sprites_v2/heroes/thomas_rogan/thomas_rogan__v2__action_cycle__8dirx8f.png`
- `assets/sprites_v2/heroes/agent_g/agent_g__v2__action_cycle__8dirx8f.png`


Les autres costumes de la galerie utilisent des identifiants distincts et ne sont pas inclus dans cet audit des apparences de base HOTD1. Les captures narratives sont recensées parce que `illustration()` les charge pour Rogan ; leur défaut visuel éventuel reste à inspecter individuellement.

## Échelle et méthode de correction

Conserver les gardes historiques comme repères anatomiques : Rogan, sommet y=58, menton y=210, span=152 px ; G, sommet y=57, menton y=187, span=130 px. Les deux utilisent la base historique de 905 px par hauteur debout. Ce sont des repères de taille affichée, pas une autorité sur les détails de costume erronés. Relever les nouveaux sommets/mentons, axe de tête si incliné, appuis et pivots sur les PNG natifs corrigés.

Corriger d’abord les deux modèles de référence à partir des sources, puis appliquer les détails validés à toutes les poses et aux portraits concernés en préservant les gestes et les fonctions. Les nouvelles gardes et phases de saut pourront ensuite être produites dans ces ensembles cohérents. Les timings, munitions et états de gameplay ne demandent aucune modification pour cette correction visuelle.

Revue visuelle réalisée ici sur `rogan_guard`, `rogan_select`, `rogan_walk1`, `g_guard`, `g_select` et `g_block`. Les autres fichiers sont recensés depuis le registre et les chemins runtime. Aucun asset de jeu, cache d’import, fichier runtime, manifeste ou compteur n’a été modifié.
