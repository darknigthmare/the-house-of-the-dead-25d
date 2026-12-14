# Lot 7 — personnages, créature, costume, projectile, objets et HUD

Date : **14 décembre 2026** · Projet : **The House of the Dead 2.5D / Dossier Curien**

Base examinée : `d09741d5cd731762c28ee3f8383fee621d32c376`

Branche : `feat/hotd-fidelity-lot7-2026-12-14`

## Livraison

**14 PNG individuels natifs, 11 273 204 octets** : huit poses reliées aux états existants du combat et six éléments consultables dans les Archives visuelles. Les quatorze copies ont été comparées à leurs sorties de génération ; leurs empreintes sont identiques.

| Famille | Élément | Fichiers | Utilisation livrée |
|---|---|---:|---|
| Personnage | Thomas Rogan | 3 | Deux poses de marche distinctes et recharge |
| Personnage | Agent G | 1 | Recharge |
| Créature / boss | Chariot | 2 | Deux poses de marche distinctes, hallebarde entière |
| Costume | Kate, tenue de réception Scarlet Dawn | 2 | Recharge avec MP7 et posture basse |
| Projectile | Couteau de Drake, Scarlet Dawn | 1 | Arme isolée dans les archives |
| Objet | Gemme bonus, HOTD2 | 1 | Objet isolé dans les archives |
| Objet | Chamber +2, HOTD2 Original Mode | 1 | Icône isolée dans les archives |
| Objet | Coffret LIFE, Scarlet Dawn | 1 | Objet isolé dans les archives |
| HUD | Cartouche, HOTD2 | 1 | Indicateur isolé dans les archives |
| HUD | Flamme de vie, HOTD2 | 1 | Indicateur isolé dans les archives |

Les fichiers de poses se trouvent dans [motion_2026-12-14_lot7](../../../../../assets/dossier_curien/motion_2026-12-14_lot7/). Les objets, projectile et éléments du HUD se trouvent dans [support_2026-12-14_lot7](../../../../../assets/dossier_curien/support_2026-12-14_lot7/).

## Ce que le joueur peut utiliser

Le moteur choisit les nouvelles poses lorsque Rogan et Chariot marchent, lorsque Rogan, G ou Kate en tenue de réception rechargent, et lorsque cette Kate adopte une posture basse. Les poses sont calibrées par la tête et les appuis, en excluant la longueur de la hallebarde du calcul de stature. La posture basse ne grossit pas jusqu’à la hauteur de la garde debout.

Le menu de galerie ouvre maintenant les **Archives visuelles**. Les six éléments de support possèdent leur catégorie et leur épisode. Leurs fiches indiquent leur rôle et leur état d’intégration.

Les six supports sont des illustrations consultables : ce lot n’active ni ramassage de la gemme ou du coffret, ni capacité Chamber +2, ni projectile hostile de Drake, ni remplacement du HUD en partie. Leurs données portent explicitement `gameplay_enabled=false` et `integration_status=archive_only`.

## Références et décisions de fidélité

Les références sauvegardées et leurs empreintes figurent dans [source_index.json](../../../sources_art/references-2026-12-14/source_index.json).

