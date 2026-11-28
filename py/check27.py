# Comprueba en los 27 términos conocidos de A194472: EN (definición), par, cadena d_{i+1}<=2d_i, sigma par
from sympy import factorint, divisors
T=[24,2016,8190,42336,45864,392448,714240,1571328,61900800,91963648,211891200,1931236608,2013143040,4428914688,10200236032,214204956672,
104828758917120,916858574438400,967609154764800,93076753068441600,215131015678525440,1371332329173024768,
96892692739248881664,41407449045801454927872,101616496263816777695232,1346571992706422996646631651147776,3304572752464376776401640967110656]
print("columns below: tau(n) and factorization")
for n in T:
    f=factorint(n); d=divisors(n); s=0; en=False
    for x in d[:-2]:
        s+=x
        if s==n: en=True;break
        if s>n: break
    chain=all(d[i+1]<=2*d[i] for i in range(len(d)-1)); sig=sum(d)
    assert n%2==0 and en and chain and sig%2==0, n
    print('even, EN, chain, sigma-even = True; tau =',len(d),f)
print('27 terms: all even, Erdos-Nicolas, chain condition, sigma even')
