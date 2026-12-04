import Ktlean.X5Corner
import Ktlean.X5Cert

/-!
# X5 Step 2: the width-2 left strip

Every knight edge is stored in canonical form `(lower end point, upward vector)` (`cform`).
`pres g` counts the edges of the family with canonical form `g` (0 or 1 for distinct edges).

At row `r` of the left strip (squares `(0, r)` and `(1, r)`), the twelve cost segments `seg12`
(V0..V3, H0..H3, W0..W3, in coordinates `(x, y - r)`) are the only edges whose tiles meet the two
squares, and the degree of the strip points `(0, r)`, `(1, r)` is a sum over the cost segments and
the five segments `segD` (D0..D4). So `beta(0,r) + beta(1,r)`, `abnL r` and the degree condition
are functions of 17 bits, and the kernel-checked certificate `cert_le` applies.

* `beta_transport`: `beta` is invariant under a map of quarter triangles that maps tiles to tiles
  and keeps the crossing pairs (used for translations here and for rotations in the assembly).
* `strip_sum`: `2L - 6 + 2 Σ abnL ≤ Σ_{r=2}^{L+1} (beta(0,r) + beta(1,r))`.
-/

open Finset

namespace KT

/-- The four upward knight vectors. -/
def upVecs : Finset Pt := {(1, 2), (-1, 2), (2, 1), (-2, 1)}

lemma upVecs_sub : upVecs ⊆ knightVecs := by decide

/-- The canonical form of the knight edge from `p` to `p + d`: lower end point, upward vector. -/
def cform (p d : Pt) : Pt × Pt := if 0 < d.2 then (p, d) else (p + d, -d)

/-- The tile of a canonical segment. -/
def segT (g : Pt × Pt) : Finset QTri := tri g.1 g.2

lemma tri0_neg_shift : ∀ d ∈ knightVecs, (tri0 (-d)).image (shift d) = tri0 d := by decide

lemma tri_flip {d : Pt} (hd : d ∈ knightVecs) (p : Pt) : tri (p + d) (-d) = tri p d := by
  rw [tri, tri, ← tri0_neg_shift d hd, image_image]
  congr 1
  funext t
  simp only [Function.comp_def, shift, Prod.fst_add, Prod.snd_add]
  refine Prod.ext ?_ (Prod.ext ?_ rfl) <;> simp only <;> ring

lemma segT_cform {d : Pt} (hd : d ∈ knightVecs) (p : Pt) : segT (cform p d) = tri p d := by
  unfold cform segT
  split_ifs
  · rfl
  · exact tri_flip hd p

lemma cform_snd {d : Pt} (hd : d ∈ knightVecs) (p : Pt) : (cform p d).2 ∈ upVecs := by
  simp only [knightVecs, mem_insert, mem_singleton] at hd
  rcases hd with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> simp [cform, upVecs]

lemma cform_ends (p d : Pt) :
    ((cform p d).1 = p ∧ (cform p d).1 + (cform p d).2 = p + d) ∨
      ((cform p d).1 = p + d ∧ (cform p d).1 + (cform p d).2 = p) := by
  unfold cform
  split_ifs
  · exact Or.inl ⟨rfl, rfl⟩
  · exact Or.inr ⟨rfl, by simp⟩

lemma cform_sub (p d t : Pt) : cform (p - t) d = ((cform p d).1 - t, (cform p d).2) := by
  unfold cform
  split_ifs
  · rfl
  · simp only [Prod.mk.injEq, and_true]; abel

/-- The weight of the ordered pair of canonical segments `(g, h)` in the square `s`. -/
def PWc (g h : Pt × Pt) (s : Pt) : ℕ :=
  (if (segT g ∩ segT h).card = 1 then 2 else 1) * cntSq (segT g ∩ segT h) s

lemma cntSq_image (o : Finset QTri) (φ : QTri → QTri) (hφ : Function.Injective φ)
    (ψ : Pt → Pt) (hψ : Function.Injective ψ) (hsq : ∀ t, sqOf (φ t) = ψ (sqOf t)) (s : Pt) :
    cntSq (o.image φ) (ψ s) = cntSq o s := by
  unfold cntSq
  rw [← card_image_of_injective (o.filter fun t => sqOf t = s) hφ]
  congr 1
  ext t
  simp only [mem_filter]
  constructor
  · rintro ⟨h1, h2⟩
    obtain ⟨u, hu, rfl⟩ := mem_image.1 h1
    exact mem_image.2 ⟨u, mem_filter.2 ⟨hu, hψ (by rw [← hsq]; exact h2)⟩, rfl⟩
  · intro h
    obtain ⟨u, hu, rfl⟩ := mem_image.1 h
    rw [mem_filter] at hu
    exact ⟨mem_image_of_mem _ hu.1, by rw [hsq, hu.2]⟩

section Family

variable {ι : Type*} [Fintype ι] (a d : ι → Pt)

/-- The canonical form of edge `i`. -/
def cseg (i : ι) : Pt × Pt := cform (a i) (d i)

/-- The number of edges with canonical form `g`. -/
def pres (g : Pt × Pt) : ℕ := (univ.filter fun i => cseg a d i = g).card

omit [Fintype ι] in
lemma cseg_inj (hdist : DistinctEdges a d) {i j : ι} (h : cseg a d i = cseg a d j) : i = j := by
  by_contra hij
  apply hdist i j hij
  have ei := cform_ends (a i) (d i)
  have ej := cform_ends (a j) (d j)
  unfold cseg at h
  rw [h] at ei
  rcases ei with ⟨e1, e2⟩ | ⟨e1, e2⟩ <;> rcases ej with ⟨f1, f2⟩ | ⟨f1, f2⟩
  · exact Or.inl ⟨e1.symm.trans f1, e2.symm.trans f2⟩
  · exact Or.inr ⟨e1.symm.trans f1, e2.symm.trans f2⟩
  · exact Or.inr ⟨e2.symm.trans f2, e1.symm.trans f1⟩
  · exact Or.inl ⟨e2.symm.trans f2, e1.symm.trans f1⟩

