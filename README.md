# JJK Open World RPG — nouvelle base

Projet fan en cours de conception, développé avec Godot 4. Utiliser uniquement des ressources originales ou autorisées.

## Première base technique
- Prototype 3D à la troisième personne.
- Écran de création : nom, genre, grade initial et couleur provisoire de tenue.
- Le profil choisi est transmis au personnage au lancement de la partie.
- Personnage provisoire représenté par une capsule (le modèle 3D final reste à créer).
- Déplacement, course, saut et esquive.
- Caméra derrière le personnage, contrôle à la souris ou par glissement tactile.
- Commandes tactiles à l'écran.
- Petite zone urbaine de test construite avec des formes provisoires.

## Ouvrir le projet
1. Installer Godot 4.
2. Télécharger le ZIP de la branche `restart-from-zero` ou cloner cette branche.
3. Dans Godot, choisir **Importer**, puis sélectionner ce dossier.
4. Ouvrir `project.godot` et lancer le projet avec F6/F5.

## Commandes
- ZQSD ou WASD : déplacement.
- Souris : orienter la caméra (cliquer dans la fenêtre pour capturer la souris).
- Espace : sauter.
- Maj : courir.
- E : esquiver.\n- F : attaque de base.
- 1 : Bleu (délai de recharge 5 s).
- 2 : Rouge (délai de recharge 8 s).
- 3 : Violet (délai de recharge 18 s).
- Les techniques touchent les objets du groupe `combat_targets` qui utilisent `combat_target.gd`.
- Sur Android : utiliser les boutons tactiles affichés pour se déplacer, sauter, esquiver, courir, attaquer et lancer Bleu, Rouge ou Violet; glisser dans la partie supérieure droite pour orienter la caméra.

## État
Cette version est une fondation de prototype. Le modèle 3D personnalisable, les animations, les combats, les missions, la sauvegarde, le monde persistant et le multijoueur restent à développer et à tester. Aucun APK n'a encore été généré. Le projet n'a pas encore été exécuté dans l'éditeur Godot.
