# House of the Dead 2.5D — Dossier Curien, lot 11

Date : 14 décembre 2026, Europe/Paris. Base publiée : `334de2ade179ce40946988e4ff0b470afdb9cafc`. Livraison dans la [PR nº 9](https://github.com/darknigthmare/the-house-of-the-dead-25d/pull/9).

## Résultat

**21 PNG natifs indépendants, 26 930 032 octets** : dix corrections de combat, deux portraits de sélection harmonisés et neuf poses auparavant absentes. Le suivi minimal passe de **238 à 229 poses manquantes**. Les douze corrections ne sont pas comptées comme de nouvelles poses ou de nouveaux personnages.

| Personnage | Poses de combat corrigées | Portrait | Poses auparavant absentes | Total |
| --- | --- | ---: | --- | ---: |
| Lisa Rogan, HOTD III | Garde, préparation, contact, recul, marche 1, marche 2 | 1 | Récupération, rechargement, accroupissement, blocage debout, garde accroupie | 12 |
| Isaac Washington, Overkill | Garde, préparation, contact, recul | 1 | Récupération, marche 1, marche 2, rechargement | 9 |

Les dessins sont dans `assets/dossier_curien/motion_2026-12-14_lot11/`. Le [manifeste](../../../../../data/assets/dossier_curien_motion_2026-12-14_lot11.json), la [provenance des générations](../motion_2026-12-14_lot11/generation_inputs.json), les [contrôles natifs](../motion_2026-12-14_lot11/NATIVE_CHECKS.json) et la [calibration](../motion_2026-12-14_lot11/calibration.json) identifient chaque fichier.

## Combat et sélection harmonisés

L’inspection des références a révélé des détails sans appui dans les anciens dessins. Lisa reprend le carré blond court, le gilet orange couvrant la taille, le pantalon bleu-vert et les bottes hautes brun rouge du modèle HOTD III ; les lunettes disparaissent. Les captures du jeu original fournissent la silhouette du fusil à capot ajouré, tandis que les rendus couleur servent au visage, aux cheveux et à la tenue.

Isaac reprend la casquette de tissu à carreaux, la veste brune à col simple, le tee-shirt blanc, la chaîne, le jean délavé et les chaussures ocre du rendu promotionnel inspecté. Son grand pistolet argent remplace l’ancien fusil, que la source citée dans le projet ne montrait pas. La première garde générée avait une arme trop courte : une seconde sortie a été retenue après relecture. Le portrait suit le même modèle.

Les deux personnages possèdent une foulée et une phase de passage avec un pied soulevé. La première proposition de `lisa_walk2`, trop proche de `walk1`, a été écartée. Ces deux essais non retenus restent tracés comme références de travail ; ils n’augmentent pas le nombre de sprites livrés ou de manques résolus.

Les 21 sorties ont été relues indépendamment contre les fichiers de référence et les attitudes prévues. Aucun défaut visuel bloquant n’est signalé sur les versions finales. Les [revues Isaac](../motion_2026-12-14_lot11/isaac_independent_visual_review.json) et [Lisa](../motion_2026-12-14_lot11/lisa_independent_visual_review.json) conservent les SHA-256 exacts et les corrections demandées. La [revue de fidélité](../../../sources_art/references-2026-12-14_lot11/FIDELITE_LOT11.md) détaille les sources et leurs limites.

## Raccordement au jeu

Les nouvelles entrées Motion sont sélectionnées par les actions déjà présentes : garde, attaque, réaction, récupération, déplacement, rechargement et, pour Lisa, accroupissement et blocage. Les deux portraits restent des illustrations de sélection ; ils ne sont pas utilisés pour combattre.

Les pixels natifs sont conservés sans recadrage ni réencodage local. Chaque correction pointe vers son PNG historique et son SHA-256, qui restent disponibles. Les pivots sont placés sur les appuis du dessin. Les poses basses gardent une échelle dérivée des proportions de tête ; les têtes inclinées utilisent un axe mesuré dans les deux dimensions, avec une incertitude manuelle déclarée.

Les images de contact ne contiennent pas de flash peint. Le rendu existant place son effet séparé sur la bouche du canon mesurée, avec le même miroir et la même transformation que le personnage. Le lot ne modifie pas les profils de combat, dégâts, munitions ou durées des actions. Les listes des trois outils de pack et de compatibilité incluent la nouvelle collection.

## Validation

Les suites locales finales passent avec **1 704 contrôles Godot, aucun échec et aucun diagnostic**. Elles portent sur les 21 nouveaux dessins, portraits compris, avec Godot **4.7.2** dans la copie de test du projet. Les résultats détaillés et les journaux sont conservés dans [VALIDATION.json](../motion_2026-12-14_lot11/VALIDATION.json).

| Vérification | Résultat |
| --- | --- |
| Motion : poses, portraits, actions, rechargements et tirs | 710 contrôles, 0 échec |
| Smoke Saga : régressions du mode partagé | 854 contrôles, 0 échec |
| HUD HOTD2 | 140 contrôles, 0 échec |
| Validateur Motion Node | 113 sources, 111 visuels actifs, 2 sources remplacées |
| Cas de validation Node | 34 cas réussis |
| Textures importées du lot | 21 caches contrôlés : dimensions, alpha et pixels attendus |
| Analyse des outils de pack et de compatibilité | 3 succès ; aucun export exécuté |
| Sources natives | 21 empreintes distinctes, octets identiques aux sorties du générateur |

Les tests déclenchent les vraies commandes de déplacement, de garde, d’attaque et de rechargement. Lisa charge une cartouche au tick 18 ; Isaac termine sa recharge au tick 34. Les deux orientations, les deux côtés du duel et une transformation de scène non identitaire sont couverts. Les appels de dessin vérifient les textures sélectionnées, les pivots, la géométrie et les effets séparés au canon ; ils ne constituent pas une séance de jeu interactive ni une certification de fluidité des animations.

L’import local standard a été interrompu par `SIGKILL`, sans diagnostic établissant sa cause. Les textures ont ensuite été produites dans un petit projet utilisant le codec PNG sans perte ; le traitement habituel des contours transparents de Godot est conservé. Un arrêt tardif après l’import d’Isaac en préparation est également enregistré ; son cache a été vérifié avant utilisation. Les 21 caches chargés dans la copie de test correspondent exactement aux pixels natifs après ce traitement attendu. Les PNG sources sont inchangés et le fichier `project.godot` de la copie a été restauré à l’identique avant les tests. Les détails et limites figurent dans [IMPORT_CHECKS.json](../motion_2026-12-14_lot11/IMPORT_CHECKS.json).

L’[enveloppe des entrées testées](../motion_2026-12-14_lot11/TESTED_INPUTS.json) comprend **948 empreintes** : 885 ressources de la copie de test et 63 références ou entrées de production. Elle identifie les fichiers disponibles aux vérifications ; elle ne prétend pas tracer l’exécution de chacun d’eux.

Le workflow GitHub existant effectue l’import standard complet sous **Godot 4.7.1**, puis les suites Motion, Saga et HUD, ainsi que les autres contrôles du dépôt. Son résultat doit être rattaché au commit publié de ce lot et consulté dans la PR. Le succès local avec des caches PNG sans perte ne remplace pas cette vérification de l’import standard.

## Compteurs et suites

Le registre Motion contient **113 sources conservées et 111 visuels actifs : 106 poses de combat et 5 portraits**. Les deux révisions historiques de Kate restent conservées. Les douze corrections du lot 11 remplacent des replis historiques, pas des entrées Motion déjà enregistrées ; elles n’ajoutent donc aucune révision enregistrée supplémentaire.

Le dossier d’assets Curien compte **519 PNG**. Les lots 7 à 11 réunis ajoutent **80 PNG de jeu, 84 892 450 octets**, dans la même PR. Depuis son début, la matrice minimale passe de **268 à 229 manques**. Sa référence historique reste de 299 absences initiales, dont 70 disposent maintenant d’une pose identifiée. Cette matrice ne représente pas tous les sprites ou contenus de la franchise.

Les quatre suivis de fidélité historiques clos sont conservés. Quatre suivis ouverts, hors compteur de poses, sont ajoutés : modèle de Rogan, modèle de G, illustrations narratives de Lisa et illustrations narratives d’Isaac. L’[audit Rogan/G](../motion_2026-12-14_lot11/ROGAN_G_FIDELITY_FOLLOWUP.md) couvre 26 PNG actifs et deux atlas de secours ; il conserve les incertitudes de couleur du modèle original. Les cinq poses initialement envisagées pour ces personnages restent explicitement manquantes.

Le [suivi narratif](../motion_2026-12-14_lot11/NARRATIVE_FIDELITE_FOLLOWUPS.json) relève cinq illustrations à harmoniser : les introductions et fins HOTD III, ainsi que l’introduction, la rivalité et la fin Overkill. `hotd3_rival` représente Death sans Lisa et n’est pas inclus dans ses corrections. Les détails invisibles ne sont pas supposés : l’introduction Overkill ne permet pas de juger sa chemise ou son arme.

La portée de cette livraison reste **combat et sélection**. Les illustrations narratives, autres poses manquantes et décors gardent leur suivi. Deux dessins de marche ne certifient pas un cycle complet. La fidélité canonique 1:1, les animations d’origine et la mécanique exacte des armes ne sont pas certifiées. Cette livraison concerne les sources, les assets et les outils de pack ; aucun nouvel export PCK/web ou déploiement n’est revendiqué.
