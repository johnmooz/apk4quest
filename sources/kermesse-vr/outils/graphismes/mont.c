// mont.c : montagnes photoréalistes en panorama (lancer de rayons sur relief fractal). mont <mode 0=alpes 1=fuji> <l> <h bande> <elev max deg> <az soleil deg> <el soleil deg> > rgba float
#include <stdio.h>
#include <stdlib.h>
#include <math.h>
static int mode;
static float hs(int x,int y){unsigned n=x*374761393u+y*668265263u;n=(n^(n>>13))*1274126177u;return ((n^(n>>16))&0xffffff)/16777215.f;}
static float vn(float x,float y){float fx=floorf(x),fy=floorf(y);int i=fx,j=fy;x-=fx;y-=fy;float u=x*x*x*(x*(x*6-15)+10),v=y*y*y*(y*(y*6-15)+10);
 float a=hs(i,j),b=hs(i+1,j),c=hs(i,j+1),d=hs(i+1,j+1);return a+(b-a)*u+(c-a)*v+(a-b-c+d)*u*v;}
static float ridge(float x,float y,int o){float s=0,a=.5,w=1;for(int k=0;k<o;k++){float n=1-fabsf(2*vn(x,y)-1);n*=n;n*=w;w=n*1.7f;if(w>1)w=1;s+=n*a;a*=.5f;float t=x*1.62f-y*1.18f;y=x*1.18f+y*1.62f+3.1f;x=t+7.7f;}return s;}
static float fbm(float x,float y,int o){float s=0,a=.5;for(int k=0;k<o;k++){s+=vn(x,y)*a;a*=.5f;float t=x*1.6f-y*1.2f;y=x*1.2f+y*1.6f+5;x=t+9;}return s;}
// km
static float H(float x,float z,int o){
 float d=sqrtf(x*x+z*z);
 if(mode==0){float m=(d-2.4f)/4.2f;if(m<0)m=0;if(m>1)m=1;m=m*m*(3-2*m);
  float a=atan2f(x,-z);float g=.95f+.22f*sinf(a*2+.7f)+.14f*sinf(a*5+2);
  float r=ridge(x*.23f+3,z*.23f+11,o);return m*(r*3.1f*g+.15f*fbm(x*.8f,z*.8f,4))-.05f;}
 float X=x+4.f,Z=z+15.f;float r=sqrtf(X*X+Z*Z);float a=atan2f(X,Z);
 float f=3.9f*expf(-r/4.3f);float cr=.62f;if(r<cr)f=3.9f*expf(-cr/4.3f)-.12f*(1-r/cr);
 float ra=.1f*(fbm(a*7+20,r*.35f,5)-.5f)*fminf(1,r*.6f)*expf(-r*.10f)*2.2f; f+=ra;
 float m=(d-5)/5;if(m<0)m=0;if(m>1)m=1; float b=m*(ridge(x*.2f,z*.2f,o)*.8f)*fminf(1,r/9.f);
 return fmaxf(f-.18f,b-.05f);}
int main(int c,char**v){mode=atoi(v[1]);int W=atoi(v[2]),HH=atoi(v[3]);float em=atof(v[4])*M_PI/180,sa=atof(v[5])*M_PI/180,se=atof(v[6])*M_PI/180;
 float sx=cosf(se)*sinf(sa),sy=sinf(se),sz=-cosf(se)*cosf(sa);float*o=calloc(W*HH*4,4);
 #pragma omp parallel for schedule(dynamic,8)
 for(int i=0;i<W;i++){float az=((i+.5f)/W-.5f)*2*M_PI;float dx=sinf(az),dz=-cosf(az);float t=2.5f;int row=HH-1;// de bas en haut
  // balayage : horizon croissant
  float top=-1;while(t<60&&row>=0){float h=H(dx*t,dz*t,t<20?11:9);float e=(h-.03f)/t;
   while(row>=0){float el=tanf(em*(HH-1-row+.5f)/HH);if(el>e)break;
     float x=dx*t,z=dz*t;float ep=.012f+t*.0006f;float nx=H(x-ep,z,11)-H(x+ep,z,11),nz=H(x,z-ep,11)-H(x,z+ep,11),ny=2*ep;float n=1/sqrtf(nx*nx+ny*ny+nz*nz);nx*=n;ny*=n;nz*=n;
     float sh=1;for(float s=.03f;s<4;s*=1.25f){float yy=h+.004f+sy*s-H(x+sx*s,z+sz*s,7);float q=yy/s*14+.6f;if(q<sh)sh=q;if(sh<0){sh=0;break;}}
     float di=nx*sx+ny*sy+nz*sz;if(di<0)di=0;di*=sh;
     float neige,R,G,B;float gr=fbm(x*9,z*9,5);
     if(mode==0){float lim=.25f+.5f*gr;neige=(ny-.50f-.28f*(gr-.5f))*7+(h-lim)*.7f;float bois=h<.42f+.5f*gr?1:0;
       float k=.10f+.14f*gr+.08f*vn(h*30,x*3);R=k*1.05f;G=k;B=k*.96f;if(bois&&ny>.35f){float cl=fbm(x*3.1f,z*3.1f,4);if(cl<.62f){float q=.55f+.5f*vn(x*45,z*45);R=.050f*q;G=.072f*q;B=.062f*q;neige=.10f+.25f*vn(x*38,z*38);}}}
     else {float X=x+4,Z=z+15;float r=sqrtf(X*X+Z*Z);float a=atan2f(X,Z);neige=(h-1.55f-1.0f*(fbm(a*9+20,r*.25f,5)-.5f))*5;if(r>9)neige=0;R=.11f+.05f*gr;G=.10f+.05f*gr;B=.12f+.05f*gr;if(h<1.1f){R=.05f+.05f*gr;G=.08f+.06f*gr;B=.05f+.03f*gr;}}
     if(neige<0)neige=0;if(neige>1)neige=1;R+=(.88f-R)*neige;G+=(.92f-G)*neige;B+=(.98f-B)*neige;
     float am=.30f+.22f*ny;R*=di*2.3f+am*.72f;G*=di*2.15f+am*.92f;B*=di*1.95f+am*1.25f;
     float f=1-expf(-t*(mode?.028f:.026f));float*p=o+(row*W+i)*4;p[0]=R;p[1]=G;p[2]=B;p[3]=1-f; top=t;row--;}
   t*=1.0011f;t+=.002f;}
 }
 fwrite(o,4,W*HH*4,stdout);return 0;}
