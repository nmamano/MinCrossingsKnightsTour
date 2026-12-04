import Ktlean.X5Beta

/-!
# X5 Step 3: the mod-3 corner charge

Box `B = [0, k]²` (`k ≥ 2`). Let `c = χ(0, k)`. The closed-loop identity `three_dvd_sum_bdry` and
the flux identity `flux_eq` give, mod 3, with `m` the multiplicity of quarter triangles:

  `(1 + c) + c (F_L(k) + 2) + c (F_B(k) + 2) + Σ_{γ₃} ω ≡ 0`,

where `F_L(k) = m(0,k,W) - m(0,k,E) - m(1,k,W) + m(1,k,E)` (left strip, row `k`),
`F_B(k) = m(k,0,S) - m(k,0,N) - m(k,1,S) + m(k,1,N)` (bottom strip, column `k`), and `γ₃` are the
boundary steps beside the squares of the L-path `P_k = {s ∈ [2,k]² : max s = k}`. If all quarters
of `P_k` have multiplicity one, then `Σ_{γ₃} ω ≡ 0`, and `F_L ≡ F_B ≡ 2` gives `1 + 9c ≡ 0`: false.

Conclusion (`corner_beta`): `Σ_{s ∈ P_k} beta s + 2 abnL(k) + 2 abnB(k) ≥ 2`.
-/

open Finset

namespace KT

/-- The L-path of unit squares `P_k = {(k, y) : 2 ≤ y ≤ k} ∪ {(x, k) : 2 ≤ x < k}`. -/
def Lpath (k : ℤ) : Finset Pt := (Icc 2 k ×ˢ Icc 2 k).filter fun s => s.1 = k ∨ s.2 = k

/-- The end steps of the box boundary (top steps at `x = 0, 1, 2`, right steps at `y = 0, 1, 2`). -/
def E6 (k : ℤ) : Finset GridEdge :=
  {((0, k), true), ((1, k), true), ((2, k), true), ((k, 0), false), ((k, 1), false),
    ((k, 2), false)}

/-- The other steps of the interior path (top steps at `x = 3..k`, right steps at `y = 3..k`). -/
def G3 (k : ℤ) : Finset GridEdge :=
  ((Icc 3 k).image fun x => ((x, k), true)) ∪ ((Icc 3 k).image fun y => ((k, y), false))

lemma bdry_box_E6 {k : ℤ} (hk : 2 ≤ k) :
    bdry (box k) = outerSteps k ∪ E6 k ∪ G3 k := by
  ext ⟨⟨x, y⟩, v⟩
  rw [mem_bdry]
  cases v <;> simp [box, outerSteps, E6, G3, dirOf, Prod.ext_iff] <;> omega

lemma disjoint_E6 {k : ℤ} (hk : 2 ≤ k) :
    Disjoint (outerSteps k ∪ E6 k) (G3 k) ∧ Disjoint (outerSteps k) (E6 k) := by
  constructor <;> rw [disjoint_left] <;> rintro ⟨⟨x, y⟩, v⟩ h1 h2 <;> cases v <;>
    simp [outerSteps, E6, G3, Prod.ext_iff] at h1 h2 <;> omega

section Family

variable {ι : Type*} [Fintype ι] (a d : ι → Pt)

/-- The left strip end value at row `r`. -/
def FL5 (r : ℤ) : ℤ :=
  (mult a d (0, r, 3) : ℤ) - mult a d (0, r, 1) - mult a d (1, r, 3) + mult a d (1, r, 1)

/-- The bottom strip end value at column `c` (the transpose of `FL5`). -/
def FB5 (c : ℤ) : ℤ :=
  (mult a d (c, 0, 0) : ℤ) - mult a d (c, 0, 2) - mult a d (c, 1, 0) + mult a d (c, 1, 2)

/-- Row `r` of the left strip is abnormal: `F_L(r) ≢ 2 (mod 3)`. -/
def abnL (r : ℤ) : ℤ := if FL5 a d r % 3 = 2 then 0 else 1

