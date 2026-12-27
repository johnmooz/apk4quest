# Icône et bannière tirées de l'icône du jeu
import sys;from PIL import Image
i=Image.open(sys.argv[1]).convert('RGBA').resize((192,192),Image.LANCZOS);i.save(sys.argv[2])
