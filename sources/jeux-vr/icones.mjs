// Fabrique l'icône de chaque application à partir de l'icône du portail. Usage : node icones.mjs DOSSIER_OUTILS SORTIE
import fs from 'fs';import {createRequire} from 'module';const [,,outils,sortie]=process.argv;const sharp=createRequire(outils+'/')('sharp');
const C={amber:'#d97706',blue:'#2563eb',cyan:'#0891b2',emerald:'#059669',fuchsia:'#c026d3',green:'#16a34a',indigo:'#4f46e5',lime:'#65a30d',orange:'#ea580c',pink:'#db2777',purple:'#9333ea',red:'#dc2626',rose:'#e11d48',sky:'#0284c7',slate:'#475569',teal:'#0d9488',violet:'#7c3aed',yellow:'#ca8a04'};
fs.mkdirSync(sortie,{recursive:true});
for(const j of JSON.parse(fs.readFileSync(new URL('jeux.json',import.meta.url)))){
 let f=`${outils}/node_modules/@fortawesome/fontawesome-free/svgs/${j.icone[0]}/${j.icone[1]}.svg`;if(!fs.existsSync(f)){ // ancien nom : même caractère que l'icône actuelle
  f=null;const css=fs.readFileSync(`${outils}/node_modules/@fortawesome/fontawesome-free/css/all.css`,'utf8'),R=[...css.matchAll(/\.fa-([a-z0-9-]+)(?:::?before)?\s*\{\s*(?:--fa|content):\s*("[^"]+")/g)].map(m=>[m[1],m[2]]),c=R.find(r=>r[0]==j.icone[1])?.[1];
  for(const[n,x]of R)if(c&&x==c){const g=`${outils}/node_modules/@fortawesome/fontawesome-free/svgs/${j.icone[0]}/${n}.svg`;if(fs.existsSync(g)){f=g;break}}
  if(!f||!fs.existsSync(f)){console.log('icône absente',j.page,j.icone);f=`${outils}/node_modules/@fortawesome/fontawesome-free/svgs/solid/vr-cardboard.svg`}}
 const s=fs.readFileSync(f,'utf8'),[,,w,h]=s.match(/viewBox="([^"]+)"/)[1].split(' ').map(Number),e=104/Math.max(w,h),d=[...s.matchAll(/<path[^>]* d="([^"]+)"/g)].map(m=>m[1]).join(' ');
 const c=C[j.couleur.split('-')[0]]||'#7c3aed';
 await sharp(Buffer.from(`<svg xmlns="http://www.w3.org/2000/svg" width="192" height="192"><rect width="192" height="192" rx="42" fill="${c}"/><path transform="translate(${96-w*e/2} ${96-h*e/2}) scale(${e})" fill="#fff" d="${d}"/></svg>`)).png().toFile(`${sortie}/${j.paquet.split('.').pop()}.png`);
}
