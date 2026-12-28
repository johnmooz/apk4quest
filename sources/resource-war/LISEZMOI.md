# Resource War pour casque Quest

L'application contient le jeu et l'affiche dans une fenêtre du casque (WebView). Un petit serveur interne, limité à l'appareil, donne les fichiers à la page, ouverte avec `?casque` (commandes à la manette).

1. `python3 preparer.py SORTIE` : copie allégée du jeu (terrain en AVIF, musiques plus légères, sans les images très haute définition). Le dossier `app/` du jeu doit être à côté de ce dossier.
2. `./construire.sh SORTIE CLE.jks MOT_DE_PASSE.txt ResourceWar_Quest.apk VERSION CODE` : `CODE` augmente de 1 à chaque version (la 1.9.0 a le code 1).

La clé de signature n'est pas dans ce dépôt. Sans la même clé, il faut désinstaller l'ancienne version avant d'installer la nouvelle.

`python3 web.py COPIE_ALLÉGÉE SORTIE DÉPÔT_RESOURCEWAR` fabrique la version navigateur, installable et hors connexion (dossier `jeu/` du dépôt resourceWar). Il refait la liste des fichiers de `sw.js` : ne jamais modifier `jeu/` à la main.
