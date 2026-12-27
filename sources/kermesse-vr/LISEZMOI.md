# Kermesse VR — sources

Jeu fait avec Godot 4.7.2 (GDScript). Ouvre ce dossier dans Godot pour le modifier.

- `src/app.gd` : casque, mains, menus, salon en ligne
- `src/cat.gd` : liste des jeux et de leurs options
- `src/decor.gd` : les 12 lieux
- `src/jeux/` : un fichier par mini-jeu
- `outils/tex.py` et `outils/son.py` : fabriquent les textures, les musiques et les bruitages
- `outils/apk.sh` : fabrique l'APK (export Godot, chargeur OpenXR de Khronos, manifeste VR, signature)

Le multijoueur passe par des serveurs de messages MQTT publics et gratuits. Le premier chiffre du code indique le serveur.

Polices Fredoka et Lilita One : licence SIL Open Font.
