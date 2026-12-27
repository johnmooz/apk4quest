# Un APK Quest par jeu VR du portail

Chaque application contient une copie du jeu et ouvre celui-ci dans le navigateur du casque, seul capable d'afficher la réalité virtuelle d'une page web. Avec internet elle ouvre la page en ligne du dépôt `news` (records, multijoueur, dernière version) ; sans internet, sa propre copie.

Une modification d'un jeu dans `news` se voit donc sans refaire l'APK. Il faut le refaire seulement pour mettre à jour la copie sans internet ou pour ajouter un jeu.

1. Outils : `apt install aapt dalvik-exchange zipalign apksigner libandroid-23-java`, un JDK, Node, Python 3. Copier `package.json` dans un dossier `outils` et y lancer `npm install`.
2. `python3 preparer.py ../news outils copies` : lit le portail, garde les jeux VR, prépare les copies.
3. `node icones.mjs /chemin/complet/outils icones`
4. `./construire.sh copies icones ../../jeux cle.jks motdepasse.txt` (ajouter des noms de pages pour n'en refaire que quelques-uns)
5. `python3 page.py` : met à jour la liste de la page.

`jeux.json` garde le nom de paquet, le port et la version de chaque jeu : augmenter `version` avant de refaire un APK. La clé de signature n'est pas dans ce dépôt ; il faut la même pour qu'une mise à jour s'installe par-dessus l'ancienne application.

Icônes : Font Awesome Free (CC BY 4.0).

Menu « Quitter » en VR (B ou Y maintenu une seconde) : `quitter-vr.js` dans le dépôt `news`, chargé juste après `<head>` par chaque jeu VR. Pour un nouveau jeu, ajouter `<script src="quitter-vr.js"></script>` au même endroit.
