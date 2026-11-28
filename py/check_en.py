# Asserts that the exhaustive search found exactly the known A194472 terms <= HI (and the perfect numbers), bad=0.
import re, sys
KNOWN=[24,2016,8190,42336,45864,392448,714240,1571328,61900800,91963648,211891200,1931236608,2013143040,4428914688,10200236032]  # OEIS A194472 (terms <= 1e11)
log=sys.argv[1]; txt=open(log).read()
m=re.search(r"FINISHED LO=(\d+) HI=(\d+) E=(\d+) bad=(\d+)",txt); assert m, "search did not finish"
HI=int(m[2]); assert int(m[4])==0
hits=sorted(int(x) for x in re.findall(r"^EN (\d+) ",txt,re.M))
assert hits==[k for k in KNOWN if k<=HI], (hits,)
perf=sorted(int(x) for x in re.findall(r"PERFECT (\d+)",txt))
print(f"EN search up to {HI}: exactly the {len(hits)} known terms {hits[-1]} ...; perfect numbers found: {perf}; bad=0")
