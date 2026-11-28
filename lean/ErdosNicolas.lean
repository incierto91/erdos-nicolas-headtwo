import Mathlib

/-!
# Erdős–Nicolas numbers (OEIS A194472)

`n` is an Erdős–Nicolas number if it is not perfect and equals a partial sum
`∑_{d ∣ n, d ≤ x} d` of its divisors (Wikipedia / OEIS definition; `1 < n` excludes the
degenerate `n = 1`).  Since `n` itself is a divisor and the prefix sum equals `n`,
such a prefix contains only proper divisors and not all of them (else `n` is perfect),
which is the OEIS condition `k < τ(n) - 1`.
-/

open Finset

namespace ErdosNicolas

/-- sum of divisors -/
def sig (n : ℕ) : ℕ := ∑ d ∈ n.divisors, d

def IsEN (n : ℕ) : Prop :=
  1 < n ∧ sig n ≠ 2 * n ∧ ∃ x, ∑ d ∈ n.divisors.filter (· ≤ x), d = n

/-- Splitting the divisor sum at the threshold `n/(c+1)`. -/
lemma sum_split (n c : ℕ) :
    ∑ d ∈ n.divisors.filter (· ≤ n / (c + 1)), d
      + ∑ d ∈ n.divisors.filter (fun d => ¬ d ≤ n / (c + 1)), d = sig n := by
  unfold sig
  exact sum_filter_add_sum_filter_not _ _ _

/-- For `n > 0`, the divisors `d` with `d > n/3` are exactly `n` and (if `2 ∣ n`) `n/2`. -/
lemma big_divisors_three {n : ℕ} (hn : 0 < n) (h2 : 2 ∣ n) :
    n.divisors.filter (fun d => ¬ d ≤ n / 3) = {n, n / 2} := by
  ext d
  simp only [mem_filter, Nat.mem_divisors, mem_insert, mem_singleton, not_le]
  constructor
  · rintro ⟨⟨⟨k, rfl⟩, -⟩, hd⟩
    have hk : k < 3 := by
      by_contra hk; rw [not_lt] at hk
      have : d * 3 ≤ d * k := Nat.mul_le_mul_left d hk
      have : d ≤ d * k / 3 := by omega
      omega
    interval_cases k
    · simp at hn
    · left; ring
    · right; omega
  · rintro (rfl | rfl)
    · exact ⟨⟨dvd_refl _, by omega⟩, by omega⟩
    · obtain ⟨t, rfl⟩ := h2
      refine ⟨⟨⟨2, by omega⟩, by omega⟩, by omega⟩

/-- **Theorem.** Every `n` with abundancy `σ(n)/n = 5/2` is an Erdős–Nicolas number.
(So OEIS A141643 ⊆ A194472, for all terms, known or not.) -/
theorem isEN_of_abundancy_five_halves {n : ℕ} (hn : 0 < n) (h : 2 * sig n = 5 * n) :
    IsEN n := by
  have h2 : 2 ∣ n := ⟨n / 2, by omega⟩
  obtain ⟨t, rfl⟩ := h2
  have hsplit := sum_split (2 * t) 2
  rw [show (2:ℕ) + 1 = 3 by rfl, big_divisors_three hn ⟨t, rfl⟩] at hsplit
  have hne : 2 * t ≠ 2 * t / 2 := by omega
  rw [sum_pair hne] at hsplit
  refine ⟨by omega, by omega, 2 * t / 3, ?_⟩
  omega

/-- For odd `n`, the divisors `d` with `d > n/5` are exactly `n` and (if `3 ∣ n`) `n/3`. -/
lemma big_divisors_five {n : ℕ} (hn : 0 < n) (hodd : Odd n) (h3 : 3 ∣ n) :
    n.divisors.filter (fun d => ¬ d ≤ n / 5) = {n, n / 3} := by
  ext d
  simp only [mem_filter, Nat.mem_divisors, mem_insert, mem_singleton, not_le]
  constructor
  · rintro ⟨⟨⟨k, rfl⟩, -⟩, hd⟩
    have hk : k < 5 := by
      by_contra hk; rw [not_lt] at hk
      have : d * 5 ≤ d * k := Nat.mul_le_mul_left d hk
      have : d ≤ d * k / 5 := by omega
      omega
    obtain ⟨r, hr⟩ := hodd
    interval_cases k
    · simp at hn
    · left; ring
    · exfalso; omega
    · right; omega
    · exfalso; omega
  · rintro (rfl | rfl)
    · exact ⟨⟨dvd_refl _, by omega⟩, by omega⟩
    · obtain ⟨t, rfl⟩ := h3
      refine ⟨⟨⟨3, by omega⟩, by omega⟩, by omega⟩

