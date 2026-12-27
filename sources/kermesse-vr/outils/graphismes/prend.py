# prend.py motif… : extrait les fichiers (chemins complets, expression régulière) vers /home/claude/lib/x/
import sys,re,subprocess as sp,os,collections
idx=[l.rstrip('\n').split(' ',1) for l in open('/home/claude/lib/index.txt')]
rx=re.compile('|'.join('(?:^%s$)'%a for a in sys.argv[1:]));g=collections.defaultdict(list)
for r,p in idx:
    if rx.match(p) and not os.path.exists('/home/claude/lib/x/'+p): g[r].append(p)
def f(r):
    e=dict(os.environ,GIT_INDEX_FILE='/tmp/ix_'+r);sp.run(['git','-c','core.sparseCheckout=false','-C','/home/claude/lib/ph/'+r,'--work-tree=/home/claude/lib/x','checkout','HEAD','--']+g[r],env=e,check=False)
os.makedirs('/home/claude/lib/x',exist_ok=True)
from concurrent.futures import ThreadPoolExecutor as T
list(T(5).map(f,g));print(sum(map(len,g.values())),'fichiers')