lemma pres_le_one (hdist : DistinctEdges a d) (g : Pt × Pt) : pres a d g ≤ 1 := by
  unfold pres
  refine card_le_one.2 fun i hi j hj => cseg_inj a d hdist ?_
  rw [(mem_filter.1 hi).2, (mem_filter.1 hj).2]

lemma pres_eq_bv (hdist : DistinctEdges a d) (g : Pt × Pt) :
    pres a d g = bv (decide (pres a d g = 1)) := by
  have := pres_le_one a d hdist g
  unfold bv
  split_ifs with h <;> simp at h <;> omega

/-- **Regrouping** a sum over edges by canonical forms. -/
lemma sum_regroup (L : Finset (Pt × Pt)) (f : Pt × Pt → ℤ)
    (hf : ∀ i, f (cseg a d i) ≠ 0 → cseg a d i ∈ L) :
    ∑ i, f (cseg a d i) = ∑ g ∈ L, (pres a d g : ℤ) * f g := by
  rw [← sum_filter_of_ne (p := fun i => cseg a d i ∈ L) (fun i _ h => hf i h)]
  rw [← sum_fiberwise_of_maps_to (g := cseg a d) (t := L) (fun i hi => (mem_filter.1 hi).2)]
  refine sum_congr rfl fun g hg => ?_
  rw [sum_congr rfl (fun i hi => by rw [(mem_filter.1 hi).2]), sum_const, nsmul_eq_mul]
  congr 2
  unfold pres
  congr 1
  ext i
  simp only [mem_filter, mem_univ, true_and]
  constructor
  · exact fun h => h.2
  · intro h; exact ⟨h ▸ hg, h⟩

variable {a d}

/-- **Transport of `beta`** along a map `φ` of quarter triangles (over a map `ψ` of squares) that
maps tiles to tiles and keeps the crossing pairs. -/
theorem beta_transport [DecidableEq ι] (a' d' : ι → Pt) (φ : QTri → QTri)
    (hφ : Function.Injective φ)
    (ψ : Pt → Pt) (hψ : Function.Injective ψ) (hsq : ∀ t, sqOf (φ t) = ψ (sqOf t))
    (htri : ∀ i, tri (a' i) (d' i) = (tri (a i) (d i)).image φ)
    (hcp : crossPairs a' d' = crossPairs a d) (s : Pt) :
    beta a' d' (ψ s) = beta a d s := by
  have hov : ∀ i j, ovl a' d' i j = (ovl a d i j).image φ := by
    intro i j; unfold ovl; rw [htri, htri, image_inter _ _ hφ]
  have hpw : ∀ i j, pairW a' d' i j (ψ s) = pairW a d i j s := by
    intro i j
    unfold pairW
    rw [hov, card_image_of_injective _ hφ, cntSq_image _ φ hφ ψ hψ hsq]
  unfold beta
  rw [hcp]
  simp only [hpw, htri, cntSq_image _ φ hφ ψ hψ hsq]

lemma mult_transport (a' d' : ι → Pt) (φ : QTri → QTri) (hφ : Function.Injective φ)
    (htri : ∀ i, tri (a' i) (d' i) = (tri (a i) (d i)).image φ) (t : QTri) :
    mult a' d' (φ t) = mult a d t := by
  unfold mult
  simp only [htri, hφ.mem_finset_image]

lemma tri_sub_pt (p d t : Pt) : tri (p - t) d = (tri p d).image (shift (-t)) := by
  rw [tri, tri, image_image]
  congr 1
  funext u
  simp only [Function.comp_def, shift, Prod.fst_sub, Prod.snd_sub, Prod.fst_neg, Prod.snd_neg]
  refine Prod.ext ?_ (Prod.ext ?_ rfl) <;> simp only <;> ring

lemma crossPairs_sub [DecidableEq ι] (t : Pt) :
    crossPairs (fun i => a i - t) d = crossPairs a d := by
  unfold crossPairs
  congr 1
  ext p
  simp only
  rw [show a p.1 - t + d p.1 = (a p.1 + d p.1) - t by abel,
    show a p.2 - t + d p.2 = (a p.2 + d p.2) - t by abel, properCross_sub]

lemma beta_sub [DecidableEq ι] (t s : Pt) : beta (fun i => a i - t) d (s - t) = beta a d s := by
  have := beta_transport (a := a) (d := d) (fun i => a i - t) d (shift (-t)) (shift_injective _)
    (fun s => s - t) (sub_left_injective)
    (fun u => Prod.ext (by simp [sqOf, shift, sub_eq_add_neg])
      (by simp [sqOf, shift, sub_eq_add_neg]))
    (fun i => tri_sub_pt _ _ _) (crossPairs_sub t) s
  exact this

lemma mult_sub (t : Pt) (u : QTri) :
    mult (fun i => a i - t) d (shift (-t) u) = mult a d u :=
  mult_transport _ _ _ (shift_injective _) (fun _ => tri_sub_pt _ _ _) u

lemma pres_sub (t : Pt) (g : Pt × Pt) :
    pres (fun i => a i - t) d g = pres a d (g.1 + t, g.2) := by
  unfold pres cseg
  congr 1
  ext i
  simp only [mem_filter, mem_univ, true_and, cform_sub]
  constructor
  · rintro rfl; simp
  · intro h; rw [h]; simp

lemma deg_sub (t v : Pt) : deg (fun i => a i - t) d v = deg a d (v + t) := by
  unfold deg
  have e1 : ∀ i, (a i - t = v ↔ a i = v + t) := fun i => sub_eq_iff_eq_add
  have e2 : ∀ i, (a i - t + d i = v ↔ a i + d i = v + t) := fun i => by
    rw [show a i - t + d i = (a i + d i) - t by abel]; exact sub_eq_iff_eq_add
  simp only [e1, e2]

