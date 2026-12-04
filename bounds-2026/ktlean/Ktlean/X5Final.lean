import Ktlean.X5Main
import Ktlean.TourMain

/-!
# `X ≥ 5n - 23` for closed tours and 2-factors

The rebuild of a bound whose idea an unspecified agent found: every spanning knight 2-factor
(and so every closed knight's tour) of the `n × n` board has at least `5n - 23` proper crossings.
For `n ≤ 21` this follows from the bound `4n - 2`; for `n ≥ 22` from `ten_mul_le_crossPairs`.
-/

open Finset

namespace KT

variable {n : ℕ}

/-- **Crossings of closed tours, `5n - 23`.** -/
theorem ClosedTour.five_mul_le_numCrossings_add_23 (T : ClosedTour n) :
    5 * n ≤ T.numCrossings + 23 := by
  by_cases hn : n ≤ 21
  · have := T.four_mul_sub_two_le_numCrossings
    omega
  push Not at hn
  have hG : Good n T.ptA T.ptD :=
    { hd := fun i => (T.isKnightMove i).mem_knightVecs
      ha := fun i => pt_bounds _
      hb := fun i => by rw [T.ptA_add]; exact pt_bounds _
      hdist := T.distinct (by omega)
      hdeg := fun v hv => T.deg_eq hv }
  have key := ten_mul_le_crossPairs hG (by simp) (by omega)
  have := T.card_crossPairs_le
  omega

/-- **Crossings of closed tours, `5n - 23`** (natural subtraction form). -/
theorem ClosedTour.five_mul_sub_23_le_numCrossings (T : ClosedTour n) :
    5 * n - 23 ≤ T.numCrossings := by
  have := T.five_mul_le_numCrossings_add_23
  omega

section TwoFactor

variable (F : TwoFactor n)

open Classical in
/-- The edges of a 2-factor as a family: edge `e` from `(rep e).1` to `(rep e).2`. -/
noncomputable def TwoFactor.fa (e : F.graph.edgeFinset) : Pt :=
  pt (rep e.1).1

open Classical in
/-- The vectors of the edges of a 2-factor. -/
noncomputable def TwoFactor.fd (e : F.graph.edgeFinset) : Pt :=
  pt (rep e.1).2 - pt (rep e.1).1

open Classical in
lemma TwoFactor.fa_add (e : F.graph.edgeFinset) : F.fa e + F.fd e = pt (rep e.1).2 := by
  simp [TwoFactor.fa, TwoFactor.fd]

open Classical in
lemma TwoFactor.adj_rep (e : F.graph.edgeFinset) : (rep e.1).2 ∈ F.nbrs (rep e.1).1 := by
  have he := e.2
  rw [← mk_rep e.1] at he
  exact (SimpleGraph.mem_edgeFinset.1 he : F.graph.Adj _ _)

open Classical in
lemma TwoFactor.distinct : DistinctEdges F.fa F.fd := by
  intro e f hef h
  simp only [TwoFactor.fa_add] at h
  simp only [TwoFactor.fa] at h
  apply hef
  apply Subtype.ext
  rw [← mk_rep e.1, ← mk_rep f.1]
  rcases h with ⟨h1, h2⟩ | ⟨h1, h2⟩
  · rw [pt_injective h1, pt_injective h2]
  · rw [pt_injective h1, pt_injective h2, Sym2.eq_swap]

open Classical in
lemma TwoFactor.deg_eq {v : Pt} (hv : InBoard n v) : deg F.fa F.fd v = 2 := by
  classical
  obtain ⟨x, y⟩ := v
  unfold InBoard at hv
  simp only at hv
  set c : Cell n := (⟨x.toNat, by omega⟩, ⟨y.toNat, by omega⟩)
  have hc : pt c = (x, y) := by simp [pt, c]; omega
  rw [← hc]
  -- the edges at `c`
  have hdeg : F.graph.degree c = 2 := by
    rw [← SimpleGraph.card_neighborFinset_eq_degree, ← F.card_nbrs c]
    congr 1
    ext u
    rw [SimpleGraph.mem_neighborFinset]
    rfl
  rw [← SimpleGraph.card_incidenceFinset_eq_degree, SimpleGraph.incidenceFinset_eq_filter] at hdeg
  have hsum : deg F.fa F.fd (pt c) = ∑ e : F.graph.edgeFinset,
      if c ∈ (e : Sym2 (Cell n)) then (1 : ℕ) else 0 := by
    unfold deg
    simp only [TwoFactor.fa_add]
    simp only [TwoFactor.fa, pt_injective.eq_iff, card_filter]
    rw [← sum_add_distrib]
    refine sum_congr rfl fun e _ => ?_
    have hne : (rep e.1).1 ≠ (rep e.1).2 := by
      intro h
      have := F.adj_rep e
      rw [← h] at this
      exact F.graph.loopless.irrefl _ this
    have hm : c ∈ (e : Sym2 (Cell n)) ↔ (rep e.1).1 = c ∨ (rep e.1).2 = c := by
      have h := Sym2.mem_iff (a := c) (b := (rep e.1).1) (c := (rep e.1).2)
      rw [mk_rep] at h
      rw [h]; tauto
    by_cases h1 : (rep e.1).1 = c
    · have h2 : ¬ (rep e.1).2 = c := fun h2 => hne (h1.trans h2.symm)
      rw [ite_eq_left h1, ite_eq_right h2, ite_eq_left (hm.2 (Or.inl h1))]
    · by_cases h2 : (rep e.1).2 = c
      · rw [ite_eq_right h1, ite_eq_left h2, ite_eq_left (hm.2 (Or.inr h2))]
      · rw [ite_eq_right h1, ite_eq_right h2,
          ite_eq_right (fun h => (hm.1 h).elim h1 h2)]
  rw [hsum, ← hdeg, card_filter]
  exact sum_coe_sort F.graph.edgeFinset (fun e => if c ∈ e then 1 else 0)

open Classical in
lemma TwoFactor.card_crossPairs_le : (crossPairs F.fa F.fd).card ≤ 2 * F.numCrossings := by
  classical
  unfold TwoFactor.numCrossings
  set E := F.graph.edgeFinset
  refine card_le_mul_card_image_of_maps_to (f := fun q : E × E => ({q.1.1, q.2.1} : Finset _))
    (s := crossPairs F.fa F.fd)
    (t := (E.powersetCard 2).filter fun P => ∃ e ∈ P, ∃ f ∈ P, e ≠ f ∧ EdgesCross e f) ?_ 2 ?_
  · intro q hq0
    have hq := (mem_filter.1 hq0).2
    rw [F.fa_add, F.fa_add] at hq
    simp only [TwoFactor.fa] at hq
    have hne : q.1.1 ≠ q.2.1 := fun h => hq.1 (Subtype.ext h)
    simp only [mem_filter, mem_powersetCard]
    refine ⟨⟨?_, card_pair hne⟩, q.1.1, by simp, q.2.1, by simp, hne, ?_⟩
    · intro x hx
      simp only [mem_insert, mem_singleton] at hx
      rcases hx with rfl | rfl
      · exact q.1.2
      · exact q.2.2
    · exact ⟨_, _, _, _, (mk_rep _).symm, (mk_rep _).symm, hq.2.openSegmentsMeet⟩
  · intro P hP
    simp only [mem_filter, mem_powersetCard] at hP
    obtain ⟨x, y, hxy, rfl⟩ := card_eq_two.1 hP.1.2
    refine (card_le_card_of_injOn (fun q : E × E => (q.1.1, q.2.1))
      (t := {(x, y), (y, x)}) ?_ ?_).trans (card_le_two)
    · intro q hq
      rw [mem_coe, mem_filter] at hq
      obtain ⟨hq1, hq2⟩ := hq
      have hq1' := (mem_filter.1 hq1).2.1
      have hne : q.1.1 ≠ q.2.1 := fun h => hq1' (Subtype.ext h)
      have h1 : q.1.1 ∈ ({x, y} : Finset _) := hq2 ▸ by simp
      have h2 : q.2.1 ∈ ({x, y} : Finset _) := hq2 ▸ by simp
      simp only [mem_insert, mem_singleton] at h1 h2
      simp only [coe_insert, coe_singleton, Set.mem_insert_iff, Set.mem_singleton_iff,
        Prod.mk.injEq]
      rcases h1 with h1 | h1 <;> rcases h2 with h2 | h2 <;> simp_all
    · intro q _ r _ h
      simp only [Prod.mk.injEq] at h
      exact Prod.ext (Subtype.ext h.1) (Subtype.ext h.2)

end TwoFactor

/-- **Crossings of 2-factors, `5n - 23`.** Every 2-factor of the knight's graph on the `n × n`
board has at least `5n - 23` crossings. -/
theorem TwoFactor.five_mul_le_numCrossings_add_23 (F : TwoFactor n) :
    5 * n ≤ F.numCrossings + 23 := by
  classical
  by_cases hn : n ≤ 21
  · have := F.four_mul_sub_two_le_numCrossings
    omega
  push Not at hn
  have hG : Good n F.fa F.fd :=
    { hd := fun e => (F.isKnightMove _ _ (F.adj_rep e)).mem_knightVecs
      ha := fun e => pt_bounds _
      hb := fun e => by rw [F.fa_add]; exact pt_bounds _
      hdist := F.distinct
      hdeg := fun v hv => F.deg_eq hv }
  have key := ten_mul_le_crossPairs hG (by rw [Fintype.card_coe]; exact F.card_edgeFinset)
    (by omega)
  have := F.card_crossPairs_le
  omega

/-- **Crossings of 2-factors, `5n - 23`** (natural subtraction form). -/
theorem TwoFactor.five_mul_sub_23_le_numCrossings (F : TwoFactor n) :
    5 * n - 23 ≤ F.numCrossings := by
  have := F.five_mul_le_numCrossings_add_23
  omega

end KT