/-- Column `c` of the bottom strip is abnormal: `F_B(c) ≢ 2 (mod 3)`. -/
def abnB (c : ℤ) : ℤ := if FB5 a d c % 3 = 2 then 0 else 1

lemma abnL_nonneg (r : ℤ) : 0 ≤ abnL a d r := by unfold abnL; split_ifs <;> omega
lemma abnB_nonneg (c : ℤ) : 0 ≤ abnB a d c := by unfold abnB; split_ifs <;> omega

/-- No tile of an edge in the quadrant `x, y ≥ 0` has a quarter triangle at `x = -1` or
`y = -1`. -/
lemma mult_neg_zero (hd : ∀ i, d i ∈ knightVecs)
    (hpos : ∀ i, 0 ≤ (a i).1 ∧ 0 ≤ (a i).2 ∧ 0 ≤ (a i + d i).1 ∧ 0 ≤ (a i + d i).2)
    (t : QTri) (ht : t.1 = -1 ∨ t.2.1 = -1) : mult a d t = 0 := by
  unfold mult
  rw [card_eq_zero, filter_eq_empty_iff]
  intro i _ hi
  have hb := mem_tri_bounds (hd i) hi
  have hp := hpos i
  simp only [Prod.fst_add, Prod.snd_add] at hp
  have h1 : min 0 (d i).1 = 0 ∨ min 0 (d i).1 = (d i).1 := min_choice _ _
  have h2 : min 0 (d i).2 = 0 ∨ min 0 (d i).2 = (d i).2 := min_choice _ _
  omega

/-- `ω = flux + χ` in terms of the multiplicities beside `q`. -/
lemma omega_eq (hd : ∀ i, d i ∈ knightVecs) (q : GridEdge) :
    flux a d q + chi q.1 = chi q.1 * ((mult a d (nearLo q) : ℤ) + mult a d (nearHi q) + 1) -
      3 * (chi q.1 * shortCount a d q) := by
  rw [flux_eq a d hd]; ring

/-- The outer steps carry `1 + χ(0, k)`. -/
lemma outer_sum (hd : ∀ i, d i ∈ knightVecs)
    (hpos : ∀ i, 0 ≤ (a i).1 ∧ 0 ≤ (a i).2 ∧ 0 ≤ (a i + d i).1 ∧ 0 ≤ (a i + d i).2) (k : ℕ) :
    2 * ∑ q ∈ outerSteps k, eps (box k) q * (flux a d q + chi q.1) = 2 * (1 + chi (0, k)) := by
  have hflux : ∀ q ∈ outerSteps k, flux a d q = 0 := fun q hq =>
    sum_eq_zero fun i _ => flux1_outer (hd i) ⟨(hpos i).1, (hpos i).2.1⟩
      ⟨(hpos i).2.2.1, (hpos i).2.2.2⟩ hq
  rw [sum_congr rfl fun q hq => by rw [hflux q hq, zero_add]]
  unfold outerSteps
  rw [sum_union]
  · rw [sum_image (by intro x _ y _ h; simpa using h),
      sum_image (by intro x _ y _ h; simpa using h)]
    have e1 : ∀ y ∈ Icc (0 : ℤ) k, eps (box k) ((-1, y), false) * chi ((-1, y), false).1 =
        chi (0, y) := by
      intro y _; simp [eps, box, chi]; split_ifs <;> omega
    have e2 : ∀ x ∈ Icc (0 : ℤ) k, eps (box k) ((x, -1), true) * chi ((x, -1), true).1 =
        chi (x, 0) := by
      intro x _; simp [eps, box, chi]; split_ifs <;> omega
    rw [sum_congr rfl e1, sum_congr rfl e2, mul_add, two_mul_sum_chi_col, two_mul_sum_chi_row]
    ring
  · rw [disjoint_left]; intro q h1 h2
    simp only [mem_image] at h1 h2
    obtain ⟨y, -, rfl⟩ := h1; obtain ⟨x, -, h⟩ := h2; simp [Prod.ext_iff] at h

