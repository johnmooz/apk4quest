# Version web : web.py COPIE_ALLEGEE SORTIE (COPIE_ALLEGEE vient de preparer.py)
import sys,os,shutil
A=os.path.join(os.path.dirname(os.path.abspath(__file__)),'..','app');Q,D=sys.argv[1:3]
shutil.rmtree(D,ignore_errors=True);shutil.copytree(Q,D);shutil.copytree(A+'/src',D+'/src',dirs_exist_ok=True)
shutil.copytree(A+'/assets/uhd',D+'/assets/uhd');shutil.copy(A+'/index.html',D)
os.path.exists(D+'/src/package.json') and os.remove(D+'/src/package.json')
p=D+'/index.html';s=open(p).read()
s=s.replace('<html lang="fr">','<html lang="fr" data-web>',1).replace('<body>','<body><div id="tourne">Tourne ton appareil à l’horizontale pour jouer.</div>',1)
s=s.replace('</head>','<meta name="description" content="Resource War, jeu de stratégie en temps réel, à jouer dans le navigateur."><link rel="icon" href="icone.png"></head>',1)
open(p,'w').write(s);shutil.copy(os.path.join(os.path.dirname(os.path.abspath(__file__)),'icone.png'),D)
