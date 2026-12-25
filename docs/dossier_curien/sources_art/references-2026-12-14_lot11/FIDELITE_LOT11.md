# Revue de fidélité — Dossier Curien, lot 11

Date : 14 décembre 2026, Europe/Paris. Base de travail : `334de2ade179ce40946988e4ff0b470afdb9cafc`.

## Choix de production

La lecture des références a révélé des écarts de modèle dans les dessins historiques de Lisa et d’Isaac. Le lot harmonise donc leurs poses de combat et leurs portraits de sélection avant de multiplier les nouvelles poses. Les références originales définissent le personnage et sa tenue ; les anciens PNG servent seulement à conserver le style peint et le sens des gestes.

Le périmètre est de **21 PNG de jeu : 9 poses auparavant absentes et 12 corrections**. Il n’ajoute aucun personnage, costume sélectionnable ou stage. Les cinq nouvelles poses de Rogan/G initialement envisagées restent manquantes : leur correction doit d’abord porter sur l’ensemble de leurs modèles actifs.

## Lisa Rogan — The House of the Dead III

Les rendus HOTD3 conservés dans le projet, le manuel SEGA et les captures ©SEGA publiées pour *HOTD2 & 3 Return* permettent de recouper le modèle du jeu original. La [publication Game Watch du 10 mars 2008](https://game.watch.impress.co.jp/docs/20080310/hod.htm) est la page de contexte des captures. Les médias précis et leurs empreintes sont conservés dans le sous-dossier `lisa/` et dans les reçus de génération.

| Élément | Ancien modèle du projet | Modèle retenu à partir des références |
| --- | --- | --- |
| Visage et cheveux | Chevelure ondulée, lunettes sur la tête | Carré blond court et asymétrique, mèches avant longues, sans lunettes |
| Haut | Gilet court, ventre découvert | Gilet orange à col montant et bordure sombre, couvrant la taille, plaque au cou |
| Bas | Gros pantalon cargo bleu et bottines noires | Pantalon bleu-vert sombre et bottes hautes brun rouge à lacets |
| Gants | Couleur parfois ambiguë dans les anciens dessins | Beige/taupe clair appuyé par le rendu couleur ; le manuel monochrome ne suffit pas à définir leur couleur |
| Arme | Fusil avec crosse pleine et détails approximatifs | Silhouette longue sombre visible dans les captures du jeu, capot supérieur ajouré, pompe et poignée sombres |

L’arme visible dans les captures du jeu est privilégiée pour sa silhouette. Les rendus promotionnels gardent leur rôle de référence de visage et de tenue ; leurs éventuelles différences d’arme ne sont pas fusionnées en un modèle supposé exact. Aucun nom de fabricant ou modèle mécanique réel n’est certifié.

Les six poses historiques `guard`, `windup`, `contact`, `recoil`, `walk1` et `walk2`, ainsi que `select`, reçoivent des remplaçants cohérents. Les cinq nouvelles poses sont `recovery`, `reload`, `crouch`, `block` et `crouch_guard`.

## Isaac Washington — The House of the Dead: Overkill

Le [rendu promotionnel conservé par GameGrin](https://www.gamegrin.com/assets/game/house-of-the-dead-overkill/artwork/house-of-the-dead-overkill-artwork-1.JPG) montre Isaac à droite d’Agent G. Il était déjà cité par l’ancienne documentation, mais ne justifie ni la chemise jaune ni le fusil des anciens sprites. Le [manuel SEGA disponible sur le CDN Steam](https://shared.fastly.steamstatic.com/store_item_assets/steam/apps/246580/manuals/TOTDO_STEAM_MANUAL_ENG.PDF), page imprimée 19, confirme son visage, sa casquette et l’encolure ronde du tee-shirt. Le manuel est monochrome ; les couleurs viennent du rendu promotionnel.

| Élément | Ancien modèle du projet | Modèle retenu à partir des références |
| --- | --- | --- |
| Casquette | Cuir brun à grandes coutures | Tissu gris-brun à carreaux, visière courte |
| Haut | Chemise jaune à col et boutons | Tee-shirt blanc à col rond, fine chaîne dorée |
| Veste | Grands revers et poches à rabats avec boutons dorés | Cuir brun, col simple, couture horizontale de poitrine |
| Bas | Jean sombre, chaussures brunes brillantes | Jean bleu délavé, chaussures ocre-brun à semelles sombres |
| Arme | Fusil à pompe court | Grand pistolet argent anguleux montré dans le rendu |

La première garde générée reprenait correctement la tenue mais avait raccourci le pistolet. Elle a été écartée de l’intégration ; une seconde sortie conserve mieux sa silhouette longue et son avant carré. L’essai écarté est une référence de travail identifiée, pas une dixième pose livrée. Une tentative de retouche n’a produit aucun fichier ; elle n’augmente pas le nombre de dessins.

Les quatre poses historiques `guard`, `windup`, `contact` et `recoil`, ainsi que `select`, sont corrigées. Les quatre nouvelles poses sont `recovery`, `walk1`, `walk2` et `reload`. Les statistiques du profil Isaac, les dégâts, les munitions et les timings restent ceux du jeu existant ; la correction graphique n’introduit aucun nouveau système de choix d’arme.

## Contrôle des dessins et du raccordement

Chaque sortie sélectionnée est copiée comme PNG natif, sans recadrage, redimensionnement, recoloration ni réencodage local. Les reçus conservent les prompts, les fichiers de référence et leurs SHA-256, le chemin de sortie du générateur, la taille et l’empreinte du PNG intégré. Les corrections nomment exactement le PNG historique remplacé et son empreinte ; ces anciens fichiers restent conservés.

Les aperçus peuvent montrer des couleurs sous un alpha nul. La transparence est vérifiée dans le canal alpha, et le contour visible est contrôlé au seuil `alpha > 16`. Les dimensions natives peuvent varier. Les portraits restent des bustes de sélection, avec un cadrage bas intentionnel, et ne sont pas utilisés comme poses de combat.

Les pieds donnent les repères d’appui. La hauteur d’affichage est dérivée d’une mesure anatomique de tête rapportée à la garde historique, pas de la hauteur d’une silhouette accroupie ni de la longueur d’une arme. Les axes inclinés sont mesurés dans les deux dimensions lorsque nécessaire. Ces repères ont une incertitude manuelle déclarée ; ils ne sont pas des mesures de taille canonique.

Les deux images `contact` ne contiennent pas de flash peint. Le rendu place l’effet séparé à la bouche du canon mesurée dans chaque dessin. Le miroir et la transformation de scène sont vérifiés par les tests runtime décrits dans le [reçu de validation](../../saga/production/motion_2026-12-14_lot11/VALIDATION.json).

Les [reçus de génération](../../saga/production/motion_2026-12-14_lot11/generation_inputs.json), la [calibration](../../saga/production/motion_2026-12-14_lot11/calibration.json), les [contrôles natifs](../../saga/production/motion_2026-12-14_lot11/NATIVE_CHECKS.json) et les revues indépendantes [Isaac](../../saga/production/motion_2026-12-14_lot11/isaac_independent_visual_review.json) / [Lisa](../../saga/production/motion_2026-12-14_lot11/lisa_independent_visual_review.json) permettent de relire ces décisions sur les fichiers exacts.

## Travaux qui restent ouverts

L’[audit Rogan/G](../../saga/production/motion_2026-12-14_lot11/ROGAN_G_FIDELITY_FOLLOWUP.md) décrit les coiffures, la veste portée sous le manteau de Rogan et les longueurs de manteau à harmoniser. Il suit les 26 PNG actifs concernés et les deux atlas de secours. La nuance des cheveux de Rogan reste à recouper : le manuel écrit « blond », alors que l’éclairage du rendu couleur paraît sombre. Cette contradiction est conservée au lieu d’en déduire une recoloration certaine.

Les illustrations narratives de Lisa et d’Isaac ne sont pas remplacées par ces corrections de combat et de sélection. Les autres poses manquantes, les animations intermédiaires, les vues directionnelles et les décors conservent leur suivi distinct. Deux dessins de marche, même différenciés, ne constituent pas une animation complète.

Le lot rapproche les modèles des références inspectées. Il ne certifie pas une fidélité canonique 1:1, un cycle d’animation complet ou la mécanique exacte des armes.
