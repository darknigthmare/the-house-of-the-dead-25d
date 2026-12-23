#!/usr/bin/env python3
"""Writes data/runtime/saga_*_timeline.json from saga_campaigns_content.py:
fights, routes, events and walks follow the same rules in every campaign."""
import json, math, os, random, re
from saga_campaigns_content import CAMPAIGNS

ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..')
ART = 'res://assets/saga_campaigns/%s.webp'
SHEETS = json.load(open(f'{ROOT}/assets/saga_campaigns/sprites.json'))
MODEL = json.load(open(f'{ROOT}/data/runtime/black_tide_timeline.json'))

# height in metres, health, speed, behaviour, more
LOW = {'hitbox_profile': 'low_creature', 'melee_range': 3.4}
FLY = {'hitbox_profile': 'flying_small', 'weave_width': 1.2}
HEAVY = {'hitbox_profile': 'heavy_humanoid'}
def shot(asset, speed=4.2): return {'projectile_asset': asset, 'projectile_speed': speed}
ACTORS = {
 'sam_a1': (1.85, 3, 1.0, 'walk', {}), 'neil_a2': (1.85, 3, .95, 'walk', {}), 'cyril_a3': (1.95, 3, .95, 'throw_projectile', shot('thrown_axe')),
 'kageo_b1': (1.8, 2, 1.2, 'walk', {}), 'bourbon_b2': (2.05, 6, .64, 'heavy_weapon', HEAVY), 'ebitan_a_b3': (1.7, 2, 1.45, 'aquatic_weave', {'weave_width': 1.2}),
 'ebitan_b_b4': (1.9, 3, 1.5, 'charge', {}), 'samson_c1': (2.15, 6, .62, 'heavy_weapon', HEAVY), 'bentley_c2': (2.1, 6, .55, 'throw_projectile', HEAVY | shot('thrown_barrel', 3.4)),
 'burner_c3': (2.1, 6, .7, 'heavy_weapon', HEAVY), 'simon_d1': (2.0, 4, 1.0, 'throw_projectile', shot('thrown_barrel', 3.6)), 'gilmore_d2': (2.1, 5, .85, 'heavy_weapon', HEAVY),
 'harris_d3': (1.95, 4, .95, 'walk', {}), 'robert_d4': (2.15, 7, .66, 'heavy_weapon', HEAVY), 'rubin_e1': (1.75, 3, 1.35, 'charge', {}),
 'drake_e2': (1.9, 3, .95, 'throw_projectile', shot('thrown_dagger', 4.5)), 'moody_e3': (1.9, 3, 1.1, 'throw_projectile', shot('iron_claw')), 'parlor_e4': (1.9, 3, 1.3, 'throw_projectile', shot('thrown_dagger', 4.6)),
 'kenfis_f1': (1.0, 2, 1.3, 'aquatic_weave', LOW), 'saruzou_f2': (1.35, 3, 1.5, 'charge', LOW), 'bouere_f3': (.8, 2, 1.5, 'aquatic_weave', LOW), 'name_g2': (.95, 2, 1.2, 'throw_projectile', LOW | shot('organic_spit', 4.0)),
 'murrer_g1': (1.05, 2, 1.2, 'aquatic_weave', LOW), 'taran_g3': (1.1, 3, 1.35, 'aquatic_weave', LOW), 'devilon_f4': (.95, 1, 1.9, 'flight_swarm', FLY), 'mutant_bat': (.9, 1, 1.9, 'flight_swarm', FLY), 'bat_zombie': (.8, 1, 1.8, 'flight_swarm', FLY),
 'biff': (1.9, 3, 1.0, 'walk', {}), 'buddy': (1.85, 3, 1.1, 'walk', {}), 'latch': (1.9, 3, .9, 'walk', {}), 'factory_worker_1': (1.9, 3, 1.0, 'walk', {}), 'factory_worker_2': (1.9, 4, .85, 'walk', {}),
 'mansion_zombie_1': (1.85, 3, 1.0, 'walk', {}), 'mansion_zombie_2': (1.85, 3, 1.45, 'charge', {}), 'mccoy': (1.9, 3, 1.05, 'walk', {}), 'mummy': (1.9, 4, .8, 'walk', {}), 'mecha_zombie': (2.0, 4, .9, 'walk', {}),
 'frog': (.8, 2, 1.4, 'aquatic_weave', LOW), 'hedgeros': (.95, 3, 1.4, 'aquatic_weave', LOW), 'hedlin': (1.9, 2, 1.3, 'walk', {}), 'hedrian': (1.5, 3, .9, 'throw_projectile', LOW | shot('organic_spit', 4.0)),
 'hermonkey': (1.95, 5, .9, 'heavy_weapon', HEAVY), 'sophie_zombie': (1.75, 2, 1.25, 'walk', {}), 'yukio_creature': (1.9, 3, 1.5, 'charge', {}),
}
CIVILIANS = {n: h for n, h in {'scientist_female_lab': 1.75, 'scientist_male_gray': 1.85, 'scientist_male_blue': 1.85, 'dbr_scientist': 1.85, 'clement_darling': 1.85, 'researcher_saturn': 1.75, 'sophie_saturn': 1.75}.items()}
FLYERS = {k for k, v in ACTORS.items() if v[3] == 'flight_swarm'}