omit [Fintype ι] in
lemma DistinctEdges.shiftSub (h : DistinctEdges a d) (t : Pt) :
    DistinctEdges (fun i => a i - t) d := by
  intro i j hij hc
  apply h i j hij
  simp only [show ∀ k, a k - t + d k = (a k + d k) - t from fun k => by abel,
    sub_left_inj] at hc
  exact hc

end Family

/-! ### Row `0` of the left strip, in local coordinates -/

/-- The twelve cost segments (canonical form): V0..V3, H0..H3, W0..W3. -/
def seg12 : Fin 12 → Pt × Pt :=
  ![((0, -1), (1, 2)), ((1, -1), (-1, 2)), ((1, -1), (1, 2)), ((2, -1), (-1, 2)),
    ((0, 0), (2, 1)), ((2, 0), (-2, 1)), ((1, 0), (2, 1)), ((3, 0), (-2, 1)),
    ((0, 0), (1, 2)), ((1, 0), (-1, 2)), ((1, 0), (1, 2)), ((2, 0), (-1, 2))]

/-- The five degree segments (canonical form): D0..D4. -/
def segD : Fin 5 → Pt × Pt :=
  ![((1, -2), (-1, 2)), ((0, -2), (1, 2)), ((2, -2), (-1, 2)), ((2, -1), (-2, 1)),
    ((3, -1), (-2, 1))]

lemma seg12_injective : Function.Injective seg12 := by decide

/-- The only canonical edges (end points in `x ≥ 0`) whose tiles meet the squares `(0, 0)` and
`(1, 0)` are the twelve cost segments. -/
lemma local_seg : ∀ x ∈ Icc (0 : ℤ) 3, ∀ y ∈ Icc (-3 : ℤ) 3, ∀ δ ∈ upVecs, 0 ≤ x + δ.1 →
    ∀ t ∈ tri (x, y) δ, (t.1 = 0 ∨ t.1 = 1) → t.2.1 = 0 →
      ∃ g : Fin 12, seg12 g = ((x, y), δ) := by
  decide +kernel

lemma PWT_eq : ∀ g h : Fin 12, (PWT g h : ℤ) = if g = h then 0 else
    (PWc (seg12 g) (seg12 h) (0, 0) : ℤ) + PWc (seg12 g) (seg12 h) (1, 0) := by
  decide +kernel

lemma CT_eq : ∀ g : Fin 12,
    (CT g : ℤ) = cntSq (segT (seg12 g)) (0, 0) + cntSq (segT (seg12 g)) (1, 0) := by
  decide +kernel

lemma MT_eq : ∀ (g : Fin 12) (sx : Fin 2) (k : Fin 4),
    MT g sx k = if (((sx : ℕ) : ℤ), (0 : ℤ), k) ∈ segT (seg12 g) then 1 else 0 := by
  decide +kernel

lemma PWc_ne_zero {g h : Pt × Pt} {s : Pt} (H : PWc g h s ≠ 0) :
    ∃ t, t ∈ segT g ∧ t ∈ segT h ∧ sqOf t = s := by
  unfold PWc cntSq at H
  have hc : (filter (fun t => sqOf t = s) (segT g ∩ segT h)).card ≠ 0 := by
    intro h0; apply H; rw [h0, mul_zero]
  obtain ⟨t, ht⟩ := card_pos.1 (Nat.pos_of_ne_zero hc)
  simp only [mem_filter, mem_inter] at ht
  exact ⟨t, ht.1.1, ht.1.2, ht.2⟩

lemma cntSq_ne_zero {o : Finset QTri} {s : Pt} (H : cntSq o s ≠ 0) : ∃ t ∈ o, sqOf t = s := by
  unfold cntSq at H
  obtain ⟨t, ht⟩ := card_pos.1 (Nat.pos_of_ne_zero H)
  simp only [mem_filter] at ht
  exact ⟨t, ht.1, ht.2⟩

lemma sqOf_eq {t : QTri} {sx : ℤ} (h : sqOf t = (sx, 0)) : t.1 = sx ∧ t.2.1 = 0 :=
  ⟨(Prod.ext_iff.1 h).1, (Prod.ext_iff.1 h).2⟩

section Family

variable {ι : Type*} [Fintype ι] [DecidableEq ι] {a d : ι → Pt}

omit [Fintype ι] [DecidableEq ι] in
lemma tri_cseg (hd : ∀ i, d i ∈ knightVecs) (i : ι) : tri (a i) (d i) = segT (cseg a d i) :=
  (segT_cform (hd i) _).symm

