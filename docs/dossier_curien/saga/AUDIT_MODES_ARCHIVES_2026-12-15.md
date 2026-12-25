# Audit des modes annexes et adaptations — 15 décembre 2026

Inventaire statique du code PR 9, sans exécution des tests. Les adaptations ne sont pas les jeux complets.

## Archives (29)

| ID | Titre | Dossier | Règle | Description |
|---|---|---|---|---|
| typing | The Typing of the Dead | hotd2 | word | Saisir les appels de la radio du canal. Un mot complet interrompt l’adversaire. |
| typing2 | The Typing of the Dead 2 | hotd3 | word | Saisir le vocabulaire du centre EFI. Une confirmation rend aussi une cartouche à Lisa. |
| typing_overkill | The Typing of the Dead: Overkill | overkill | word | Remonter la bobine mot à mot. Les termes sont ceux d’un tournage à Bayou City. |
| english | English of the Dead | hotd2 | translation | Lire le mot français et saisir sa traduction anglaise. Une réponse correcte étourdit le rival. |
| flick | Zombie Da: Flick of the Dead | hotd2 | flick | Reproduire trois directions successives avec les flèches ou la croix. La dernière libère une onde. |
| ktyping | K-Typing of the Dead | hotd2 | word | Saisir des mots courts sur le terminal de poche. Les mots reprennent le format bref de l’écran. |
| pinball | The Pinball of the Dead | hotd2 | pinball | Suivre la bille sur le mini-plateau. Près du bas, Tab ou View actionne le batteur. Le troisième retour frappe le rival. |
| darts | Darts of the Dead | curien | darts | Une cible balaie la réglette. Tab ou View lance une fléchette. Viser la bande centrale pour toucher. |
| site | The Site of the Dead | curien | lab | Élever un spécimen en duel. Un coup léger, un lourd et une projection confirmés le font évoluer et rendent de la vie. |
| mobile | The House of the Dead Mobile | curien | battery | Gérer la batterie du terminal. Une attaque spéciale confirmée la vide, une parade tenue la recharge. |
| nightmare | The House of the Dead: Nightmare | curien | sector | Traverser le secteur signalé au sol. Trois passages alternés donnent une ouverture sur le rival. |
| extended | Overkill – Extended Cut | overkill | reel | Monter une prise complète. Confirmer un léger, un lourd puis un spécial dans cet ordre, sur autant d’échanges que nécessaire. |
| lost | Overkill – The Lost Reels | overkill | sector | Retrouver trois fragments de bobine en passant d’un repère latéral à l’autre. |
| return | The House of the Dead 2 & 3 Return | hotd2 | relay | Rejouer la sélection Wii sous forme de relais. Les manches alternent entre le canal du II et le poste de sécurité du III. |
| remake | The House of the Dead: Remake | curien | rescue | Remplir une fenêtre de secours de six secondes. Confirmer un lourd ou un spécial pendant le signal rend six points de vie. |
| remake2 | The House of the Dead 2: Remake | hotd2 | rescue | L’appel du quai revient par intermittence. Un lourd ou un spécial confirmé pendant l’appel ajoute du temps à la manche. |
| attraction | Scarlet Dawn – The Attraction | scarlet | sector | Rejoindre trois postes lumineux tirés de la salle collective. Les postes s’activent en alternance. |
| genesis | Scarlet Dawn – Battle Genesis | scarlet | reel | Réaliser la combinaison légère, lourde, spéciale. Les trois symboles complétés déclenchent un impact. |
| reels | Scarlet Dawn on Reels | scarlet | locks | Arrêter trois bandes lumineuses sur le centre. Tab ou View verrouille la bande active. Trois verrous réussis déclenchent un impact. |
| panic | The Typing of the Dead: Zombie Panic | hotd2 | word | Transcrire les messages d’alerte dans une réserve de mots propre à cette édition. |
| online | The Typing of the Dead Online | hotd2 | word | Rejouer en solo une série de transmission. Les mots appartiennent au lexique des communications. |
| t2003 | The Typing of the Dead 2003 | hotd2 | word | Réviser une série autour de la ville inondée. Chaque saisie correcte facilite le prochain échange. |
| t2004 | The Typing of the Dead 2004 | hotd2 | word | Série de saisie consacrée aux lieux de passage de l’enquête. |
| rakuten | The Typing of the Dead featuring Rakuten | hotd2 | word | Saisir le lexique du bureau. Une transmission correcte déclenche une ouverture. |
| lariat | Zombie Da: Typing Lariat for Mac | hotd2 | word | Épreuve de frappe réservée aux mots du corps-à-corps, dans la simulation du canal. |
| typing_us | The Typing of the Dead US Edition | hotd2 | word | Appels de secours en anglais. Transmettre le mot affiché au poste du quai pour interrompre le rival. |
| typing_budget | The Typing of the Dead · réédition PC 2005 | hotd2 | word | Réédition à prix révisé. Dans cet exercice AMS, une saisie courte rend une seconde, dans la limite du temps initial. |
| lariat_win | Zombie Da: Typing Lariat · Windows | hotd2 | word | Valider un ordre de lutte pour prolonger l’étourdissement du rival, puis s’approcher pour la projection. |
| reawakened | House of the Dead: Reawakened | curien | openings | Les trois ouvertures. La borne VR propose trois missions en solo ou en coopération. Dans ce duel AMS, surveillez le volet gauche, la porte puis le volet droit. Appuyez sur Tab ou View, ou touchez le rival pendant chaque ouverture verte. Une série complète enlève 12 PV. Une ouverture manquée annule la série. |

## Boss Rush

| ID | Circuit | Rencontres | Paires indices |
|---|---|---:|---|
| manoir | Les gardiens du manoir | 2 | [[2,1],[3,2]] |
| goldman | Les créations de Goldman | 3 | [[11,3],[3,13],[17,11]] |
| efi | Les gardiens d’EFI | 2 | [[12,4],[18,12]] |
| anthologie | L’anthologie des gardiens | 8 | [[2,0],[11,3],[13,5],[14,14],[3,6],[12,4],[17,11],[18,12]] |
| pandore_arche | De Pandore à l’Arche | 3 | [[13,5],[21,15],[22,16]] |

## Costumes

const NAMES := ["Selon le dossier", "Tenue du jeu 2D", "Réception du manoir"]

## Backlog

- Comparer chaque adaptation au jeu source : personnages, objets, HUD, stages et règles spécifiques.
- Distinguer mini-jeu de substitution et reproduction complète.
- Étendre Boss Rush par édition après vérification des boss et phases.
- Reawakened : trois missions originales non documentées ; épreuve openings existante.
- Ne pas déclarer un mode absent sur la seule absence de son nom dans ces fichiers.

## Sources

- src/dossier_curien/saga_archives.gd : 6c035b181c57006413228ff63f53637ba8e526e3
- src/dossier_curien/saga_rush.gd : b2794e2c2e03a833eaea536bbb9ba3281fff9fb7
- src/dossier_curien/saga.gd : b520f0c1689da4da7eaa7631415d877c75ca0384
- src/dossier_curien/saga_costumes.gd : 32d6b1196a9b23a3dd4f4716c60abf80b378f3d1