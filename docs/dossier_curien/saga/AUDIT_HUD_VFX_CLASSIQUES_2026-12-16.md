# Audit HUD, VFX et arènes classiques — 16 décembre 2026

Lecture statique de presentation.gd, saga_hud.gd, saga.gd et arbre Git d02a489.

## Arènes classiques
- Cour : court_back/mid/front.png présents dans assets/dossier_curien ; chargement classique dédié.
- Antichambre : mansion-hall.png, props mansion_double_door et mansion_sconce ; pas de triplet dédié dans ce chemin de rendu.
- Laboratoire : curien-laboratory.png, props lab_specimen_tank et lab_pipe_cluster ; pas de triplet dédié dans ce chemin de rendu.
- 30 autres arènes : 90 plans présents (audit précédent). Total 31 arènes avec triplet dédié, 2 avec fond et props.

## HUD
HUD commun : noms, J1/J2/IA, PV, munitions texte, technique, combo, garde, temps, manches, nom arène, commandes, entraînement, Boss Rush et règles d'archives. Huit règles de dossier spécifiques déclarées. HUD HOTD2 : icône de munition dédiée, uniquement James/Gary, capacité 6, dossier hotd2 sans édition. Pas de changement de gameplay. Autres HUD spécifiques à inventorier ; ne pas déduire leur absence globale de ce seul fichier.

## VFX
Impacts et garde dessinés procéduralement ; finitions utilisent notamment arcs, lignes, cercles, polygones. Vérifier sprites dédiés, synchronisation et fidélité par technique. Aucun rendu ni test exécuté.