omit [Fintype ι] [DecidableEq ι] in
lemma cseg_local (hd : ∀ i, d i ∈ knightVecs) (hx : ∀ i, 0 ≤ (a i).1 ∧ 0 ≤ (a i + d i).1)
    (i : ι) {t : QTri} (ht : t ∈ segT (cseg a d i)) (hsx : t.1 = 0 ∨ t.1 = 1) (hy : t.2.1 = 0) :
    ∃ g, seg12 g = cseg a d i := by
  have hc2 : (cseg a d i).2 ∈ upVecs := cform_snd (hd i) _
  have hb := mem_tri_bounds (upVecs_sub hc2) ht
  have he : 0 ≤ (cseg a d i).1.1 ∧ 0 ≤ ((cseg a d i).1 + (cseg a d i).2).1 := by
    have := hx i
    rcases cform_ends (a i) (d i) with ⟨e1, e2⟩ | ⟨e1, e2⟩
    · exact ⟨by unfold cseg; rw [e1]; exact this.1, by unfold cseg; rw [e2]; exact this.2⟩
    · exact ⟨by unfold cseg; rw [e1]; exact this.2, by unfold cseg; rw [e2]; exact this.1⟩
  have hv : ((cseg a d i).2.1 = 1 ∨ (cseg a d i).2.1 = -1 ∨ (cseg a d i).2.1 = 2 ∨
      (cseg a d i).2.1 = -2) ∧ ((cseg a d i).2.2 = 1 ∨ (cseg a d i).2.2 = 2) := by
    simp only [upVecs, mem_insert, mem_singleton] at hc2
    rcases hc2 with h | h | h | h <;> rw [h] <;> simp
  simp only [Prod.fst_add] at he
  have hm1 : min 0 (cseg a d i).2.1 = 0 ∨ min 0 (cseg a d i).2.1 = (cseg a d i).2.1 :=
    min_choice _ _
  have hm2 : min 0 (cseg a d i).2.2 = 0 := by rw [min_eq_left]; omega
  have hM2 : max 0 (cseg a d i).2.2 = (cseg a d i).2.2 := by rw [max_eq_right]; omega
  rw [hm2, hM2] at hb
  obtain ⟨g, hg⟩ := local_seg (cseg a d i).1.1 (mem_Icc.2 ⟨he.1, by omega⟩) (cseg a d i).1.2
    (mem_Icc.2 ⟨by omega, by omega⟩) (cseg a d i).2 hc2 (by omega) t
    (by rw [Prod.mk.eta]; exact ht) hsx hy
  exact ⟨g, by rw [hg]⟩

variable (a d)

/-- The twelve cost bits of row `0`. -/
def bits0 (g : Fin 12) : Bool := decide (pres a d (seg12 g) = 1)

/-- The five degree bits of row `0`. -/
def dbits0 (j : Fin 5) : Bool := decide (pres a d (segD j) = 1)

variable {a d}

omit [DecidableEq ι] in
lemma sum_over_seg12 (hd : ∀ i, d i ∈ knightVecs) (hx : ∀ i, 0 ≤ (a i).1 ∧ 0 ≤ (a i + d i).1)
    (f : Pt × Pt → ℤ) (hf : ∀ g, f g ≠ 0 → ∃ t ∈ segT g, (t.1 = 0 ∨ t.1 = 1) ∧ t.2.1 = 0) :
    ∑ i, f (cseg a d i) = ∑ g : Fin 12, (pres a d (seg12 g) : ℤ) * f (seg12 g) := by
  rw [sum_regroup a d (univ.image seg12) f, sum_image (fun g _ h _ e => seg12_injective e)]
  intro i hi
  obtain ⟨t, ht, hsx, hy⟩ := hf _ hi
  obtain ⟨g, hg⟩ := cseg_local hd hx i ht hsx hy
  exact mem_image.2 ⟨g, mem_univ _, hg⟩

