import Mathlib

/-!
# X5 Step 2: the strip certificate (finite, kernel-checked)

Row data of the left width-2 strip, in local coordinates of row `r` (see `X5Strip.lean`):
twelve "cost" segments (index `0..3` = V0..V3, `4..7` = H0..H3, `8..11` = W0..W3) and five
"degree" segments D0..D4. `CT`, `PWT`, `MT` are the numeric tables of the two squares
`(0, r), (1, r)` (checked against the geometry in `X5Strip.lean`). `PSI` encodes the potential
`ψ : {0,1}⁹ → {0,1,2,3}` (`ψ s = PSI / 4^s % 4`), found by X5 Precheck (Bellman-Ford).

The kernel checks the explicit form `rowOKP` (straight-line integer code, generated from the
tables) in 8 parts by `decide +kernel`; `costF_eq` and `flF_eq` link it to the table form.

`cert_le`: for every legal transition (degree two at the strip points `(0, r)` and `(1, r)`),
`cost ≥ 2 + 2 abn + 2 ψ(next) - 2 ψ(state)`.
-/

namespace KT

/-- Number of quarters of the cost segment tiles in the squares `(0, 0)` and `(1, 0)`. -/
def CT : Fin 12 → ℕ :=
  ![2, 2, 2, 2, 4, 4, 2, 2, 2, 2, 2, 2]

/-- Pair weights of the cost segments in the squares `(0, 0)` and `(1, 0)` (both orders). -/
def PWT : Fin 12 → Fin 12 → ℕ :=
  ![![0, 1, 0, 0, 2, 2, 0, 0, 0, 2, 0, 0],
    ![1, 0, 0, 0, 2, 0, 0, 0, 2, 0, 0, 0],
    ![0, 0, 0, 1, 0, 2, 2, 2, 0, 0, 0, 2],
    ![0, 0, 1, 0, 2, 2, 2, 0, 0, 0, 2, 0],
    ![2, 2, 0, 2, 0, 2, 0, 2, 0, 2, 2, 2],
    ![2, 0, 2, 2, 2, 0, 2, 0, 2, 2, 2, 0],
    ![0, 0, 2, 2, 0, 2, 0, 1, 0, 0, 0, 2],
    ![0, 0, 2, 0, 2, 0, 1, 0, 0, 0, 2, 2],
    ![0, 2, 0, 0, 0, 2, 0, 0, 0, 1, 0, 0],
    ![2, 0, 0, 0, 2, 2, 0, 0, 1, 0, 0, 0],
    ![0, 0, 0, 2, 2, 2, 0, 2, 0, 0, 0, 1],
    ![0, 0, 2, 0, 2, 0, 2, 2, 0, 0, 1, 0]]

/-- `MT g sx k = 1` if the tile of cost segment `g` contains quarter `k` of square `(sx, 0)`. -/
def MT : Fin 12 → Fin 2 → Fin 4 → ℕ :=
  ![![![1, 1, 0, 0], ![0, 0, 0, 0]],
    ![![1, 0, 0, 1], ![0, 0, 0, 0]],
    ![![0, 0, 0, 0], ![1, 1, 0, 0]],
    ![![0, 0, 0, 0], ![1, 0, 0, 1]],
    ![![1, 1, 0, 0], ![0, 0, 1, 1]],
    ![![0, 1, 1, 0], ![1, 0, 0, 1]],
    ![![0, 0, 0, 0], ![1, 1, 0, 0]],
    ![![0, 0, 0, 0], ![0, 1, 1, 0]],
    ![![0, 0, 1, 1], ![0, 0, 0, 0]],
    ![![0, 1, 1, 0], ![0, 0, 0, 0]],
    ![![0, 0, 0, 0], ![0, 0, 1, 1]],
    ![![0, 0, 0, 0], ![0, 1, 1, 0]]]

set_option linter.style.longLine false in
/-- The potential table: digit `s` in base 4 is `ψ s`. -/
def PSI : ℕ := 179769313486231590772930519078902473361797697894230657273430080720697673845632111131551343528504348217391733681245574560056325096119463180090212193938604041192461762921138743850655942559759759358298862203139505307131318793978983683280633768137938836301754056559815037403558825278153611282287813014082658459986

/-- `1` for `true`, `0` for `false`. -/
def bv (b : Bool) : ℕ := if b then 1 else 0

/-- The potential. -/
def psiOf (s : ℕ) : ℕ := PSI / 4 ^ s % 4

/-- `beta(0, r) + beta(1, r)` as a function of the twelve cost bits. -/
def costF (b : Fin 12 → Bool) : ℤ :=
  8 - ∑ g, (bv (b g) : ℤ) * CT g + ∑ g, ∑ h, (bv (b g) : ℤ) * bv (b h) * PWT g h

/-- The multiplicity of quarter `k` of square `(sx, r)`. -/
def mF (b : Fin 12 → Bool) (sx : Fin 2) (k : Fin 4) : ℤ := ∑ g, (bv (b g) : ℤ) * MT g sx k

