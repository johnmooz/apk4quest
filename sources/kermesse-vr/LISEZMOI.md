# Kermesse VR — sources (version 2.1, 45 mini-jeux)

Jeu fait avec Godot 4.7.2 (GDScript). Ouvre ce dossier dans Godot pour le modifier.

- `src/app.gd` : casque, mains, menus, salon en ligne
- `src/plat.gd` : jeu sur écran plat (souris, clavier, manette, doigt) pour Windows et Android
- `src/cat.gd` : liste des jeux et de leurs options
- `src/decor.gd` : les 12 lieux
- `src/halo.gdshader`, `rai`, `poussiere`, `teinte`, `ombre` : bloom, rayons de lumière et étalonnage sans passe plein écran (elle sort une image noire en stéréo)
- `tests/sonde.gd` : fabrique les images de reflets du bar et de la salle néon
- `src/jeux/` : un fichier par mini-jeu
- `src/mod.gd` et `mod/` : objets photoscannés et personnages
- `outils/son.py` : fabrique les musiques et les bruitages
- `outils/graphismes/` : prépare les ciels, matières, feuillages, objets, personnages et menus
- `outils/apk_tel.sh` : APK pour téléphone et tablette
- `outils/win.sh` : version Windows
- `outils/apk.sh` : fabrique l'APK (export Godot, chargeur OpenXR de Khronos, manifeste VR, signature)

Le multijoueur passe par des serveurs de messages MQTT publics et gratuits. Le premier chiffre du code indique le serveur.

Polices Fredoka et Lilita One : licence SIL Open Font.

Après la première ouverture dans Godot, lance `outils/graphismes/imports.py` (chemin à adapter) pour importer les ciels et les menus en WebP.

Ciels, matières et objets photographiés : Poly Haven et ambientCG, licence CC0.
