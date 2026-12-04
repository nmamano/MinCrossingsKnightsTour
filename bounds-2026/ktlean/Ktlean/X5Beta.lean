import Ktlean.Square
import Ktlean.Corner

/-!
# X5 Step 1: the square excess `beta` (twice `halfBeta`)

For a family of knight edges (edge `i` from `a i` to `a i + d i`) and a unit square `s`:

* `W(s)`: the sum over ordered properly crossing pairs `(i, j)` of `pairW i j s`, where
  `pairW = (2 / |o|) * |o ∩ s|` with `o = tile i ∩ tile j` (so `2 |o ∩ s|` if `|o| = 1`, and
  `|o ∩ s|` if `|o| = 2`);
* `M(s)`: the sum of the multiplicities of the four quarter triangles of `s`;
* `beta s = W(s) - M(s) + 4`. (With unordered pairs, `beta = 2 * halfBeta`.)

Facts:
* `beta_ge`: `Σ_k (m(s,k) - 1)² ≤ beta s` (the local fact);
* `two_le_beta`: a square with a quarter of multiplicity `≠ 1` has `beta ≥ 2`;
* `sum_beta_le`: `Σ_s beta s ≤ 2Y - 8n + 4` over the `(n-1)²` squares of the board, where `Y` is
  the number of ordered properly crossing pairs (`Y = 2X`).
-/

open Finset

namespace KT

/-- The number of quarter triangles of `o` in the unit square `s`. -/
def cntSq (o : Finset QTri) (s : Pt) : ℕ := (o.filter fun t => sqOf t = s).card

/-- The four quarter triangles of the unit square `s`. -/
def sqTris (s : Pt) : Finset QTri := (univ : Finset (Fin 4)).image fun k => (s.1, s.2, k)

lemma mem_sqTris {s : Pt} {t : QTri} : t ∈ sqTris s ↔ sqOf t = s := by
  obtain ⟨x, y, k⟩ := t
  simp only [sqTris, mem_image, mem_univ, true_and, sqOf]
  constructor
  · rintro ⟨k', h⟩; simp only [Prod.mk.injEq] at h; ext <;> simp [h.1, h.2.1]
  · intro h; exact ⟨k, by rw [← h]⟩

lemma filter_sqOf_eq (o : Finset QTri) (s : Pt) :
    o.filter (fun t => sqOf t = s) = o ∩ sqTris s := by
  ext t; simp [mem_sqTris]

lemma sum_sqTris (s : Pt) (f : QTri → ℤ) :
    ∑ t ∈ sqTris s, f t = ∑ k : Fin 4, f (s.1, s.2, k) := by
  rw [sqTris, sum_image]
  intro k _ k' _ h
  simpa using h