/-- The strip end value `F_L(r)`. -/
def flF (b : Fin 12 → Bool) : ℤ := mF b 0 3 - mF b 0 1 - mF b 1 3 + mF b 1 1

/-- Abnormal row. -/
def abnF (b : Fin 12 → Bool) : ℤ := if flF b % 3 = 2 then 0 else 1

/-- The state index from the bits V0..V3 and D0..D4. -/
def stIdx (v0 v1 v2 v3 e0 e1 e2 e3 e4 : Bool) : ℕ :=
  bv v0 + 2 * bv v1 + 4 * bv v2 + 8 * bv v3 + 16 * bv e0 + 32 * bv e1 + 64 * bv e2 +
    128 * bv e3 + 256 * bv e4

/-- Legal: degree two at `(0, r)` (D0, D3, H0, W0) and at `(1, r)` (D1, D2, D4, H2, W1, W2). -/
def legalF (b : Fin 12 → Bool) (e : Fin 5 → Bool) : Bool :=
  bv (e 0) + bv (e 3) + bv (b 4) + bv (b 8) == 2 &&
    bv (e 1) + bv (e 2) + bv (e 4) + bv (b 6) + bv (b 9) + bv (b 10) == 2

/-- `costF` as an explicit polynomial (generated from `CT`, `PWT`). -/
def costP (x0 x1 x2 x3 x4 x5 x6 x7 x8 x9 x10 x11 : Bool) : ℤ :=
  8 - (2 * (bv x0 : ℤ) + 2 * (bv x1 : ℤ) + 2 * (bv x2 : ℤ) + 2 * (bv x3 : ℤ) + 4 * (bv x4 : ℤ) +
    4 * (bv x5 : ℤ) + 2 * (bv x6 : ℤ) + 2 * (bv x7 : ℤ) + 2 * (bv x8 : ℤ) + 2 * (bv x9 : ℤ) + 2 *
    (bv x10 : ℤ) + 2 * (bv x11 : ℤ)) + (2 * ((bv x0 : ℤ) * bv x1) + 4 * ((bv x0 : ℤ) * bv x4) + 4
    * ((bv x0 : ℤ) * bv x5) + 4 * ((bv x0 : ℤ) * bv x9) + 4 * ((bv x1 : ℤ) * bv x4) + 4 * ((bv x1
    : ℤ) * bv x8) + 2 * ((bv x2 : ℤ) * bv x3) + 4 * ((bv x2 : ℤ) * bv x5) + 4 * ((bv x2 : ℤ) * bv
    x6) + 4 * ((bv x2 : ℤ) * bv x7) + 4 * ((bv x2 : ℤ) * bv x11) + 4 * ((bv x3 : ℤ) * bv x4) + 4
    * ((bv x3 : ℤ) * bv x5) + 4 * ((bv x3 : ℤ) * bv x6) + 4 * ((bv x3 : ℤ) * bv x10) + 4 * ((bv
    x4 : ℤ) * bv x5) + 4 * ((bv x4 : ℤ) * bv x7) + 4 * ((bv x4 : ℤ) * bv x9) + 4 * ((bv x4 : ℤ) *
    bv x10) + 4 * ((bv x4 : ℤ) * bv x11) + 4 * ((bv x5 : ℤ) * bv x6) + 4 * ((bv x5 : ℤ) * bv x8)
    + 4 * ((bv x5 : ℤ) * bv x9) + 4 * ((bv x5 : ℤ) * bv x10) + 2 * ((bv x6 : ℤ) * bv x7) + 4 *
    ((bv x6 : ℤ) * bv x11) + 4 * ((bv x7 : ℤ) * bv x10) + 4 * ((bv x7 : ℤ) * bv x11) + 2 * ((bv
    x8 : ℤ) * bv x9) + 2 * ((bv x10 : ℤ) * bv x11))

/-- `flF` as an explicit linear form (generated from `MT`). -/
def flP (x0 x1 x2 x3 x4 x5 x6 x7 x8 x9 x10 x11 : Bool) : ℤ :=
  (-1) * (bv x0 : ℤ) + (1) * (bv x1 : ℤ) + (1) * (bv x2 : ℤ) + (-1) * (bv x3 : ℤ) + (-2) * (bv x4
    : ℤ) + (-2) * (bv x5 : ℤ) + (1) * (bv x6 : ℤ) + (1) * (bv x7 : ℤ) + (1) * (bv x8 : ℤ) + (-1)
    * (bv x9 : ℤ) + (-1) * (bv x10 : ℤ) + (1) * (bv x11 : ℤ)

def allB (f : Bool → Bool) : Bool := f false && f true

lemma allB_iff {f : Bool → Bool} : allB f = true ↔ ∀ b, f b = true := by
  constructor
  · intro h b; cases b <;> simp_all [allB]
  · intro h; simp [allB, h]