lemma beta_row0 (hd : ∀ i, d i ∈ knightVecs) (hdist : DistinctEdges a d)
    (hx : ∀ i, 0 ≤ (a i).1 ∧ 0 ≤ (a i + d i).1) (sx : ℤ) (hsx : sx = 0 ∨ sx = 1) :
    beta a d (sx, 0) = ∑ g : Fin 12, ∑ h : Fin 12, (pres a d (seg12 g) : ℤ) *
        ((pres a d (seg12 h) : ℤ) * (if g = h then 0 else (PWc (seg12 g) (seg12 h) (sx, 0) : ℤ))) -
      ∑ g : Fin 12, (pres a d (seg12 g) : ℤ) * (cntSq (segT (seg12 g)) (sx, 0) : ℤ) + 4 := by
  -- the pair part
  have hW : ((∑ p ∈ crossPairs a d, pairW a d p.1 p.2 (sx, 0) : ℕ) : ℤ) =
      ∑ i, ∑ j, (if cseg a d i = cseg a d j then 0 else
        (PWc (cseg a d i) (cseg a d j) (sx, 0) : ℤ)) := by
    rw [Nat.cast_sum, crossPairs, sum_filter, Fintype.sum_prod_type]
    refine sum_congr rfl fun i _ => sum_congr rfl fun j _ => ?_
    dsimp only
    have hpw : pairW a d i j (sx, 0) = PWc (cseg a d i) (cseg a d j) (sx, 0) := by
      unfold pairW PWc ovl; rw [tri_cseg hd, tri_cseg hd]
    by_cases hij : i = j
    · subst hij; simp
    · have hc : cseg a d i ≠ cseg a d j := fun h => hij (cseg_inj a d hdist h)
      rw [ite_eq_right hc, ← hpw]
      by_cases hcp : ProperCross (a i) (a i + d i) (a j) (a j + d j)
      · simp [hij, hcp]
      · rw [ite_eq_right (by tauto)]
        by_contra hne
        have hne' : pairW a d i j (sx, 0) ≠ 0 := by exact_mod_cast (Ne.symm hne)
        obtain ⟨t, h1, h2, -⟩ := PWc_ne_zero (hpw ▸ hne')
        rw [← tri_cseg hd] at h1 h2
        have := mem_crossPairs_of_ovl a d hd hdist hij ⟨t, mem_inter.2 ⟨h1, h2⟩⟩
        simp only [crossPairs, mem_filter, mem_univ, true_and] at this
        exact hcp this.2
  -- regroup the pair part
  have hR : ∑ i, ∑ j, (if cseg a d i = cseg a d j then 0 else
        (PWc (cseg a d i) (cseg a d j) (sx, 0) : ℤ)) =
      ∑ g : Fin 12, ∑ h : Fin 12, (pres a d (seg12 g) : ℤ) *
        ((pres a d (seg12 h) : ℤ) *
          (if g = h then 0 else (PWc (seg12 g) (seg12 h) (sx, 0) : ℤ))) := by
    have inner : ∀ i, ∑ j, (if cseg a d i = cseg a d j then 0 else
        (PWc (cseg a d i) (cseg a d j) (sx, 0) : ℤ)) = ∑ h : Fin 12, (pres a d (seg12 h) : ℤ) *
          (if cseg a d i = seg12 h then 0 else (PWc (cseg a d i) (seg12 h) (sx, 0) : ℤ)) := by
      intro i
      refine sum_over_seg12 hd hx (fun h => if cseg a d i = h then 0 else
        (PWc (cseg a d i) h (sx, 0) : ℤ)) ?_
      intro h hh
      by_cases hc : cseg a d i = h
      · simp [hc] at hh
      rw [ite_eq_right hc] at hh
      obtain ⟨t, -, h2, h3⟩ := PWc_ne_zero (by exact_mod_cast hh)
      exact ⟨t, h2, by rw [(sqOf_eq h3).1]; exact hsx, (sqOf_eq h3).2⟩
    simp only [inner]
    rw [sum_over_seg12 hd hx (fun g => ∑ h : Fin 12, (pres a d (seg12 h) : ℤ) *
        (if g = seg12 h then 0 else (PWc g (seg12 h) (sx, 0) : ℤ)))]
    · refine sum_congr rfl fun g _ => ?_
      rw [mul_sum]
      refine sum_congr rfl fun h _ => ?_
      simp only [seg12_injective.eq_iff]
    · intro g hg
      obtain ⟨h, -, hh⟩ := exists_ne_zero_of_sum_ne_zero hg
      have hh2 : (if g = seg12 h then 0 else (PWc g (seg12 h) (sx, 0) : ℤ)) ≠ 0 := by
        intro h0; apply hh; rw [h0, mul_zero]
      by_cases hc : g = seg12 h
      · simp [hc] at hh2
      rw [ite_eq_right hc] at hh2
      obtain ⟨t, h1, -, h3⟩ := PWc_ne_zero (by exact_mod_cast hh2)
      exact ⟨t, h1, by rw [(sqOf_eq h3).1]; exact hsx, (sqOf_eq h3).2⟩
  -- the multiplicity part
  have hM : ((∑ i, cntSq (tri (a i) (d i)) (sx, 0) : ℕ) : ℤ) =
      ∑ g : Fin 12, (pres a d (seg12 g) : ℤ) * (cntSq (segT (seg12 g)) (sx, 0) : ℤ) := by
    rw [Nat.cast_sum]
    simp only [tri_cseg hd]
    refine sum_over_seg12 hd hx (fun g => (cntSq (segT g) (sx, 0) : ℤ)) ?_
    intro g hg
    obtain ⟨t, ht, h3⟩ := cntSq_ne_zero (by exact_mod_cast hg)
    exact ⟨t, ht, by rw [(sqOf_eq h3).1]; exact hsx, (sqOf_eq h3).2⟩
  unfold beta
  rw [hW, hR, hM]

omit [DecidableEq ι] in
lemma mult_row0 (hd : ∀ i, d i ∈ knightVecs) (hx : ∀ i, 0 ≤ (a i).1 ∧ 0 ≤ (a i + d i).1)
    (sx : ℤ) (hsx : sx = 0 ∨ sx = 1) (k : Fin 4) :
    (mult a d (sx, 0, k) : ℤ) = ∑ g : Fin 12, (pres a d (seg12 g) : ℤ) *
      (if (sx, (0 : ℤ), k) ∈ segT (seg12 g) then 1 else 0) := by
  rw [mult_eq_sum, Nat.cast_sum]
  simp only [tri_cseg hd]
  push_cast
  refine sum_over_seg12 hd hx (fun g => if (sx, (0 : ℤ), k) ∈ segT g then 1 else 0) ?_
  intro g hg
  simp only [ne_eq, ite_eq_right_iff, not_forall] at hg
  obtain ⟨ht, -⟩ := hg
  exact ⟨_, ht, hsx, rfl⟩

theorem cost_row0 (hd : ∀ i, d i ∈ knightVecs) (hdist : DistinctEdges a d)
    (hx : ∀ i, 0 ≤ (a i).1 ∧ 0 ≤ (a i + d i).1) :
    beta a d (0, 0) + beta a d (1, 0) = costF (bits0 a d) := by
  rw [beta_row0 hd hdist hx 0 (Or.inl rfl), beta_row0 hd hdist hx 1 (Or.inr rfl)]
  unfold costF
  have hp : ∀ g, (bv (bits0 a d g) : ℤ) = pres a d (seg12 g) := fun g => by
    rw [pres_eq_bv a d hdist (seg12 g)]; rfl
  simp only [hp, CT_eq, PWT_eq]
  have e1 : ∀ g h : Fin 12, (pres a d (seg12 g) : ℤ) * (pres a d (seg12 h) : ℤ) *
      (if g = h then 0 else (PWc (seg12 g) (seg12 h) (0, 0) : ℤ) + PWc (seg12 g) (seg12 h) (1, 0)) =
      (pres a d (seg12 g) : ℤ) * ((pres a d (seg12 h) : ℤ) *
        (if g = h then 0 else (PWc (seg12 g) (seg12 h) (0, 0) : ℤ))) +
      (pres a d (seg12 g) : ℤ) * ((pres a d (seg12 h) : ℤ) *
        (if g = h then 0 else (PWc (seg12 g) (seg12 h) (1, 0) : ℤ))) := by
    intro g h; split_ifs <;> ring
  simp only [e1, sum_add_distrib, mul_add]
  ring

omit [DecidableEq ι] in
theorem abnL_row0 (hd : ∀ i, d i ∈ knightVecs) (hdist : DistinctEdges a d)
    (hx : ∀ i, 0 ≤ (a i).1 ∧ 0 ≤ (a i + d i).1) : abnL a d 0 = abnF (bits0 a d) := by
  have hp : ∀ g, (bv (bits0 a d g) : ℤ) = pres a d (seg12 g) := fun g => by
    rw [pres_eq_bv a d hdist (seg12 g)]; rfl
  have hm : ∀ (sx : Fin 2) (k : Fin 4),
      mF (bits0 a d) sx k = (mult a d (((sx : ℕ) : ℤ), 0, k) : ℤ) := by
    intro sx k
    rw [mult_row0 hd hx _ (by rcases Fin.exists_fin_two.1 ⟨sx, rfl⟩ with h | h <;> subst h <;>
      simp) k]
    unfold mF
    refine sum_congr rfl fun g _ => ?_
    rw [hp, MT_eq]; push_cast; rfl
  unfold abnL abnF flF FL5
  rw [hm, hm, hm, hm]
  simp

end Family

/-! ### Degrees, translation to row `r`, and the telescoping sum -/

section Family

variable {ι : Type*} [Fintype ι] [DecidableEq ι] {a d : ι → Pt}

omit [Fintype ι] [DecidableEq ι] in
lemma cseg_x (hx : ∀ i, 0 ≤ (a i).1 ∧ 0 ≤ (a i + d i).1) (i : ι) :
    0 ≤ (cseg a d i).1.1 ∧ 0 ≤ ((cseg a d i).1 + (cseg a d i).2).1 := by
  have := hx i
  rcases cform_ends (a i) (d i) with ⟨e1, e2⟩ | ⟨e1, e2⟩
  · exact ⟨by unfold cseg; rw [e1]; exact this.1, by unfold cseg; rw [e2]; exact this.2⟩
  · exact ⟨by unfold cseg; rw [e1]; exact this.2, by unfold cseg; rw [e2]; exact this.1⟩

omit [DecidableEq ι] in
lemma pres_zero (hx : ∀ i, 0 ≤ (a i).1 ∧ 0 ≤ (a i + d i).1) (g : Pt × Pt)
    (h : g.1.1 < 0 ∨ (g.1 + g.2).1 < 0) : pres a d g = 0 := by
  unfold pres
  rw [card_eq_zero, filter_eq_empty_iff]
  intro i _ hi
  have := cseg_x hx i
  rw [hi] at this
  omega

omit [DecidableEq ι] in
lemma deg_eq_pres (hd : ∀ i, d i ∈ knightVecs) (v : Pt) :
    (deg a d v : ℤ) = ∑ δ ∈ upVecs, ((pres a d (v, δ) : ℤ) + pres a d (v - δ, δ)) := by
  have L : (deg a d v : ℤ) = ∑ i, ((if a i = v then (1 : ℤ) else 0) +
      (if a i + d i = v then 1 else 0)) := by
    unfold deg
    simp only [card_filter, Nat.cast_add, Nat.cast_sum, Nat.cast_ite, Nat.cast_one, Nat.cast_zero]
    rw [sum_add_distrib]
  have R : ∑ δ ∈ upVecs, ((pres a d (v, δ) : ℤ) + pres a d (v - δ, δ)) =
      ∑ i, ∑ δ ∈ upVecs, ((if cseg a d i = (v, δ) then (1 : ℤ) else 0) +
        (if cseg a d i = (v - δ, δ) then 1 else 0)) := by
    rw [sum_comm]
    refine sum_congr rfl fun δ _ => ?_
    unfold pres
    simp only [card_filter, Nat.cast_sum, Nat.cast_ite, Nat.cast_one, Nat.cast_zero]
    rw [sum_add_distrib]
  rw [L, R]
  refine sum_congr rfl fun i _ => ?_
  have hc2 := cform_snd (hd i) (a i)
  have hends := cform_ends (a i) (d i)
  unfold cseg
  generalize cform (a i) (d i) = c at hc2 hends ⊢
  obtain ⟨c1, c2⟩ := c
  simp only at hc2 hends
  rw [sum_add_distrib]
  have h1 : ∑ δ ∈ upVecs, (if ((c1, c2) : Pt × Pt) = (v, δ) then (1 : ℤ) else 0) =
      if c1 = v then 1 else 0 := by
    rw [sum_congr rfl fun δ _ => (show (if ((c1, c2) : Pt × Pt) = (v, δ) then (1 : ℤ) else 0) =
      if c2 = δ then (if c1 = v then 1 else 0) else 0 by
        by_cases h : c2 = δ <;> by_cases h' : c1 = v <;> simp [h, h'])]
    rw [sum_ite_eq, ite_eq_left hc2]
  have h2 : ∑ δ ∈ upVecs, (if ((c1, c2) : Pt × Pt) = (v - δ, δ) then (1 : ℤ) else 0) =
      if c1 + c2 = v then 1 else 0 := by
    rw [sum_congr rfl fun δ _ => (show (if ((c1, c2) : Pt × Pt) = (v - δ, δ) then (1 : ℤ) else 0)
      = if c2 = δ then (if c1 + c2 = v then 1 else 0) else 0 by
        by_cases h : c2 = δ
        · subst h; simp [eq_sub_iff_add_eq]
        · simp [h])]
    rw [sum_ite_eq, ite_eq_left hc2]
  rw [h1, h2]
  rcases hends with ⟨e1, e2⟩ | ⟨e1, e2⟩ <;> rw [e2, e1]
  ring

