# Déplie les blocs écrits sur une seule ligne que GDScript n'accepte pas
import sys,re,glob
KW=('if ','for ','while ','elif ','else','match ')
def split(s):
    """découpe au niveau 0 : renvoie liste de (texte, sep) avec sep ':' ou ';' ou ''"""
    out=[];d=0;q=None;b='';i=0;hdr=bool(re.match(r'(static func|func|if|for|while|elif|else|match)\b',s)) ;case=not hdr
    while i<len(s):
        c=s[i]
        if q:
            b+=c
            if c=='\\':b+=s[i+1];i+=1
            elif c==q:q=None
        elif c in'"\'':q=c;b+=c
        elif c=='#':b='' if not b.strip() else b;break
        elif c in'([{':d+=1;b+=c
        elif c in')]}':d-=1;b+=c
        elif c==';' and d==0:out.append((b.strip(),';'));b='';hdr=None
        elif c==':' and d==0 and s[i+1:i+2]!='=':
            t=b.strip()
            iskw=re.match(r'(static func|func|if|for|while|elif|else|match)\b',t)
            if iskw:
                if t.startswith('for ') and not re.search(r'\bin\b',t):b+=c   # annotation de type
                else:out.append((t,':'));b=''
            elif not out and re.match(r'^("[^"]*"|\d+|_)(, *("[^"]*"|\d+))*$',t):out.append((t,':'));b=''
            else:b+=c
        else:b+=c
        i+=1
    if b.strip():out.append((b.strip(),''))
    return out
def go(line,force=False):
    m=re.match(r'^(\t*)(.*)$',line);ind=len(m[1]);s=m[2]
    if not s or s[0]=='#' or s.rstrip().endswith(('(','[','{',',')):return[line]
    if s.count('(')!=s.count(')') or s.count('[')!=s.count(']'):return[line]
    p=split(s);nh=[k for k,(t,sep) in enumerate(p) if sep==':']
    lam=any(re.search(r':?= func\(',t) and k<len(p)-1 for k,(t,_) in enumerate(p))
    if (len(nh)<1 or nh==[0]) and not lam and not force:return[line]
    if p[-1][1]==':' :return[line] if len(nh)==1 else exp(p,ind)
    return exp(p,ind)
def exp(p,ind):
    out=[];st=[(ind,None)];cur=ind
    for t,sep in p:
        if not t:continue
        if sep==':':
            if t.startswith(('elif','else')):cur=max(cur-1,ind)
            out.append('\t'*cur+t+':');cur+=1
        else:
            out.append('\t'*cur+t)
            if re.match(r'(continue|break|return)\b',t):cur-=1
    return out
for f in sys.argv[1:]:
    L=open(f).read().split('\n');o=[]
    ind=lambda x:len(x)-len(x.lstrip('\t'))
    for n,l in enumerate(L):
        nx=L[n+1] if n+1<len(L) else ''
        o+=go(l,bool(nx.strip()) and ind(nx)>ind(l) and not l.rstrip().endswith(':') and l.count('(')==l.count(')'))
    # corps manquant après "else" isolé : rien
    open(f,'w').write('\n'.join(o))