# Zones are fractions of the idle picture (left to right, top to bottom).
HEAD, HEART, ARM = ('HEAD', 'LA TÊTE'), ('THE HEART', 'LE COEUR'), ('THE WEAPON ARM', 'LE BRAS ARMÉ')
BOSSES = {
 'kuarl': ('kuarl', 3.6, 'THE HEADLESS JUDGE', 'LE JUGE SANS TÊTE', 'Judgment', 'Jugement', "A suit of armour raises its axe. A small red thing laughs behind it.", "Une armure lève sa hache. Derrière, une petite chose rouge ricane.",
   [('arm', .8, .16, .8, .7, ('THE AXE', 'LA HACHE')), ('core', .34, .27, 1.0, .8, ('THE BREASTPLATE', 'LE PLASTRON')), ('head', .36, .05, .7, .6, ('THE EMPTY COLLAR', 'LE COL VIDE'))], 'axe', 'zeal'),
 'hierophant': ('hierophant', 3.5, 'THE HIEROPHANT', 'LE HIÉROPHANTE', 'Lord of the canals', 'Seigneur des canaux', "The water rises to greet him.", "L'eau se lève pour le saluer.",
   [('core', .33, .32, .8, .75, HEART), ('head', .4, .17, .8, .6, HEAD), ('core', .33, .32, .8, .75, HEART)], 'fire', None),
 'tower': ('tower', 4.4, 'THE TOWER', 'LA TOUR', 'Five heads, one hunger', 'Cinq têtes, une seule faim', "The basin empties. Five mouths open.", "Le bassin se vide. Cinq gueules s'ouvrent.",
   [('left', .12, .4, .9, 1.5, ('THE LEFT HEADS', 'LES TÊTES DE GAUCHE')), ('right', .86, .45, .9, 1.7, ('THE RIGHT HEADS', 'LES TÊTES DE DROITE')), ('head', .58, .1, 1.1, .9, ('THE GREEN HEAD', 'LA TÊTE VERTE'))], 'spit', None),
 'strength': ('strength', 3.6, 'STRENGTH', 'LA FORCE', 'Champion of the arena', "Champion de l'arène", "The chainsaw starts on the first pull.", "La tronçonneuse démarre du premier coup.",
   [('head', .5, .1, .8, .7, HEAD), ('arm', .55, .55, 1.0, .8, ('THE CHAINSAW', 'LA TRONÇONNEUSE')), ('head', .5, .1, .8, .7, HEAD)], 'axe', None),
 'emperor': ('emperor', 3.5, 'THE EMPEROR', "L'EMPEREUR", 'Made to replace you', 'Conçu pour vous remplacer', "It copies your stance. Then it improves it.", "Il copie votre posture. Puis il l'améliore.",
   [('core', .56, .28, .75, .7, HEART), ('head', .5, .09, .8, .6, HEAD), ('core', .56, .28, .75, .7, HEART)], 'fire', None),
 'death': ('death', 3.7, 'DEATH', 'LA MORT', 'Head of security', 'Chef de la sécurité', "He checks your pass. He does not like your pass.", "Il vérifie votre badge. Votre badge ne lui plaît pas.",
   [('head', .52, .08, .85, .65, HEAD), ('belly', .64, .55, 1.0, .8, ('THE BELLY', 'LE VENTRE')), ('arm', .8, .26, .9, .8, ('THE CLUB', 'LA MASSUE'))], 'axe', None),
 'death_two': ('death', 4.0, 'DEATH, SECOND SHIFT', 'LA MORT, DEUXIÈME SERVICE', 'Still head of security', 'Toujours chef de la sécurité', "Overtime.", "Heures supplémentaires.",
   [('arm', .8, .26, .9, .8, ('THE CLUB', 'LA MASSUE')), ('head', .52, .08, .85, .65, HEAD), ('belly', .64, .55, 1.0, .8, ('THE BELLY', 'LE VENTRE'))], 'axe', None),
 'fool': ('fool', 3.2, 'THE FOOL', 'LE FOU', 'It never leaves the cage', 'Il ne quitte jamais sa cage', "Slow animals should not be this fast.", "Un animal lent ne devrait pas aller si vite.",
   [('head', .72, .36, .75, .65, HEAD), ('claw', .88, .08, .9, .6, ('THE RAISED CLAWS', 'LES GRIFFES LEVÉES')), ('head', .72, .36, .75, .65, HEAD)], 'claw', None),
 'sun': ('sun', 4.8, 'THE SUN', 'LE SOLEIL', 'Mother of the greenhouse', 'Mère de la serre', "The petals turn towards the warmest thing in the room. You.", "Les pétales se tournent vers ce qu'il y a de plus chaud ici. Vous.",
   [('flower', .65, .34, 1.0, .9, ('THE GREAT FLOWER', 'LA GRANDE FLEUR')), ('faces', .46, .5, 1.1, .8, ('THE FACES', 'LES VISAGES')), ('flower', .65, .34, 1.0, .9, ('THE GREAT FLOWER', 'LA GRANDE FLEUR'))], 'spit', None),
 'wheel': ('wheel', 4.4, 'THE WHEEL OF FATE', 'LA ROUE DU DESTIN', 'Nineteen years in the making', 'Dix-neuf ans de préparation', "The ring spins up. The man inside opens his eyes.", "L'anneau s'emballe. L'homme à l'intérieur ouvre les yeux.",
   [('core', .56, .42, .9, .9, HEART), ('ring', .5, .1, 1.2, .7, ('THE TOP OF THE RING', "LE HAUT DE L'ANNEAU")), ('core', .56, .42, .9, .9, HEART)], 'fire', None),
 'justice': ('justice', 3.7, 'JUSTICE', 'LA JUSTICE', 'Four arms, no mercy', 'Quatre bras, aucune pitié', "The rubble stands up.", "Les décombres se lèvent.",
   [('core', .47, .38, 1.2, .9, ('THE CHEST', 'LE TORSE')), ('head', .66, .11, .9, .7, HEAD), ('core', .47, .38, 1.2, .9, ('THE CHEST', 'LE TORSE'))], 'rock', None),
 'lovers': ('lovers_ex', 2.6, 'THE LOVERS', 'LES AMOUREUX', 'Till death', "Jusqu'à la mort", "The ceiling unfolds its legs.", "Le plafond déplie ses pattes.",
   [('head', .56, .28, 1.0, .7, HEAD), ('back', .3, .62, 1.2, .8, ("THE ABDOMEN", "L'ABDOMEN")), ('head', .56, .28, 1.0, .7, HEAD)], 'spit', 'taran_g3'),
 'empress': ('empress_ex', 3.4, 'THE EMPRESS', "L'IMPÉRATRICE", 'Terminus', 'Terminus', "She circles you once, blades low.", "Elle tourne une fois autour de vous, lames basses.",
   [('head', .67, .08, .8, .65, HEAD), ('core', .54, .27, .9, .7, ('THE CHEST', 'LE TORSE')), ('arm', .4, .42, 1.1, .6, ('THE TWIN CHAINSAW', 'LA DOUBLE TRONÇONNEUSE'))], 'axe', None),
 'temperance': ('temperance_ex', 4.6, 'TEMPERANCE', 'LA TEMPÉRANCE', 'He ate the avenue', "Il a mangé l'avenue", "The ground shakes before each step. Then after.", "Le sol tremble avant chaque pas. Puis après.",
   [('head', .54, .08, 1.0, .75, HEAD), ('belly', .54, .5, 1.5, 1.2, ('THE BELLY', 'LE VENTRE')), ('head', .54, .08, 1.0, .75, HEAD)], 'rock', None),
 'world': ('world', 3.6, 'THE WORLD', 'LE MONDE', 'The last arcana', 'Le dernier arcane', "Ice cracks. Wings open.", "La glace craque. Des ailes s'ouvrent.",
   [('core', .58, .44, .8, .8, HEART), ('head', .62, .12, .8, .7, HEAD), ('core', .58, .44, .8, .8, HEART)], 'fire', 'devilon_f4'),
 'jasper': ('jasper', 3.4, 'JASPER', 'JASPER', 'The neglected genius', 'Le génie négligé', "The furniture lifts off the floor.", "Les meubles décollent du sol.",
   [('head', .52, .06, .8, .6, ('THE BRAIN', 'LE CERVEAU')), ('hand', .84, .45, .8, .7, ('THE HANDS', 'LES MAINS')), ('head', .52, .06, .8, .6, ('THE BRAIN', 'LE CERVEAU'))], 'rock', None),
 'screamer': ('screamer', 3.4, 'THE SCREAMER', 'LA HURLEUSE', 'Patient zero nine', 'Patiente zéro neuf', "She breathes in.", "Elle prend son souffle.",
   [('head', .45, .1, .85, .7, ('THE MOUTH', 'LA BOUCHE')), ('core', .48, .4, .9, .8, ('THE CHEST', 'LE TORSE')), ('head', .45, .1, .85, .7, ('THE MOUTH', 'LA BOUCHE'))], 'spit', None),
 'nigel_sebastian': ('nigel_sebastian', 4.2, 'NIGEL & SEBASTIAN', 'NIGEL ET SEBASTIAN', 'Inseparable', 'Inséparables', "\"After you.\" \"No, after YOU.\"", "« Après toi. » « Non, après TOI. »",
   [('head', .57, .06, .85, .65, ('NIGEL', 'NIGEL')), ('twin', .54, .4, .9, .75, ('SEBASTIAN', 'SEBASTIAN')), ('head', .57, .06, .85, .65, ('NIGEL', 'NIGEL'))], 'fire', None),
 'lobber': ('lobber', 4.0, 'THE LOBBER', 'LE CRACHEUR', 'Pride of the swamp', 'La fierté du marais', "The swamp sits up.", "Le marais se redresse.",
   [('sac', .52, .24, 1.2, .8, ('THE GLOWING SAC', 'LA POCHE LUISANTE')), ('back', .24, .22, 1.0, .8, ('THE BLISTERS', 'LES PUSTULES')), ('sac', .52, .24, 1.2, .8, ('THE GLOWING SAC', 'LA POCHE LUISANTE'))], 'spit', None),
 'brutus': ('brutus', 3.8, 'BRUTUS', 'BRUTUS', 'The warden\'s favourite', 'Le préféré du directeur', "The cannon clicks into place where a hand should be.", "Le canon s'enclenche là où devrait se trouver une main.",
   [('tank', .32, .1, .9, .7, ('THE BACKPACK', 'LE RÉSERVOIR')), ('arm', .12, .42, .9, .8, ('THE CANNON', 'LE CANON')), ('head', .5, .07, .75, .65, ('THE HOOD', 'LA CAGOULE'))], 'barrel', None),
 'chariot': ('chariot', 3.5, 'THE CHARIOT', 'LE CHARIOT', 'Guest of honour', "Invité d'honneur", "The oldest suit of armour in the house takes one step.", "La plus vieille armure de la maison fait un pas.",
   [('core', .42, .38, .8, .75, HEART), ('head', .42, .12, .7, .6, HEAD), ('core', .42, .38, .8, .75, HEART)], 'axe', None),
 'high_priestess': ('high_priestess', 4.4, 'THE HIGH PRIESTESS', 'LA PAPESSE', 'She keeps the tides', 'Gardienne des marées', "The font overflows. It does not stop.", "Le bénitier déborde. Et ne s'arrête plus.",
   [('head', .54, .42, 1.0, 1.0, ('THE GREAT MOUTH', 'LA GRANDE GUEULE')), ('right', .8, .15, 1.0, .9, ('THE RIGHT TENTACLES', 'LES TENTACULES DE DROITE')), ('left', .15, .3, 1.0, .9, ('THE LEFT TENTACLES', 'LES TENTACULES DE GAUCHE'))], 'spit', None),
 'hangedman_sd': ('hangedman_scarlet_dawn', 4.0, 'THE HANGED MAN', 'LE PENDU', 'Lord of the rooftops', 'Seigneur des toits', "He folds his wings like a man buttoning a coat.", "Il replie ses ailes comme on boutonne un manteau.",
   [('core', .47, .58, .9, .8, ('THE CHEST', 'LE TORSE')), ('wing', .2, .32, 1.1, 1.0, ('THE LEFT WING', "L'AILE GAUCHE")), ('head', .5, .46, .8, .65, HEAD)], 'fire', 'devilon_f4'),
 'hermit': ('hermit', 2.9, 'THE HERMIT', "L'ERMITE", 'The last parishioner', 'La dernière paroissienne', "The altar cloth moves. It has eight legs.", "La nappe d'autel bouge. Elle a huit pattes.",
   [('head', .62, .48, 1.1, .75, HEAD), ('back', .3, .28, 1.4, .8, ("THE CARAPACE", "LA CARAPACE")), ('head', .62, .48, 1.1, .75, HEAD)], 'spit', 'taran_g3'),
 'moon': ('moon', 4.2, 'THE MOON', 'LA LUNE', 'Regeneration', 'Régénération', "It grows the arm back before the old one lands.", "Le bras repousse avant que l'ancien touche le sol.",
   [('eye', .68, .27, .9, .75, ('THE EYE', "L'OEIL")), ('core', .42, .37, 1.0, .85, HEART), ('hand', .87, .67, .9, .8, ('THE HAND', 'LA MAIN'))], 'fire', None),
 'uds03': ('uds03', 4.0, 'UDS THREE', 'UDS TROIS', 'Unstable', 'Instable', "It breaks its own chains to say hello.", "Il brise ses propres chaînes pour dire bonjour.",
   [('head', .84, .08, .8, .7, HEAD), ('arm', .22, .24, .8, .9, ('THE FLAYED ARM', 'LE BRAS ÉCORCHÉ')), ('core', .5, .25, .9, .8, ('THE CHEST', 'LE TORSE'))], 'rock', None),
 'nikelle': ('nikelle', 3.6, 'NIKELLE', 'NIKELLE', 'Queen of the line', 'Reine de la ligne', "The signals go out one by one.", "Les signaux s'éteignent l'un après l'autre.",
   [('core', .53, .42, .8, .8, ('THE CHEST', 'LE TORSE')), ('head', .72, .09, 1.0, .7, HEAD), ('wing', .24, .5, 1.2, 1.0, ('THE LEFT WING', "L'AILE GAUCHE"))], 'fire', 'bat_zombie'),
 'neclien': ('neclien', 3.8, 'NECLIEN', 'NECLIEN', 'Shift supervisor', "Chef d'équipe", "The fire stands up and looks at the clock.", "Le feu se lève et regarde l'heure.",
   [('core', .5, .3, .9, .8, HEART), ('head', .72, .15, .8, .7, HEAD), ('core', .5, .3, .9, .8, HEART)], 'fire', None),
 'uds06b': ('uds06b', 4.2, 'UDS SIX', 'UDS SIX', 'The garden itself', 'Le jardin lui-même', "A stalk bends down to look at you properly.", "Une tige se penche pour mieux vous regarder.",
   [('eye', .9, .27, .9, .8, ('THE EYE', "L'OEIL")), ('cap', .3, .3, 1.5, 1.1, ('THE CAP', 'LE CHAPEAU')), ('eye', .9, .27, .9, .8, ('THE EYE', "L'OEIL"))], 'spit', None),
 'black_magician': ('black_magician', 3.8, 'THE BLACK MAGICIAN', 'LE MAGICIEN NOIR', 'What Zed became', 'Ce que Zed est devenu', "Feathers fall like ash.", "Des plumes tombent comme de la cendre.",
   [('core', .53, .36, .85, .8, HEART), ('head', .61, .12, .8, .7, HEAD), ('core', .53, .36, .85, .8, HEART)], 'fire', 'devilon_f4'),
}
PROJECTILES = {'axe': 'thrown_axe', 'fire': 'magician_fireball', 'spit': 'organic_spit', 'claw': 'iron_claw', 'barrel': 'thrown_barrel', 'rock': 'saga_rock'}

