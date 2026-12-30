// The Licheckers 3D logo, drawn by a small ray marcher (our own work, no
// outside model). Build and run:
//   gcc -O3 -ffast-math -fopenmp render.c -o render -lm
//   ./render MODE SIZE out.raw     MODE: 0 board, 1 pieces, 2 whole logo
// out.raw is SIZE x SIZE pixels of RGBA; save it as tile/piece/logo.png.
#include <stdio.h>
#include <stdlib.h>
#include <math.h>
typedef struct{float x,y,z;}V;
static V v(float x,float y,float z){V r={x,y,z};return r;}
static V add(V a,V b){return v(a.x+b.x,a.y+b.y,a.z+b.z);} static V sub(V a,V b){return v(a.x-b.x,a.y-b.y,a.z-b.z);}
static V mul(V a,float s){return v(a.x*s,a.y*s,a.z*s);} static float dot(V a,V b){return a.x*b.x+a.y*b.y+a.z*b.z;}
static V had(V a,V b){return v(a.x*b.x,a.y*b.y,a.z*b.z);}
static V cr(V a,V b){return v(a.y*b.z-a.z*b.y,a.z*b.x-a.x*b.z,a.x*b.y-a.y*b.x);} static V nrm(V a){return mul(a,1/sqrtf(dot(a,a)));}
static float cl(float x,float a,float b){return x<a?a:x>b?b:x;}
static float len2(float a,float b){return sqrtf(a*a+b*b);}
static int mode; static _Thread_local int mat;
static float cyl(V p,float r,float h,float rd){float dx=len2(p.x,p.z)-r+rd,dy=fabsf(p.y)-h+rd;return fminf(fmaxf(dx,dy),0)+len2(fmaxf(dx,0),fmaxf(dy,0))-rd;}
static float box(V p,V b,float r){V q=v(fabsf(p.x)-b.x+r,fabsf(p.y)-b.y+r,fabsf(p.z)-b.z+r);return len2(len2(fmaxf(q.x,0),fmaxf(q.y,0)),fmaxf(q.z,0))+fminf(fmaxf(q.x,fmaxf(q.y,q.z)),0)-r;}
static float smin(float a,float b,float k){float h=fmaxf(k-fabsf(a-b),0)/k;return fminf(a,b)-h*h*k*.25f;}
#define PI 3.14159265f
static float disc(V p){ // one draughts piece, half height .26
  float d=cyl(p,1.18f,.26f,.09f); float r=len2(p.x,p.z),a=atan2f(p.z,p.x);
  // milled edge
  d+= .018f*(0.5f+0.5f*cosf(a*44))*cl((r-1.0f)*8,0,1)*cl((.2f-fabsf(p.y))*12,0,1);
  float top=.26f-p.y; // rings
  float g=fabsf(r-.92f)-.045f; d=fmaxf(d,-(len2(fmaxf(g,0),fmaxf(top-.02f,0))-.03f));
  return d;}
static float crown(V p){ // ring wall with 5 points and balls, base at y=0
  float r=len2(p.x,p.z),a=atan2f(p.z,p.x); float R=.50f+.16f*p.y;
  float s=a/(2*PI)*7; float f=fabsf(s-floorf(s)-.5f)*2; // 0 mid,1 point... 
  float h=.30f+.36f*f; 
  float d=fmaxf(fabsf(r-R)-.055f,fmaxf(-p.y,p.y-h))*.62f-.012f;
  float b=len2(len2(r-.505f,0),p.y-.07f)-.085f; d=smin(d,b,.04f);
  float k=(floorf(s+.5f))/7*2*PI; float RR=.50f+.16f*.70f; V c=v(cosf(k)*RR,.72f,sinf(k)*RR);
  V q=sub(p,c); d=smin(d,sqrtf(dot(q,q))-.085f,.05f); return d;}
static float map(V p){float d=1e9f;mat=0;
  if(mode!=1){float t=box(sub(p,v(0,-.22f,0)),v(1.72f,.22f,1.72f),.16f); if(t<d){d=t;mat=1;}}
  if(mode!=0){V q=sub(p,v(0,.27f,0));float a=disc(q);if(a<d){d=a;mat=2;}
    q=sub(p,v(.0f,.80f,0));a=disc(q);if(a<d){d=a;mat=3;}
    q=sub(p,v(0,1.05f,0));a=crown(q);if(a<d){d=a;mat=4;}}
  return d;}