lemma card_sqTris (s : Pt) : (sqTris s).card = 4 := by
  rw [sqTris, card_image_of_injective _ (by intro k k' h; simpa using h)]
  simp

/-- The unit squares of the board `[0, n-1]²`. -/
def sqBoard (n : ℕ) : Finset Pt := Icc 0 ((n : ℤ) - 2) ×ˢ Icc 0 ((n : ℤ) - 2)

lemma sqOf_mem_sqBoard {n : ℕ} {t : QTri} (ht : t ∈ boardTris n) : sqOf t ∈ sqBoard n := by
  simp only [boardTris, mem_product, mem_Icc, mem_univ, and_true] at ht
  simp only [sqBoard, sqOf, mem_product, mem_Icc]
  omega

lemma sum_cntSq {n : ℕ} {o : Finset QTri} (ho : o ⊆ boardTris n) :
    ∑ s ∈ sqBoard n, cntSq o s = o.card := by
  rw [card_eq_sum_card_fiberwise (f := sqOf) (t := sqBoard n)
    (fun t ht => sqOf_mem_sqBoard (ho ht))]
  rfl

section Family

variable {ι : Type*} [Fintype ι] [DecidableEq ι] (a d : ι → Pt)

/-- The overlap of the tiles of edges `i` and `j`. -/
def ovl (i j : ι) : Finset QTri := tri (a i) (d i) ∩ tri (a j) (d j)

/-- The weight of the ordered pair `(i, j)` in the unit square `s`: `(2 / |o|) * |o ∩ s|`. -/
def pairW (i j : ι) (s : Pt) : ℕ :=
  (if (ovl a d i j).card = 1 then 2 else 1) * cntSq (ovl a d i j) s

/-- The square excess `beta = W - M + 4` (twice `halfBeta`). -/
def beta (s : Pt) : ℤ :=
  ((∑ p ∈ crossPairs a d, pairW a d p.1 p.2 s : ℕ) : ℤ) -
    ((∑ i, cntSq (tri (a i) (d i)) s : ℕ) : ℤ) + 4

lemma ovl_card_le (hd : ∀ i, d i ∈ knightVecs) (hdist : DistinctEdges a d) {i j : ι}
    (h : (i, j) ∈ crossPairs a d) : (ovl a d i j).card ≤ 2 := by
  have hij : i ≠ j := (mem_filter.1 h).2.1
  have := tri_inter_card_le (hd i) (hd j) (hdist i j hij)
  unfold ovl
  split_ifs at this <;> omega

lemma mem_crossPairs_of_ovl (hd : ∀ i, d i ∈ knightVecs) (hdist : DistinctEdges a d)
    {i j : ι} (hij : i ≠ j) (h : (ovl a d i j).Nonempty) : (i, j) ∈ crossPairs a d := by
  have := tri_inter_card_le (hd i) (hd j) (hdist i j hij)
  have h1 := h.card_pos
  unfold ovl at h1
  simp only [crossPairs, mem_filter, mem_univ, true_and]
  refine ⟨hij, ?_⟩
  by_contra hc
  simp only [hc, ite_false] at this
  omega

/-- **The local fact.** `Σ_k (m(s,k) - 1)² ≤ beta s`. -/
theorem beta_ge (hd : ∀ i, d i ∈ knightVecs) (hdist : DistinctEdges a d) (s : Pt) :
    ∑ k : Fin 4, ((mult a d (s.1, s.2, k) : ℤ) - 1) ^ 2 ≤ beta a d s := by
  set S := sqTris s with hS
  have h1 := sum_mult a d S
  have h2 := sum_mult_sq a d S
  -- the off-diagonal pairs
  have hoff : ∀ i j, (tri (a i) (d i) ∩ tri (a j) (d j) ∩ S).card ≤
      (if i = j then (tri (a i) (d i) ∩ S).card else 0) +
        (if (i, j) ∈ crossPairs a d then pairW a d i j s else 0) := by
    intro i j
    by_cases hij : i = j
    · subst hij; simp
    · simp only [hij, ite_false, zero_add]
      by_cases hne : (ovl a d i j ∩ S).Nonempty
      · have hcp := mem_crossPairs_of_ovl a d hd hdist hij
          (hne.mono inter_subset_left)
        simp only [hcp, ite_true, pairW, cntSq, filter_sqOf_eq, ← hS]
        unfold ovl
        split_ifs <;> omega
      · rw [not_nonempty_iff_eq_empty] at hne
        unfold ovl at hne
        simp [hne]
  have h3 := sum_le_sum fun i (_ : i ∈ univ) => sum_le_sum fun j (_ : j ∈ univ) => hoff i j
  simp only [sum_add_distrib, sum_ite_eq, mem_univ, ite_true] at h3
  have hW : ∑ i, ∑ j, (if (i, j) ∈ crossPairs a d then pairW a d i j s else 0) =
      ∑ p ∈ crossPairs a d, pairW a d p.1 p.2 s := by
    rw [← Fintype.sum_prod_type' (fun i j => if (i, j) ∈ crossPairs a d then pairW a d i j s
      else 0), ← sum_filter]
    simp
  rw [hW, ← h2] at h3
  have hM : ∑ i, cntSq (tri (a i) (d i)) s = ∑ t ∈ S, mult a d t := by
    rw [h1]; simp only [cntSq, filter_sqOf_eq, S]
  unfold beta
  rw [hM, ← sum_sqTris s (fun t => ((mult a d t : ℤ) - 1) ^ 2)]
  have e : ∑ t ∈ S, ((mult a d t : ℤ) - 1) ^ 2 =
      ∑ t ∈ S, ((mult a d t : ℤ) ^ 2) - 2 * ∑ t ∈ S, (mult a d t : ℤ) + 4 := by
    have h4 : (4 : ℤ) = ∑ t ∈ S, (1 : ℤ) := by
      rw [sum_const, card_sqTris]; simp
    rw [h4, mul_sum, ← sum_sub_distrib, ← sum_add_distrib]
    refine sum_congr rfl fun t _ => ?_
    ring
  rw [e]
  have h3' : ((∑ t ∈ S, mult a d t ^ 2 : ℕ) : ℤ) ≤
      ((∑ t ∈ S, mult a d t : ℕ) : ℤ) + ((∑ p ∈ crossPairs a d, pairW a d p.1 p.2 s : ℕ) : ℤ) := by
    rw [h1]; exact_mod_cast h3
  push_cast at h3' ⊢
  linarith

lemma beta_nonneg (hd : ∀ i, d i ∈ knightVecs) (hdist : DistinctEdges a d) (s : Pt) :
    0 ≤ beta a d s :=
  le_trans (sum_nonneg fun _ _ => sq_nonneg _) (beta_ge a d hd hdist s)

/-- **Integrality gap.** A square with a quarter of multiplicity `≠ 1` has `beta ≥ 2`. -/
theorem two_le_beta (hd : ∀ i, d i ∈ knightVecs) (hdist : DistinctEdges a d) (s : Pt)
    {k : Fin 4} (hk : mult a d (s.1, s.2, k) ≠ 1) : 2 ≤ beta a d s := by
  obtain ⟨t', ht', hsq, hm⟩ := two_bad a d hd hk
  obtain ⟨x', y', k'⟩ := t'
  simp only [sqOf, Prod.mk.injEq] at hsq
  obtain ⟨rfl, rfl⟩ := hsq
  have hkk : k' ≠ k := by intro h; apply ht'; rw [h]
  refine le_trans ?_ (beta_ge a d hd hdist s)
  have hpos : ∀ j : Fin 4, mult a d (s.1, s.2, j) ≠ 1 →
      1 ≤ ((mult a d (s.1, s.2, j) : ℤ) - 1) ^ 2 := by
    intro j hj
    have : ((mult a d (s.1, s.2, j) : ℤ) - 1) ≠ 0 := by omega
    have := pow_pos (abs_pos.2 this) 2
    rw [sq_abs] at this
    omega
  rw [← sum_erase_add _ _ (mem_univ k),
    ← sum_erase_add _ _ (mem_erase.2 ⟨hkk, mem_univ k'⟩)]
  have h0 := sum_nonneg (s := ((univ : Finset (Fin 4)).erase k).erase k')
    fun j _ => sq_nonneg ((mult a d (s.1, s.2, j) : ℤ) - 1)
  have := hpos k hk
  have := hpos k' hm
  linarith

/-- **Global identity (inequality form).** Over the `(n-1)²` squares of the board,
`Σ beta ≤ 2Y - 8n + 4`, where `Y` is the number of ordered properly crossing pairs. -/
theorem sum_beta_le (n : ℕ) (hd : ∀ i, d i ∈ knightVecs)
    (ha : ∀ i, 0 ≤ (a i).1 ∧ (a i).1 < n ∧ 0 ≤ (a i).2 ∧ (a i).2 < n)
    (hb : ∀ i, 0 ≤ (a i + d i).1 ∧ (a i + d i).1 < n ∧ 0 ≤ (a i + d i).2 ∧ (a i + d i).2 < n)
    (hdist : DistinctEdges a d) (hcard : Fintype.card ι = n * n) (hn : 1 ≤ n) :
    ∑ s ∈ sqBoard n, beta a d s ≤ 2 * ((crossPairs a d).card : ℤ) - 8 * n + 4 := by
  have hsub : ∀ i, tri (a i) (d i) ⊆ boardTris n := fun i =>
    tri_subset_boardTris n (hd i) (ha i) (hb i)
  -- the multiplicity part
  have hM : ∑ s ∈ sqBoard n, (∑ i, cntSq (tri (a i) (d i)) s) = 4 * (n * n) := by
    rw [sum_comm]
    simp only [sum_cntSq (hsub _), tri_card (hd _), sum_const, card_univ, hcard, smul_eq_mul]
    ring
  -- the pair part
  have hP : ∑ s ∈ sqBoard n, (∑ p ∈ crossPairs a d, pairW a d p.1 p.2 s) ≤
      2 * (crossPairs a d).card := by
    rw [sum_comm, card_eq_sum_ones, mul_sum]
    refine sum_le_sum fun p hp => ?_
    have hle := ovl_card_le a d hd hdist hp
    simp only [pairW, ← mul_sum]
    rw [sum_cntSq (o := ovl a d p.1 p.2) (by unfold ovl; exact inter_subset_left.trans (hsub p.1))]
    split_ifs <;> omega
  have hcardSq : (sqBoard n).card = (n - 1) * (n - 1) := by
    simp only [sqBoard, card_product, Int.card_Icc]
    rw [show ((n : ℤ) - 2 + 1 - 0) = ((n - 1 : ℕ) : ℤ) by push_cast [hn]; ring, Int.toNat_natCast]
  unfold beta
  rw [sum_add_distrib, sum_sub_distrib, ← Nat.cast_sum, ← Nat.cast_sum, hM, sum_const, hcardSq]
  have hP' : ((∑ s ∈ sqBoard n, ∑ p ∈ crossPairs a d, pairW a d p.1 p.2 s : ℕ) : ℤ) ≤
      2 * ((crossPairs a d).card : ℤ) := by exact_mod_cast hP
  have : (((n - 1) * (n - 1) : ℕ) : ℤ) = ((n : ℤ) - 1) * ((n : ℤ) - 1) := by
    push_cast [hn]; ring
  rw [nsmul_eq_mul, this]
  push_cast
  nlinarith

end Family

end KT