# Every way the pair can call an attack, for either speaker: (English, French).
CALLS = {
 'left': [("On the left!", "À gauche !"), ("Left side, coming out of the walls!", "Côté gauche, ils sortent des murs !"), ("Your left! Now!", "Ta gauche ! Maintenant !")],
 'right': [("On the right!", "À droite !"), ("Right side, more of them!", "Côté droit, il y en a d'autres !"), ("Right! Turn right!", "À droite ! Tourne à droite !")],
 'rear': [("Behind us!", "Derrière nous !"), ("They got in behind!", "Ils sont passés derrière !"), ("Turn around! TURN AROUND!", "Retourne-toi ! RETOURNE-TOI !")],
 'dark': [("The lights! Shoot by the muzzle flash!", "Les lumières ! Tire à la lueur des coups !"), ("I can't see a thing. I can hear them.", "Je ne vois rien. Mais je les entends."), ("Power's gone. Stay close.", "Plus de courant. Reste près de moi.")],
 'last': [("Almost through. Don't slow down.", "On y est presque. Ne ralentis pas."), ("One more push!", "Encore un effort !"), ("That's the way out. They know it too.", "La sortie est là. Eux aussi le savent.")],
 'champ': [("Back up! Give it room!", "Recule ! Laisse-lui de la place !"), ("Oh. That one's not like the others.", "Oh. Celui-là n'est pas comme les autres."), ("Something big is moving the furniture.", "Quelque chose de gros déplace les meubles.")],
 'civ': [("There's someone alive! Watch your fire!", "Il y a quelqu'un de vivant ! Attention où tu tires !"), ("Hold on! We're coming!", "Tenez bon ! On arrive !")],
}
PLEAS = [("Over here! Please!", "Par ici ! Aidez-moi !"), ("Don't shoot! I'm not one of them!", "Ne tirez pas ! Je ne suis pas comme eux !"), ("They're right behind me!", "Ils sont juste derrière moi !"), ("Get it off me!", "Débarrassez-moi de ça !"), ("I thought nobody was left!", "Je croyais qu'il n'y avait plus personne !")]
MENACES = { # from, seconds, marks, warning, win, lose
 'container': ([0, 5.4, -18.5], 7.0, [[-1.7, 0, 1.5], [1.7, .4, 1.5], [0, -.6, 1.5], [.2, .8, 1.5]], ("Above! It's coming down!", "En haut ! Ça tombe !"), ("Scrap metal.", "De la ferraille."), ("That was close. Too close.", "C'était moins une. Vraiment.")),
 'chandelier': ([0, 5.6, -14], 6.5, [[-1.5, .1, .9], [1.5, .1, .9], [0, .3, 1.9], [0, 1.3, .9]], ("The chandelier! Break it up!", "Le lustre ! Casse-le !"), ("Mind the glass.", "Attention au verre."), ("Glass everywhere. Can you walk?", "Du verre partout. Tu peux marcher ?")),
 'boulder': ([0, 1.6, -18], 6.5, [[-.9, .3, 1.5], [.9, .4, 1.5], [0, -.7, 1.5], [0, 1.0, 1.3]], ("The ceiling's coming down! Break that rock!", "Le plafond s'effondre ! Casse ce rocher !"), ("Gravel. I can live with gravel.", "Du gravier. Je peux vivre avec du gravier."), ("I'm fine. Mostly.", "Ça va. En gros.")),
 'tram': ([0, .7, -18.4], 6.0, [[-.9, 1.7, 1.3], [.9, 1.7, 1.3], [0, .7, 1.4], [0, 2.4, 1.3]], ("It's not stopping! Hit the front!", "Il ne s'arrête pas ! Vise l'avant !"), ("End of the line.", "Terminus."), ("It took my hat. I don't wear a hat.", "Il a pris mon chapeau. Je n'ai pas de chapeau.")),
 'tentacle': ([0, 1.6, -17], 6.5, [[-1.1, 1.4, .8], [1.1, 1.4, .8], [0, 1.6, 1.0], [0, .3, 1.3]], ("What IS that? Shoot the growths!", "C'est QUOI, ça ? Vise les excroissances !"), ("It's pulling back!", "Ça recule !"), ("It nearly had us!", "Ça a failli nous avoir !")),
 'bell': ([0, 5.2, -15], 6.5, [[-1.0, -.6, 1.3], [1.0, -.6, 1.3], [0, .3, 1.2], [0, -1.0, 1.5]], ("The bell's come loose!", "La cloche s'est décrochée !"), ("Last call.", "Dernier appel."), ("My ears. My EARS.", "Mes oreilles. MES OREILLES.")),
 'car': ([0, .8, -18.4], 6.2, [[-.7, .1, 2.3], [.7, .1, 2.3], [0, .7, 1.6], [0, -.2, 2.3]], ("Burning car! It's rolling right at us!", "Une voiture en feu ! Elle nous fonce dessus !"), ("I never liked that model.", "Je n'ai jamais aimé ce modèle."), ("Pat out your sleeve. It's on fire.", "Tape sur ta manche. Elle brûle.")),
 'barrels': ([0, .7, -18], 6.2, [[-1.7, 0, .8], [.1, 0, .8], [1.8, 0, .8], [0, 1.1, .8]], ("Fuel drums! Shoot them before they get here!", "Des fûts d'essence ! Tire avant qu'ils arrivent !"), ("And that's how you warm a room.", "Voilà comment on chauffe une pièce."), ("Everything still attached? Good.", "Tout est encore en place ? Bien.")),
 'boat': ([0, .8, -18], 6.5, [[-.9, .9, 1.8], [.9, .9, 1.8], [0, 1.3, 1.9], [0, .1, 1.9]], ("Something's pushing that boat!", "Quelque chose pousse ce bateau !"), ("Abandon ship.", "Tout le monde à l'eau."), ("It rammed us! Keep moving!", "Il nous a percutés ! Avance !")),
 'blade': ([0, 3.0, -17], 6.2, [[-1.0, 0, .4], [1.0, 0, .4], [0, 1.0, .4], [0, -1.0, .4]], ("Saw blade! Jam it!", "Une lame ! Bloque-la !"), ("Jammed.", "Bloquée."), ("Duck faster next time.", "La prochaine fois, baisse-toi plus vite.")),
}
STYLES = {'street': 'garden', 'canal': 'garden', 'yard': 'garden', 'roof': 'roof', 'bridge': 'roof', 'arena': 'roof', 'vault': 'sewer', 'cavern': 'sewer', 'car': 'laboratory'}
SHELL_DOOR = {'stone': 'stone', 'ashlar': 'stone', 'rock': 'stone', 'brick': 'stone', 'flesh': 'stone', 'plate': 'iron', 'paint': 'iron', 'tile': 'iron', 'rust': 'iron', 'paint_white': 'iron', 'glasswall': 'iron', 'quay': 'iron'}
LANE = [-1.6, 1.6, .1, -2.3, 2.2, .9]
DELAY = {'walk': 4.4, 'charge': 3.7, 'throw_projectile': 3.7, 'heavy_weapon': 5.1, 'aquatic_weave': 3.7, 'flight_swarm': 3.5}
rd = lambda v: round(v, 2)


