import Ktlean
import Ktlean.Example

-- X5 Audit: statements, definitions, axioms
set_option pp.proofs true
#check @KT.TwoFactor.five_mul_sub_23_le_numCrossings
#check @KT.ClosedTour.five_mul_sub_23_le_numCrossings
#check @KT.TwoFactor.five_mul_le_numCrossings_add_23
#check @KT.ClosedTour.five_mul_le_numCrossings_add_23
#print KT.TwoFactor
#print KT.ClosedTour
#print KT.TwoFactor.numCrossings
#print KT.ClosedTour.numCrossings
#print KT.EdgesCross
#print KT.OpenSegmentsMeet
#print KT.toPlane
#print KT.IsKnightMove
#print KT.IsKnightVec
#print KT.disp
#print KT.TwoFactor.graph
#print axioms KT.TwoFactor.five_mul_sub_23_le_numCrossings
#print axioms KT.ClosedTour.five_mul_sub_23_le_numCrossings
#print axioms KT.TwoFactor.five_mul_le_numCrossings_add_23
#print axioms KT.ClosedTour.five_mul_le_numCrossings_add_23

-- my own restatement, with only the base definitions, no hypothesis on n
theorem audit_tf (n : ℕ) (F : KT.TwoFactor n) : 5 * n - 23 ≤ F.numCrossings :=
  KT.TwoFactor.five_mul_sub_23_le_numCrossings F
theorem audit_ct (n : ℕ) (T : KT.ClosedTour n) : 5 * n - 23 ≤ T.numCrossings :=
  KT.ClosedTour.five_mul_sub_23_le_numCrossings T
theorem audit_tf' (n : ℕ) (F : KT.TwoFactor n) : 5 * n ≤ F.numCrossings + 23 :=
  KT.TwoFactor.five_mul_le_numCrossings_add_23 F
theorem audit_ct' (n : ℕ) (T : KT.ClosedTour n) : 5 * n ≤ T.numCrossings + 23 :=
  KT.ClosedTour.five_mul_le_numCrossings_add_23 T

-- non-vacuity: a real 8x8 closed tour, and its 2-factor
def auditTF : KT.TwoFactor 8 := KT.Example.tour8.toTwoFactor (by norm_num)
example : 5 * 8 - 23 ≤ KT.Example.tour8.numCrossings := audit_ct 8 _
example : 5 * 8 - 23 ≤ auditTF.numCrossings := audit_tf 8 _
#print axioms audit_tf
#print axioms audit_ct
#print axioms audit_tf'
#print axioms audit_ct'
#print axioms KT.Example.tour8
