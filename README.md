# JJK Open World RPG — nouvelle base

Projet fan en cours de conception, développé avec Godot 4. Utiliser uniquement des ressources originales ou autorisées.

## Première base technique
- Prototype 3D à la troisième personne.
- Écran de création : nom, genre, grade initial et couleur provisoire de tenue.
- Personnage provisoire représenté par une capsule (le modèle 3D final reste à créer).
- Déplacement, course, saut et esquive.
- Caméra derrière le personnage, contrôle à la souris ou par glissement tactile.
- Commandes tactiles à l'écran.
- Petite zone urbaine de test construite avec des formes provisoires.
- Attaque de base et techniques provisoires Bleu, Rouge et Violet contre une cible d'entraînement.

## Réglages pour téléphones modestes
- Rendu Godot Mobile en mode Compatibility (OpenGL).
- Résolution de base 960 × 540 avec mise à l'échelle de l'interface.
- Anti-crénelage 3D désactivé.
- Ombres dynamiques désactivées dans la scène de test.
- Physique réglée à 30 mises à jour par seconde pour réduire la charge.
- Boutons tactiles compacts et repositionnés selon la taille de l'écran.

Ces réglages visent les appareils Android d'entrée de gamme, notamment l'itel A18s, mais les performances réelles doivent être mesurées sur l'appareil. Ils ne garantissent pas encore un fonctionnement fluide.

## Ouvrir le projet
1. Installer Godot 4.
2. Télécharger le ZIP de la branche `restart-from-zero` ou cloner cette branche.
3. Dans Godot, choisir **Importer**, puis sélectionner ce dossier.
4. Ouvrir `project.godot` et lancer le projet avec F6/F5.

## Commandes
- ZQSD ou WASD : déplacement.
- Souris : orienter la caméra (cliquer dans la fenêtre pour capturer la souris).
- Sur Android : glisser dans la partie supérieure droite pour orienter la caméra.
- Espace : sauter.
- Maj : courir.
- E : esquiver.
- F : attaque de base.
- 1 : Bleu (recharge 5 s).
- 2 : Rouge (recharge 8 s).
- 3 : Violet (recharge 18 s).
- Sur Android, utiliser les boutons tactiles affichés pour ces actions.

## État et limites
Cette version reste une fondation de prototype. Le modèle 3D personnalisable, les animations, les effets visuels définitifs, les missions, la sauvegarde, le monde persistant et le multijoueur restent à développer et à tester. Aucun APK n'a encore été généré. Le projet n'a pas encore été exécuté dans l'éditeur Godot ni testé sur un itel A18s.


## Réglage de qualité graphique
Après la création du personnage, le bouton **PARAMÈTRES** ouvre trois profils :
- **Basse** : ombres désactivées et éclairage réduit. Profil initial conseillé pour les téléphones modestes.
- **Moyenne** : ombres désactivées et éclairage standard.
- **Haute** : ombres activées et éclairage renforcé.

Le choix est appliqué immédiatement à la lumière directionnelle de la scène. Il n'est pas encore enregistré entre les sessions. Les profils sont intégrés au code, mais doivent être validés dans Godot puis sur un vrai téléphone. L'itel A18s n'a pas encore été testé.


## Progression (première implémentation)
- Le personnage commence au niveau 1 et le niveau maximum est fixé à 100.
- Vaincre la cible d'entraînement rapporte 50 points d'expérience.
- Le seuil du niveau suivant augmente selon le niveau actuel (niveau × 100 EXP).
- Chaque niveau gagné donne 1 point de compétence.
- La progression augmente légèrement les dégâts de base et les vitesses de déplacement.
- Le niveau, l'expérience et les points disponibles sont affichés dans l'interface.
- La sauvegarde persistante et la dépense manuelle des points de compétence restent à développer.


## Boss final — première version
- Un boss final nommé provisoirement **Roi des Ombres** apparaît dans la zone de test.
- Il possède 1 500 points de vie et poursuit le joueur.
- À courte portée, il effectue une attaque qui retire 18 points de vie toutes les 2 secondes.
- Le joueur possède 200 points de vie et revient à son point de départ après 3 secondes s'il est vaincu.
- Les attaques et techniques existantes peuvent toucher le boss.
- Le vaincre rapporte 1 000 EXP et affiche un message de victoire.
- Cette première IA est volontairement simple ; les animations, les phases de combat et les effets spéciaux du boss restent à créer.


## Incarner le Boss final
- Le personnage jouable est fixé à Satoru Gojo pour cette version.
- Le profil identifie Gojo comme `final_boss` ; son choix reste verrouillé pendant la partie.
- Gojo possède 1 500 PV et un titre visible « BOSS FINAL — SATORU GOJO ».
- Les dégâts des techniques Bleu, Rouge et Violet sont renforcés dans ce prototype.
- Le boss séparé « Roi des Ombres » n’est plus créé au démarrage : le joueur incarne lui-même le Boss final.