/-- **Theorem.** Every odd friend of 12 (odd `n` with `σ(n)/n = 7/3`) is an
Erdős–Nicolas number. Hence "all Erdős–Nicolas numbers are even" implies that 12 has no
odd friend. -/
theorem isEN_of_odd_friend_of_twelve {n : ℕ} (hn : 0 < n) (hodd : Odd n)
    (h : 3 * sig n = 7 * n) : IsEN n := by
  have h3 : 3 ∣ n := ⟨n / 3, by omega⟩
  have hsplit := sum_split n 4
  rw [show (4:ℕ) + 1 = 5 by rfl, big_divisors_five hn hodd h3] at hsplit
  have hne : n ≠ n / 3 := by omega
  rw [sum_pair hne] at hsplit
  refine ⟨by omega, by omega, n / 5, ?_⟩
  omega

/-- The chain condition `d_{i+1} ≤ 2 d_i` (every divisor `d < n` has another divisor in
`(d, 2d]`) forces `n` to be even (look at `d = 1`). -/
def Chain (n : ℕ) : Prop := ∀ d ∈ n.divisors, d < n → ∃ e ∈ n.divisors, d < e ∧ e ≤ 2 * d

theorem even_of_chain {n : ℕ} (hn : 1 < n) (hc : Chain n) : Even n := by
  obtain ⟨e, he, h1, h2⟩ := hc 1 (by simp; omega) hn
  have : e = 2 := by omega
  subst this
  exact even_iff_two_dvd.mpr (Nat.dvd_of_mem_divisors he)


/-! ## General head-two theorem -/

/-- Core counting fact: if `p ≥ 2` and every divisor `k ≥ 2` of `p*t` is `≥ p`, then the
divisors `d` of `p*t` with `d > t - 1` are exactly `p*t` and `t`. -/
lemma big_divisors_core {p t : ℕ} (hp2 : 2 ≤ p) (htpos : 0 < t)
    (hmin : ∀ k, 2 ≤ k → k ∣ p * t → p ≤ k) :
    (p * t).divisors.filter (fun d => ¬ d ≤ t - 1) = {p * t, t} := by
  ext d
  simp only [mem_filter, Nat.mem_divisors, mem_insert, mem_singleton, not_le]
  constructor
  · rintro ⟨⟨⟨k, hk⟩, -⟩, hd⟩
    have hdt : t ≤ d := by omega
    have hkp : k ≤ p := by
      have h1 : d * k ≤ d * p := by
        calc d * k = p * t := hk.symm
          _ ≤ p * d := Nat.mul_le_mul_left _ hdt
          _ = d * p := Nat.mul_comm _ _
      exact Nat.le_of_mul_le_mul_left h1 (by omega)
    rcases Nat.lt_or_ge k 2 with hk1 | hk2
    · interval_cases k
      · simp at hk; rcases hk with h | h <;> omega
      · left; omega
    · right
      have hkd : k ∣ p * t := ⟨d, by rw [hk]; ring⟩
      have hkeq : k = p := le_antisymm hkp (hmin k hk2 hkd)
      subst hkeq
      have : d * k = t * k := by rw [← hk]; ring
      exact Nat.eq_of_mul_eq_mul_right (by omega) this
  · rintro (rfl | rfl)
    · refine ⟨⟨dvd_refl _, by positivity⟩, ?_⟩
      have : t ≤ p * t := Nat.le_mul_of_pos_left t (by omega)
      omega
    · exact ⟨⟨⟨p, by ring⟩, by positivity⟩, by omega⟩

/-- **Theorem (head of length two).** Let `p` be the least prime factor of `n > 1`.
If `σ(n)/n = 2 + 1/p`, i.e. `p·σ(n) = (2p+1)·n`, then `n` is an Erdős–Nicolas number
(the prefix is the first `τ(n) - 2` divisors). For `p = 2` this is abundancy `5/2` (A141643);
for `p = 3` it is abundancy `7/3`, i.e. an odd friend of 12. -/
theorem isEN_of_head_two {n : ℕ} (hn : 1 < n)
    (h : n.minFac * sig n = (2 * n.minFac + 1) * n) : IsEN n := by
  have hp : n.minFac.Prime := Nat.minFac_prime (by omega)
  have hp2 : 2 ≤ n.minFac := hp.two_le
  have hmin : ∀ k, 2 ≤ k → k ∣ n → n.minFac ≤ k := fun k hk hkd => Nat.minFac_le_of_dvd hk hkd
  obtain ⟨t, ht⟩ := Nat.minFac_dvd n
  generalize n.minFac = p at *
  subst ht
  have htpos : 0 < t := by
    rcases Nat.eq_zero_or_pos t with h0 | h0
    · subst h0; omega
    · exact h0
  have hsplit : ∑ d ∈ (p * t).divisors.filter (· ≤ t - 1), d
      + ∑ d ∈ (p * t).divisors.filter (fun d => ¬ d ≤ t - 1), d = sig (p * t) := by
    unfold sig; exact sum_filter_add_sum_filter_not _ _ _
  rw [big_divisors_core hp2 htpos hmin] at hsplit
  have hne : p * t ≠ t := by
    have : 2 * t ≤ p * t := Nat.mul_le_mul_right t hp2
    omega
  rw [sum_pair hne] at hsplit
  have hsig : sig (p * t) = (2 * p + 1) * t := by
    have : p * sig (p * t) = p * ((2 * p + 1) * t) := by rw [h]; ring
    exact Nat.eq_of_mul_eq_mul_left (by omega) this
  set u := p * t with hu
  have hsig' : sig u = 2 * u + t := by rw [hsig, hu]; ring
  refine ⟨hn, ?_, t - 1, ?_⟩
  · intro hperf; omega
  · omega