/-- **The mod-3 corner lemma.** With degree two on `[0, k]²`, all quarters of the L-path `P_k`
of multiplicity one, and both strip ends normal (`F_L(k) ≡ F_B(k) ≡ 2 mod 3`): contradiction. -/
theorem corner_mod3 (hd : ∀ i, d i ∈ knightVecs)
    (hpos : ∀ i, 0 ≤ (a i).1 ∧ 0 ≤ (a i).2 ∧ 0 ≤ (a i + d i).1 ∧ 0 ≤ (a i + d i).2)
    (k : ℕ) (hk : 2 ≤ k) (hdeg : ∀ v ∈ box k, deg a d v = 2)
    (hP : ∀ s ∈ Lpath k, ∀ j : Fin 4, mult a d (s.1, s.2, j) = 1)
    (hL : FL5 a d k % 3 = 2) (hB : FB5 a d k % 3 = 2) : False := by
  have hk2 : (2 : ℤ) ≤ k := by exact_mod_cast hk
  have h0 := three_dvd_sum_bdry a d hd (box k) hdeg
  obtain ⟨dj1, dj2⟩ := disjoint_E6 hk2
  rw [bdry_box_E6 hk2, sum_union dj1, sum_union dj2] at h0
  have hO := outer_sum a d hd hpos k
  -- the steps of `G3`
  have hG : (3 : ℤ) ∣ ∑ q ∈ G3 k, eps (box k) q * (flux a d q + chi q.1) := by
    refine dvd_sum fun q hq => dvd_mul_of_dvd_right ?_ _
    apply three_dvd_flux_add_chi a d hd
    · simp only [G3, mem_union, mem_image, mem_Icc] at hq
      rcases hq with ⟨x, hx, rfl⟩ | ⟨y, hy, rfl⟩
      · exact hP (x - 1, k) (by simp [Lpath]; omega) 1
      · exact hP (k, y - 1) (by simp [Lpath]; omega) 2
    · simp only [G3, mem_union, mem_image, mem_Icc] at hq
      rcases hq with ⟨x, hx, rfl⟩ | ⟨y, hy, rfl⟩
      · exact hP (x, k) (by simp [Lpath]; omega) 3
      · exact hP (k, y) (by simp [Lpath]; omega) 0
  -- the six end steps
  have hz1 := mult_neg_zero a d hd hpos (-1, (k : ℤ), 1) (Or.inl rfl)
  have hz2 := mult_neg_zero a d hd hpos ((k : ℤ), -1, 2) (Or.inr rfl)
  have hm1 := hP (2, k) (by simp [Lpath]; omega) 3
  have hm2 := hP (k, 2) (by simp [Lpath]; omega) 0
  have hE : ∑ q ∈ E6 k, eps (box k) q * (flux a d q + chi q.1) =
      ∑ q ∈ E6 k, (chi q.1 * ((mult a d (nearLo q) : ℤ) + mult a d (nearHi q) + 1) -
        3 * (chi q.1 * shortCount a d q)) := by
    refine sum_congr rfl fun q hq => ?_
    have he : eps (box k) q = 1 := by
      simp only [E6, mem_insert, mem_singleton] at hq
      rcases hq with rfl | rfl | rfl | rfl | rfl | rfl <;> simp [eps, box] <;> omega
    rw [he, one_mul, omega_eq a d hd]
  rw [hE, sum_sub_distrib, ← mul_sum] at h0
  set c := chi (0, (k : ℤ))
  have hc1 : chi (1, (k : ℤ)) = -c := by simp only [c, chi]; split_ifs <;> omega
  have hc2 : chi (2, (k : ℤ)) = c := by simp only [c, chi]; split_ifs <;> omega
  have hc3 : chi ((k : ℤ), 0) = c := by simp only [c, chi]; split_ifs <;> omega
  have hc4 : chi ((k : ℤ), 1) = -c := by simp only [c, chi]; split_ifs <;> omega
  have hc5 : chi ((k : ℤ), 2) = c := by simp only [c, chi]; split_ifs <;> omega
  have hsum : ∑ q ∈ E6 k, chi q.1 * ((mult a d (nearLo q) : ℤ) + mult a d (nearHi q) + 1) =
      c * (FL5 a d k + 2) + c * (FB5 a d k + 2) := by
    unfold E6
    rw [sum_insert (by simp [Prod.ext_iff]), sum_insert (by simp [Prod.ext_iff]),
      sum_insert (by simp [Prod.ext_iff]), sum_insert (by simp [Prod.ext_iff]),
      sum_insert (by simp [Prod.ext_iff]), sum_singleton]
    simp only [nearLo, nearHi, ite_true, ite_false, Bool.false_eq_true, hc1, hc2, hc3, hc4, hc5]
    simp only [show (0 : ℤ) - 1 = -1 by norm_num, show (1 : ℤ) - 1 = 0 by norm_num,
      show (2 : ℤ) - 1 = 1 by norm_num, hz1, hz2, hm1, hm2, FL5, FB5]
    push_cast
    ring
  rw [hsum] at h0
  set O := ∑ q ∈ outerSteps k, eps (box k) q * (flux a d q + chi q.1)
  set G := ∑ q ∈ G3 k, eps (box k) q * (flux a d q + chi q.1)
  set S := ∑ q ∈ E6 k, 3 * (chi q.1 * shortCount a d q)
  have hS : (3 : ℤ) ∣ S := dvd_sum fun q _ => dvd_mul_right _ _
  have hcc : c = 1 ∨ c = -1 := by simp only [c, chi]; split_ifs <;> simp
  obtain ⟨u, hu⟩ := h0
  obtain ⟨v, hv⟩ := hG
  obtain ⟨w, hw⟩ := hS
  rcases hcc with h | h <;> rw [h] at hO hu <;> omega