omit [DecidableEq ι] in
lemma deg0_eq (hd : ∀ i, d i ∈ knightVecs) (hx : ∀ i, 0 ≤ (a i).1 ∧ 0 ≤ (a i + d i).1) :
    deg a d (0, 0) = pres a d (segD 0) + pres a d (segD 3) + pres a d (seg12 4) +
      pres a d (seg12 8) := by
  have h := deg_eq_pres (a := a) (d := d) hd (0, 0)
  simp only [upVecs] at h
  rw [sum_insert (by decide), sum_insert (by decide), sum_insert (by decide), sum_singleton] at h
  have z1 := pres_zero (a := a) (d := d) hx ((0, 0) - (1, 2), (1, 2)) (by decide)
  have z2 := pres_zero (a := a) (d := d) hx ((0, 0), (-1, 2)) (by decide)
  have z3 := pres_zero (a := a) (d := d) hx ((0, 0) - (2, 1), (2, 1)) (by decide)
  have z4 := pres_zero (a := a) (d := d) hx ((0, 0), (-2, 1)) (by decide)
  rw [z1, z2, z3, z4] at h
  have e1 : ((0, 0) - (-1, 2), (-1, 2)) = segD 0 := by decide
  have e2 : ((0, 0) - (-2, 1), (-2, 1)) = segD 3 := by decide
  have e3 : (((0 : ℤ), (0 : ℤ)), ((2 : ℤ), (1 : ℤ))) = seg12 4 := by decide
  have e4 : (((0 : ℤ), (0 : ℤ)), ((1 : ℤ), (2 : ℤ))) = seg12 8 := by decide
  rw [e1, e2, e3, e4] at h
  omega