/-! ## Certified small terms -/

theorem isEN_24 : IsEN 24 := ⟨by norm_num, by decide, 8, by decide⟩

theorem isEN_2016 : IsEN 2016 := ⟨by norm_num, by decide +kernel, 288, by decide +kernel⟩

theorem isEN_8190 : IsEN 8190 := ⟨by norm_num, by decide +kernel, 1170, by decide +kernel⟩

lemma sig_eq_sigma (n : ℕ) : sig n = ArithmeticFunction.sigma 1 n := by
  simp [sig, ArithmeticFunction.sigma_one_apply]

open ArithmeticFunction in
lemma sig_mul {a b : ℕ} (h : Nat.Coprime a b) : sig (a * b) = sig a * sig b := by
  simp only [sig_eq_sigma]; exact isMultiplicative_sigma.map_mul_of_coprime h

/-- 91963648 = 2^8·7·19·37·73 has abundancy 5/2, hence is Erdős–Nicolas. -/
theorem isEN_91963648 : IsEN 91963648 := by
  apply isEN_of_abundancy_five_halves (by norm_num)
  have e : (91963648:ℕ) = 256 * 7 * 19 * 37 * 73 := by norm_num
  rw [e, sig_mul (by norm_num), sig_mul (by norm_num), sig_mul (by norm_num),
    sig_mul (by norm_num)]
  have h1 : sig 256 = 511 := by decide +kernel
  have h2 : sig 7 = 8 := by decide
  have h3 : sig 19 = 20 := by decide
  have h4 : sig 37 = 38 := by decide
  have h5 : sig 73 = 74 := by decide +kernel
  rw [h1, h2, h3, h4, h5]

/-- 10200236032 = 2^14·7·19·31·151 has abundancy 5/2, hence is Erdős–Nicolas. -/
theorem isEN_10200236032 : IsEN 10200236032 := by
  apply isEN_of_abundancy_five_halves (by norm_num)
  have e : (10200236032:ℕ) = 16384 * 7 * 19 * 31 * 151 := by norm_num
  rw [e, sig_mul (by norm_num), sig_mul (by norm_num), sig_mul (by norm_num),
    sig_mul (by norm_num)]
  have h1 : sig 16384 = 32767 := by decide +kernel
  have h2 : sig 7 = 8 := by decide
  have h3 : sig 19 = 20 := by decide
  have h4 : sig 31 = 32 := by decide +kernel
  have h5 : sig 151 = 152 := by decide +kernel
  rw [h1, h2, h3, h4, h5]

/-- 12 itself is not EN (sanity check: the oddness hypothesis above is needed). -/
theorem not_isEN_12 : ¬ IsEN 12 := by
  rintro ⟨-, -, x, hx⟩
  -- prefix sums of divisors of 12 are 1,3,6,10,16,28
  have : ∀ x ≤ 12, ∑ d ∈ (Nat.divisors 12).filter (· ≤ x), d ≠ 12 := by decide +kernel
  by_cases h : x ≤ 12
  · exact this x h hx
  · have hf : (Nat.divisors 12).filter (· ≤ x) = Nat.divisors 12 := by
      apply filter_true_of_mem; intro d hd; have := Nat.divisor_le hd; omega
    rw [hf] at hx; revert hx; decide

end ErdosNicolas

#print axioms ErdosNicolas.isEN_of_abundancy_five_halves
#print axioms ErdosNicolas.isEN_of_odd_friend_of_twelve
#print axioms ErdosNicolas.even_of_chain
#print axioms ErdosNicolas.isEN_of_head_two
#print axioms ErdosNicolas.isEN_8190
#print axioms ErdosNicolas.isEN_10200236032
#print axioms ErdosNicolas.not_isEN_12