def text(target, key, pair):
    target[key], target[key + '_fr'] = pair


def actor(name, height, health, speed, behavior, more, low=False):
    art = SHEETS[name]
    # Hit boxes assume a 1.85 m body; the picture is scaled to match.
    entry = {'texture': ART % name, 'pixel_size': round(height / art['body'], 5), 'ground_row': art['ground_row'], 'shift': art['shift'], 'side': art['side'],
             'health': health, 'speed': speed, 'score': 60 + 20 * health, 'behavior': behavior, 'attack_period': 2.3 if behavior == 'heavy_weapon' else 1.7} | more
    if art['side'] and behavior != 'flight_swarm':
        if low:
            entry['zones'] = [zone('head', art['head'] * height, height * .72, .6, height * .5, 1.4), zone('torso', art['trunk'] * height, height * .4, min(1.6, (art['box'][1] - art['box'][0]) * height * .7), height * .7, 1)]
        else:
            entry['zones'] = [zone('head', art['head'] * height, height * .915, .44, height * .17, 2), zone('torso', art['trunk'] * height, height * .62, .66, height * .4, 1), zone('legs', art['trunk'] * height * .5, height * .24, .7, height * .44, .7)]
    return entry


def zone(name, x, y, width, tall, multiplier):
    return {'zone': name, 'position': [rd(x), rd(y), 0], 'size': [rd(width), rd(tall), .45], 'multiplier': multiplier}


