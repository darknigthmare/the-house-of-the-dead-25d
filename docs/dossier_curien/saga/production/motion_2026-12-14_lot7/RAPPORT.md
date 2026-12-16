# Motion — lot 7 du 14 décembre 2026

## Livraison

Huit dessins individuels complètent les poses déjà sélectionnées par le moteur de Dossier Curien :

| Identifiant | Utilisation réelle |
| --- | --- |
| `rogan_walk1` | Première pose dessinée de la séquence de marche |
| `rogan_walk2` | Phase de passage avec genou levé et une semelle d’appui |
| `rogan_reload` | Action de recharge de Thomas Rogan |
| `g_reload` | Action de recharge de l’Agent G |
| `chariot_walk1` | Première pose dessinée de la marche de Chariot |
| `chariot_walk2` | Phase de passage de Chariot avec genou levé |
| `kate_soiree_reload` | Recharge de Kate dans sa tenue de réception |
| `kate_soiree_crouch` | Posture basse de Kate dans sa tenue de réception |

Le lot représente **6 591 692 octets et huit empreintes SHA-256 distinctes**. Cinq images conservent leur canevas natif de 1254 × 1254 pixels, les deux Chariot leur canevas de 1420 × 1108, et la recharge de Kate son canevas de 1024 × 1536. Le manifeste `data/assets/dossier_curien_motion_2026-12-14_lot7.json` contient les dimensions, empreintes, boîtes alpha, pivots, repères et références de chaque dessin.

Le chargement est additif : les 30 entrées historiques et les neuf poses Rikiya du lot 6 restent présentes. Les trois collections totalisent **47 poses et 49 252 655 octets**. Aucun nouveau combattant, coup, dégât, hitbox, délai ou coût en munitions n’est ajouté.

## Production et provenance

Les prompts, chemins de sortie, références et décisions de sélection sont enregistrés dans `generation_inputs.json`. Le constructeur compare chaque fichier déposé avec sa sortie native : les huit copies étaient identiques octet pour octet lors de la construction. Les PNG finaux n’ont subi ni redimensionnement, ni recadrage, ni recolorisation, ni réencodage local.

Les dessins historiques de Rogan, G et Chariot servent de références de continuité du projet. Les deux nouvelles poses Kate ajoutent la référence officielle de Scarlet Dawn conservée dans `docs/dossier_curien/sources_art/references-2026-12-14/kate_scarlet_official.png`. Cette référence guide notamment le remplacement de l’Uzi de l’ancienne adaptation par une représentation du MP7.

Le premier essai de marche2 de Rogan répétait trop étroitement le premier appui. Une phase de passage plus distincte a été retenue. La première recharge de Kate reprenait l’ancienne arme ; elle a été écartée. Ces décisions sont consignées dans les notes de sélection du reçu.

Aucune fidélité canonique 1:1, extraction de sprites Sega ou animation complète n’est certifiée.

## Transparence et inspection des sources

Les huit PNG ont été examinés visuellement et leurs canaux alpha mesurés. Tous possèdent un alpha minimum de zéro et aucun pixel d’alpha supérieur à 127 sur les quatre bords du canevas. Les boîtes au seuil 16 restent proches des silhouettes, sans halo étendu.

La recharge de Kate possède un alpha maximal de 254, soit environ 99,6 % d’opacité. Cette sortie native est valide ; son canal n’a pas été forcé à 255. L’aperçu outil montrait un dégradé brun autour du personnage, mais les points contrôlés de ce dégradé ont un alpha nul. La couleur RGB cachée sous alpha zéro ne constitue pas un fond visible dans un compositage qui respecte la transparence.

Sur la posture basse de Kate, les 862 pixels rouges vifs identifiés dans la zone des contours des cheveux ont un alpha maximal de 2/255. Aucun n’excède 16/255. Ces résidus de sortie native ont été conservés sans retouche.

## Calibration et appuis

`calibration.json` conserve les repères visuels sur les images natives. La hauteur debout équivalente est calculée à partir du rapport couronne-menton entre pose et garde de référence. Pour Chariot, le repère inférieur est le bas du masque. La hallebarde est exclue de la mesure : sa lame dépasse largement le casque.

La base de 905 pixels correspond à la calibration de rendu historique de ces gardes dans `presentation.gd`. La conserver maintient la taille de tête entre les anciens états et les nouveaux, même lorsque la posture est basse ou que le personnage occupe davantage son canevas.

| Pose | Pivot natif | Hauteur debout équivalente |
| --- | --- | ---: |
| Rogan marche1 | (620, 1161) | 1071,711 px |
| Rogan marche2 | (620, 1152) | 1125,296 px |
| Rogan recharge | (630, 1184) | 1119,342 px |
| G recharge | (600, 1173) | 1079,038 px |
| Chariot marche1 | (660, 1027) | 929,795 px |
| Chariot marche2 | (620, 1041) | 948,390 px |
| Kate réception recharge | (480, 1485) | 1323,639 px |
| Kate réception posture basse | (540, 1134) | 1477,551 px |

Les points sont des estimations visuelles, avec une incertitude déclarée de quatre pixels ; ils ne constituent pas une reconstruction du squelette original. Les repères de semelles, mains et armes servent à la revue géométrique. Aucun émetteur de projectile n’est déclaré pour ces poses non tirantes.

