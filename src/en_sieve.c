/* Exhaustive search for Erdős–Nicolas numbers (A194472) and A064510-type hits.
 * n is EN iff the sum of its first k divisors (k >= 2, k < tau(n)-1) equals n.
 * Dual form: let m = n/d_k (a divisor). Divisors > d_k are n/e with e|n, e<m. So
 *   EN  <=>  exists divisor m with  sum_{e|n, e<m} n/e = sigma(n) - n  and #{e|n: e<m} >= 2.
 * (#head = 1 means sigma(n)=2n: perfect; reported separately as a validation.)
 * Bound: the tail {e|n : e>=m} has sum of 1/e equal to 1 and at most tau(n) terms, each <= 1/m,
 * so m <= tau(n). We scan e = 1..E with E > max tau in range (asserted per n).
 * Usage: en_sieve LO HI E threads  ; prints hits and progress to stdout.
 */
#include <stdio.h>
#include <stdlib.h>
#include <stdint.h>
#include <string.h>
#include <math.h>
#include <omp.h>
typedef unsigned long long u64; typedef unsigned __int128 u128;
static uint32_t *primes; static int np;
int main(int argc,char**argv){
  u64 LO=strtoull(argv[1],0,10), HI=strtoull(argv[2],0,10); int E=atoi(argv[3]); int th=atoi(argv[4]);
  if(LO<2) LO=2;
  u64 sq=(u64)sqrtl((long double)HI)+2;
  char *c=calloc(sq+1,1); primes=malloc(sizeof(uint32_t)*(sq/2+10)); np=0;
  for(u64 i=2;i<=sq;i++){ if(!c[i]){primes[np++]=i; for(u64 j=i*i;j<=sq;j+=i)c[j]=1;} }
  const u64 S=1ULL<<22;
  u64 nseg=(HI-LO+S)/S; u64 done=0; int bad=0;
  omp_set_num_threads(th);
  #pragma omp parallel
  {
    u64 *rem=malloc(8*S), *sig=malloc(8*S), *acc=malloc(8*S); uint32_t *tau=malloc(4*S); uint8_t *st=malloc(S); uint16_t *cnt=malloc(2*S);
    #pragma omp for schedule(dynamic,1)
    for(u64 sgi=0;sgi<nseg;sgi++){
      u64 L=LO+sgi*S, R=L+S; if(R>HI+1) R=HI+1; u64 len=R-L;
      for(u64 i=0;i<len;i++){rem[i]=L+i; sig[i]=1; tau[i]=1; acc[i]=0; st[i]=0; cnt[i]=0;}
      for(int pi=0;pi<np;pi++){ u64 p=primes[pi]; if(p*p>R) break;
        u64 s=(L+p-1)/p*p;
        for(u64 x=s;x<R;x+=p){ u64 i=x-L; u64 pk=1, ss=1; int a=0; while(rem[i]%p==0){rem[i]/=p; pk*=p; ss+=pk; a++;}
          sig[i]*=ss; tau[i]*=(a+1); }
      }
      for(u64 i=0;i<len;i++){ if(rem[i]>1){ sig[i]*=(rem[i]+1); tau[i]*=2; } if(tau[i]>=(uint32_t)E){
          #pragma omp critical
          { printf("TAU_TOO_BIG %llu tau=%u\n",L+i,tau[i]); bad=1; } } }
      /* head scan: e increasing, add n/e for e|n, e<n */
      for(u64 e=1;e<(u64)E;e++){
        u64 s=(L+e-1)/e*e; if(s<L) s=L;
        for(u64 x=s;x<R;x+=e){ u64 i=x-L; if(st[i]||x<=e) continue;
          acc[i]+= x/e; cnt[i]++;
          u64 tgt=sig[i]-x;
          if(acc[i]==tgt){ st[i]=1;
            #pragma omp critical
            { if(cnt[i]>=2) printf("EN %llu head_end_e=%llu headcount=%u sigma=%llu tau=%u\n",x,e,cnt[i],sig[i],tau[i]);
              else printf("PERFECT %llu\n",x); fflush(stdout);} }
          else if(acc[i]>tgt) st[i]=1;
        }
      }
      #pragma omp atomic
      done++;
      if(done%64==0){
        #pragma omp critical
        { printf("PROGRESS %llu/%llu segs (upto ~%llu)\n",done,nseg,L+len); fflush(stdout);} }
    }
  }
  printf("FINISHED LO=%llu HI=%llu E=%d bad=%d\n",LO,HI,E,bad);
  return 0;
}
