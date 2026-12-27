# Jeux VR : une application pour tous les petits jeux

`Jeux_VR_Quest.apk` affiche le menu (`menu/index.html`) et ouvre le jeu choisi dans le navigateur du casque, seul capable d'afficher la réalité virtuelle d'une page web. Avec internet elle ouvre la page en ligne du dépôt `news` (records, réseau, dernière version) ; sans internet, la copie contenue dans l'application (serveur local, port 8600).

- `java/` : l'application. `raccourci/` : l'icône d'un jeu, mini-application qui appelle la première.
- « Ajouter l'icône » installe une mini-application `fr.jonathan.jeux.<jeu>`. Même nom de paquet et même clé que les anciens APK séparés : elle les remplace.
- Menu pendant la partie (B ou Y maintenu une seconde) : `quitter-vr.js` dans le dépôt `news`, à charger juste après `<head>` dans chaque jeu VR : `<script src="quitter-vr.js"></script>`.

Une modification d'un jeu dans `news` se voit sans refaire l'APK. Il faut le refaire pour ajouter un jeu ou mettre à jour les copies sans internet.

1. Outils : `apt install aapt dalvik-exchange zipalign apksigner libandroid-23-java`, un JDK, Node, Python 3. Copier `package.json` dans un dossier `outils` et y lancer `npm install`.
2. Nouveau jeu : ajouter sa capture 480x270 dans `jeux/images/`.
3. `python3 preparer.py ../news outils contenu` (le dossier `contenu` ne doit pas exister)
4. `node icones.mjs /chemin/complet/outils /chemin/complet/icones`
5. `./construire.sh contenu icones ../.. cle.jks motdepasse.txt VERSION` (augmenter VERSION à chaque fois)

La clé de signature n'est pas dans ce dépôt ; il faut la même pour qu'une mise à jour s'installe.

Icônes : Font Awesome Free (CC BY 4.0).
