# adversarial checks: (1) Lean-style IsEN == OEIS definition for n<=N; (2) head-two theorem on all n<=M
import numpy as np, sys
N=int(sys.argv[1]); M=int(sys.argv[2])
def divs(n):
    s=[];l=[];i=1
    while i*i<=n:
        if n%i==0:
            s.append(i)
            if i*i!=n: l.append(n//i)
        i+=1
    return s+l[::-1]
def oeis(n):
    d=divs(n); sg=sum(d)
    if sg<=2*n: return False
    s=0
    for k in range(len(d)-2):
        s+=d[k]
        if s==n: return True
        if s>n: return False
    return False
def lean(n):
    if n<=1: return False
    d=divs(n); sg=sum(d)
    if sg==2*n: return False
    s=0
    for x in d:
        s+=x
        if s==n: return True
        if s>n: return False
    return False
bad=[n for n in range(1,N+1) if oeis(n)!=lean(n)]
print('def mismatch count up to',N,':',len(bad),bad[:10])
# sigma sieve up to M
sig=np.zeros(M+1,dtype=np.int64)
for i in range(1,M+1): sig[i::i]+=i
spf=np.zeros(M+1,dtype=np.int64)
for i in range(2,M+1):
    if spf[i]==0: 
        idx=np.arange(i,M+1,i); sel=spf[idx]==0; spf[idx[sel]]=i
n=np.arange(M+1)
hits=[int(k) for k in np.nonzero((n>1)&(spf*sig==(2*spf+1)*n))[0]]
print('n<=',M,'with p*sigma=(2p+1)n:',hits,[oeis(h) for h in hits])