La posture basse de Kate distingue les appuis des chaussures et le bas de l’ourlet. Sa hauteur visible raccourcie ne définit pas la stature anatomique. Le moteur conserve la hauteur de profil de 266 unités avant application de la calibration et n’ajoute pas la réduction automatique de 71 % utilisée par les poses de repli.

## Consommation par le moteur

Le chargeur lit explicitement la collection datée après les deux collections historiques. Les identités déjà acceptées gardent priorité ; l’ajout ne remplace pas un dessin antérieur. Les chemins restent limités aux racines autorisées.

La marche utilise le sélecteur existant lorsque le combattant se déplace au sol, sans action et avec les deux poses disponibles. Les quatre emplacements restent `walk1`, garde, `walk2`, garde ; leur ordre est inversé pendant le recul en garde. Les nouvelles marches2 sont des passages à genou levé, pas une reconstruction complète d’appuis de talons opposés. Les images intermédiaires et la cadence originale restent à produire.

Les recharges sont sélectionnées par l’action réelle `reload`. Les délais restent ceux des profils : 40 tics pour Rogan et G, 42 pour Kate. Le test dépense d’abord les munitions par une véritable commande spéciale, lance la recharge, vérifie que l’image et les munitions épuisées persistent au pénultième tic, puis contrôle le remplissage et le retour au neutre exactement au terme.

La posture basse de Kate est sélectionnée par l’entrée bas. Bas-arrière conserve ce dessin tant que sa garde basse dédiée n’existe pas. Le relâchement revient à la garde historique. L’identité de combat demeure `kate`, tandis que les dessins sont enregistrés sous `kate_soiree` ; ils n’apparaissent pas dans sa tenue de base.

## Bilan des manques

`MANQUANTS.json` cite le bilan du lot 6 et son SHA-256. Les huit correspondances sont rapprochées des manques réellement enregistrés pour chaque identité artistique.

Le minimum suivi passe de **268 à 260 poses nommées manquantes**. Le nombre de résolutions depuis la base de 299 passe de 31 à 39. Ce total est distinct des 47 fichiers présents dans les manifestes motion : toutes les images historiques du catalogue ne correspondent pas à une résolution de cette matrice.

La nouvelle copie corrige également l’épisode documentaire de `kate_soiree` de `hotd4` vers `scarlet_dawn`, avec une trace explicite. Aucun bilan historique n’est réécrit.

La section `fidelity_followups` garde ouverte la continuité des anciennes poses de Kate : garde, amorce, contact, recul et deux marches. Seules les nouvelles recharge et posture basse utilisent la référence MP7 corrigée. La tenue entière n’est donc pas annoncée comme corrigée. Les images intermédiaires, autres mouvements, clips directionnels du rail shooter et maîtres historiques non récupérés restent hors du compte des huit résolutions.

## Validation et conservation des preuves

`VALIDATION.json` consigne les résultats effectivement obtenus, leurs limites et les contrôles de conservation après le redémarrage de l’environnement.

Le self-test Node réussit 15 cas. La vérification de publication accepte les trois collections, leurs 47 images et leurs 49 252 655 octets. Elle contrôle notamment les empreintes, dimensions, pivots, chemins, fichiers non déclarés et doublons entre collections.

Un premier import dans le checkout principal a échoué faute d’espace sur le volume de travail. Cet essai n’est pas considéré comme une validation.

La validation suivante utilise une copie isolée réduite, avec 88 PNG réels totalisant 81 204 908 octets, les scripts, données et scènes copiés sans modification. Les PNG sont importés normalement par Godot ; aucun faux chargeur ni remplacement de texture n’est utilisé. Le journal de cet import ne contient ni erreur ni avertissement.

Sous **Godot 4.7.2**, `tests/test_saga_motion.gd` réussit **276 contrôles avec zéro échec**. La suite conserve les contrôles historiques et ajoute les textures natives, pivots dans les deux orientations, marche avant et arrière, maintien des munitions, recharges aux tics attendus, posture basse et séparation du costume Kate.

Après le test, les empreintes des scripts ciblés, du manifeste et des PNG de la copie sont comparées au checkout : aucune différence n’est constatée. Seuls les huit nouveaux descripteurs `.png.import` sont recopiés depuis cette validation.

La fermeture du test signale **quatre instances ObjectDB conservées**. La tentative de diagnostic détaillé a été interrompue par la déconnexion de l’environnement avant son lancement. Le résultat est donc 276 contrôles réussis, zéro échec, avec cet avertissement de fermeture encore non expliqué ; aucune absence totale d’avertissement n’est revendiquée.

Le redémarrage a supprimé la copie temporaire `/tmp/hotd-lot7-motion-3_zkq_zq`, ses journaux et son snapshot d’empreintes. Le résultat ci-dessus était déjà retourné par l’exécuteur avant la coupure. Les valeurs individuelles de ce snapshot n’avaient pas été imprimées ; elles ne sont pas reconstituées a posteriori. Le reçu distingue ce constat antérieur des empreintes du checkpoint actuel. Après reconnexion, les huit PNG correspondent toujours aux empreintes du manifeste et les huit nouveaux sidecars sont non vides et structurellement valides. Aucun import ni test Godot supplémentaire n’est revendiqué après ce redémarrage.

Aucune capture native du duel rendu n’a été réalisée pour ce lot. L’inspection des PNG, les mesures géométriques et les tests sans affichage ne remplacent pas une revue visuelle des transitions dans le combat.

Aucun export PCK ou web, commit, push ou fusion n’a été effectué par ce chantier motion. La publication commune est suivie séparément.