static V normal(V p){float e=.0012f;return nrm(v(map(add(p,v(e,0,0)))-map(sub(p,v(e,0,0))),map(add(p,v(0,e,0)))-map(sub(p,v(0,e,0))),map(add(p,v(0,0,e)))-map(sub(p,v(0,0,e)))));}
static float march(V o,V d,float mx){float t=0;for(int i=0;i<260&&t<mx;i++){float h=map(add(o,mul(d,t)));if(h<.0006f)return t;t+=h*.8f;}return -1;}
static float shadow(V o,V d){float t=.02f,r=1;for(int i=0;i<90&&t<8;i++){float h=map(add(o,mul(d,t)));if(h<.0008f)return 0;r=fminf(r,9*h/t);t+=cl(h*.8f,.01f,.25f);}return r;}
static float ao(V p,V n){float s=0,w=1;for(int i=1;i<=6;i++){float h=.05f*i;s+=w*(h-map(add(p,mul(n,h))));w*=.72f;}return cl(1-1.6f*s,0,1);}
static V sky(V d){float u=.5f+.5f*d.y;V c=add(mul(v(.16f,.19f,.17f),1-u),mul(v(.62f,.70f,.66f),u));
  float s1=powf(fmaxf(dot(d,nrm(v(-.6f,.75f,.5f))),0),26)*2.6f,s2=powf(fmaxf(dot(d,nrm(v(.9f,.35f,.2f))),0),12)*.7f;
  return add(c,add(mul(v(1,.97f,.9f),s1),mul(v(.7f,.85f,1),s2)));}
static V albedo(V p,int m,float*sp,float*met){*sp=.35f;*met=0;
  if(m==1){*sp=.22f;int a=(int)floorf((p.x+1.72f)/.86f),b=(int)floorf((p.z+1.72f)/.86f);a=a<0?0:a>3?3:a;b=b<0?0:b>3?3:b;
    float gr=.94f+.06f*sinf(p.x*9+2.2f*sinf(p.z*1.7f)+b*3)*sinf(p.x*31+a*7);
    if(p.y<-.06f)return mul(v(.20f,.105f,.055f),gr);
    return ((a+b)&1)?mul(v(.27f,.145f,.075f),gr):mul(v(.80f,.62f,.40f),gr);}
  if(m==2){*sp=.5f;return v(.84f,.80f,.70f);} if(m==3){*sp=.6f;return v(.10f,.36f,.075f);}
  *met=1;*sp=1;return v(1.0f,.56f,.12f);}
static V shade(V o,V d,float t,int m,int depth){V p=add(o,mul(d,t));V n=normal(p);float sp,met;V al=albedo(p,m,&sp,&met);
  V L=nrm(v(-.55f,1.05f,.62f));float sh=shadow(add(p,mul(n,.004f)),L),A=ao(p,n);float df=fmaxf(dot(n,L),0)*sh;
  V amb=mul(add(mul(v(.34f,.38f,.44f),.5f+.5f*n.y),mul(v(.20f,.15f,.11f),.5f-.5f*n.y)),A*1.05f);
  V c=had(al,add(amb,mul(v(1.55f,1.45f,1.28f),df)));
  V r=sub(d,mul(n,2*dot(d,n)));float fr=.04f+.96f*powf(1-fmaxf(-dot(d,n),0),5);
  V rc=sky(r);if(depth<1){float t2=march(add(p,mul(n,.01f)),r,7);if(t2>0){map(add(add(p,mul(n,.01f)),mul(r,t2)));int m2=mat;rc=shade(add(p,mul(n,.01f)),r,t2,m2,depth+1);}}
  if(met>0){c=add(mul(c,.42f),mul(had(rc,al),1.05f*(.5f+.5f*A)));}
  else{c=add(mul(c,1-fr*sp),mul(rc,fr*sp*A));V h=nrm(sub(L,d));float s=powf(fmaxf(dot(n,h),0),70)*sh*sp;c=add(c,mul(v(1,.97f,.9f),s*.55f));}
  return c;}
static float tm(float x){x*=.66f;x=(x*(2.51f*x+.03f))/(x*(2.43f*x+.59f)+.14f);return powf(cl(x,0,1),1/2.2f);}
int main(int c,char**a){mode=atoi(a[1]);int S=atoi(a[2]);FILE*f=fopen(a[3],"wb");
  V ro=v(3.9f,5.6f,6.6f),ta=v(0,.50f,0);V w=nrm(sub(ta,ro)),u=nrm(cr(w,v(0,1,0))),vv=cr(u,w);const int N=4;
  unsigned char*b=malloc(S*S*4);
  #pragma omp parallel for schedule(dynamic,4)
  for(int y=0;y<S;y++)for(int x=0;x<S;x++){V s=v(0,0,0);float al=0;for(int j=0;j<N;j++)for(int i=0;i<N;i++){float px=((x+(i+.5f)/N)/S*2-1),py=-((y+(j+.5f)/N)/S*2-1);
      V d=nrm(add(mul(w,3.5f),add(mul(u,px),mul(vv,py))));float t=march(ro,d,20);if(t>0){map(add(ro,mul(d,t)));int m=mat;V k=shade(ro,d,t,m,0);s=add(s,v(tm(k.x),tm(k.y),tm(k.z)));al+=1;}}
    unsigned char*q=b+4*(y*S+x);if(al>0){q[0]=255*s.x/al;q[1]=255*s.y/al;q[2]=255*s.z/al;}else q[0]=q[1]=q[2]=0;q[3]=255*al/(N*N);}
  fwrite(b,1,S*S*4,f);fclose(f);return 0;}
