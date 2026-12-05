# Erdős–Nicolas numbers of divisor-depth two, and why evenness is hard

Mauricio Montiel, Independent researcher · ORCID [0009-0007-3344-6243](https://orcid.org/0009-0007-3344-6243)

[![DOI](https://zenodo.org/badge/DOI/10.5281/zenodo.24634307.svg)](https://doi.org/10.5281/zenodo.24634307) · Preprint and code: <https://doi.org/10.5281/zenodo.24634307> (all versions: <https://doi.org/10.5281/zenodo.24634306>) · License: MIT (code), CC BY 4.0 (text)

**How to cite.** Montiel, M. (2026). *Erdős–Nicolas numbers of divisor-depth two, and why evenness is hard* [Preprint]. Zenodo. https://doi.org/10.5281/zenodo.24634307

**Result.** If $p$ is the least prime factor of $n>1$, then $n$ is the sum of all its divisors except the two largest iff $\sigma(n)/n=2+1/p$. So every number of abundancy $5/2$ is an Erdős–Nicolas number ([A194472](https://oeis.org/A194472)), an odd friend of $12$ would be one, and "all Erdős–Nicolas numbers are even" would imply that $12$ has no odd friend (an open problem).

**Method.** $\sum_{i\le\tau-2}d_i=\sigma(n)-n-n/p$; set it equal to $n$. Formalised in Lean 4/Mathlib (`lean/ErdosNicolas.lean`).

**Evidence.**

| Item | Status |
|---|---|
| Head-two theorem, 5/2 and odd 7/3 cases, chain ⇒ even | proved; Lean-verified |
| Exhaustive search n ≤ 10¹⁰ | exactly the 14 known terms |
| Search n = N·q (N ≤ 10⁸, q prime unbounded) | nothing new |
| 27 known terms (≤ 3.3·10³³) | all even, chain condition holds, Zumkeller |

**Novelty.** p = 2 is essentially known (Neder, OEIS A306373). The general statement and the barrier were not found in the sources checked (not a guarantee).

**Reproduce.** `./run_all.sh` (default n ≤ 10⁹, ~1 CPU-min; `--full` for 10¹⁰) · `./run_lean.sh`. Pinned: gcc 14.2.0, Python 3.13.5, numpy 2.5.5, sympy 1.14.0; Lean/Mathlib `v4.37.0-rc1`. `logs/` holds the earlier full 10¹⁰ run and the 10⁸ lift output.

Note: [`note.pdf`](note.pdf).

## License and citation

- Code: MIT. Text (README, note): CC BY 4.0. See `LICENSE` and `LICENSES/`.
- To cite, use `CITATION.cff` (GitHub's "Cite this repository") or the Zenodo record below.

## Declarations

AI tools were used for the literature search, code, computations, the Lean formalisation and the first draft. The author directed the work, checked the arguments and takes full responsibility for the content.