def boss(key):
    sheet, height, name, name_fr, epithet, epithet_fr, intro, intro_fr, parts, missile, helper = BOSSES[key]
    art, order = SHEETS[sheet], [p[0] for p in parts]
    left, right = [v * height for v in art['box']]
    zones = {p[0]: zone(p[0], left + (right - left) * p[1], height * (1 - p[2]), p[3], p[4], 1.35) for p in parts}
    zones['torso'] = zone('torso', art['trunk'] * height, height * .5, min(2.4, (right - left) * .6), height * .8, 1)
    zones['torso']['size'][2] = .2
    entry = {'texture': ART % sheet, 'pixel_size': round(height / art['body'], 5), 'ground_row': art['ground_row'], 'shift': art['shift'], 'health': 46, 'scale': 1.0, 'score': 2000,
             'weak_zones': [[z] for z in order], 'zones': list(zones.values()), 'attacks': ['melee', 'projectile', 'melee'] if missile in ('axe', 'claw') else ['projectile', 'melee', 'projectile'],
             'sway': [.8, .8], 'stagger': 3.0, 'projectile': PROJECTILES[missile]}
    text(entry, 'name', (name, name_fr)); text(entry, 'epithet', (epithet, epithet_fr)); text(entry, 'intro', (intro, intro_fr))
    entry['weak_hints'] = ['WEAK POINT: ' + p[5][0] for p in parts]
    entry['weak_hints_fr'] = ['POINT FAIBLE : ' + p[5][1] for p in parts]
    return entry, helper


