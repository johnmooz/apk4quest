#!/bin/bash
set -e
W=/tmp/win;rm -rf /tmp/win;mkdir -p /tmp/win/Kermesse;cd /home/claude/kermesse
godot --headless --export-release Windows /tmp/win/Kermesse/Kermesse.exe >/tmp/win/exp.log 2>&1
printf 'KERMESSE, version Windows\r\n\r\n1. Extrais tout le dossier (clic droit sur le zip, puis Extraire tout).\r\n2. Ouvre Kermesse.exe.\r\n3. Si Windows affiche un avertissement bleu : Informations complementaires, puis Executer quand meme.\r\n\r\nSouris et clavier, ou manette. F11 : plein ecran. Echap : pause.\r\nSi l image est lente : Reglages, Image, Fluide.\r\n' > /tmp/win/Kermesse/LISEZMOI.txt
cd /tmp/win;7z a -tzip -mx=9 -mm=Deflate -mfb=258 -mpass=8 Kermesse_Windows.zip Kermesse >/dev/null;ls -la /tmp/win