variable [DecidableEq ι]

/-- **Corner charge (`halfBeta` form, doubled).** With degree two on `[0, k]²`:
`Σ_{s ∈ P_k} beta s + 2 abnL(k) + 2 abnB(k) ≥ 2`. -/
theorem corner_beta (hd : ∀ i, d i ∈ knightVecs) (hdist : DistinctEdges a d)
    (hpos : ∀ i, 0 ≤ (a i).1 ∧ 0 ≤ (a i).2 ∧ 0 ≤ (a i + d i).1 ∧ 0 ≤ (a i + d i).2)
    (k : ℕ) (hk : 2 ≤ k) (hdeg : ∀ v ∈ box k, deg a d v = 2) :
    2 ≤ ∑ s ∈ Lpath k, beta a d s + 2 * abnL a d k + 2 * abnB a d k := by
  have h0 : 0 ≤ ∑ s ∈ Lpath k, beta a d s := sum_nonneg fun s _ => beta_nonneg a d hd hdist s
  have hL0 := abnL_nonneg a d k
  have hB0 := abnB_nonneg a d k
  by_cases h : ∃ s ∈ Lpath k, ∃ j : Fin 4, mult a d (s.1, s.2, j) ≠ 1
  · obtain ⟨s, hs, j, hj⟩ := h
    have h2 := two_le_beta a d hd hdist s hj
    have := single_le_sum (f := fun s => beta a d s) (fun s _ => beta_nonneg a d hd hdist s) hs
    omega
  · push Not at h
    by_contra hlt
    have hL : FL5 a d k % 3 = 2 := by
      by_contra hne; simp only [abnL, hne, ite_false] at hlt; omega
    have hB : FB5 a d k % 3 = 2 := by
      by_contra hne; simp only [abnB, hne, ite_false] at hlt; omega
    exact corner_mod3 a d hd hpos k hk hdeg h hL hB

end Family

end KT
