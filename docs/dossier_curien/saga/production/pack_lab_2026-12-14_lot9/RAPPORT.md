# Lot 9 — emballage et fermeture de l’Atelier technique

## Résultat ciblé

Le test de l’Atelier technique reste à **72 exercices terminés, 229 contrôles et 0 erreur**. Sa fermeture conservait deux `AudioStreamWAV` et quatre `AudioStreamPlaybackWAV` dans ObjectDB. Après `stop()`, `queue_free()` et une frame de traitement, une seule attente de **100 ms** permet à la partie audio de libérer ces objets. L’essai comparatif dans le projet temporaire déjà importé ne produit plus aucun avertissement, aucune fuite ni aucun `StringName` orphelin. Le script temporaire a ensuite été restauré ; la version testée avec cette seule attente a été appliquée au checkout avec l’accord du responsable du lot.

Les deux journaux détaillés sont `lab_before_verbose.txt` et `lab_after_verbose.txt`. Le reçu `VALIDATION.json` conserve les commandes, les résultats et les empreintes des neuf fichiers du diagnostic initial. L’empreinte du test corrigé dans le checkout est identique à celle de la variante réellement exécutée.

## Ressources conservées et poses actives

Les trois scripts d’emballage incluent le manifeste Motion du lot 9. Le vérificateur garde deux inventaires distincts : chaque PNG natif déclaré doit rester chargeable avec ses dimensions, et chaque identité active doit résoudre le dessin et la calibration attendus. Une révision ne remplace l’entrée précédente que si son `replaces` désigne exactement son chemin et son SHA-256, sans changer `fighter_id`, `art_id` ni `pose`. Les doublons ordinaires ne prennent pas la priorité.

Le lot prévu contient 74 dessins Motion conservés pour 72 poses actives, avec deux révisions explicites. Ce nombre est le contrat attendu ; les 14 images du lot ne sont pas encore toutes livrées au moment de ce reçu. Les anciens dessins Kate du lot 7 restent des ressources vérifiées indépendamment du choix actif du moteur. Les deux anciennes assertions du test Motion qui confondaient le nombre de dessins avec celui des poses actives, ou qui demandaient au rendu actif les dimensions d’un ancien dessin, ont été signalées et corrigées par le propriétaire du test.

La relecture indépendante du chargeur, du validateur Node et des tests de révision n’a relevé aucun défaut concret dans le contrat. La recherche des consommateurs dans `src`, `scripts`, `tests` et le workflow CI n’a identifié aucun autre chemin Kate du lot 7 imposé au rendu actif. L’assertion du smoke concernant la récupération du coup de coude de Gary reste correcte : la branche de mêlée sans tir retourne avant la sélection de la récupération armée.

## Garde de la cartouche HOTD2

Le rafraîchisseur PCK exigeait encore le rôle d’archive seul pour tous les supports et aurait refusé la cartouche HOTD2 raccordée au HUD au lot 8. Il applique désormais le validateur partagé `saga_hud.is_ammunition_entry` provenant des sources qui seront embarquées. Le binding exact de la cartouche demeure nécessaire ; les autres archives restent soumises à leur contrat non jouable.

## Validation et limites

Les trois scripts `build_dossier_curien_compat.gd`, `build_dossier_curien_pack.gd` et `verify_dossier_curien_pack.gd` passent le parseur Godot 4.7.2 sans diagnostic. Les journaux du parseur sont conservés à côté de ce rapport. Une seconde relecture indépendante du vérificateur de pack et du garde HUD n’a relevé aucun défaut concret ; elle n’a lancé aucun test supplémentaire.

**Aucun nouvel export PCK, aucun import global et aucune nouvelle copie du projet n’ont été lancés.** Le contrôle complet des ressources du lot 9 attend la livraison et l’import des images. Dans un PCK, le vérificateur utilise les ressources importées et compare les cibles de révision aux empreintes des manifestes ; la validation Node de publication contrôle les octets PNG natifs avant emballage. Cette validation ne certifie pas une fidélité visuelle 1:1 absolue.

## Preuve du chargement HUD par chemin absolu

Un micro projet séparé sous `/tmp`, sans aucun PNG et sans copie locale de `saga_hud.gd`, charge réellement le GDScript par son chemin absolu dans le checkout, puis appelle sa fonction statique sur les entrées du vrai manifeste. Résultat : **4 contrôles, 0 échec**, sans diagnostic. La cartouche `hotd2_bullet_round` est acceptée ; l’entrée voisine `hotd2_life_flame` est refusée par le contrat des munitions. Le chemin de la ressource retournée est bien le chemin absolu extérieur au micro projet.

Le journal `hud_absolute_source.txt`, le script exact `hud_absolute_source_check.gd.txt`, les commandes et les empreintes des sources sont conservés dans le reçu. Aucun PCK n’a été exporté et la copie native partagée de validation n’a pas été modifiée.

## Inspection de l’espace temporaire

L’inspection en lecture seule de notre répertoire de travail retrouve environ 47 Mo d’images générées et 28 Mo de références hors checkout. Dans le checkout, les seuls fichiers non suivis ou ignorés de plus de 1 Mo, hors objets Git, sont les nouveaux PNG natifs du lot 9. Aucun gros temporaire non natif et jetable propre à notre tâche n’a été identifié. Aucun fichier n’a été déplacé ni supprimé. Au moment du contrôle, `/workspace` disposait de 832 Mo libres et `/tmp` d’environ 3 Go.