omit [DecidableEq ι] in
lemma deg1_eq (hd : ∀ i, d i ∈ knightVecs) (hx : ∀ i, 0 ≤ (a i).1 ∧ 0 ≤ (a i + d i).1) :
    deg a d (1, 0) = pres a d (segD 1) + pres a d (segD 2) + pres a d (segD 4) +
      pres a d (seg12 6) + pres a d (seg12 9) + pres a d (seg12 10) := by
  have h := deg_eq_pres (a := a) (d := d) hd (1, 0)
  simp only [upVecs] at h
  rw [sum_insert (by decide), sum_insert (by decide), sum_insert (by decide), sum_singleton] at h
  have z3 := pres_zero (a := a) (d := d) hx ((1, 0) - (2, 1), (2, 1)) (by decide)
  have z4 := pres_zero (a := a) (d := d) hx ((1, 0), (-2, 1)) (by decide)
  rw [z3, z4] at h
  have e1 : ((1, 0) - (1, 2), (1, 2)) = segD 1 := by decide
  have e2 : ((1, 0) - (-1, 2), (-1, 2)) = segD 2 := by decide
  have e5 : ((1, 0) - (-2, 1), (-2, 1)) = segD 4 := by decide
  have e3 : (((1 : ℤ), (0 : ℤ)), ((2 : ℤ), (1 : ℤ))) = seg12 6 := by decide
  have e4 : (((1 : ℤ), (0 : ℤ)), ((-1 : ℤ), (2 : ℤ))) = seg12 9 := by decide
  have e6 : (((1 : ℤ), (0 : ℤ)), ((1 : ℤ), (2 : ℤ))) = seg12 10 := by decide
  rw [e1, e2, e3, e4, e5, e6] at h
  omega

omit [DecidableEq ι] in
lemma legal_row0 (hd : ∀ i, d i ∈ knightVecs) (hdist : DistinctEdges a d)
    (hx : ∀ i, 0 ≤ (a i).1 ∧ 0 ≤ (a i + d i).1) (h0 : deg a d (0, 0) = 2)
    (h1 : deg a d (1, 0) = 2) : legalF (bits0 a d) (dbits0 a d) = true := by
  have hb : ∀ g, bv (bits0 a d g) = pres a d (seg12 g) := fun g =>
    (pres_eq_bv a d hdist (seg12 g)).symm
  have he : ∀ j, bv (dbits0 a d j) = pres a d (segD j) := fun j =>
    (pres_eq_bv a d hdist (segD j)).symm
  rw [deg0_eq hd hx] at h0
  rw [deg1_eq hd hx] at h1
  unfold legalF
  simp only [hb, he, Bool.and_eq_true, beq_iff_eq]
  omega

variable (a d)

/-- The twelve cost bits of row `r`. -/
def rowB (r : ℤ) (g : Fin 12) : Bool := decide (pres a d ((seg12 g).1 + (0, r), (seg12 g).2) = 1)

/-- The five degree bits of row `r`. -/
def rowE (r : ℤ) (j : Fin 5) : Bool := decide (pres a d ((segD j).1 + (0, r), (segD j).2) = 1)

/-- The automaton state at row `r`. -/
def stateIdx (r : ℤ) : ℕ :=
  stIdx (rowB a d r 0) (rowB a d r 1) (rowB a d r 2) (rowB a d r 3)
    (rowE a d r 0) (rowE a d r 1) (rowE a d r 2) (rowE a d r 3) (rowE a d r 4)

variable {a d}

omit [DecidableEq ι] in
lemma rowB_eq_bits0 (r : ℤ) : rowB a d r = bits0 (fun i => a i - (0, r)) d := by
  funext g; unfold rowB bits0; rw [pres_sub]

omit [DecidableEq ι] in
lemma rowE_eq_dbits0 (r : ℤ) : rowE a d r = dbits0 (fun i => a i - (0, r)) d := by
  funext j; unfold rowE dbits0; rw [pres_sub]

omit [DecidableEq ι] in
lemma rowB_shift {g h : Fin 12} (r : ℤ) (e1 : (seg12 g).1 + (0, 1) = (seg12 h).1)
    (e2 : (seg12 g).2 = (seg12 h).2) : rowB a d (r + 1) g = rowB a d r h := by
  have e3 : (seg12 g).1 + (0, 1) + (0, r) = (seg12 g).1 + (0, r + 1) := by
    ext <;> simp; ring
  unfold rowB
  rw [← e1, ← e2, e3]