- La garde existante de Rogan, G et Chariot sert au raccord de silhouette et de palette. Ce sont des adaptations du projet, pas des masters Sega.
- La [référence officielle de Kate](https://hod.sega.jp/images/top/chara_player_img/01.png) a conduit à corriger la nouvelle recharge, initialement trop proche de l’Uzi de l’ancienne adaptation. Les deux nouvelles poses visent le MP7 visible sur la référence.
- La [capture HOTD2](https://www.k-triggerhappy.com/hod2/chapter6-7.jpg) guide la gemme blanc/bleu pâle, la cartouche inclinée et la coupelle de vie rouge/orange.
- Les [icônes Original Mode](https://www.k-triggerhappy.com/hod2/item-original-C.jpg) distinguent le **+2 vert** des autres capacités.
- La [référence officielle des objets Scarlet Dawn](https://hod.sega.jp/images/faq/faq-image3.png) guide le coffret métallique marqué **LIFE**.
- Le [rendu officiel de Drake](https://hod.sega.jp/images/top/chara_creature_img/drake.png) guide sa lame d’acier et sa poignée rouge. La main masque une partie du manche ; cette portion est reconstituée.

Le premier essai de marche2 de Rogan répétait trop étroitement le premier appui. Une phase de passage à genou levé a été retenue. Les deux dessins de marche restent des poses clés : un cycle complet exige d’autres appuis et images intermédiaires.

Les couleurs de fond parfois montrées par l’aperçu outil appartiennent à du RGB sous alpha nul. Le canal alpha des PNG a été mesuré avant sélection ; ces pixels sont transparents lors du compositage. Aucun détourage par script, recadrage, redimensionnement ou réencodage local n’a été appliqué aux quatorze sorties retenues.

## Bilan chiffré

| Suivi | Avant | Après |
|---|---:|---:|
| PNG sous assets/dossier_curien | 439 | 453 |
| Poses dans les collections motion | 39 | 47 |
| Manques nommés dans la matrice de poses | 268 | 260 |
| Fiches des archives | 93 | 99 |
| Combattants sélectionnables | 24 | 24 |
| Costumes alternatifs sélectionnables | 2 | 2 |
| Arènes | 33 | 33 |

Les huit résolutions de la matrice ne doivent pas être confondues avec huit animations complètes. Les six nouvelles archives ne sont pas six personnages supplémentaires. Le nombre de tâches d’inventaire sans base reste **16** ; le lot traite des poses et des supports graphiques.

Les rapports détaillés contiennent les identités, mesures, calibrations, conditions de sélection et réserves :

- [Rapport des poses](../motion_2026-12-14_lot7/RAPPORT.md)
- [Matrice des poses manquantes](../motion_2026-12-14_lot7/MANQUANTS.json)
- [Rapport des supports](../support_2026-12-14_lot7/RAPPORT.md)
- [Recettes des poses](../motion_2026-12-14_lot7/generation_inputs.json)
- [Recettes des supports](../support_2026-12-14_lot7/generation_inputs.json)

## Validation

- Motion : **47 images contrôlées**, self-test Node **15 cas**, test Godot **276 contrôles / 0 échec**.
- Supports : six PNG natifs distincts, **4 681 512 octets** ; manifeste reconstruit et vérifié.
- Galerie Node : **7 collections**, 59 ajouts non jouables, empreintes, alpha et références contrôlés.
- Expansion Node : **49 PNG / 40 fiches**, self-test **10 cas**.
- Les trois scripts de préparation/contrôle de pack passent leur analyse syntaxique ; aucun nouveau pack ou export n’est produit par ce lot.
- Galerie Godot : **1 029 contrôles / 0 échec**, avec les **99 fiches réelles**, leurs textures, leurs catégories et les restrictions d’accès au combat. Le journal de ce test ne contient ni erreur ni avertissement.

Les détails et limitations de chaque exécution figurent dans [VALIDATION motion](../motion_2026-12-14_lot7/VALIDATION.json) et [VALIDATION supports](../support_2026-12-14_lot7/VALIDATION.json).

Un import global a échoué lorsque le volume de travail était plein. Ses **452 anciens sidecars .import** tronqués ont été restaurés depuis HEAD, avant les validations isolées. Les nouveaux sidecars proviennent d’imports ciblés réussis. Une déconnexion ultérieure a effacé les journaux temporaires du premier test motion ; son résultat avait déjà été obtenu et communiqué. Il signale quatre instances ObjectDB conservées à la fermeture, sans échec d’assertion. Ce diagnostic reste ouvert.

La commande élargie `npm run qa:curien-assets` a été interrompue avec le code137 pendant cet incident d’environnement. Elle n’est pas comptée comme réussie. Les contrôles ciblés ci-dessus décrivent la validation du lot ; aucune validation globale de campagne, export web ou nouvelle publication Vercel n’est revendiquée.

## Manques qui restent ouverts

La cible est la fidélité aux jeux de référence. **Aucune certification canonique 1:1 n’est attribuée à ces reconstructions.** La revue des sources, les poses ajoutées et les tests moteur constituent des avancées vérifiables.

1. Produire les images intermédiaires, autres poses et cycles directionnels des combattants et créatures ; la matrice conserve260 poses minimales à compléter.
2. Aligner les anciennes gardes, marches et attaques de Kate réception sur la référence MP7 utilisée par les nouvelles poses ; la tenue complète n’est pas encore corrigée.
3. Relier les six supports aux modes de jeu appropriés, avec placement du HUD, états de vie/munitions, effets d’objets et comportement du projectile mesurés.
4. Vérifier visuellement les projectiles de Parlor, d’Ebitan B et la flamme de Burner en mouvement. Le couteau de Drake ne les remplace pas.
5. Compléter les16 tâches sans base du [catalogue précédent](../catalogue_2026-11-20_lot6/personnages_tenues.json) : Bart Picard, Mother, enfants Typing2004, refontes des deux remakes, sept modèles Original Mode, médecin du site, ensembles Reawakened/Mobile Nightmare et apparitions EX non vérifiées. Certaines entrées désignent un groupe ou une substitution de modèle, pas un nouveau personnage.
6. Retrouver les204 masters historiques encore non récupérés et confronter les adaptations à des références autorisées plus complètes.

Les épisodes, costumes et variantes restent suivis séparément afin qu’une illustration d’une version ne ferme pas artificiellement les manques d’une autre.
