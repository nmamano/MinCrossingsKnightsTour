import Ktlean.X5Strip
import Ktlean.Frames

/-!
# X5 Step 4: assembly by quarter turns

For a family of `n²` distinct knight edges in the board with degree two everywhere (`Good`):

* `quarter_bound`: the left strip (rows `2..n-4`) and the `c = ⌊(n-5)/2⌋` nested L-paths of the
  bottom-left corner give `2L - 6 + 2c + 2U - 2B ≤ Σ_Q beta`, where `U` counts the abnormal rows
  `n-4-i` (`i < c`) of the left strip and `B` the abnormal columns `2+i` of the bottom strip.
* The quarter turn maps the left strip to the bottom strip: `B(rot F) = U(F)`.
* Summing over the four quarter turns, the `U - B` terms cancel; the four regions are disjoint,
  so `8L - 24 + 8c ≤ Σ_board beta ≤ 2Y - 8n + 4`, and `10n ≤ Y + 46`.
-/

open Finset

namespace KT

lemma rotSq_injective (n : ℤ) : Function.Injective (rotSq n) := by
  intro p q h
  simp only [rotSq, Prod.mk.injEq] at h
  ext <;> omega

lemma det_rotPt (n : ℤ) (p q r : Pt) : det (rotPt n p) (rotPt n q) (rotPt n r) = det p q r := by
  simp only [det, rotPt]; ring

section Family

variable {ι : Type*} [Fintype ι] [DecidableEq ι]

/-- The hypotheses on a family: knight edges in the board, distinct, degree two everywhere. -/
structure Good (n : ℕ) (a d : ι → Pt) : Prop where
  hd : ∀ i, d i ∈ knightVecs
  ha : ∀ i, InBoard n (a i)
  hb : ∀ i, InBoard n (a i + d i)
  hdist : DistinctEdges a d
  hdeg : ∀ v, InBoard n v → deg a d v = 2

/-- The family turned by a quarter turn. -/
def rotA (n : ℕ) (a : ι → Pt) : ι → Pt := fun i => rotPt n (a i)

/-- The vectors turned by a quarter turn. -/
def rotD (d : ι → Pt) : ι → Pt := fun i => rotL (d i)

variable {n : ℕ} {a d : ι → Pt}