omit [DecidableEq ι] in
lemma rowE_shift {j : Fin 5} {h : Fin 12} (r : ℤ) (e1 : (segD j).1 + (0, 1) = (seg12 h).1)
    (e2 : (segD j).2 = (seg12 h).2) : rowE a d (r + 1) j = rowB a d r h := by
  have e3 : (segD j).1 + (0, 1) + (0, r) = (segD j).1 + (0, r + 1) := by
    ext <;> simp; ring
  unfold rowE rowB
  rw [← e1, ← e2, e3]

omit [DecidableEq ι] in
lemma stateIdx_succ (r : ℤ) : stateIdx a d (r + 1) =
    stIdx (rowB a d r 8) (rowB a d r 9) (rowB a d r 10) (rowB a d r 11)
      (rowB a d r 1) (rowB a d r 0) (rowB a d r 3) (rowB a d r 5) (rowB a d r 7) := by
  unfold stateIdx
  rw [rowB_shift (h := 8) r (by decide) (by decide), rowB_shift (h := 9) r (by decide) (by decide),
    rowB_shift (h := 10) r (by decide) (by decide), rowB_shift (h := 11) r (by decide) (by decide),
    rowE_shift (h := 1) r (by decide) (by decide), rowE_shift (h := 0) r (by decide) (by decide),
    rowE_shift (h := 3) r (by decide) (by decide), rowE_shift (h := 5) r (by decide) (by decide),
    rowE_shift (h := 7) r (by decide) (by decide)]

/-- **One row of the strip.** -/
theorem strip_row (hd : ∀ i, d i ∈ knightVecs) (hdist : DistinctEdges a d)
    (hx : ∀ i, 0 ≤ (a i).1 ∧ 0 ≤ (a i + d i).1) (r : ℤ) (h0 : deg a d (0, r) = 2)
    (h1 : deg a d (1, r) = 2) :
    2 + 2 * abnL a d r + 2 * (psiOf (stateIdx a d (r + 1)) : ℤ) -
      2 * (psiOf (stateIdx a d r) : ℤ) ≤ beta a d (0, r) + beta a d (1, r) := by
  set a' : ι → Pt := fun i => a i - (0, r)
  have hd' := hd
  have hdist' : DistinctEdges a' d := hdist.shiftSub (0, r)
  have hx' : ∀ i, 0 ≤ (a' i).1 ∧ 0 ≤ (a' i + d i).1 := fun i => by
    have := hx i; simp only [a', Prod.fst_add, Prod.fst_sub] at this ⊢; omega
  have hb0 : beta a d (0, r) = beta a' d (0, 0) := by
    rw [← beta_sub (a := a) (d := d) (0, r) (0, r)]; congr 1; ext <;> simp
  have hb1 : beta a d (1, r) = beta a' d (1, 0) := by
    rw [← beta_sub (a := a) (d := d) (0, r) (1, r)]; congr 1; ext <;> simp
  have hm : ∀ (sx : ℤ) (k : Fin 4), mult a d (sx, r, k) = mult a' d (sx, 0, k) := by
    intro sx k
    rw [← mult_sub (a := a) (d := d) (0, r) (sx, r, k)]
    simp [shift, a']
  have habn : abnL a d r = abnL a' d 0 := by
    unfold abnL FL5; simp only [hm]
  have hdeg0 : deg a' d (0, 0) = 2 := by rw [deg_sub]; simpa using h0
  have hdeg1 : deg a' d (1, 0) = 2 := by rw [deg_sub]; simpa using h1
  have hl := legal_row0 hd hdist' hx' hdeg0 hdeg1
  have key := cert_le (bits0 a' d) (dbits0 a' d) hl
  rw [← abnL_row0 hd hdist' hx', ← cost_row0 hd hdist' hx', ← habn, ← hb0, ← hb1] at key
  rw [stateIdx_succ]
  unfold stateIdx
  rw [rowB_eq_bits0, rowE_eq_dbits0]
  exact key

/-- **The strip sum.** For a family with end points in `x ≥ 0` and degree two at the strip points
of rows `2..L+1`: `2L - 6 + 2 Σ abnL ≤ Σ (beta(0, r) + beta(1, r))`. -/
theorem strip_sum (hd : ∀ i, d i ∈ knightVecs) (hdist : DistinctEdges a d)
    (hx : ∀ i, 0 ≤ (a i).1 ∧ 0 ≤ (a i + d i).1) (L : ℕ)
    (hdeg : ∀ i < L, deg a d (0, 2 + (i : ℤ)) = 2 ∧ deg a d (1, 2 + (i : ℤ)) = 2) :
    2 * (L : ℤ) - 6 + 2 * ∑ i ∈ range L, abnL a d (2 + i) ≤
      ∑ i ∈ range L, (beta a d (0, 2 + i) + beta a d (1, 2 + i)) := by
  have tel : ∀ L' ≤ L, 2 * (L' : ℤ) + 2 * ∑ i ∈ range L', abnL a d (2 + i) +
      2 * (psiOf (stateIdx a d (2 + L')) : ℤ) - 2 * (psiOf (stateIdx a d 2) : ℤ) ≤
      ∑ i ∈ range L', (beta a d (0, 2 + i) + beta a d (1, 2 + i)) := by
    intro L' hL'
    induction L' with
    | zero => simp
    | succ m ih =>
      have ih' := ih (by omega)
      obtain ⟨h0, h1⟩ := hdeg m (by omega)
      have hr := strip_row hd hdist hx (2 + m) h0 h1
      rw [sum_range_succ, sum_range_succ]
      push_cast
      rw [show (2 : ℤ) + ((m : ℤ) + 1) = 2 + m + 1 by ring]
      linarith
  have := tel L le_rfl
  have h1 := psiOf_le (stateIdx a d 2)
  have h2 : (0 : ℤ) ≤ psiOf (stateIdx a d (2 + L)) := by positivity
  have h1' : (psiOf (stateIdx a d 2) : ℤ) ≤ 3 := by exact_mod_cast h1
  linarith

end Family

end KT