class Act:
    def __init__(self, campaign, number, spec):
        self.cid, self.number, self.spec, self.duo = campaign, number, spec, CAMPAIGNS[campaign]['duo']
        self.people = CAMPAIGNS[campaign]['people']
        self.dice = random.Random(f'{campaign}{number}')
        self.pool = spec['pool'].split()
        self.crates = self.asked = self.said = 0
        self.ids = ['s%s_%d%s' % (campaign[5:], number, k) for k in ('a', 'b1', 'b2', 'c', 'd1', 'd2', 'e', 'boss')]
        self.plans = [self.plan(p[2]) for p in spec['places']]

    @staticmethod
    def plan(line):
        shell, mood, *rest = line.split()
        plan = {'shell': shell, 'mood': mood}
        for item in rest:
            key, value = item.split('=')
            if key == 'fronts': plan[key] = [f.split(':') for f in value.split(',')]
            elif key in ('props', 'walls', 'beyond'): plan[key] = value.split(',')
            elif re.fullmatch(r'[\d.]+', value): plan[key] = float(value)
            else: plan[key] = value
        plan['inside'] = 'timber' if shell in ('street', 'canal') else 'iron' if shell in ('car', 'roof', 'bridge') else SHELL_DOOR.get(plan.get('wall'), 'timber')
        return plan

    def say(self, kind):
        self.said += 1
        en, fr = self.dice.choice(CALLS[kind])
        who = self.duo[self.said % 2]
        return f'{who}: {en}', f'{who} : {fr}'

    def units(self, names, x, z, yaw, dist, start, reach, target=False):
        a = math.radians(yaw); ahead = (math.sin(a), -math.cos(a)); right = (math.cos(a), math.sin(a)); out = []
        for i, name in enumerate(names):
            far = dist + [0, 1.2, 2.2][i % 3] * (1 if yaw == 0 else .5)
            lateral = LANE[i % 6] * (1 if yaw % 180 == 0 else .8)
            px = max(-reach, min(reach, x + ahead[0] * far + right[0] * lateral))
            pz = max(-17.6, min(12.4, z + ahead[1] * far + right[1] * lateral))
            behavior = ACTORS[name][3]
            spawn = {'delay': rd(start + i * .95), 'actor': name, 'position': [rd(px), [2.2, 2.6, 2.9][i % 3] if name in FLYERS else 0, rd(pz)], 'attack_delay': rd(DELAY[behavior] + (i % 3) * .35)}
            if target and i == 0: spawn['targets_civilian'] = True
            out.append(spawn)
        return out

    def pick(self, count, heavy=False):
        names = [self.dice.choice(self.pool) for _ in range(count)]
        if heavy: names[1] = self.spec['heavy']
        return names

    def crate(self, x, z):
        self.crates += 1
        return {'id': f'{self.ids[0][:-1]}crate{self.crates}', 'asset': 'bt_crate', 'position': [x, .5, z], 'health': 2, 'pickup': 'life', 'spawn_pickup_on_break': True, 'blocks_enemy_motion': False, 'persist_broken_visual': False}

    def civilian(self, x, z, dist):
        self.asked += 1
        person = {'actor_id': self.people[(self.number + self.asked) % 3], 'position': [x, 0, rd(z - dist)], 'deadline': 6.8}
        text(person, 'dialogue', self.dice.choice(PLEAS))
        return person

    def wave(self, z, names=(), call=None, x=0.0, yaw=0, dist=None, reach=4.6, high=1.7, target=False):
        dist = dist or (9.4 if yaw % 180 == 0 else 6.2)
        a = math.radians(yaw)
        wave = {'stand': [x, high, z], 'look': [rd(x + math.sin(a) * 10), 1.35, rd(z - math.cos(a) * 10)], 'spawns': self.units(names, x, z, yaw, dist, .2, reach, target)}
        if call: text(wave, 'dialogue', self.say(call) if isinstance(call, str) else call)
        return wave

    def place(self, index):
        name, name_fr, _, line, line_fr, event = self.spec['places'][index]
        plan, me, ids = self.plans[index], self.ids[index], self.ids
        shell = plan['shell']
        node = {'id': me, 'name': name.upper(), 'name_fr': name_fr.upper(), 'duration': 8.5, 'style': STYLES.get(shell, 'laboratory' if plan['mood'] in ('cold', 'green') else 'mansion'), 'place': plan}
        node['environment'] = {'style': node['style']}
        text(node, 'dialogue', (line, line_fr))
        if index == 7:
            hint = BOSSES[self.spec['boss']]
            text(node, 'objective', ('DEFEAT ' + hint[2], 'ABATTEZ ' + hint[3]))
            return node | {'duration': 60, 'rail': {'x': 0, 'y': 1.8, 'z': 7.4, 'sweep': 0}, 'spawns': [], 'type': 'boss', 'boss': f'{self.cid}_{self.spec["boss"]}', 'timing_mode': 'dynamic_until_defeated', 'post_defeat_hold_seconds': 1.2, 'next': 'chapter_complete', 'entrance': {'at': [0, 0, 15.2], 'yaw': 0}}
        after = {0: ids[1:3], 1: ids[3:4], 2: ids[3:4], 3: ids[4:6], 4: ids[6:7], 5: ids[6:7], 6: ids[7:]}[index]
        plan['doors'] = [[next_id, 0 if len(after) == 1 else [-3.4, 3.4][k], self.plans[ids.index(next_id)]['inside']] for k, next_id in enumerate(after)]
        side = 1 if (index + self.number) % 2 else -1
        reach = min(4.9, plan.get('half', 6.6) - 1.5)
        node['rail'] = {'x': .3 * side, 'y': 1.7, 'z': 1.2, 'origin': [-.9 * side, 2.4 if shell != 'car' else 2.0, 11.4], 'points': [
            {'at': 0, 'position': [-.9 * side, 2.4 if shell != 'car' else 2.0, 11.4], 'look': [4 * side, 3.4 if shell != 'car' else 2.0, -14]}, {'at': .5, 'position': [1.2 * side, 2.0, 6.4], 'look': [-1.4 * side, 2.6 if shell != 'car' else 2.0, -14]}, {'at': 1, 'position': [.3 * side, 1.7, 1.2], 'look': [0, 1.35, -9]}]}
        choice = len(after) == 2
        # Every route through an act meets at least one survivor.
        rescue = event == 'civ' or index == 6
        node['spawns'] = self.units(self.pick(3), 0, 1.2, 0, 11.2, .4, reach, rescue and choice)
        text(node, 'objective', (name.upper(), name_fr.upper()))
        waves = []
        if choice and rescue:
            node['civilian'] = self.civilian(1.5, 1.2, 11.4)
            text(node, 'objective', ('SAVE THE SURVIVOR', 'SAUVEZ LA PERSONNE'))
        if event == 'lev':
            text(node, 'objective', ('SHOOT A LEVER TO CHOOSE THE WAY', 'TIREZ SUR UN LEVIER POUR CHOISIR'))
            plan['levers'] = True
            targets = [n + '_way' for n in after]
            node['route_condition'] = {'kind': 'target_choice', 'success_target': targets[0], 'failure_target': targets[1], 'requires_resolution': True}
            node['breakables'] = [{'asset': 'c03_elevator_route_switch', 'position': [x, 1.5, -10.5], 'health': 1, 'pickup': '', 'id': t + '_target', 'route_target': t, 'score': 0, 'scale': .4, 'pixel_size': .0022} for t, x in zip(targets, (-2.4, 2.4))]
        if event == 'sw':
            text(node, 'objective', ('SHOOT THE SWITCH IN TIME', "TIREZ SUR L'INTERRUPTEUR À TEMPS"))
            plan['switch'] = True
            node['breakable'] = {'asset': 'c03_elevator_route_switch', 'position': [2.4, 1.5, -10.5], 'health': 3, 'pickup': 'medal'}
        turn = 48 if shell in ('car', 'bridge', 'roof') else 54
        facing = 'right' if side > 0 else 'left'
        waves.append(self.wave(-1.5, self.pick(3), facing, x=-1.1 * side, yaw=turn * side, reach=reach))
        if event.startswith('men:'):
            kind = event[4:]
            start, seconds, marks, warning, win, lose = MENACES[kind]
            if shell == 'car': start = [0, min(start[1], 1.2), start[2]]
            who = self.duo[index % 2]; other = self.duo[1 - index % 2]
            wave = self.wave(-1.0, (), (f'{who}: {warning[0]}', f'{who} : {warning[1]}'))
            wave['look'][1] = rd(max(1.35, start[1] * .62))
            wave['menace'] = {'kind': kind, 'from': start, 'seconds': seconds, 'marks': marks}
            text(wave['menace'], 'win', (f'{other}: {win[0]}', f'{other} : {win[1]}')); text(wave['menace'], 'lose', (f'{other}: {lose[0]}', f'{other} : {lose[1]}'))
            text(wave, 'objective', ('SHOOT THE MARKS', 'TIREZ SUR LES CIBLES'))
            waves.append(wave)
        if index in (1, 2, 4, 5, 6) and (index + self.number) % 3 != 0:
            waves.append(self.wave(-2.0, self.pick(3), 'rear', yaw=180, reach=reach))
        else:
            waves.append(self.wave(-2.2, self.pick(3), 'left' if facing == 'right' else 'right', x=1.1 * side, yaw=-turn * side, reach=reach))
        waves.append(self.wave(-2.8, self.pick(3 + index % 2), x=-.4 * side, reach=reach))
        if event == 'dark':
            waves.append(self.wave(-3.2, self.pick(4), 'dark', x=.3 * side, reach=reach)); waves[-1]['dark'] = True
        if rescue and not choice:
            wave = self.wave(-2.8, self.pick(3), 'civ', reach=reach, target=True)
            wave['civilian'] = self.civilian(1.5, -2.8, 8.6)
            text(wave, 'objective', ('SAVE THE SURVIVOR', 'SAUVEZ LA PERSONNE'))
            waves.append(wave)
        waves.append(self.wave(-4.4, self.pick(4, heavy=index != 0), 'last' if index in (1, 4, 6) else None, x=.4 * side, reach=reach))
        if index in (1, 2, 4, 5, 6):
            waves[-1]['breakables'] = [self.crate(-2.8 * side, -12.4)]
        if index == 6:
            wave = self.wave(4.5, (), 'champ')
            wave['seconds'] = 4.2
            wave['spawns'] = [{'delay': .2, 'actor': f'champion_{self.number}', 'position': [0, 0, -8.6], 'attack_delay': 5.0}]
            title = self.spec['champ'][1:]
            text(wave, 'objective', ('STOP ' + title[0], 'ARRÊTEZ ' + title[1]))
            waves.append(wave)
        node['waves'] = waves
        if choice:
            node['next_success'], node['next_failure'] = after
            node['transition'] = {}
            for key, next_id, words in zip(('success', 'failure'), after, (('The way is open.', 'La voie est ouverte.'), ('Then we take the other way.', 'Alors on prend l\'autre chemin.'))):
                target = self.spec['places'][ids.index(next_id)]
                node['transition'][key] = {'title': target[0].upper(), 'title_fr': target[1].upper(), 'text': words[0], 'text_fr': words[1]}
        else:
            node['next'] = after[0]
        return node