omit [DecidableEq ι] in
lemma Good.rot (h : Good n a d) : Good n (rotA n a) (rotD d) where
  hd i := rotL_mem (h.hd i)
  ha i := (h.ha i).rot
  hb i := by simp only [rotA, rotD, ← rotPt_add]; exact (h.hb i).rot
  hdist := DistinctEdges.rot a d h.hdist n
  hdeg v hv := by
    have hw : InBoard n (v.2, n - 1 - v.1) := by unfold InBoard at hv ⊢; simp only; omega
    have hv' : rotPt n (v.2, n - 1 - v.1) = v := by
      simp only [rotPt]; ext <;> simp
    rw [← hv']
    exact (deg_rot a d n _).trans (h.hdeg _ hw)

lemma crossPairs_rot : crossPairs (rotA n a) (rotD d) = crossPairs a d := by
  unfold crossPairs
  congr 1
  ext p
  simp only [rotA, rotD, ← rotPt_add, ProperCross, det_rotPt]

lemma beta_rot (h : Good n a d) (u : Pt) :
    beta (rotA n a) (rotD d) u = beta a d (u.2, n - 2 - u.1) := by
  have := beta_transport (a := a) (d := d) (rotA n a) (rotD d) (rotTri n) (rotTri_injective n)
    (rotSq n) (rotSq_injective n) (fun t => rfl) (fun i => tri_rot (h.hd i) n (a i))
    crossPairs_rot (u.2, n - 2 - u.1)
  rw [← this]
  congr 1
  simp only [rotSq]; ext <;> simp

omit [DecidableEq ι] in
lemma mult_rot (h : Good n a d) (t : QTri) : mult (rotA n a) (rotD d) (rotTri n t) = mult a d t :=
  mult_transport _ _ (rotTri n) (rotTri_injective n) (fun i => tri_rot (h.hd i) n (a i)) t

omit [DecidableEq ι] in
lemma abnB_rot (h : Good n a d) (k : ℤ) :
    abnB (rotA n a) (rotD d) k = abnL a d (n - 2 - k) := by
  have e : ∀ (x : ℤ) (q : Fin 4), ((k, x, q + 1) : QTri) = rotTri n (x, n - 2 - k, q) := by
    intro x q; simp only [rotTri]; ext <;> simp
  have h0 : ((k, (0 : ℤ), (0 : Fin 4)) : QTri) = (k, 0, (3 : Fin 4) + 1) := rfl
  have h2 : ((k, (0 : ℤ), (2 : Fin 4)) : QTri) = (k, 0, (1 : Fin 4) + 1) := rfl
  have h0' : ((k, (1 : ℤ), (0 : Fin 4)) : QTri) = (k, 1, (3 : Fin 4) + 1) := rfl
  have h2' : ((k, (1 : ℤ), (2 : Fin 4)) : QTri) = (k, 1, (1 : Fin 4) + 1) := rfl
  unfold abnB abnL FB5 FL5
  rw [h0, h2, h0', h2', e, e, e, e, mult_rot h, mult_rot h, mult_rot h, mult_rot h]

/-! ### One quarter -/

/-- The left strip squares. -/
def Qs (L : ℕ) : Finset Pt :=
  (range L).image (fun i : ℕ => ((0 : ℤ), 2 + (i : ℤ))) ∪
    (range L).image (fun i : ℕ => ((1 : ℤ), 2 + (i : ℤ)))

/-- The corner squares: the L-paths `P_2, …, P_{c+1}`. -/
def Qc (c : ℕ) : Finset Pt := (range c).biUnion fun i => Lpath ((2 + i : ℕ) : ℤ)

lemma mem_Qs {L : ℕ} {s : Pt} :
    s ∈ Qs L ↔ (s.1 = 0 ∨ s.1 = 1) ∧ 2 ≤ s.2 ∧ s.2 < 2 + L := by
  obtain ⟨x, y⟩ := s
  simp only [Qs, mem_union, mem_image, mem_range, Prod.mk.injEq]
  constructor
  · rintro (⟨i, hi, rfl, rfl⟩ | ⟨i, hi, rfl, rfl⟩) <;> omega
  · rintro ⟨hx | hx, h1, h2⟩
    · left; exact ⟨(y - 2).toNat, by omega, hx.symm, by omega⟩
    · right; exact ⟨(y - 2).toNat, by omega, hx.symm, by omega⟩

lemma mem_Qc {c : ℕ} {s : Pt} :
    s ∈ Qc c ↔ 2 ≤ s.1 ∧ s.1 < 2 + c ∧ 2 ≤ s.2 ∧ s.2 < 2 + c := by
  obtain ⟨x, y⟩ := s
  simp only [Qc, mem_biUnion, mem_range, Lpath, mem_filter, mem_product, mem_Icc]
  push_cast
  constructor
  · rintro ⟨i, hi, ⟨⟨h1, h2⟩, h3, h4⟩, h5⟩; omega
  · rintro ⟨h1, h2, h3, h4⟩
    rcases le_total x y with hxy | hxy
    · exact ⟨(y - 2).toNat, by omega, ⟨⟨h1, by omega⟩, h3, by omega⟩, by omega⟩
    · exact ⟨(x - 2).toNat, by omega, ⟨⟨h1, by omega⟩, h3, by omega⟩, by omega⟩

lemma sum_Qs (L : ℕ) (f : Pt → ℤ) :
    ∑ s ∈ Qs L, f s = ∑ i ∈ range L, (f (0, 2 + i) + f (1, 2 + i)) := by
  unfold Qs
  rw [sum_union, sum_image, sum_image, sum_add_distrib]
  · intro i _ j _ h; simp only [Prod.mk.injEq] at h; omega
  · intro i _ j _ h; simp only [Prod.mk.injEq] at h; omega
  · rw [disjoint_left]
    intro s h1 h2
    simp only [mem_image] at h1 h2
    obtain ⟨i, -, rfl⟩ := h1; obtain ⟨j, -, h⟩ := h2
    simp [Prod.ext_iff] at h

lemma sum_Qc (c : ℕ) (f : Pt → ℤ) :
    ∑ s ∈ Qc c, f s = ∑ i ∈ range c, ∑ s ∈ Lpath ((2 + i : ℕ) : ℤ), f s := by
  unfold Qc
  rw [sum_biUnion]
  intro i _ j _ hij
  simp only [Function.onFun]
  rw [disjoint_left]
  intro s h1 h2
  simp only [Lpath, mem_filter, mem_product, mem_Icc] at h1 h2
  push_cast at h1 h2
  apply hij
  omega

/-- **One quarter.** -/
theorem quarter_bound (h : Good n a d) (hn : 8 ≤ n) :
    2 * ((n - 5 : ℕ) : ℤ) - 6 + 2 * (((n - 5) / 2 : ℕ) : ℤ) +
      2 * ∑ i ∈ range ((n - 5) / 2), abnL a d (n - 4 - i) -
      2 * ∑ i ∈ range ((n - 5) / 2), abnB a d (2 + i) ≤
      ∑ s ∈ Qs (n - 5) ∪ Qc ((n - 5) / 2), beta a d s := by
  set L := n - 5
  set c := (n - 5) / 2
  have hpos : ∀ i, 0 ≤ (a i).1 ∧ 0 ≤ (a i).2 ∧ 0 ≤ (a i + d i).1 ∧ 0 ≤ (a i + d i).2 :=
    fun i => ⟨(h.ha i).1, (h.ha i).2.2.1, (h.hb i).1, (h.hb i).2.2.1⟩
  have hx : ∀ i, 0 ≤ (a i).1 ∧ 0 ≤ (a i + d i).1 := fun i => ⟨(hpos i).1, (hpos i).2.2.1⟩
  -- the strip
  have hS := strip_sum h.hd h.hdist hx L (fun i hi => ⟨h.hdeg _ (by
    unfold InBoard; simp only; omega), h.hdeg _ (by unfold InBoard; simp only; omega)⟩)
  -- the corners
  have hC : ∀ i ∈ range c, 2 ≤ ∑ s ∈ Lpath ((2 + i : ℕ) : ℤ), beta a d s +
      2 * abnL a d ((2 + i : ℕ) : ℤ) + 2 * abnB a d ((2 + i : ℕ) : ℤ) := by
    intro i hi
    rw [mem_range] at hi
    exact corner_beta a d h.hd h.hdist hpos (2 + i) (by omega) (fun v hv => h.hdeg v (by
      simp only [box, mem_product, mem_Icc] at hv
      unfold InBoard; push_cast at hv; omega))
  have hC' := sum_le_sum hC
  simp only [sum_const, card_range, nsmul_eq_mul, sum_add_distrib, ← mul_sum] at hC'
  push_cast at hC'
  -- the abnormal rows of the strip: two disjoint index sets
  have hA : ∑ i ∈ range c, abnL a d (2 + i) + ∑ i ∈ range c, abnL a d (n - 4 - i) ≤
      ∑ i ∈ range L, abnL a d (2 + i) := by
    have e : ∑ i ∈ range c, abnL a d (n - 4 - i) =
        ∑ j ∈ (range c).image (fun i => L - 1 - i), abnL a d (2 + j) := by
      rw [sum_image (by intro i hi j hj e; simp only [mem_coe, mem_range] at hi hj e; omega)]
      refine sum_congr rfl fun i hi => ?_
      rw [mem_range] at hi
      congr 1
      have : ((L - 1 - i : ℕ) : ℤ) = (n : ℤ) - 6 - i := by omega
      rw [this]; ring
    rw [e, ← sum_union]
    · apply sum_le_sum_of_subset_of_nonneg
      · intro j hj
        simp only [mem_union, mem_range, mem_image] at hj ⊢
        omega
      · intro j _ _; exact abnL_nonneg a d _
    · rw [disjoint_left]
      intro j h1 h2
      simp only [mem_range, mem_image] at h1 h2
      omega
  rw [sum_union]
  · rw [sum_Qs, sum_Qc]
    push_cast at hS hC' ⊢
    linarith
  · rw [disjoint_left]
    intro s h1 h2
    rw [mem_Qs] at h1; rw [mem_Qc] at h2; omega

/-! ### The four quarters -/

/-- The squares of quarter `j` in the coordinates of the original family. -/
def tau (n : ℤ) : ℕ → Pt → Pt
  | 0, s => s
  | 1, s => (s.2, n - 2 - s.1)
  | 2, s => (n - 2 - s.1, n - 2 - s.2)
  | _, s => (n - 2 - s.2, s.1)

lemma tau_injective (n : ℤ) (j : ℕ) : Function.Injective (tau n j) := by
  intro p q hpq
  rcases j with _ | _ | _ | j <;> simp only [tau, Prod.mk.injEq] at hpq <;>
    first | exact hpq | (ext <;> omega)

/-- **Main counting theorem for families.** -/
theorem ten_mul_le_crossPairs (h : Good n a d) (hcard : Fintype.card ι = n * n) (hn : 8 ≤ n) :
    10 * (n : ℤ) ≤ (crossPairs a d).card + 46 := by
  -- the four families
  have h1 := h.rot
  have h2 := h1.rot
  have h3 := h2.rot
  have h4a : rotA n (rotA n (rotA n (rotA n a))) = a := by
    funext i; simp only [rotA, rotPt]; ext <;> simp
  have h4d : rotD (rotD (rotD (rotD d))) = d := by
    funext i; simp only [rotD, rotL]; ext <;> simp
  have q0 := quarter_bound h hn
  have q1 := quarter_bound h1 hn
  have q2 := quarter_bound h2 hn
  have q3 := quarter_bound h3 hn
  set L := n - 5
  set c := (n - 5) / 2
  set Q := Qs L ∪ Qc c
  -- the boundary terms cancel
  have b1 : ∀ {a' d' : ι → Pt}, Good n a' d' → ∑ i ∈ range c, abnB (rotA n a') (rotD d') (2 + i) =
      ∑ i ∈ range c, abnL a' d' (n - 4 - i) := by
    intro a' d' h'
    refine sum_congr rfl fun i _ => ?_
    rw [abnB_rot h']; congr 1; ring
  have b0 := b1 h3
  rw [h4a, h4d] at b0
  rw [b0] at q0
  rw [b1 h] at q1
  rw [b1 h1] at q2
  rw [b1 h2] at q3
  -- the regions in the original coordinates
  have hb1 : ∀ u, beta (rotA n a) (rotD d) u = beta a d (tau n 1 u) := fun u => beta_rot h u
  have hb2 : ∀ u, beta (rotA n (rotA n a)) (rotD (rotD d)) u = beta a d (tau n 2 u) := by
    intro u; rw [beta_rot h1, hb1]; exact congrArg (beta a d) (by ext <;> simp [tau])
  have hb3 : ∀ u, beta (rotA n (rotA n (rotA n a))) (rotD (rotD (rotD d))) u =
      beta a d (tau n 3 u) := by
    intro u; rw [beta_rot h2, hb2]; exact congrArg (beta a d) (by ext <;> simp [tau])
  have reg : ∀ j, ∑ s ∈ Q, beta a d (tau n j s) = ∑ u ∈ Q.image (tau n j), beta a d u :=
    fun j => (sum_image fun x _ y _ e => tau_injective n j e).symm
  have t0 : ∑ s ∈ Q, beta a d s = ∑ u ∈ Q.image (tau n 0), beta a d u := reg 0
  simp only [hb1] at q1
  simp only [hb2] at q2
  simp only [hb3] at q3
  rw [reg 1] at q1
  rw [reg 2] at q2
  rw [reg 3] at q3
  rw [t0] at q0
  -- the four regions are disjoint and lie in the board
  have hL : (L : ℤ) = n - 5 := by omega
  have hc2 : 2 * (c : ℤ) ≤ L := by omega
  have hc1 : (L : ℤ) ≤ 2 * c + 1 := by omega
  have memQ : ∀ s ∈ Q, ((s.1 = 0 ∨ s.1 = 1) ∧ 2 ≤ s.2 ∧ s.2 < 2 + L) ∨
      (2 ≤ s.1 ∧ s.1 < 2 + c ∧ 2 ≤ s.2 ∧ s.2 < 2 + c) := by
    intro s hs
    rcases mem_union.1 hs with hs | hs
    · exact Or.inl (mem_Qs.1 hs)
    · exact Or.inr (mem_Qc.1 hs)
  have disj : ∀ j k, j < 4 → k < 4 → j ≠ k →
      Disjoint (Q.image (tau n j)) (Q.image (tau n k)) := by
    intro j k hj hk hjk
    rw [disjoint_left]
    intro u h1 h2
    obtain ⟨s, hs, rfl⟩ := mem_image.1 h1
    obtain ⟨s', hs', he⟩ := mem_image.1 h2
    have m1 := memQ s hs
    have m2 := memQ s' hs'
    interval_cases j <;> interval_cases k <;> simp only [tau, Prod.ext_iff] at he <;> omega
  have sub : ∀ j, Q.image (tau n j) ⊆ sqBoard n := by
    intro j u hu
    obtain ⟨s, hs, rfl⟩ := mem_image.1 hu
    have m := memQ s hs
    simp only [sqBoard, mem_product, mem_Icc]
    rcases j with _ | _ | _ | j <;> simp only [tau] <;> omega
  have hsum : ∑ u ∈ Q.image (tau n 0), beta a d u + ∑ u ∈ Q.image (tau n 1), beta a d u +
      ∑ u ∈ Q.image (tau n 2), beta a d u + ∑ u ∈ Q.image (tau n 3), beta a d u ≤
      ∑ u ∈ sqBoard n, beta a d u := by
    rw [← sum_union (disj 0 1 (by omega) (by omega) (by omega)),
      ← sum_union (disjoint_union_left.2 ⟨disj 0 2 (by omega) (by omega) (by omega),
        disj 1 2 (by omega) (by omega) (by omega)⟩),
      ← sum_union (disjoint_union_left.2 ⟨disjoint_union_left.2
        ⟨disj 0 3 (by omega) (by omega) (by omega), disj 1 3 (by omega) (by omega) (by omega)⟩,
        disj 2 3 (by omega) (by omega) (by omega)⟩)]
    apply sum_le_sum_of_subset_of_nonneg
    · exact union_subset (union_subset (union_subset (sub 0) (sub 1)) (sub 2)) (sub 3)
    · intro u _ _; exact beta_nonneg a d h.hd h.hdist u
  have hY := sum_beta_le a d n h.hd h.ha h.hb h.hdist hcard (by omega)
  linarith

end Family

end KT