/-- The certificate inequality for one transition, in explicit form. -/
def rowOKP (x0 x1 x2 x3 x4 x5 x6 x7 x8 x9 x10 x11 y0 y1 y2 y3 y4 : Bool) : Bool :=
  !(bv y0 + bv y3 + bv x4 + bv x8 == 2 && bv y1 + bv y2 + bv y4 + bv x6 + bv x9 + bv x10 == 2) ||
    decide (2 + 2 * (if flP x0 x1 x2 x3 x4 x5 x6 x7 x8 x9 x10 x11 % 3 = 2 then 0 else 1) +
      2 * (psiOf (stIdx x8 x9 x10 x11 x1 x0 x3 x5 x7) : ℤ) -
      2 * (psiOf (stIdx x0 x1 x2 x3 y0 y1 y2 y3 y4) : ℤ) ≤
      costP x0 x1 x2 x3 x4 x5 x6 x7 x8 x9 x10 x11)

/-- The check for fixed first three bits. -/
def checkPart (x0 x1 x2 : Bool) : Bool :=
  allB fun x3 => allB fun x4 => allB fun x5 =>
  allB fun x6 => allB fun x7 => allB fun x8 => allB fun x9 => allB fun x10 => allB fun x11 =>
  allB fun y0 => allB fun y1 => allB fun y2 => allB fun y3 => allB fun y4 =>
    rowOKP x0 x1 x2 x3 x4 x5 x6 x7 x8 x9 x10 x11 y0 y1 y2 y3 y4

theorem checkPart_fff : checkPart false false false = true := by decide +kernel
theorem checkPart_fft : checkPart false false true = true := by decide +kernel
theorem checkPart_ftf : checkPart false true false = true := by decide +kernel
theorem checkPart_ftt : checkPart false true true = true := by decide +kernel
theorem checkPart_tff : checkPart true false false = true := by decide +kernel
theorem checkPart_tft : checkPart true false true = true := by decide +kernel
theorem checkPart_ttf : checkPart true true false = true := by decide +kernel
theorem checkPart_ttt : checkPart true true true = true := by decide +kernel

theorem rowOKP_all (x0 x1 x2 x3 x4 x5 x6 x7 x8 x9 x10 x11 y0 y1 y2 y3 y4 : Bool) :
    rowOKP x0 x1 x2 x3 x4 x5 x6 x7 x8 x9 x10 x11 y0 y1 y2 y3 y4 = true := by
  have h : checkPart x0 x1 x2 = true := by
    cases x0 <;> cases x1 <;> cases x2
    · exact checkPart_fff
    · exact checkPart_fft
    · exact checkPart_ftf
    · exact checkPart_ftt
    · exact checkPart_tff
    · exact checkPart_tft
    · exact checkPart_ttf
    · exact checkPart_ttt
  unfold checkPart at h
  simp only [allB_iff] at h
  exact h x3 x4 x5 x6 x7 x8 x9 x10 x11 y0 y1 y2 y3 y4

lemma costF_eq (b : Fin 12 → Bool) :
    costF b = costP (b 0) (b 1) (b 2) (b 3) (b 4) (b 5) (b 6) (b 7) (b 8) (b 9) (b 10) (b 11) := by
  simp only [costF, costP, Fin.sum_univ_succ, Fin.sum_univ_zero, CT, PWT]
  simp
  ring

lemma flF_eq (b : Fin 12 → Bool) :
    flF b = flP (b 0) (b 1) (b 2) (b 3) (b 4) (b 5) (b 6) (b 7) (b 8) (b 9) (b 10) (b 11) := by
  simp only [flF, mF, flP, Fin.sum_univ_succ, Fin.sum_univ_zero, MT]
  simp
  ring

/-- **The strip certificate.** For every legal transition,
`costF ≥ 2 + 2 abn + 2 ψ(next) - 2 ψ(state)`. -/
theorem cert_le (b : Fin 12 → Bool) (e : Fin 5 → Bool) (hl : legalF b e = true) :
    2 + 2 * abnF b +
      2 * (psiOf (stIdx (b 8) (b 9) (b 10) (b 11) (b 1) (b 0) (b 3) (b 5) (b 7)) : ℤ) -
      2 * (psiOf (stIdx (b 0) (b 1) (b 2) (b 3) (e 0) (e 1) (e 2) (e 3) (e 4)) : ℤ) ≤
      costF b := by
  have h := rowOKP_all (b 0) (b 1) (b 2) (b 3) (b 4) (b 5) (b 6) (b 7) (b 8) (b 9) (b 10) (b 11)
    (e 0) (e 1) (e 2) (e 3) (e 4)
  have hl' : (bv (e 0) + bv (e 3) + bv (b 4) + bv (b 8) == 2 &&
      bv (e 1) + bv (e 2) + bv (e 4) + bv (b 6) + bv (b 9) + bv (b 10) == 2) = true := hl
  rw [rowOKP, hl'] at h
  simp only [Bool.not_true, Bool.false_or, decide_eq_true_eq] at h
  rw [costF_eq, abnF, flF_eq]
  exact h

lemma psiOf_le (s : ℕ) : psiOf s ≤ 3 := by
  unfold psiOf; omega

end KT
