/* Lift search: all Erdős–Nicolas numbers of the form n = N*q, q prime, q !| N, N <= B (q unbounded).
 * Divisors of n: t, q*t (t|N).  S_n(x) = S_N(x) + q*S_N(x/q).  S_n(x) = qN  =>  q | S_N(x) =: s,
 * and S_N(x/q) = N - s/q =: r.  S_N takes value P_i on [t_i, t_{i+1}) (P_0 = 0 on [0,1)).
 * So: for each prefix value P_i with prime q | P_i, q !| N, r = N - P_i/q >= 0, find j with P_j = r,
 * and require [t_i, t_{i+1}) ∩ [q t_j, q t_{j+1}) != ∅ (t_0 = 0, t_{tau+1} = inf).
 * Then S_n(x) = n for x in that intersection; n is EN unless sigma(n) = 2n.
 * Usage: lift B  -> lines "LIFT n N q i j"
 */
#include <stdio.h>
#include <stdlib.h>
#include <stdint.h>
typedef unsigned long long u64; typedef unsigned __int128 u128;
static uint32_t *spf; static u64 SM;
static int cmp(const void*a,const void*b){u64 x=*(u64*)a,y=*(u64*)b;return x<y?-1:x>y;}
int main(int argc,char**argv){
  u64 B=strtoull(argv[1],0,10); SM=6*B+100;
  spf=calloc(SM+1,4);
  for(u64 i=2;i<=SM;i++) if(!spf[i]){ for(u64 j=i;j<=SM;j+=i) if(!spf[j]) spf[j]=i; }
  u64 *t=malloc(8*200000), *P=malloc(8*200000); u64 hits=0;
  for(u64 N=1;N<=B;N++){
    /* divisors of N */
    int tau=1; t[0]=1; u64 m=N;
    while(m>1){ u64 p=spf[m]; int a=0; while(m%p==0){m/=p;a++;}
      int old=tau; u64 pk=1; for(int e=1;e<=a;e++){ pk*=p; for(int k=0;k<old;k++) t[tau++]=t[k]*pk; } }
    qsort(t,tau,8,cmp);
    P[0]=0; for(int i=0;i<tau;i++) P[i+1]=P[i]+t[i];   /* P[i] = sum of first i divisors; S_N(x)=P[i] for x in [t[i-1], t[i]) (1-based t) */
    u64 sigN=P[tau];
    for(int i=1;i<=tau;i++){
      u64 s=P[i]; if(s>SM){fprintf(stderr,"SM too small N=%llu\n",N);return 1;}
      u64 z=s;
      while(z>1){ u64 q=spf[z]; while(z%q==0) z/=q;
        if(N%q==0) continue;
        u64 sq=s/q; if(sq>N) continue; u64 r=N-sq;
        /* find j with P[j]==r */
        int lo=0,hi=tau; int j=-1; while(lo<=hi){int md=(lo+hi)/2; if(P[md]==r){j=md;break;} if(P[md]<r) lo=md+1; else hi=md-1;}
        if(j<0) continue;
        /* x in [t_i, t_{i+1}) : 1-based t_i = t[i-1]; upper t[i] or inf */
        u128 a1=t[i-1], b1=(i<tau)? (u128)t[i] : (u128)-1;
        u128 a2=(j==0)?0:(u128)q*t[j-1], b2=(j<tau)?(u128)q*t[j]:(u128)-1;
        u128 lo2=a1>a2?a1:a2, hi2=b1<b2?b1:b2;
        if(lo2<hi2){
          u128 n=(u128)N*q; u128 sign=(u128)sigN*(q+1);
          if(sign==2*n) continue; /* perfect */
          hits++;
          /* print n as decimal (may exceed 64 bits) */
          char buf[64]; int bl=0; u128 v=n; do{buf[bl++]='0'+(int)(v%10); v/=10;}while(v); 
          printf("LIFT "); for(int k=bl-1;k>=0;k--) putchar(buf[k]); printf(" %llu %llu %d %d\n",N,q,i,j);
        }
      }
    }
    if(N%1000000==0){ fprintf(stderr,"progress N=%llu hits=%llu\n",N,hits); }
  }
  fprintf(stderr,"FINISHED B=%llu hits=%llu\n",B,hits);
  return 0;
}