def build(cid, spec):
    used, bosses, chapters = {}, {}, []
    for number, act_spec in enumerate(spec['acts'], 1):
        act = Act(cid, number, act_spec)
        nodes = [act.place(i) for i in range(8)]
        for name in act.pool + [act_spec['heavy']]:
            used[name] = actor(name, *ACTORS[name], low=ACTORS[name][4].get('hitbox_profile') == 'low_creature')
        sheet, title, title_fr = act_spec['champ']
        low = SHEETS[sheet]['box'][1] - SHEETS[sheet]['box'][0] > 1.25
        champion = actor(sheet, 2.3 if low else 3.0, 24, .8, 'heavy_weapon', {'melee_range': 4.4, 'score': 800, 'attack_period': 2.6}, low)
        champion.pop('hitbox_profile', None)
        if 'zones' not in champion:
            h = 3.0
            champion['zones'] = [zone('head', 0, h * .9, .8, h * .2, 1.8), zone('torso', 0, h * .5, 1.4, h * .62, 1)]
        text(champion, 'champion', (title, title_fr)); text(champion, 'weak_hint', ('WEAK POINT: HEAD', 'POINT FAIBLE : LA TÊTE'))
        used[f'champion_{number}'] = champion
        data, helper = boss(act_spec['boss'])
        data['health'] += number * 2
        helper = helper or act.pool[0]
        def two(name, delay):
            if name == 'zeal' or name not in ACTORS: name = 'mutant_bat'
            used.setdefault(name, actor(name, *ACTORS[name], low=ACTORS[name][4].get('hitbox_profile') == 'low_creature'))
            up = 2.2 if name in FLYERS else 0
            return [{'delay': 0, 'actor': name, 'position': [x, up, -11.5], 'attack_delay': delay + (x > 0) * .6} for x in (-2.6, 2.6)]
        data['reinforcements'] = [two(helper, 3.6), two(act.pool[1], 3.8)]
        bosses[f'{cid}_{act_spec["boss"]}'] = data
        chapter = {'id': f'{cid}_{number:02d}', 'style': 'roof', 'start': nodes[0]['id'], 'boss': f'{cid}_{act_spec["boss"]}', 'rescues_expected': 1 + sum(p[5] == 'civ' for p in act_spec['places'])}
        text(chapter, 'title', act_spec['title']); text(chapter, 'intro', act_spec['intro'])
        chapters.append(chapter | {'nodes': nodes})
    for name in spec['people']:
        art = SHEETS[name]
        used[name] = {'texture': ART % name, 'pixel_size': round(CIVILIANS[name] / art['body'], 5), 'ground_row': art['ground_row'], 'shift': art['shift'], 'side': art['side'], 'health': 1, 'speed': 0, 'score': 0, 'behavior': 'walk'}
    for name, profile in used.items():
        profile.setdefault('scale', 1.0)
    out = {'schema_version': 1, 'id': cid}
    text(out, 'title', spec['title'])
    text(out, 'credits', ('A fan homage with its own story, dialogue and places. Characters and creatures from the series belong to SEGA.', 'Un hommage de fans, avec sa propre histoire, ses dialogues et ses lieux. Les personnages et créatures de la série appartiennent à SEGA.'))
    out['provenance'] = 'Unofficial fan homage. Layouts, dialogue and plot written for this project; creature art from the fan-made library of this repository.'
    out['sequence_policy'] = MODEL['sequence_policy']
    out['projectiles'] = {'saga_rock': {'path': 'res://assets/saga_campaigns/rock.webp'}}
    out['endings'] = []
    for key, ratio, (title, title_fr, body, body_fr) in zip(('best', 'good', 'bad'), (1, .5, 0), spec['endings']):
        ending = {'id': f'{cid}_{key}', 'minimum_rescue_ratio': ratio}
        text(ending, 'title', (title, title_fr)); text(ending, 'body', (body, body_fr))
        out['endings'].append(ending)
    out['actors'], out['bosses'], out['chapters'] = used, bosses, chapters
    line = json.dumps(out, ensure_ascii=False, indent=1)
    line = re.sub(r'\[\s+(-?[\d.]+),\s+(-?[\d.]+),\s+(-?[\d.]+)\s+\]', r'[\1, \2, \3]', line)
    open(f'{ROOT}/data/runtime/{cid}_timeline.json', 'w').write(line + '\n')
    print(cid, 'places', sum(len(c['nodes']) for c in chapters), 'waves', sum(len(n.get('waves', [])) + 1 for c in chapters for n in c['nodes']))


if __name__ == '__main__':
    for key, value in CAMPAIGNS.items():
        build(key, value)
