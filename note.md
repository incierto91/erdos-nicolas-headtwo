---
title: "Erdős–Nicolas numbers of divisor-depth two, and why evenness is hard"
author: "Mauricio Montiel (ORCID 0009-0007-3344-6243)"
date: "28 November 2026 — draft, not peer reviewed"
geometry: margin=2.4cm
---

**Result.** If $p$ is the least prime factor of $n>1$, then $n$ equals the sum of all its divisors except the two largest if and only if $\sigma(n)/n=2+1/p$. Consequently every number of abundancy $5/2$ is an Erdős–Nicolas number, every odd friend of $12$ would be one, and the question "are all Erdős–Nicolas numbers even?" (OEIS A194472) contains the open problem of whether $12$ has an odd friend.

## 1. Setting

An *Erdős–Nicolas number* is an $n>1$, not perfect, with $\sum_{d\mid n,\ d\le x}d=n$ for some $x$ [1] (OEIS A194472: 24, 2016, 8190, 42336, ...; all known terms are even). Write $1=d_1<\dots<d_\tau=n$ for the divisors.

## 2. Method

Let $n=p\,t$ with $p$ the least prime factor. The two largest divisors are $n$ and $t$, so $\sum_{i\le\tau-2}d_i=\sigma(n)-n-n/p$, and this equals $n$ iff $p\,\sigma(n)=(2p+1)\,n$; the converse (a prefix sum of length $\tau-2$ forces this relation) is the same computation read backwards. The case $p=2$ (abundancy $5/2$, OEIS A141643) is the argument Charlie Neder gave in OEIS A306373 (2019) for abundancy $7/2$ in the variant "sum $=2m$"; for $p=3$ it gives that an odd friend of $12$ (abundancy $7/3$) would be an Erdős–Nicolas number. By Kim [2], an odd friend of $12$ would be a square $m^2$ with $3\mid m$ and at least five prime factors in $m$, so the least-prime hypothesis $p=3$ applies.

**Barrier.** If every Erdős–Nicolas number were even, then $12$ would have no odd friend. Likewise, the chain condition $d_{i+1}\le2d_i$ (cited in A194472 via [3]) forces $n$ even ($d_1=1$, $d_2\le2$) and therefore also implies the same consequence: a proof of evenness or of the chain condition for all Erdős–Nicolas numbers would settle a question of odd-perfect-number type, so the problem is not a gap in an easy argument.

## 3. Evidence

| Item | Status |
|:--|:--|
| Head-two theorem (direct direction), $5/2$ and odd $7/3$, chain $\Rightarrow$ even | proved; formalised in Lean 4/Mathlib (standard axioms only) |
| Converse | proved on paper |
| Exhaustive search $n\le10^{10}$ (dual form, bound $m\le\tau(n)$) | exactly the 14 known terms; none odd |
| Search $n=N\,q$, $q$ prime, $q\nmid N$, $N\le10^8$, $q$ unbounded | no new terms |
| The 27 known terms (up to $\approx3.3\cdot10^{33}$) | all even, Erdős–Nicolas by direct check, satisfy the chain condition, $\sigma(n)$ even, hence Zumkeller [3] |

## 4. Conclusion and novelty

Depth-two Erdős–Nicolas numbers are exactly the numbers of abundancy $2+1/p(n)$, and evenness of all Erdős–Nicolas numbers would imply that $12$ has no odd friend. The case $p=2$ is essentially known (Neder's argument above, and Marcus's empirical remark in A194472); I did not find the general statement or the barrier in OEIS A194472/A141643/A306373/A074902, in [1], [2], or in web searches, which is not a guarantee of novelty. The searches do not extend the known terms.

## 5. Reproducibility

`run_all.sh` rebuilds the evidence ($n\le10^9$ by default, $10^{10}$ with `--full`); `run_lean.sh` checks the Lean file (no `sorry`, no `native_decide`). Repository: <https://github.com/incierto91/erdos-nicolas-headtwo>. Zenodo DOI: [https://doi.org/10.5281/zenodo.24634307](https://doi.org/10.5281/zenodo.24634307); concept DOI: [https://doi.org/10.5281/zenodo.24634306](https://doi.org/10.5281/zenodo.24634306).

## 6. AI-use declaration

Literature search, code, computations, the Lean formalisation and the first draft were produced with an AI research assistant (Grok Bot) under my direction. I checked the arguments and I am responsible for the content.

## References

1. P. Erdős, J.-L. Nicolas, *Répartition des nombres superabondants*, Bull. Soc. Math. France **103** (1975), 65--90.
2. D. Kim, *Friends of 12*, Alabama J. Math. **39** (2015); arXiv:1608.06834.
3. Y. Peng, K. P. S. Bhaskara Rao, *On Zumkeller numbers*, J. Number Theory **133** (2013), 1135--1155; arXiv:0912.0052 (Proposition 18 of the arXiv version: chain condition and $\sigma(n)$ even imply Zumkeller).
4. OEIS A194472, A141643, A306373, A074902.
