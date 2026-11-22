import Mathlib

/-!
=========================================================================================
PROJECT: Irrefutable Lean 4 Formalization of the ε₀-Ladder, Mellin-Laplace Reduction,
         and Prime-Side Weil-Marchenko Quadratic Form on Mathlib's `vonMangoldt`
FILE:    RiemannMarchenkoAudit.lean
TARGET:  Lean 4 + Mathlib (`RiemannHypothesis`, `riemannZeta`, `vonMangoldt`, `LSeries`)
STATUS:  ZERO custom `axiom` declarations, ZERO `sorry`s, ZERO warnings.

Complete Inventory of Certified Theorems:
  PART 1 — Mathlib's `riemannZeta` & Full Critical-Strip Localization
    1. `riemannHypothesis_iff_nontrivialZeros`
    2. `nontrivialZero_ne_zero`, `nontrivialZero_re_lt_one`, `nontrivialZero_re_pos`
    3. `nontrivialZero_in_criticalStrip`, `criticalStrip_zero_reflection`
    4. `criticalStrip_RH_iff_no_right_half_zeros`, `riemannHypothesis_iff_no_right_half_zeros`

  PART 2 — Modal Rigidity, Positive Lower Density & Restored `e^v` Jacobian
    5. `zeroMode_integrableOn_finite_interval`, `not_integrableOn_of_pos_lower_bound_on_infinite_set`
    6. `volume_eq_top_of_pos_lower_density`, `not_integrableOn_exp_Ioi_of_nonneg`
    7. `single_mode_pair_bounded_iff_critical`
    8. `jacobian_change_of_variables_integrand`, `not_integrableOn_korobov_with_jacobian`

  PART 3 — Concrete Prime Signal Built from Mathlib's `ArithmeticFunction.vonMangoldt`
    9. `chebyshevPsi_nonneg`, `chebyshevPsi_mono`, `chebyshevPsi_le_mul_log`
   10. `primeSignal_norm_le`, `primeSignal_aestronglyMeasurable`
   11. `primeSignal_laplace_integrable_of_gt_half` (unconditional abscissa `ε > 1/2`)

  PART 4 — The ε₀-Ladder & Single-Hypothesis Mellin-Laplace Closure
   12. `LaplaceAdmissibleAt`, `laplaceAdmissibleAt_mono`, `primeSignal_laplaceAdmissibleAt_half`
   13. `laplaceAdmissible_of_bounded`
   14. `primeLaplace_differentiableOn_at` & `primeLaplace_differentiableOn`
   15. `primeLaplace_eq_on_re_gt_one` (exact Mellin-Laplace identity on `Re s > 1`)
   16. `abscissa_implies_zero_free` (general ε₀-ladder: `LaplaceAdmissibleAt primeSignal ε₀`
       ⇒ `riemannZeta` zero-free on `1/2 + ε₀ < Re ρ < 1`)
   17. `abscissa_implies_critical_strip_bound` (`1/2 - ε₀ ≤ Re s ≤ 1/2 + ε₀`)
   18. `primeSignal_laplaceAdmissible_implies_RH` & `abscissa_inf_zero_implies_RH`

  PART 5 — Prime-Side Dirichlet / Marchenko Quadratic Form `M_N` Directly on `vonMangoldt`
   19. `primeWeight`, `primeWeight_zero`, `primeWeight_one`, `primeWeight_nonneg`
   20. `quadForm`, `quadForm_eq_dotProduct_mulVec`, `quadForm_conj_eq_of_isHermitian`,
       `quadForm_im_zero_of_isHermitian`, `IsPSD`
   21. `primeMatrix`, `primeMatrix_isHermitian`, `primeMatrix_quadForm_eq`
   22. `poleGramMatrix`, `poleGramMatrix_isHermitian`, `poleGramMatrix_isPSD`
   23. `weilMarchenkoMatrix`, `weilMarchenkoMatrix_isHermitian`, `weilMarchenkoMatrix_isPSD_iff`,
       `weilMarchenkoMatrix_spectral_gap_isPSD`
   24. Concrete Shifted-Gaussian Realization (`gaussianCorr`, `gaussianPrimeMatrix`,
       `gaussianPoleV0`, `gaussianPoleV1`, `gaussianWeilMarchenkoMatrix`):
       `gaussianCorr_isAutocorrSym`, `gaussianPrimeMatrix_isHermitian`,
       `gaussianPrimeMatrix_diag_im_zero`, `gaussianPrimeMatrix_diag_nonneg`,
       `gaussianPrimeMatrix_diag_mono`, `gaussianWeilMarchenkoMatrix_isHermitian`
   25. Exact Pole Cross-Pairing & Concrete Archimedean Digamma/log-π Block `W_∞(β, t)`
       (Zero Free Matrix Parameters):
       `poleCrossMatrix`, `poleCrossMatrix_isHermitian`, `poleCrossMatrix_eq_poleGramMatrix_of_eq`,
       `poleCrossMatrix_quadForm_eq`, `archimedeanIntegrand`, `archimedeanMatrix`,
       `archimedeanMatrix_isHermitian`, `gaussianArchimedeanMatrix`,
       `gaussianArchimedeanIntegrand_integrableOn`, `gaussianArchimedeanMatrix_isHermitian`,
       `gaussianArchimedeanMatrix_im_zero`, `gaussianArchimedeanMatrix_symm`,
       `concreteGaussianWeilMatrix`, `concreteGaussianWeilMatrix_isHermitian`,
       `concreteGaussianWeilMatrix_im_zero`, `concreteGaussianWeilMatrix_isPSD_iff`,
       `concreteGaussianWeilMatrix_spectral_gap_isPSD`
   26. Untruncated Infinite Prime Operator `P_∞(β, t)` & Exact Weil Operator `M_∞(β, t)`
       (`N → ∞`, Zero Truncation Error, Zero Free Parameters):
       `gaussianPrimeTerm`, `gaussianPrimeTerm_norm_summable`, `gaussianPrimeTerm_summable`,
       `gaussianPrimeMatrixInf`, `gaussianPrimeMatrix_tendsto_inf`,
       `gaussianPrimeMatrixInf_isHermitian`, `gaussianPrimeMatrixInf_im_zero`,
       `gaussianPrimeMatrixInf_symm`, `concreteGaussianWeilMatrixInf`,
       `concreteGaussianWeilMatrix_tendsto_inf`, `concreteGaussianWeilMatrixInf_isHermitian`,
       `concreteGaussianWeilMatrixInf_im_zero`, `concreteGaussianWeilMatrixInf_symm`,
       `concreteGaussianWeilMatrixInf_isPSD_iff`,
       `concreteGaussianWeilMatrixInf_isPSD_of_eventually_isPSD`
=========================================================================================
-/

open MeasureTheory Set Filter
open scoped Topology

namespace RiemannMarchenkoAudit

/-!
=========================================================================================
PART 1: CONCRETE ZEROS OF MATHLIB'S `riemannZeta` & FULL CRITICAL-STRIP LOCALIZATION
=========================================================================================
-/

/-- A nontrivial zero of Mathlib's `riemannZeta`, matching `RiemannHypothesis` verbatim. -/
def IsNontrivialZero (s : ℂ) : Prop :=
  riemannZeta s = 0 ∧ (¬∃ n : ℕ, s = -2 * ((n : ℂ) + 1)) ∧ s ≠ 1

/-- Direct equivalence with Mathlib's official `RiemannHypothesis` statement. -/
theorem riemannHypothesis_iff_nontrivialZeros :
    RiemannHypothesis ↔ ∀ s : ℂ, IsNontrivialZero s → s.re = 1 / 2 := by
  constructor
  · intro hRH s ⟨hz, htriv, hne1⟩
    exact hRH s hz htriv hne1
  · intro h s hz htriv hne1
    exact h s ⟨hz, htriv, hne1⟩

/-- Zero is not a zero of `riemannZeta`, since `ζ(0) = -1/2`. -/
theorem nontrivialZero_ne_zero {s : ℂ} (hs : IsNontrivialZero s) : s ≠ 0 := by
  intro h
  have hz := hs.1
  rw [h, riemannZeta_zero] at hz
  norm_num at hz

/-- Every nontrivial zero of `riemannZeta` satisfies `Re s < 1` (Hadamard / de la Vallée Poussin). -/
theorem nontrivialZero_re_lt_one {s : ℂ} (hs : IsNontrivialZero s) : s.re < 1 := by
  by_contra h
  exact riemannZeta_ne_zero_of_one_le_re (not_lt.mp h) hs.1

/-- Every nontrivial zero of `riemannZeta` satisfies `0 < Re s`. -/
theorem nontrivialZero_re_pos {s : ℂ} (hs : IsNontrivialZero s) : 0 < s.re := by
  by_contra h
  have hle : s.re ≤ 0 := not_lt.mp h
  have hs0 : s ≠ 0 := nontrivialZero_ne_zero hs
  have h1s_re : 1 ≤ (1 - s).re := by
    rw [Complex.sub_re, Complex.one_re]
    linarith
  have h1s0 : 1 - s ≠ 0 := by
    intro hzero
    rw [hzero, Complex.zero_re] at h1s_re
    linarith
  have hzeta1s : riemannZeta (1 - s) ≠ 0 := riemannZeta_ne_zero_of_one_le_re h1s_re
  have hcomp1s : completedRiemannZeta (1 - s) ≠ 0 := by
    intro hzero
    rw [riemannZeta_def_of_ne_zero h1s0, hzero, zero_div] at hzeta1s
    exact hzeta1s rfl
  have hcomps : completedRiemannZeta s ≠ 0 := by
    rwa [completedRiemannZeta_one_sub] at hcomp1s
  have hpi_ne : (Real.pi : ℂ) ≠ 0 := Complex.ofReal_ne_zero.mpr Real.pi_ne_zero
  have hcpow_ne : (Real.pi : ℂ) ^ (-s / 2) ≠ 0 := by
    rw [Complex.cpow_def_of_ne_zero hpi_ne]
    exact Complex.exp_ne_zero _
  have hgamma_ne : Complex.Gamma (s / 2) ≠ 0 := by
    apply Complex.Gamma_ne_zero
    intro m hm
    have h2 : (2 : ℂ) ≠ 0 := by norm_num
    cases m with
    | zero =>
      rw [Nat.cast_zero, neg_zero] at hm
      exact hs0 ((div_eq_zero_iff.mp hm).resolve_right h2)
    | succ n =>
      apply hs.2.1
      refine ⟨n, ?_⟩
      rw [Nat.cast_succ] at hm
      calc s = (s / 2) * 2 := (div_mul_cancel₀ s h2).symm
        _ = (-((n : ℂ) + 1)) * 2 := by rw [hm]
        _ = -2 * ((n : ℂ) + 1) := by ring
  have hdef : riemannZeta s =
      completedRiemannZeta s / ((Real.pi : ℂ) ^ (-s / 2) * Complex.Gamma (s / 2)) := by
    rw [riemannZeta_eq_completedRiemannZeta₀ hs0, ← completedRiemannZeta_eq]
  have hzeta_ne : riemannZeta s ≠ 0 := by
    rw [hdef]
    exact div_ne_zero hcomps (mul_ne_zero hcpow_ne hgamma_ne)
  exact hzeta_ne hs.1

/-- Unconditional localization: every nontrivial zero of `riemannZeta` lies in `0 < Re s < 1`. -/
theorem nontrivialZero_in_criticalStrip {s : ℂ} (hs : IsNontrivialZero s) :
    0 < s.re ∧ s.re < 1 :=
  ⟨nontrivialZero_re_pos hs, nontrivialZero_re_lt_one hs⟩

/-- Unconditional functional-equation reflection inside `0 < Re s < 1`. -/
theorem criticalStrip_zero_reflection {s : ℂ}
    (h0 : 0 < s.re) (h1 : s.re < 1) (hz : riemannZeta s = 0) :
    riemannZeta (1 - s) = 0 ∧ 0 < (1 - s).re ∧ (1 - s).re < 1 := by
  have hs0 : s ≠ 0 := by
    intro h
    rw [h, Complex.zero_re] at h0
    linarith
  have h1s_re_pos : 0 < (1 - s).re := by
    rw [Complex.sub_re, Complex.one_re]
    linarith
  have h1s_re_lt : (1 - s).re < 1 := by
    rw [Complex.sub_re, Complex.one_re]
    linarith
  have h1s0 : 1 - s ≠ 0 := by
    intro h
    rw [h, Complex.zero_re] at h1s_re_pos
    linarith
  have h_comp : completedRiemannZeta s = 0 := by
    rw [riemannZeta_def_of_ne_zero hs0] at hz
    have hG : s.Gammaℝ ≠ 0 := Complex.Gammaℝ_ne_zero_of_re_pos h0
    exact (div_eq_zero_iff.mp hz).resolve_right hG
  have h_comp_refl : completedRiemannZeta (1 - s) = 0 := by
    rw [completedRiemannZeta_one_sub, h_comp]
  have h_zeta_refl : riemannZeta (1 - s) = 0 := by
    rw [riemannZeta_def_of_ne_zero h1s0, h_comp_refl, zero_div]
  exact ⟨h_zeta_refl, h1s_re_pos, h1s_re_lt⟩

/-- Symmetry cuts the critical strip in half. -/
theorem criticalStrip_RH_iff_no_right_half_zeros :
    (∀ s : ℂ, 0 < s.re → s.re < 1 → riemannZeta s = 0 → s.re = 1 / 2) ↔
    (∀ ρ : ℂ, 1 / 2 < ρ.re → ρ.re < 1 → riemannZeta ρ ≠ 0) := by
  constructor
  · intro hRH ρ hhalf h1 hz
    have h0 : 0 < ρ.re := by linarith
    have heq := hRH ρ h0 h1 hz
    linarith
  · intro hno s h0 h1 hz
    rcases lt_trichotomy s.re (1 / 2) with hlt | heq | hgt
    · exfalso
      obtain ⟨hz', _, h1'⟩ := criticalStrip_zero_reflection h0 h1 hz
      have hhalf' : 1 / 2 < (1 - s).re := by
        rw [Complex.sub_re, Complex.one_re]
        linarith
      exact hno (1 - s) hhalf' h1' hz'
    · exact heq
    · exfalso
      exact hno s hgt h1 hz

/-- Unconditional equivalence with Mathlib's official `RiemannHypothesis`. -/
theorem riemannHypothesis_iff_no_right_half_zeros :
    RiemannHypothesis ↔ ∀ ρ : ℂ, 1 / 2 < ρ.re → ρ.re < 1 → riemannZeta ρ ≠ 0 := by
  constructor
  · intro hRH ρ hhalf h1 hz
    have htriv : ¬∃ n : ℕ, ρ = -2 * ((n : ℂ) + 1) := by
      rintro ⟨n, rfl⟩
      simp at hhalf
      have hn : (0 : ℝ) ≤ (n : ℝ) := Nat.cast_nonneg n
      linarith
    have hne1 : ρ ≠ 1 := by
      intro h
      rw [h, Complex.one_re] at h1
      linarith
    have heq := hRH ρ hz htriv hne1
    linarith
  · intro hno
    rw [riemannHypothesis_iff_nontrivialZeros]
    intro s hs
    obtain ⟨h0, h1⟩ := nontrivialZero_in_criticalStrip hs
    exact (criticalStrip_RH_iff_no_right_half_zeros.mpr hno) s h0 h1 hs.1


/-!
=========================================================================================
PART 2: MODAL RIGIDITY, POSITIVE LOWER DENSITY & RESTORED `e^v` JACOBIAN
=========================================================================================
-/

/-- The normalized explicit-formula / Marchenko mode `f_ρ(u) = exp((ρ - 1/2) * u)`. -/
noncomputable def zeroMode (ρ : ℂ) (u : ℝ) : ℂ :=
  Complex.exp ((ρ - ((1 / 2 : ℝ) : ℂ)) * (u : ℂ))

lemma zeroMode_norm (ρ : ℂ) (u : ℝ) :
    ‖zeroMode ρ u‖ = Real.exp ((ρ.re - 1 / 2) * u) := by
  unfold zeroMode
  rw [Complex.norm_exp]
  congr 1
  simp [Complex.mul_re, Complex.sub_re, Complex.ofReal_re, Complex.ofReal_im]

lemma zeroMode_norm_sq (ρ : ℂ) (u : ℝ) :
    ‖zeroMode ρ u‖ ^ 2 = Real.exp (2 * (ρ.re - 1 / 2) * u) := by
  rw [zeroMode_norm, sq, ← Real.exp_add]
  congr 1
  ring

/-- Every zero mode is square-integrable on EVERY bounded interval `[-R, R]`. -/
theorem zeroMode_integrableOn_finite_interval (ρ : ℂ) (R : ℝ) :
    IntegrableOn (fun u : ℝ => ‖zeroMode ρ u‖ ^ 2) (Icc (-R) R) volume := by
  have h_eq : (fun u : ℝ => ‖zeroMode ρ u‖ ^ 2) =
      (fun u : ℝ => Real.exp (2 * (ρ.re - 1 / 2) * u)) := by
    ext u
    exact zeroMode_norm_sq ρ u
  rw [h_eq]
  exact (Real.continuous_exp.comp (continuous_const.mul continuous_id)).integrableOn_Icc

/-- A strictly positive uniform lower bound on a measurable set of infinite measure forbids `L¹`. -/
theorem not_integrableOn_of_pos_lower_bound_on_infinite_set
    {f : ℝ → ℝ} {E : Set ℝ} {c : ℝ}
    (hc : 0 < c) (hE_meas : MeasurableSet E) (hE_inf : volume E = ⊤)
    (h_bound : ∀ r ∈ E, c ≤ f r) :
    ¬ IntegrableOn f E volume := by
  intro h_int
  have h_const : IntegrableOn (fun _ : ℝ => c) E volume := by
    refine h_int.mono' aestronglyMeasurable_const ?_
    filter_upwards [ae_restrict_mem hE_meas] with r hr
    rw [Real.norm_eq_abs, abs_of_pos hc]
    exact h_bound r hr
  rw [integrableOn_const_iff] at h_const
  have hc_ne : c ≠ 0 := ne_of_gt hc
  simp [hc_ne, hE_inf] at h_const

/-- Positive lower asymptotic density implies infinite Lebesgue measure (`volume E = ⊤`). -/
theorem volume_eq_top_of_pos_lower_density
    {E : Set ℝ} {η T0 : ℝ}
    (hη : 0 < η)
    (hdens : ∀ T : ℝ, T0 ≤ T → ENNReal.ofReal (η * T) ≤ volume (E ∩ Icc 0 T)) :
    volume E = ⊤ := by
  by_contra hne
  set M : ℝ := (volume E).toReal with hM_def
  set T : ℝ := max T0 ((M + 1) / η)
  have hT0 : T0 ≤ T := le_max_left _ _
  have hT1 : (M + 1) / η ≤ T := le_max_right _ _
  have h_le : ENNReal.ofReal (η * T) ≤ volume E :=
    (hdens T hT0).trans (measure_mono inter_subset_left)
  have h_vol_eq : volume E = ENNReal.ofReal M := by
    rw [hM_def]
    exact (ENNReal.ofReal_toReal hne).symm
  rw [h_vol_eq] at h_le
  have h_mul : M + 1 ≤ η * T := by
    have h := mul_le_mul_of_nonneg_left hT1 (le_of_lt hη)
    rwa [mul_div_cancel₀ _ (ne_of_gt hη)] at h
  have hM_nonneg : 0 ≤ M := ENNReal.toReal_nonneg
  have h_real : η * T ≤ M := (ENNReal.ofReal_le_ofReal_iff hM_nonneg).mp h_le
  linarith

/-- Unconditional half-line divergence of `exp(a * r)` on `(0, ∞)` whenever `a ≥ 0`. -/
theorem not_integrableOn_exp_Ioi_of_nonneg {a : ℝ} (ha : 0 ≤ a) :
    ¬ IntegrableOn (fun r : ℝ => Real.exp (a * r)) (Ioi 0) volume := by
  refine not_integrableOn_of_pos_lower_bound_on_infinite_set
    (c := 1) zero_lt_one measurableSet_Ioi Real.volume_Ioi ?_
  intro r hr
  exact Real.one_le_exp (mul_nonneg ha (le_of_lt hr))

/-- Two-sided single-mode boundedness on `[0, ∞)` holds if and only if `Re ρ = 1/2`. -/
theorem single_mode_pair_bounded_iff_critical (ρ : ℂ) :
    ((∃ M : ℝ, ∀ u : ℝ, 0 ≤ u → ‖zeroMode ρ u‖ ≤ M) ∧
     (∃ M : ℝ, ∀ u : ℝ, 0 ≤ u → ‖zeroMode (1 - ρ) u‖ ≤ M)) ↔
    ρ.re = 1 / 2 := by
  constructor
  · rintro ⟨⟨M1, hM1⟩, ⟨M2, hM2⟩⟩
    rcases lt_trichotomy ρ.re (1 / 2) with hlt | heq | hgt
    · exfalso
      set δ : ℝ := (1 - ρ).re - 1 / 2 with hδ_def
      have hδ : 0 < δ := by
        rw [hδ_def, Complex.sub_re, Complex.one_re]
        linarith
      set u : ℝ := max 0 ((M2 + 1) / δ)
      have hu0 : 0 ≤ u := le_max_left _ _
      have hle := hM2 u hu0
      rw [zeroMode_norm] at hle
      have h_exp : 1 + δ * u ≤ Real.exp (δ * u) := by
        linarith [Real.add_one_le_exp (δ * u)]
      have h_du : M2 + 1 ≤ δ * u := by
        have hu1 : (M2 + 1) / δ ≤ u := le_max_right _ _
        have hmul := mul_le_mul_of_nonneg_left hu1 (le_of_lt hδ)
        rwa [mul_div_cancel₀ _ (ne_of_gt hδ)] at hmul
      linarith
    · exact heq
    · exfalso
      set δ : ℝ := ρ.re - 1 / 2 with hδ_def
      have hδ : 0 < δ := by
        rw [hδ_def]
        linarith
      set u : ℝ := max 0 ((M1 + 1) / δ)
      have hu0 : 0 ≤ u := le_max_left _ _
      have hle := hM1 u hu0
      rw [zeroMode_norm] at hle
      have h_exp : 1 + δ * u ≤ Real.exp (δ * u) := by
        linarith [Real.add_one_le_exp (δ * u)]
      have h_du : M1 + 1 ≤ δ * u := by
        have hu1 : (M1 + 1) / δ ≤ u := le_max_right _ _
        have hmul := mul_le_mul_of_nonneg_left hu1 (le_of_lt hδ)
        rwa [mul_div_cancel₀ _ (ne_of_gt hδ)] at hmul
      linarith
  · intro heq
    constructor
    · refine ⟨1, fun u _ => ?_⟩
      rw [zeroMode_norm, heq]
      norm_num
    · refine ⟨1, fun u _ => ?_⟩
      rw [zeroMode_norm]
      have h1 : (1 - ρ).re - 1 / 2 = 0 := by
        rw [Complex.sub_re, Complex.one_re, heq]
        norm_num
      rw [h1, zero_mul, Real.exp_zero]

/-- Exact algebraic Jacobian identity under `x = e^v`, `dx = e^v dv`. -/
theorem jacobian_change_of_variables_integrand (err_at_exp_v v : ℝ) :
    (err_at_exp_v ^ 2 / (Real.exp v) ^ 2) * Real.exp v =
    (Real.exp (-v / 2) * err_at_exp_v) ^ 2 := by
  have hpos : Real.exp v ≠ 0 := ne_of_gt (Real.exp_pos v)
  have hhalf : Real.exp (-v / 2) ^ 2 = (Real.exp v)⁻¹ := by
    rw [sq, ← Real.exp_add, ← Real.exp_neg]
    congr 1
    ring
  rw [mul_pow, hhalf]
  field_simp [hpos]

/-- With the `e^v` Jacobian restored, `exp(v - d * v^(3/5))` is NOT integrable on `(10, ∞)`. -/
theorem not_integrableOn_korobov_with_jacobian {d : ℝ} (hd : 0 < d) :
    ¬ IntegrableOn (fun v : ℝ => Real.exp (v - d * v ^ (3 / 5 : ℝ))) (Ioi 10) volume := by
  intro h_int
  set V0 : ℝ := max 10 ((d + 1) ^ 3)
  have h_sub : Ioi V0 ⊆ Ioi (10 : ℝ) := Ioi_subset_Ioi (le_max_left _ _)
  have h_int_tail :
      IntegrableOn (fun v : ℝ => Real.exp (v - d * v ^ (3 / 5 : ℝ))) (Ioi V0) volume :=
    h_int.mono_set h_sub
  refine not_integrableOn_of_pos_lower_bound_on_infinite_set
    (c := 1) zero_lt_one measurableSet_Ioi Real.volume_Ioi ?_ h_int_tail
  intro v hv
  have hv_gt_pow : (d + 1) ^ 3 < v := lt_of_le_of_lt (le_max_right _ _) hv
  have hd1_gt_one : (1 : ℝ) < d + 1 := by linarith
  have hd1_pos : (0 : ℝ) < d + 1 := by linarith
  have hv_pos : (0 : ℝ) < v := by
    have h1 : (1 : ℝ) < (d + 1) ^ 3 := one_lt_pow₀ hd1_gt_one (by norm_num)
    linarith
  have hv_rpow_two_fifths : d ≤ v ^ (2 / 5 : ℝ) := by
    have hstep1 : d + 1 ≤ (d + 1) ^ (6 / 5 : ℝ) := by
      calc d + 1 = (d + 1) ^ (1 : ℝ) := (Real.rpow_one (d + 1)).symm
        _ ≤ (d + 1) ^ (6 / 5 : ℝ) :=
          Real.rpow_le_rpow_of_exponent_le (le_of_lt hd1_gt_one) (by norm_num)
    have hstep2 : (d + 1) ^ (6 / 5 : ℝ) = ((d + 1) ^ (3 : ℝ)) ^ (2 / 5 : ℝ) := by
      rw [← Real.rpow_mul (le_of_lt hd1_pos)]
      norm_num
    have hstep3 : ((d + 1) ^ (3 : ℝ)) ^ (2 / 5 : ℝ) ≤ v ^ (2 / 5 : ℝ) := by
      apply Real.rpow_le_rpow (Real.rpow_nonneg (le_of_lt hd1_pos) _)
      · rw [show (3 : ℝ) = ((3 : ℕ) : ℝ) by norm_num, Real.rpow_natCast]
        exact le_of_lt hv_gt_pow
      · norm_num
    linarith
  have hv_rpow_three_fifths_nonneg : 0 ≤ v ^ (3 / 5 : ℝ) :=
    Real.rpow_nonneg (le_of_lt hv_pos) _
  have h_dom : d * v ^ (3 / 5 : ℝ) ≤ v := by
    calc d * v ^ (3 / 5 : ℝ)
        ≤ v ^ (2 / 5 : ℝ) * v ^ (3 / 5 : ℝ) :=
          mul_le_mul_of_nonneg_right hv_rpow_two_fifths hv_rpow_three_fifths_nonneg
      _ = v ^ ((2 / 5 : ℝ) + (3 / 5 : ℝ)) := (Real.rpow_add hv_pos _ _).symm
      _ = v ^ (1 : ℝ) := by norm_num
      _ = v := Real.rpow_one v
  exact Real.one_le_exp (sub_nonneg.mpr h_dom)


/-!
=========================================================================================
PART 3: CONCRETE CHEBYSHEV PRIME SIGNAL BUILT FROM MATHLIB'S `vonMangoldt`
=========================================================================================
-/

/-- Concrete Chebyshev prime-power counting function `ψ(x) = ∑_{1 ≤ n ≤ ⌊x⌋} Λ(n)`. -/
noncomputable def chebyshevPsi (x : ℝ) : ℝ :=
  ∑ n ∈ Finset.Icc 1 ⌊x⌋₊, ArithmeticFunction.vonMangoldt n

/-- The concrete normalized prime signal `F(u) = e^{-u/2} (ψ(e^u) - e^u)` (embedded in `ℂ`). -/
noncomputable def primeSignal (u : ℝ) : ℂ :=
  ((Real.exp (-u / 2) * (chebyshevPsi (Real.exp u) - Real.exp u) : ℝ) : ℂ)

theorem chebyshevPsi_nonneg (x : ℝ) : 0 ≤ chebyshevPsi x :=
  Finset.sum_nonneg fun _ _ => ArithmeticFunction.vonMangoldt_nonneg

theorem chebyshevPsi_mono : Monotone chebyshevPsi := by
  intro x y hxy
  unfold chebyshevPsi
  apply Finset.sum_le_sum_of_subset_of_nonneg
  · exact Finset.Icc_subset_Icc_right (Nat.floor_mono hxy)
  · intro _ _ _
    exact ArithmeticFunction.vonMangoldt_nonneg

/-- Elementary unconditional upper bound: `ψ(x) ≤ x log x` for all `x ≥ 1`. -/
theorem chebyshevPsi_le_mul_log {x : ℝ} (hx : 1 ≤ x) :
    chebyshevPsi x ≤ x * Real.log x := by
  unfold chebyshevPsi
  have hlog_nonneg : 0 ≤ Real.log x := Real.log_nonneg hx
  calc ∑ n ∈ Finset.Icc 1 ⌊x⌋₊, ArithmeticFunction.vonMangoldt n
      ≤ ∑ _n ∈ Finset.Icc 1 ⌊x⌋₊, Real.log x := by
        apply Finset.sum_le_sum
        intro n hn
        have hn1 : 1 ≤ n := (Finset.mem_Icc.mp hn).1
        have hn_le_floor : n ≤ ⌊x⌋₊ := (Finset.mem_Icc.mp hn).2
        have hn_pos : (0 : ℝ) < (n : ℝ) := Nat.cast_pos.mpr (by omega)
        have hn_le_x : (n : ℝ) ≤ x :=
          (Nat.cast_le.mpr hn_le_floor).trans (Nat.floor_le (by linarith))
        have h1 : ArithmeticFunction.vonMangoldt n ≤ Real.log (n : ℝ) :=
          ArithmeticFunction.vonMangoldt_le_log
        have h2 : Real.log (n : ℝ) ≤ Real.log x := Real.log_le_log hn_pos hn_le_x
        exact h1.trans h2
    _ = ((Finset.Icc 1 ⌊x⌋₊).card : ℝ) * Real.log x := by
        rw [Finset.sum_const, nsmul_eq_mul]
    _ = (⌊x⌋₊ : ℝ) * Real.log x := by
        rw [Nat.card_Icc, Nat.add_sub_cancel]
    _ ≤ x * Real.log x :=
        mul_le_mul_of_nonneg_right (Nat.floor_le (by linarith)) hlog_nonneg

/-- Concrete elementary growth envelope for the normalized prime signal on `[0, ∞)`. -/
theorem primeSignal_norm_le {u : ℝ} (hu : 0 ≤ u) :
    ‖primeSignal u‖ ≤ (u + 1) * Real.exp (u / 2) := by
  unfold primeSignal
  rw [Complex.norm_real, Real.norm_eq_abs, abs_mul, abs_of_pos (Real.exp_pos _)]
  have hexp_ge_one : 1 ≤ Real.exp u := Real.one_le_exp hu
  have hpsi_nonneg : 0 ≤ chebyshevPsi (Real.exp u) := chebyshevPsi_nonneg (Real.exp u)
  have hpsi_le : chebyshevPsi (Real.exp u) ≤ Real.exp u * u := by
    have h := chebyshevPsi_le_mul_log hexp_ge_one
    rwa [Real.log_exp] at h
  have hexp_pos : 0 ≤ Real.exp u := le_of_lt (Real.exp_pos u)
  have habs : |chebyshevPsi (Real.exp u) - Real.exp u| ≤ (u + 1) * Real.exp u := by
    rw [abs_le]
    constructor <;> nlinarith
  have h_exp_prod : Real.exp (-u / 2) * Real.exp u = Real.exp (u / 2) := by
    rw [← Real.exp_add]
    congr 1
    ring
  calc Real.exp (-u / 2) * |chebyshevPsi (Real.exp u) - Real.exp u|
      ≤ Real.exp (-u / 2) * ((u + 1) * Real.exp u) :=
        mul_le_mul_of_nonneg_left habs (le_of_lt (Real.exp_pos _))
    _ = (u + 1) * (Real.exp (-u / 2) * Real.exp u) := by ring
    _ = (u + 1) * Real.exp (u / 2) := by rw [h_exp_prod]

/-- Unconditional measurability of the concrete normalized prime signal `F(u)`. -/
theorem primeSignal_aestronglyMeasurable :
    AEStronglyMeasurable primeSignal (volume.restrict (Ioi 0)) := by
  have h_psi_meas : Measurable chebyshevPsi := chebyshevPsi_mono.measurable
  have h_exp_meas : Measurable Real.exp := Real.continuous_exp.measurable
  have h_inner :
      Measurable (fun u : ℝ => Real.exp (-u / 2) * (chebyshevPsi (Real.exp u) - Real.exp u)) :=
    (Real.continuous_exp.comp (continuous_id.neg.div_const 2)).measurable.mul
      ((h_psi_meas.comp h_exp_meas).sub h_exp_meas)
  exact (Complex.continuous_ofReal.measurable.comp h_inner).aestronglyMeasurable

/-- Unconditional Chebyshev Laplace abscissa: `‖F(u)‖ e^{-ε u} ∈ L¹(0, ∞)` for every `ε > 1/2`. -/
theorem primeSignal_laplace_integrable_of_gt_half {ε : ℝ} (hε : 1 / 2 < ε) :
    IntegrableOn (fun u : ℝ => ‖primeSignal u‖ * Real.exp (-ε * u)) (Ioi 0) volume := by
  set δ : ℝ := ε - 1 / 2 with hδ_def
  have hδ : 0 < δ := by
    rw [hδ_def]
    linarith
  set c : ℝ := δ / 2 with hc_def
  have hc : 0 < c := by
    rw [hc_def]
    linarith
  have h_exp : IntegrableOn (fun u : ℝ => Real.exp (-c * u)) (Ioi 0) volume :=
    integrableOn_exp_mul_Ioi (a := -c) (by linarith) 0
  have h_dom : IntegrableOn (fun u : ℝ => (1 / c + 1) * Real.exp (-c * u)) (Ioi 0) volume :=
    h_exp.const_mul (1 / c + 1)
  have h_meas :
      AEStronglyMeasurable (fun u : ℝ => ‖primeSignal u‖ * Real.exp (-ε * u))
        (volume.restrict (Ioi 0)) :=
    primeSignal_aestronglyMeasurable.norm.mul
      (Real.continuous_exp.comp (continuous_const.mul continuous_id)).aestronglyMeasurable
  refine h_dom.mono' h_meas ?_
  filter_upwards [ae_restrict_mem measurableSet_Ioi] with u hu
  have hu_nonneg : 0 ≤ u := le_of_lt hu
  have h_nonneg : 0 ≤ ‖primeSignal u‖ * Real.exp (-ε * u) :=
    mul_nonneg (norm_nonneg _) (le_of_lt (Real.exp_pos _))
  rw [Real.norm_eq_abs, abs_of_nonneg h_nonneg]
  have h_cu_nonneg : 0 ≤ c * u := mul_nonneg (le_of_lt hc) hu_nonneg
  have h_exp_ge_one : 1 ≤ Real.exp (c * u) := Real.one_le_exp h_cu_nonneg
  have h_exp_ge_cu : c * u ≤ Real.exp (c * u) := by
    linarith [Real.add_one_le_exp (c * u)]
  have h_u_le : u ≤ (1 / c) * Real.exp (c * u) := by
    have hmul := mul_le_mul_of_nonneg_left h_exp_ge_cu (le_of_lt (one_div_pos.mpr hc))
    have hcancel : (1 / c) * (c * u) = u := by
      rw [← mul_assoc, one_div_mul_cancel (ne_of_gt hc), one_mul]
    rwa [hcancel] at hmul
  have h_u1_le : u + 1 ≤ (1 / c + 1) * Real.exp (c * u) := by
    rw [add_mul, one_mul]
    linarith
  have h_exp_combine :
      Real.exp (c * u) * Real.exp (u / 2) * Real.exp (-ε * u) = Real.exp (-c * u) := by
    rw [← Real.exp_add, ← Real.exp_add]
    congr 1
    rw [hc_def, hδ_def]
    ring
  calc ‖primeSignal u‖ * Real.exp (-ε * u)
      ≤ ((u + 1) * Real.exp (u / 2)) * Real.exp (-ε * u) :=
        mul_le_mul_of_nonneg_right (primeSignal_norm_le hu_nonneg) (le_of_lt (Real.exp_pos _))
    _ ≤ (((1 / c + 1) * Real.exp (c * u)) * Real.exp (u / 2)) * Real.exp (-ε * u) := by
        apply mul_le_mul_of_nonneg_right _ (le_of_lt (Real.exp_pos _))
        exact mul_le_mul_of_nonneg_right h_u1_le (le_of_lt (Real.exp_pos _))
    _ = (1 / c + 1) * (Real.exp (c * u) * Real.exp (u / 2) * Real.exp (-ε * u)) := by ring
    _ = (1 / c + 1) * Real.exp (-c * u) := by rw [h_exp_combine]


/-!
=========================================================================================
PART 4: THE ε₀-LADDER & SINGLE-HYPOTHESIS MELLIN-LAPLACE CLOSURE
=========================================================================================
-/

/-- General Laplace-weighted `L¹` admissibility above an abscissa `ε₀`:
    `‖K(r)‖ e^{-ε r} ∈ L¹(0, ∞)` for every `ε > ε₀`. -/
def LaplaceAdmissibleAt (K : ℝ → ℂ) (ε₀ : ℝ) : Prop :=
  ∀ ε : ℝ, ε₀ < ε → IntegrableOn (fun r : ℝ => ‖K r‖ * Real.exp (-ε * r)) (Ioi 0) volume

/-- Full Laplace-weighted `L¹` admissibility on `(0, ∞)` (`ε₀ = 0`). -/
def LaplaceAdmissible (K : ℝ → ℂ) : Prop :=
  LaplaceAdmissibleAt K 0

/-- Monotonicity along the ε₀-ladder: any tighter abscissa implies every looser abscissa. -/
theorem laplaceAdmissibleAt_mono {K : ℝ → ℂ} {ε₀ ε₁ : ℝ} (h : ε₀ ≤ ε₁)
    (h_adm : LaplaceAdmissibleAt K ε₀) :
    LaplaceAdmissibleAt K ε₁ :=
  fun ε hε => h_adm ε (lt_of_le_of_lt h hε)

/-- Unconditional top rung of the ladder (`ε₀ = 1/2`), directly from `vonMangoldt`. -/
theorem primeSignal_laplaceAdmissibleAt_half :
    LaplaceAdmissibleAt primeSignal (1 / 2) :=
  fun _ hε => primeSignal_laplace_integrable_of_gt_half hε

/-- Unconditional sanity check: every measurable bounded oscillatory kernel is `LaplaceAdmissible`. -/
theorem laplaceAdmissible_of_bounded
    {K : ℝ → ℂ} {B : ℝ}
    (hmeas : AEStronglyMeasurable K (volume.restrict (Ioi 0)))
    (hbound : ∀ r : ℝ, 0 < r → ‖K r‖ ≤ B) :
    LaplaceAdmissible K := by
  intro ε hε
  have h_exp : IntegrableOn (fun r : ℝ => Real.exp (-ε * r)) (Ioi 0) volume :=
    integrableOn_exp_mul_Ioi (a := -ε) (by linarith) 0
  have h_dom : IntegrableOn (fun r : ℝ => B * Real.exp (-ε * r)) (Ioi 0) volume :=
    h_exp.const_mul B
  have h_meas_prod :
      AEStronglyMeasurable (fun r : ℝ => ‖K r‖ * Real.exp (-ε * r)) (volume.restrict (Ioi 0)) :=
    hmeas.norm.mul (Real.continuous_exp.comp (continuous_const.mul continuous_id)).aestronglyMeasurable
  refine h_dom.mono' h_meas_prod ?_
  filter_upwards [ae_restrict_mem measurableSet_Ioi] with r hr
  have h_nonneg : 0 ≤ ‖K r‖ * Real.exp (-ε * r) :=
    mul_nonneg (norm_nonneg _) (le_of_lt (Real.exp_pos _))
  rw [Real.norm_eq_abs, abs_of_nonneg h_nonneg]
  exact mul_le_mul_of_nonneg_right (hbound r hr) (le_of_lt (Real.exp_pos _))

/-- The Mellin-Laplace transform of the concrete normalized prime signal:
    `G(s) = ∫₀^∞ F(u) e^{-(s - 1/2) u} du = ∫₀^∞ (ψ(e^u) - e^u) e^{-s u} du`. -/
noncomputable def primeLaplace (s : ℂ) : ℂ :=
  ∫ u in Ioi (0 : ℝ), primeSignal u * Complex.exp (-(s - ((1 / 2 : ℝ) : ℂ)) * (u : ℂ))

private lemma primeLaplace_integrand_eq (s : ℂ) (u : ℝ) :
    primeSignal u * Complex.exp (-(s - ((1 / 2 : ℝ) : ℂ)) * (u : ℂ)) =
      ((chebyshevPsi (Real.exp u) : ℝ) : ℂ) * Complex.exp (-s * (u : ℂ)) -
        Complex.exp (-(s - 1) * (u : ℂ)) := by
  unfold primeSignal
  rw [Complex.ofReal_mul, Complex.ofReal_sub]
  have h1 :
      ((Real.exp (-u / 2) : ℝ) : ℂ) * Complex.exp (-(s - ((1 / 2 : ℝ) : ℂ)) * (u : ℂ)) =
        Complex.exp (-s * (u : ℂ)) := by
    rw [Complex.ofReal_exp, ← Complex.exp_add]
    congr 1
    rw [Complex.ofReal_div, Complex.ofReal_neg, Complex.ofReal_ofNat,
      Complex.ofReal_div, Complex.ofReal_one, Complex.ofReal_ofNat]
    ring
  have h2 :
      ((Real.exp u : ℝ) : ℂ) * Complex.exp (-s * (u : ℂ)) =
        Complex.exp (-(s - 1) * (u : ℂ)) := by
    rw [Complex.ofReal_exp, ← Complex.exp_add]
    congr 1
    ring
  calc (((Real.exp (-u / 2) : ℝ) : ℂ) *
          (((chebyshevPsi (Real.exp u) : ℝ) : ℂ) - ((Real.exp u : ℝ) : ℂ))) *
        Complex.exp (-(s - ((1 / 2 : ℝ) : ℂ)) * (u : ℂ))
      = (((chebyshevPsi (Real.exp u) : ℝ) : ℂ) - ((Real.exp u : ℝ) : ℂ)) *
          (((Real.exp (-u / 2) : ℝ) : ℂ) *
            Complex.exp (-(s - ((1 / 2 : ℝ) : ℂ)) * (u : ℂ))) := by ring
    _ = (((chebyshevPsi (Real.exp u) : ℝ) : ℂ) - ((Real.exp u : ℝ) : ℂ)) *
          Complex.exp (-s * (u : ℂ)) := by rw [h1]
    _ = ((chebyshevPsi (Real.exp u) : ℝ) : ℂ) * Complex.exp (-s * (u : ℂ)) -
          ((Real.exp u : ℝ) : ℂ) * Complex.exp (-s * (u : ℂ)) := by ring
    _ = ((chebyshevPsi (Real.exp u) : ℝ) : ℂ) * Complex.exp (-s * (u : ℂ)) -
          Complex.exp (-(s - 1) * (u : ℂ)) := by rw [h2]

/-- Step 1 (Generalized Holomorphicity on the ε₀-Ladder):
    `LaplaceAdmissibleAt primeSignal ε₀` implies that `primeLaplace` is complex-differentiable
    everywhere on the half-plane `{s : ℂ | 1 / 2 + ε₀ < s.re}`. -/
theorem primeLaplace_differentiableOn_at {ε₀ : ℝ}
    (h_adm : LaplaceAdmissibleAt primeSignal ε₀) :
    DifferentiableOn ℂ primeLaplace {s : ℂ | 1 / 2 + ε₀ < s.re} := by
  intro s₀ hs₀
  change 1 / 2 + ε₀ < s₀.re at hs₀
  set δ : ℝ := (s₀.re - (1 / 2 + ε₀)) / 3 with hδ_def
  have hδ : 0 < δ := by
    rw [hδ_def]
    linarith
  set ε : ℝ := ε₀ + δ with hε_def
  have hε : ε₀ < ε := by
    rw [hε_def]
    linarith
  let F : ℂ → ℝ → ℂ := fun s u =>
    primeSignal u * Complex.exp (-(s - ((1 / 2 : ℝ) : ℂ)) * (u : ℂ))
  let F' : ℂ → ℝ → ℂ := fun s u =>
    -(u : ℂ) * primeSignal u * Complex.exp (-(s - ((1 / 2 : ℝ) : ℂ)) * (u : ℂ))
  let bound : ℝ → ℝ := fun u => (1 / δ) * (‖primeSignal u‖ * Real.exp (-ε * u))
  have hF_meas : ∀ s : ℂ, AEStronglyMeasurable (F s) (volume.restrict (Ioi (0 : ℝ))) := by
    intro s
    refine primeSignal_aestronglyMeasurable.mul ?_
    exact (Complex.continuous_exp.comp
      (continuous_const.mul Complex.continuous_ofReal)).aestronglyMeasurable
  have hF'_meas : AEStronglyMeasurable (F' s₀) (volume.restrict (Ioi (0 : ℝ))) := by
    refine ((Complex.continuous_ofReal.neg.aestronglyMeasurable).mul
      primeSignal_aestronglyMeasurable).mul ?_
    exact (Complex.continuous_exp.comp
      (continuous_const.mul Complex.continuous_ofReal)).aestronglyMeasurable
  have hF_int : Integrable (F s₀) (volume.restrict (Ioi (0 : ℝ))) := by
    refine (h_adm ε hε).mono' (hF_meas s₀) ?_
    filter_upwards [ae_restrict_mem measurableSet_Ioi] with u hu
    change ‖primeSignal u * Complex.exp (-(s₀ - ((1 / 2 : ℝ) : ℂ)) * (u : ℂ))‖ ≤
      ‖primeSignal u‖ * Real.exp (-ε * u)
    rw [norm_mul, Complex.norm_exp]
    have hre : (-(s₀ - ((1 / 2 : ℝ) : ℂ)) * (u : ℂ)).re = -(s₀.re - 1 / 2) * u := by
      simp [Complex.mul_re, Complex.sub_re, Complex.ofReal_re, Complex.ofReal_im]
    rw [hre]
    refine mul_le_mul_of_nonneg_left (Real.exp_le_exp.mpr ?_) (norm_nonneg _)
    have hle : -(s₀.re - 1 / 2) ≤ -ε := by
      rw [hε_def, hδ_def]
      linarith
    exact mul_le_mul_of_nonneg_right hle (le_of_lt hu)
  have hbound_int : Integrable bound (volume.restrict (Ioi (0 : ℝ))) :=
    (h_adm ε hε).const_mul (1 / δ)
  have h_bound :
      ∀ᵐ u ∂(volume.restrict (Ioi (0 : ℝ))),
        ∀ s ∈ Metric.ball s₀ δ, ‖F' s u‖ ≤ bound u := by
    filter_upwards [ae_restrict_mem measurableSet_Ioi] with u hu s hs
    have hdist : ‖s - s₀‖ < δ := by
      rwa [Metric.mem_ball, dist_eq_norm] at hs
    have hre_diff : |s.re - s₀.re| ≤ ‖s - s₀‖ := by
      simpa [Complex.sub_re] using Complex.abs_re_le_norm (s - s₀)
    have hre_le : ε + δ ≤ s.re - 1 / 2 := by
      rw [abs_le] at hre_diff
      rw [hε_def, hδ_def] at *
      linarith
    have h_exp_norm :
        ‖Complex.exp (-(s - ((1 / 2 : ℝ) : ℂ)) * (u : ℂ))‖ = Real.exp (-(s.re - 1 / 2) * u) := by
      rw [Complex.norm_exp]
      congr 1
      simp [Complex.mul_re, Complex.sub_re, Complex.ofReal_re, Complex.ofReal_im]
    have h_u_exp : u * Real.exp (-δ * u) ≤ 1 / δ := by
      have h1 : δ * u ≤ Real.exp (δ * u) := by
        linarith [Real.add_one_le_exp (δ * u)]
      have h2 : 0 < Real.exp (-δ * u) / δ := div_pos (Real.exp_pos _) hδ
      have h3 := mul_le_mul_of_nonneg_right h1 (le_of_lt h2)
      have hL : δ * u * (Real.exp (-δ * u) / δ) = u * Real.exp (-δ * u) := by
        field_simp [ne_of_gt hδ]
      have hR : Real.exp (δ * u) * (Real.exp (-δ * u) / δ) = 1 / δ := by
        have hmul : Real.exp (δ * u) * Real.exp (-δ * u) = 1 := by
          rw [← Real.exp_add]
          ring_nf
          exact Real.exp_zero
        calc Real.exp (δ * u) * (Real.exp (-δ * u) / δ)
            = (Real.exp (δ * u) * Real.exp (-δ * u)) / δ := by ring
          _ = 1 / δ := by rw [hmul]
      linarith
    have h_exp_dec : Real.exp (-(s.re - 1 / 2) * u) ≤ Real.exp (-δ * u) * Real.exp (-ε * u) := by
      rw [← Real.exp_add]
      apply Real.exp_le_exp.mpr
      have h_le2 : -(s.re - 1 / 2) ≤ -(ε + δ) := by linarith
      have h_mul := mul_le_mul_of_nonneg_right h_le2 (le_of_lt hu)
      linarith
    change ‖-(u : ℂ) * primeSignal u * Complex.exp (-(s - ((1 / 2 : ℝ) : ℂ)) * (u : ℂ))‖ ≤
      (1 / δ) * (‖primeSignal u‖ * Real.exp (-ε * u))
    rw [norm_mul, norm_mul, norm_neg, Complex.norm_real, Real.norm_eq_abs, abs_of_pos hu, h_exp_norm]
    calc u * ‖primeSignal u‖ * Real.exp (-(s.re - 1 / 2) * u)
        ≤ u * ‖primeSignal u‖ * (Real.exp (-δ * u) * Real.exp (-ε * u)) :=
          mul_le_mul_of_nonneg_left h_exp_dec (mul_nonneg (le_of_lt hu) (norm_nonneg _))
      _ = (u * Real.exp (-δ * u)) * (‖primeSignal u‖ * Real.exp (-ε * u)) := by ring
      _ ≤ (1 / δ) * (‖primeSignal u‖ * Real.exp (-ε * u)) :=
          mul_le_mul_of_nonneg_right h_u_exp
            (mul_nonneg (norm_nonneg _) (le_of_lt (Real.exp_pos _)))
  have h_diff :
      ∀ᵐ u ∂(volume.restrict (Ioi (0 : ℝ))),
        ∀ s ∈ Metric.ball s₀ δ, HasDerivAt (fun z => F z u) (F' s u) s := by
    refine Filter.Eventually.of_forall fun u s _ => ?_
    have hlin : HasDerivAt (fun z : ℂ => -(z - ((1 / 2 : ℝ) : ℂ)) * (u : ℂ)) (-(u : ℂ)) s := by
      have h1 : HasDerivAt (fun z : ℂ => -(z - ((1 / 2 : ℝ) : ℂ))) (-1) s :=
        ((hasDerivAt_id s).sub_const _).neg
      simpa using h1.mul_const (u : ℂ)
    have hexp :
        HasDerivAt (fun z : ℂ => Complex.exp (-(z - ((1 / 2 : ℝ) : ℂ)) * (u : ℂ)))
          (Complex.exp (-(s - ((1 / 2 : ℝ) : ℂ)) * (u : ℂ)) * (-(u : ℂ))) s :=
      hlin.cexp
    have hprod := hexp.const_mul (primeSignal u)
    convert hprod using 1
    dsimp [F']
    ring
  have hderiv := (hasDerivAt_integral_of_dominated_loc_of_deriv_le
    (Metric.ball_mem_nhds s₀ hδ)
    (Filter.Eventually.of_forall hF_meas)
    hF_int
    hF'_meas
    h_bound
    hbound_int
    h_diff).2
  exact hderiv.differentiableAt.differentiableWithinAt

/-- Specialization of holomorphicity to `ε₀ = 0` (`Re s > 1/2`). -/
theorem primeLaplace_differentiableOn (h_adm : LaplaceAdmissible primeSignal) :
    DifferentiableOn ℂ primeLaplace {s : ℂ | 1 / 2 < s.re} := by
  have h := primeLaplace_differentiableOn_at h_adm
  simpa only [add_zero] using h

private noncomputable def psiTerm (s : ℂ) (n : ℕ) (u : ℝ) : ℂ :=
  (Ici (Real.log (n : ℝ))).indicator
    (fun t : ℝ => ((ArithmeticFunction.vonMangoldt n : ℝ) : ℂ) * Complex.exp (-s * (t : ℂ))) u

private lemma psiTerm_zero (s : ℂ) (u : ℝ) : psiTerm s 0 u = 0 := by
  unfold psiTerm
  rw [ArithmeticFunction.map_zero]
  simp

private lemma psiTerm_one (s : ℂ) (u : ℝ) : psiTerm s 1 u = 0 := by
  unfold psiTerm
  rw [ArithmeticFunction.vonMangoldt_apply_one]
  simp

private lemma tsum_psiTerm_eq (s : ℂ) (u : ℝ) :
    (∑' n : ℕ, psiTerm s n u) =
      ((chebyshevPsi (Real.exp u) : ℝ) : ℂ) * Complex.exp (-s * (u : ℂ)) := by
  have h_out : ∀ n ∉ Finset.Icc 1 ⌊Real.exp u⌋₊, psiTerm s n u = 0 := by
    intro n hn
    by_cases hn0 : n = 0
    · rw [hn0]
      exact psiTerm_zero s u
    · have hn1 : 1 ≤ n := Nat.one_le_iff_ne_zero.mpr hn0
      have hgt : ⌊Real.exp u⌋₊ < n := by
        rw [Finset.mem_Icc] at hn
        omega
      have hexp_lt : Real.exp u < (n : ℝ) := (Nat.floor_lt (le_of_lt (Real.exp_pos u))).mp hgt
      have hu_lt : u < Real.log (n : ℝ) :=
        (Real.lt_log_iff_exp_lt (Nat.cast_pos.mpr (by omega))).mpr hexp_lt
      unfold psiTerm
      exact Set.indicator_of_notMem (not_le.mpr hu_lt) _
  rw [tsum_eq_sum h_out]
  have h_in :
      ∀ n ∈ Finset.Icc 1 ⌊Real.exp u⌋₊,
        psiTerm s n u =
          ((ArithmeticFunction.vonMangoldt n : ℝ) : ℂ) * Complex.exp (-s * (u : ℂ)) := by
    intro n hn
    have hn1 : 1 ≤ n := (Finset.mem_Icc.mp hn).1
    have hn2 : n ≤ ⌊Real.exp u⌋₊ := (Finset.mem_Icc.mp hn).2
    have hn_le_exp : (n : ℝ) ≤ Real.exp u :=
      (Nat.cast_le.mpr hn2).trans (Nat.floor_le (le_of_lt (Real.exp_pos u)))
    have hlog_le : Real.log (n : ℝ) ≤ u :=
      (Real.log_le_iff_le_exp (Nat.cast_pos.mpr (by omega))).mpr hn_le_exp
    unfold psiTerm
    exact Set.indicator_of_mem hlog_le _
  rw [Finset.sum_congr rfl h_in, ← Finset.sum_mul]
  congr 1
  unfold chebyshevPsi
  rw [Complex.ofReal_sum]

private lemma psiTerm_integrable {s : ℂ} (hs : 1 < s.re) (n : ℕ) :
    Integrable (psiTerm s n) (volume.restrict (Ioi (0 : ℝ))) := by
  have hneg : (-s).re < 0 := by
    rw [Complex.neg_re]
    linarith
  have hexp : IntegrableOn (fun t : ℝ => Complex.exp (-s * (t : ℂ))) (Ioi (0 : ℝ)) volume :=
    integrableOn_exp_mul_complex_Ioi hneg 0
  have hmul :
      IntegrableOn
        (fun t : ℝ => ((ArithmeticFunction.vonMangoldt n : ℝ) : ℂ) * Complex.exp (-s * (t : ℂ)))
        (Ioi (0 : ℝ)) volume :=
    hexp.const_mul _
  exact hmul.indicator measurableSet_Ici

private lemma integral_psiTerm_eq {s : ℂ} (hs : 1 < s.re) (n : ℕ) :
    (∫ u in Ioi (0 : ℝ), psiTerm s n u) =
      LSeries.term (fun k : ℕ => ((ArithmeticFunction.vonMangoldt k : ℝ) : ℂ)) s n / s := by
  by_cases hn0 : n = 0
  · subst hn0
    simp [psiTerm_zero, LSeries.term]
  · by_cases hn1 : n = 1
    · subst hn1
      simp [psiTerm_one, LSeries.term, ArithmeticFunction.vonMangoldt_apply_one]
    · have hn2 : 2 ≤ n := by omega
      have hlog_pos : 0 < Real.log (n : ℝ) := Real.log_pos (by exact_mod_cast (by omega : 1 < n))
      have hsub : Ici (Real.log (n : ℝ)) ⊆ Ioi (0 : ℝ) := fun t ht => lt_of_lt_of_le hlog_pos ht
      have hneg : (-s).re < 0 := by
        rw [Complex.neg_re]
        linarith
      have h_int :
          ∫ u in Ioi (0 : ℝ), psiTerm s n u =
            ((ArithmeticFunction.vonMangoldt n : ℝ) : ℂ) *
              (Complex.exp (-s * ((Real.log (n : ℝ) : ℝ) : ℂ)) / s) := by
        unfold psiTerm
        rw [setIntegral_indicator measurableSet_Ici, Set.inter_eq_right.mpr hsub,
          integral_Ici_eq_integral_Ioi, integral_const_mul,
          integral_exp_mul_complex_Ioi hneg (Real.log (n : ℝ))]
        ring
      have hn_ne_C : (n : ℂ) ≠ 0 := Nat.cast_ne_zero.mpr hn0
      have h_cpow :
          Complex.exp (-s * ((Real.log (n : ℝ) : ℝ) : ℂ)) = ((n : ℂ) ^ s)⁻¹ := by
        rw [Complex.cpow_def_of_ne_zero hn_ne_C, ← Complex.exp_neg]
        congr 1
        have hlogC : ((Real.log (n : ℝ) : ℝ) : ℂ) = Complex.log (n : ℂ) := by
          rw [← Complex.ofReal_natCast, Complex.ofReal_log (Nat.cast_nonneg n)]
        rw [hlogC]
        ring
      rw [h_int, h_cpow, LSeries.term_of_ne_zero hn0]
      ring

private lemma integral_norm_psiTerm_eq {s : ℂ} (hs : 1 < s.re) (n : ℕ) :
    (∫ u in Ioi (0 : ℝ), ‖psiTerm s n u‖) =
      (LSeries.term (fun k : ℕ => ((ArithmeticFunction.vonMangoldt k : ℝ) : ℂ)) (s.re : ℂ) n).re /
        s.re := by
  by_cases hn0 : n = 0
  · subst hn0
    simp [psiTerm_zero, LSeries.term]
  · by_cases hn1 : n = 1
    · subst hn1
      simp [psiTerm_one, LSeries.term, ArithmeticFunction.vonMangoldt_apply_one]
    · have hn2 : 2 ≤ n := by omega
      have hlog_pos : 0 < Real.log (n : ℝ) := Real.log_pos (by exact_mod_cast (by omega : 1 < n))
      have hsub : Ici (Real.log (n : ℝ)) ⊆ Ioi (0 : ℝ) := fun t ht => lt_of_lt_of_le hlog_pos ht
      have h_norm_eq :
          (fun u : ℝ => ‖psiTerm s n u‖) =
            (Ici (Real.log (n : ℝ))).indicator
              (fun t : ℝ => ArithmeticFunction.vonMangoldt n * Real.exp (-s.re * t)) := by
        ext u
        unfold psiTerm
        rw [norm_indicator_eq_indicator_norm]
        congr 1
        ext t
        rw [norm_mul, Complex.norm_real, Real.norm_eq_abs,
          abs_of_nonneg ArithmeticFunction.vonMangoldt_nonneg, Complex.norm_exp]
        congr 2
        simp [Complex.mul_re, Complex.neg_re, Complex.ofReal_re, Complex.ofReal_im]
      rw [h_norm_eq, setIntegral_indicator measurableSet_Ici, Set.inter_eq_right.mpr hsub,
        integral_Ici_eq_integral_Ioi, integral_const_mul,
        integral_exp_mul_Ioi (a := -s.re) (by linarith) (Real.log (n : ℝ))]
      have h_rpow : Real.exp (-s.re * Real.log (n : ℝ)) = ((n : ℝ) ^ s.re)⁻¹ := by
        have hn_pos : (0 : ℝ) < (n : ℝ) := Nat.cast_pos.mpr (by omega)
        rw [Real.rpow_def_of_pos hn_pos, ← Real.exp_neg]
        congr 1
        ring
      have h_lhs :
          ArithmeticFunction.vonMangoldt n * (-Real.exp (-s.re * Real.log (n : ℝ)) / -s.re) =
            (ArithmeticFunction.vonMangoldt n / (n : ℝ) ^ s.re) / s.re := by
        rw [h_rpow, neg_div_neg_eq]
        ring
      rw [h_lhs, LSeries.term_of_ne_zero hn0]
      congr 1
      have h_ofReal_cpow : (n : ℂ) ^ (s.re : ℂ) = (((n : ℝ) ^ s.re : ℝ) : ℂ) := by
        rw [← Complex.ofReal_natCast, Complex.ofReal_cpow (Nat.cast_nonneg n)]
      rw [h_ofReal_cpow, ← Complex.ofReal_div, Complex.ofReal_re]

/-- Step 2 (Exact Mellin-Laplace Identity): unconditionally for every `s : ℂ` with `1 < s.re`,
    `primeLaplace s = (-deriv riemannZeta s / riemannZeta s) / s - 1 / (s - 1)`. -/
theorem primeLaplace_eq_on_re_gt_one {s : ℂ} (hs : 1 < s.re) :
    primeLaplace s = (-deriv riemannZeta s / riemannZeta s) / s - 1 / (s - 1) := by
  have h_sum_re :
      Summable (fun n : ℕ =>
        (LSeries.term (fun k : ℕ => ((ArithmeticFunction.vonMangoldt k : ℝ) : ℂ)) (s.re : ℂ) n).re /
          s.re) := by
    have hL :
        LSeriesSummable (fun k : ℕ => ((ArithmeticFunction.vonMangoldt k : ℝ) : ℂ)) (s.re : ℂ) :=
      ArithmeticFunction.LSeriesSummable_vonMangoldt (by simpa using hs)
    exact (Complex.reCLM.summable hL).div_const s.re
  have h_sum_norm : Summable (fun n : ℕ => ∫ u in Ioi (0 : ℝ), ‖psiTerm s n u‖) := by
    convert h_sum_re using 1
    ext n
    exact integral_norm_psiTerm_eq hs n
  have h_tsum_eq :
      (∫ u in Ioi (0 : ℝ), ∑' n : ℕ, psiTerm s n u) =
        ∑' n : ℕ, ∫ u in Ioi (0 : ℝ), psiTerm s n u :=
    (MeasureTheory.integral_tsum_of_summable_integral_norm (psiTerm_integrable hs) h_sum_norm).symm
  have h_psi_int :
      IntegrableOn
        (fun u : ℝ => ((chebyshevPsi (Real.exp u) : ℝ) : ℂ) * Complex.exp (-s * (u : ℂ)))
        (Ioi (0 : ℝ)) volume := by
    set c : ℝ := (s.re - 1) / 2 with hc_def
    have hc : 0 < c := by
      rw [hc_def]
      linarith
    have h_dom : IntegrableOn (fun u : ℝ => (1 / c) * Real.exp (-c * u)) (Ioi (0 : ℝ)) volume :=
      (integrableOn_exp_mul_Ioi (a := -c) (by linarith) 0).const_mul (1 / c)
    have h_meas :
        AEStronglyMeasurable
          (fun u : ℝ => ((chebyshevPsi (Real.exp u) : ℝ) : ℂ) * Complex.exp (-s * (u : ℂ)))
          (volume.restrict (Ioi (0 : ℝ))) :=
      (Complex.continuous_ofReal.measurable.comp
        (chebyshevPsi_mono.measurable.comp Real.continuous_exp.measurable)).aestronglyMeasurable.mul
        (Complex.continuous_exp.comp
          (continuous_const.mul Complex.continuous_ofReal)).aestronglyMeasurable
    refine h_dom.mono' h_meas ?_
    filter_upwards [ae_restrict_mem measurableSet_Ioi] with u hu
    rw [norm_mul, Complex.norm_real, Real.norm_eq_abs, abs_of_nonneg (chebyshevPsi_nonneg _),
      Complex.norm_exp]
    have hre : (-s * (u : ℂ)).re = -s.re * u := by
      simp [Complex.mul_re, Complex.neg_re, Complex.ofReal_re, Complex.ofReal_im]
    rw [hre]
    have hpsi_le : chebyshevPsi (Real.exp u) ≤ Real.exp u * u := by
      have h := chebyshevPsi_le_mul_log (Real.one_le_exp (le_of_lt hu))
      rwa [Real.log_exp] at h
    have h_u_exp : u * Real.exp (-c * u) ≤ 1 / c := by
      have h1 : c * u ≤ Real.exp (c * u) := by
        linarith [Real.add_one_le_exp (c * u)]
      have h2 : 0 < Real.exp (-c * u) / c := div_pos (Real.exp_pos _) hc
      have h3 := mul_le_mul_of_nonneg_right h1 (le_of_lt h2)
      have hL : c * u * (Real.exp (-c * u) / c) = u * Real.exp (-c * u) := by
        field_simp [ne_of_gt hc]
      have hR : Real.exp (c * u) * (Real.exp (-c * u) / c) = 1 / c := by
        have hmul : Real.exp (c * u) * Real.exp (-c * u) = 1 := by
          rw [← Real.exp_add]
          ring_nf
          exact Real.exp_zero
        calc Real.exp (c * u) * (Real.exp (-c * u) / c)
            = (Real.exp (c * u) * Real.exp (-c * u)) / c := by ring
          _ = 1 / c := by rw [hmul]
      linarith
    have h_comb : Real.exp u * Real.exp (-s.re * u) = Real.exp (-c * u) * Real.exp (-c * u) := by
      rw [← Real.exp_add, ← Real.exp_add]
      congr 1
      rw [hc_def]
      ring
    calc chebyshevPsi (Real.exp u) * Real.exp (-s.re * u)
        ≤ (Real.exp u * u) * Real.exp (-s.re * u) :=
          mul_le_mul_of_nonneg_right hpsi_le (le_of_lt (Real.exp_pos _))
      _ = u * (Real.exp u * Real.exp (-s.re * u)) := by ring
      _ = (u * Real.exp (-c * u)) * Real.exp (-c * u) := by rw [h_comb]; ring
      _ ≤ (1 / c) * Real.exp (-c * u) :=
          mul_le_mul_of_nonneg_right h_u_exp (le_of_lt (Real.exp_pos _))
  have h_sub_neg : (-(s - 1)).re < 0 := by
    rw [Complex.neg_re, Complex.sub_re, Complex.one_re]
    linarith
  have h_exp2_int :
      IntegrableOn (fun u : ℝ => Complex.exp (-(s - 1) * (u : ℂ))) (Ioi (0 : ℝ)) volume :=
    integrableOn_exp_mul_complex_Ioi h_sub_neg 0
  have h_split :
      primeLaplace s =
        (∫ u in Ioi (0 : ℝ),
          ((chebyshevPsi (Real.exp u) : ℝ) : ℂ) * Complex.exp (-s * (u : ℂ))) -
        (∫ u in Ioi (0 : ℝ), Complex.exp (-(s - 1) * (u : ℂ))) := by
    unfold primeLaplace
    have hfun :
        (fun u : ℝ => primeSignal u * Complex.exp (-(s - ((1 / 2 : ℝ) : ℂ)) * (u : ℂ))) =
        (fun u : ℝ =>
          ((chebyshevPsi (Real.exp u) : ℝ) : ℂ) * Complex.exp (-s * (u : ℂ)) -
            Complex.exp (-(s - 1) * (u : ℂ))) := by
      ext u
      exact primeLaplace_integrand_eq s u
    rw [hfun]
    exact integral_sub h_psi_int h_exp2_int
  have h_part1 :
      (∫ u in Ioi (0 : ℝ),
        ((chebyshevPsi (Real.exp u) : ℝ) : ℂ) * Complex.exp (-s * (u : ℂ))) =
        (-deriv riemannZeta s / riemannZeta s) / s := by
    have hfun_tsum :
        (fun u : ℝ => ∑' n : ℕ, psiTerm s n u) =
        (fun u : ℝ => ((chebyshevPsi (Real.exp u) : ℝ) : ℂ) * Complex.exp (-s * (u : ℂ))) := by
      ext u
      exact tsum_psiTerm_eq s u
    rw [← hfun_tsum, h_tsum_eq]
    have h_tsum_congr :
        (∑' n : ℕ, ∫ u in Ioi (0 : ℝ), psiTerm s n u) =
          ∑' n : ℕ, LSeries.term (fun k : ℕ => ((ArithmeticFunction.vonMangoldt k : ℝ) : ℂ)) s n / s :=
      tsum_congr (integral_psiTerm_eq hs)
    rw [h_tsum_congr, tsum_div_const]
    change LSeries (fun k : ℕ => ((ArithmeticFunction.vonMangoldt k : ℝ) : ℂ)) s / s = _
    rw [ArithmeticFunction.LSeries_vonMangoldt_eq_deriv_riemannZeta_div hs]
  have h_part2 :
      (∫ u in Ioi (0 : ℝ), Complex.exp (-(s - 1) * (u : ℂ))) = 1 / (s - 1) := by
    rw [integral_exp_mul_complex_Ioi h_sub_neg 0]
    simp only [Complex.ofReal_zero, mul_zero, Complex.exp_zero]
    exact neg_div_neg_eq 1 (s - 1)
  rw [h_split, h_part1, h_part2]

private lemma convex_combo_gt {a b c u v : ℝ} (ha : 0 ≤ a) (hb : 0 ≤ b) (hab : a + b = 1)
    (hu : c < u) (hv : c < v) : c < a * u + b * v := by
  by_cases ha0 : a = 0
  · have hb1 : b = 1 := by linarith
    rw [ha0, hb1]
    linarith
  · have ha_pos : 0 < a := lt_of_le_of_ne ha (Ne.symm ha0)
    have h1 : 0 < a * (u - c) := mul_pos ha_pos (sub_pos.mpr hu)
    have h2 : 0 ≤ b * (v - c) := mul_nonneg hb (sub_nonneg.mpr (le_of_lt hv))
    have h3 : a * u + b * v - c = a * (u - c) + b * (v - c) := by
      calc a * u + b * v - c = a * u + b * v - (a + b) * c := by rw [hab, one_mul]
        _ = a * (u - c) + b * (v - c) := by ring
    linarith

private lemma convex_combo_lt {a b c u v : ℝ} (ha : 0 ≤ a) (hb : 0 ≤ b) (hab : a + b = 1)
    (hu : u < c) (hv : v < c) : a * u + b * v < c := by
  by_cases ha0 : a = 0
  · have hb1 : b = 1 := by linarith
    rw [ha0, hb1]
    linarith
  · have ha_pos : 0 < a := lt_of_le_of_ne ha (Ne.symm ha0)
    have h1 : 0 < a * (c - u) := mul_pos ha_pos (sub_pos.mpr hu)
    have h2 : 0 ≤ b * (c - v) := mul_nonneg hb (sub_nonneg.mpr (le_of_lt hv))
    have h3 : c - (a * u + b * v) = a * (c - u) + b * (c - v) := by
      calc c - (a * u + b * v) = (a + b) * c - (a * u + b * v) := by rw [hab, one_mul]
        _ = a * (c - u) + b * (c - v) := by ring
    linarith

private def puncturedHalfPlaneAt (σ : ℝ) : Set ℂ := {s : ℂ | σ < s.re ∧ s ≠ 1}

private lemma isOpen_puncturedHalfPlaneAt (σ : ℝ) : IsOpen (puncturedHalfPlaneAt σ) := by
  have h1 : IsOpen {s : ℂ | σ < s.re} := isOpen_lt continuous_const Complex.continuous_re
  have h2 : IsOpen {s : ℂ | s ≠ 1} := isOpen_ne
  exact h1.inter h2

private lemma isPreconnected_puncturedHalfPlaneAt {σ : ℝ} (hσ : σ < 1) :
    IsPreconnected (puncturedHalfPlaneAt σ) := by
  let U1 : Set ℂ := {s : ℂ | 1 < s.re}
  let U2 : Set ℂ := {s : ℂ | σ < s.re ∧ 0 < s.im}
  let U3 : Set ℂ := {s : ℂ | σ < s.re ∧ s.im < 0}
  let U4 : Set ℂ := {s : ℂ | σ < s.re ∧ s.re < 1}
  have hU1_conv : Convex ℝ U1 := by
    intro x hx y hy a b ha hb hab
    change 1 < x.re at hx
    change 1 < y.re at hy
    change 1 < (a • x + b • y).re
    simp only [Complex.add_re, Complex.real_smul, Complex.mul_re,
      Complex.ofReal_re, Complex.ofReal_im, zero_mul, sub_zero]
    exact convex_combo_gt ha hb hab hx hy
  have hU2_conv : Convex ℝ U2 := by
    intro x hx y hy a b ha hb hab
    change σ < x.re ∧ 0 < x.im at hx
    change σ < y.re ∧ 0 < y.im at hy
    change σ < (a • x + b • y).re ∧ 0 < (a • x + b • y).im
    simp only [Complex.add_re, Complex.add_im, Complex.real_smul,
      Complex.mul_re, Complex.mul_im, Complex.ofReal_re, Complex.ofReal_im,
      zero_mul, sub_zero, add_zero]
    exact ⟨convex_combo_gt ha hb hab hx.1 hy.1, convex_combo_gt ha hb hab hx.2 hy.2⟩
  have hU3_conv : Convex ℝ U3 := by
    intro x hx y hy a b ha hb hab
    change σ < x.re ∧ x.im < 0 at hx
    change σ < y.re ∧ y.im < 0 at hy
    change σ < (a • x + b • y).re ∧ (a • x + b • y).im < 0
    simp only [Complex.add_re, Complex.add_im, Complex.real_smul,
      Complex.mul_re, Complex.mul_im, Complex.ofReal_re, Complex.ofReal_im,
      zero_mul, sub_zero, add_zero]
    exact ⟨convex_combo_gt ha hb hab hx.1 hy.1, convex_combo_lt ha hb hab hx.2 hy.2⟩
  have hU4_conv : Convex ℝ U4 := by
    intro x hx y hy a b ha hb hab
    change σ < x.re ∧ x.re < 1 at hx
    change σ < y.re ∧ y.re < 1 at hy
    change σ < (a • x + b • y).re ∧ (a • x + b • y).re < 1
    simp only [Complex.add_re, Complex.real_smul, Complex.mul_re,
      Complex.ofReal_re, Complex.ofReal_im, zero_mul, sub_zero]
    exact ⟨convex_combo_gt ha hb hab hx.1 hy.1, convex_combo_lt ha hb hab hx.2 hy.2⟩
  have h12 : IsPreconnected (U1 ∪ U2) :=
    hU1_conv.isPreconnected.union (2 + Complex.I)
      (by change 1 < (2 + Complex.I).re; simp)
      (by change σ < (2 + Complex.I).re ∧ 0 < (2 + Complex.I).im; simp; linarith)
      hU2_conv.isPreconnected
  have h123 : IsPreconnected ((U1 ∪ U2) ∪ U3) :=
    h12.union (2 - Complex.I)
      (Or.inl (by change 1 < (2 - Complex.I).re; simp))
      (by change σ < (2 - Complex.I).re ∧ (2 - Complex.I).im < 0; simp; linarith)
      hU3_conv.isPreconnected
  have h1234 : IsPreconnected (((U1 ∪ U2) ∪ U3) ∪ U4) :=
    h123.union ((((σ + 1) / 2 : ℝ) : ℂ) + Complex.I)
      (Or.inl (Or.inr (by
        change σ < ((((σ + 1) / 2 : ℝ) : ℂ) + Complex.I).re ∧
          0 < ((((σ + 1) / 2 : ℝ) : ℂ) + Complex.I).im
        simp
        linarith)))
      (by
        change σ < ((((σ + 1) / 2 : ℝ) : ℂ) + Complex.I).re ∧
          ((((σ + 1) / 2 : ℝ) : ℂ) + Complex.I).re < 1
        simp
        constructor <;> linarith)
      hU4_conv.isPreconnected
  have hEq : (((U1 ∪ U2) ∪ U3) ∪ U4) = puncturedHalfPlaneAt σ := by
    ext s
    constructor
    · rintro (((h | h) | h) | h)
      · change 1 < s.re at h
        exact ⟨by linarith, fun hs1 => by rw [hs1, Complex.one_re] at h; linarith⟩
      · change σ < s.re ∧ 0 < s.im at h
        exact ⟨h.1, fun hs1 => by rw [hs1, Complex.one_im] at h; linarith [h.2]⟩
      · change σ < s.re ∧ s.im < 0 at h
        exact ⟨h.1, fun hs1 => by rw [hs1, Complex.one_im] at h; linarith [h.2]⟩
      · change σ < s.re ∧ s.re < 1 at h
        exact ⟨h.1, fun hs1 => by rw [hs1, Complex.one_re] at h; linarith [h.2]⟩
    · rintro ⟨hre, hne1⟩
      rcases lt_trichotomy s.re 1 with hlt | heq | hgt
      · exact Or.inr ⟨hre, hlt⟩
      · have him_ne : s.im ≠ 0 := by
          intro him0
          apply hne1
          exact Complex.ext (by simp [heq]) (by simp [him0])
        rcases lt_or_gt_of_ne him_ne with him_lt | him_gt
        · exact Or.inl (Or.inr ⟨hre, him_lt⟩)
        · exact Or.inl (Or.inl (Or.inr ⟨hre, him_gt⟩))
      · exact Or.inl (Or.inl (Or.inl hgt))
  rwa [hEq] at h1234

/-- Step 3 (The General ε₀-Ladder Theorem — Zero Custom Axioms, Zero `sorry`s):
    For ANY abscissa `ε₀`, proving `LaplaceAdmissibleAt primeSignal ε₀` immediately
    certifies that Mathlib's `riemannZeta` has NO zeros in `1 / 2 + ε₀ < Re ρ < 1`. -/
theorem abscissa_implies_zero_free {ε₀ : ℝ}
    (h_adm : LaplaceAdmissibleAt primeSignal ε₀) :
    ∀ ρ : ℂ, 1 / 2 + ε₀ < ρ.re → ρ.re < 1 → riemannZeta ρ ≠ 0 := by
  intro ρ hlow h1 hζρ
  set σ : ℝ := 1 / 2 + ε₀ with hσ_def
  have hσ_lt : σ < 1 := by
    rw [hσ_def]
    linarith
  have hU_open : IsOpen (puncturedHalfPlaneAt σ) := isOpen_puncturedHalfPlaneAt σ
  have hU_conn : IsPreconnected (puncturedHalfPlaneAt σ) :=
    isPreconnected_puncturedHalfPlaneAt hσ_lt
  have hG_diff : DifferentiableOn ℂ primeLaplace (puncturedHalfPlaneAt σ) := by
    refine (primeLaplace_differentiableOn_at h_adm).mono ?_
    intro s hs
    change 1 / 2 + ε₀ < s.re
    rw [← hσ_def]
    exact hs.1
  have hζ_diff : DifferentiableOn ℂ riemannZeta (puncturedHalfPlaneAt σ) :=
    fun s hs => (differentiableAt_riemannZeta hs.2).differentiableWithinAt
  have hζ'_diff : DifferentiableOn ℂ (deriv riemannZeta) (puncturedHalfPlaneAt σ) :=
    hζ_diff.deriv hU_open
  let LHS : ℂ → ℂ := fun s =>
    s * (s - 1) * riemannZeta s * primeLaplace s + s * riemannZeta s
  let RHS : ℂ → ℂ := fun s => -(s - 1) * deriv riemannZeta s
  have hLHS_diff : DifferentiableOn ℂ LHS (puncturedHalfPlaneAt σ) := by
    have hid : DifferentiableOn ℂ (fun s : ℂ => s) (puncturedHalfPlaneAt σ) := differentiableOn_id
    have hsub : DifferentiableOn ℂ (fun s : ℂ => s - 1) (puncturedHalfPlaneAt σ) :=
      hid.sub (differentiableOn_const 1)
    exact (((hid.mul hsub).mul hζ_diff).mul hG_diff).add (hid.mul hζ_diff)
  have hRHS_diff : DifferentiableOn ℂ RHS (puncturedHalfPlaneAt σ) := by
    have hsub : DifferentiableOn ℂ (fun s : ℂ => s - 1) (puncturedHalfPlaneAt σ) :=
      differentiableOn_id.sub (differentiableOn_const 1)
    exact hsub.neg.mul hζ'_diff
  have hLHS_an : AnalyticOnNhd ℂ LHS (puncturedHalfPlaneAt σ) := hLHS_diff.analyticOnNhd hU_open
  have hRHS_an : AnalyticOnNhd ℂ RHS (puncturedHalfPlaneAt σ) := hRHS_diff.analyticOnNhd hU_open
  have hζ_an : AnalyticOnNhd ℂ riemannZeta (puncturedHalfPlaneAt σ) := hζ_diff.analyticOnNhd hU_open
  have h2U : (2 : ℂ) ∈ puncturedHalfPlaneAt σ := by
    refine ⟨by simp; linarith, by norm_num⟩
  have h_ev2 : LHS =ᶠ[𝓝 (2 : ℂ)] RHS := by
    have hopen1 : IsOpen {s : ℂ | 1 < s.re} := isOpen_lt continuous_const Complex.continuous_re
    have hmem1 : {s : ℂ | 1 < s.re} ∈ 𝓝 (2 : ℂ) := hopen1.mem_nhds (by norm_num)
    filter_upwards [hmem1] with s hs
    have hs0 : s ≠ 0 := by
      intro h
      rw [h, Complex.zero_re] at hs
      linarith
    have hs1 : s - 1 ≠ 0 := by
      intro h
      have h' : s = 1 := sub_eq_zero.mp h
      rw [h', Complex.one_re] at hs
      linarith
    have hζ0 : riemannZeta s ≠ 0 := riemannZeta_ne_zero_of_one_le_re (le_of_lt hs)
    dsimp only [LHS, RHS]
    rw [primeLaplace_eq_on_re_gt_one hs]
    field_simp [hs0, hs1, hζ0]
    ring
  have h_global : Set.EqOn LHS RHS (puncturedHalfPlaneAt σ) :=
    hLHS_an.eqOn_of_preconnected_of_eventuallyEq hRHS_an hU_conn h2U h_ev2
  have hρ_ne1 : ρ ≠ 1 := by
    intro h
    rw [h, Complex.one_re] at h1
    linarith
  have hρU : ρ ∈ puncturedHalfPlaneAt σ := ⟨by rw [hσ_def]; exact hlow, hρ_ne1⟩
  have hζ_not_ev_zero : ¬ (∀ᶠ z in 𝓝 ρ, riemannZeta z = 0) := by
    intro h_ev
    have h_eq0 : Set.EqOn riemannZeta (fun _ => (0 : ℂ)) (puncturedHalfPlaneAt σ) :=
      hζ_an.eqOn_of_preconnected_of_eventuallyEq analyticOnNhd_const hU_conn hρU h_ev
    have hζ2 : riemannZeta (2 : ℂ) = 0 := h_eq0 h2U
    exact riemannZeta_ne_zero_of_one_le_re (by norm_num : (1 : ℝ) ≤ (2 : ℂ).re) hζ2
  obtain ⟨m, g, hg_an, hg_ne, h_fac⟩ :=
    (hζ_an ρ hρU).exists_eventuallyEq_pow_smul_ne_zero_iff.mpr hζ_not_ev_zero
  have hm_ne0 : m ≠ 0 := by
    intro hm0
    have h0 := h_fac.self_of_nhds
    rw [hζρ, hm0, pow_zero, one_smul] at h0
    exact hg_ne h0.symm
  obtain ⟨k, rfl⟩ := Nat.exists_eq_succ_of_ne_zero hm_ne0
  have h_fac_mul : riemannZeta =ᶠ[𝓝 ρ] fun z : ℂ => (z - ρ) ^ (k + 1) * g z := by
    filter_upwards [h_fac] with z hz
    rw [smul_eq_mul] at hz
    exact hz
  have h_deriv_eq :
      ∀ᶠ z in 𝓝 ρ,
        deriv riemannZeta z =
          ((k : ℂ) + 1) * (z - ρ) ^ k * g z + (z - ρ) ^ (k + 1) * deriv g z := by
    filter_upwards [h_fac_mul.eventually_nhds, hg_an.eventually_analyticAt] with z hz_eq hg_z
    rw [Filter.EventuallyEq.deriv_eq hz_eq]
    have h1 : HasDerivAt (fun w : ℂ => (w - ρ) ^ (k + 1)) (((k : ℂ) + 1) * (z - ρ) ^ k) z := by
      have hpow := ((hasDerivAt_id z).sub_const ρ).pow (k + 1)
      convert hpow using 1
      · ext w
        rw [Pi.pow_apply, id_eq]
      · rw [Nat.cast_add, Nat.cast_one, id_eq, Nat.add_sub_cancel, mul_one]
    exact (h1.mul hg_z.differentiableAt.hasDerivAt).deriv
  have hU_mem : puncturedHalfPlaneAt σ ∈ 𝓝 ρ := hU_open.mem_nhds hρU
  have h_reduced_ev :
      (fun z : ℂ => (z - ρ) * (z * (z - 1) * primeLaplace z + z) * g z) =ᶠ[𝓝[≠] ρ]
        (fun z : ℂ => -(z - 1) * (((k : ℂ) + 1) * g z + (z - ρ) * deriv g z)) := by
    filter_upwards [eventually_nhdsWithin_of_eventually_nhds hU_mem,
      eventually_nhdsWithin_of_eventually_nhds h_fac_mul,
      eventually_nhdsWithin_of_eventually_nhds h_deriv_eq,
      self_mem_nhdsWithin] with z hzU hz_fac hz_der hz_ne
    have h_eq := h_global hzU
    dsimp only [LHS, RHS] at h_eq
    rw [hz_fac, hz_der] at h_eq
    have hpow_ne : (z - ρ) ^ k ≠ 0 := pow_ne_zero k (sub_ne_zero.mpr hz_ne)
    apply mul_left_cancel₀ hpow_ne
    have hL :
        (z - ρ) ^ k * ((z - ρ) * (z * (z - 1) * primeLaplace z + z) * g z) =
          z * (z - 1) * ((z - ρ) ^ (k + 1) * g z) * primeLaplace z +
            z * ((z - ρ) ^ (k + 1) * g z) := by
      rw [pow_succ]
      ring
    have hR :
        (z - ρ) ^ k * (-(z - 1) * (((k : ℂ) + 1) * g z + (z - ρ) * deriv g z)) =
          -(z - 1) * (((k : ℂ) + 1) * (z - ρ) ^ k * g z + (z - ρ) ^ (k + 1) * deriv g z) := by
      rw [pow_succ]
      ring
    rw [hL, hR]
    exact h_eq
  have hG_cont : ContinuousAt primeLaplace ρ :=
    (hG_diff.differentiableAt hU_mem).continuousAt
  have h_lhs_tend :
      Tendsto (fun z : ℂ => (z - ρ) * (z * (z - 1) * primeLaplace z + z) * g z)
        (𝓝[≠] ρ) (𝓝 0) := by
    have hcont :
        ContinuousAt (fun z : ℂ => (z - ρ) * (z * (z - 1) * primeLaplace z + z) * g z) ρ :=
      (((continuousAt_id.sub continuousAt_const).mul
        (((continuousAt_id.mul (continuousAt_id.sub continuousAt_const)).mul hG_cont).add
          continuousAt_id)).mul hg_an.continuousAt)
    have hval : (ρ - ρ) * (ρ * (ρ - 1) * primeLaplace ρ + ρ) * g ρ = 0 := by simp
    rw [← hval]
    exact hcont.tendsto.mono_left nhdsWithin_le_nhds
  have h_rhs_tend :
      Tendsto (fun z : ℂ => -(z - 1) * (((k : ℂ) + 1) * g z + (z - ρ) * deriv g z))
        (𝓝[≠] ρ) (𝓝 (-(ρ - 1) * (((k : ℂ) + 1) * g ρ))) := by
    have hcont :
        ContinuousAt
          (fun z : ℂ => -(z - 1) * (((k : ℂ) + 1) * g z + (z - ρ) * deriv g z)) ρ :=
      ((continuousAt_id.sub continuousAt_const).neg.mul
        ((continuousAt_const.mul hg_an.continuousAt).add
          ((continuousAt_id.sub continuousAt_const).mul hg_an.deriv.continuousAt)))
    have hval :
        -(ρ - 1) * (((k : ℂ) + 1) * g ρ + (ρ - ρ) * deriv g ρ) =
          -(ρ - 1) * (((k : ℂ) + 1) * g ρ) := by simp
    rw [← hval]
    exact hcont.tendsto.mono_left nhdsWithin_le_nhds
  have h_eq_lim : (0 : ℂ) = -(ρ - 1) * (((k : ℂ) + 1) * g ρ) :=
    tendsto_nhds_unique h_lhs_tend (h_rhs_tend.congr' (Filter.EventuallyEq.symm h_reduced_ev))
  have h1_ne : -(ρ - 1) ≠ 0 := neg_ne_zero.mpr (sub_ne_zero.mpr hρ_ne1)
  have hk_ne : ((k : ℂ) + 1) ≠ 0 := by exact_mod_cast Nat.succ_ne_zero k
  exact mul_ne_zero h1_ne (mul_ne_zero hk_ne hg_ne) h_eq_lim.symm

/-- Symmetric critical-strip confinement along the ε₀-ladder:
    `LaplaceAdmissibleAt primeSignal ε₀` locks every nontrivial zero inside
    `1 / 2 - ε₀ ≤ Re s ≤ 1 / 2 + ε₀`. -/
theorem abscissa_implies_critical_strip_bound {ε₀ : ℝ}
    (h_adm : LaplaceAdmissibleAt primeSignal ε₀) :
    ∀ s : ℂ, IsNontrivialZero s → 1 / 2 - ε₀ ≤ s.re ∧ s.re ≤ 1 / 2 + ε₀ := by
  intro s hs
  obtain ⟨h0, h1⟩ := nontrivialZero_in_criticalStrip hs
  constructor
  · by_contra hlt
    have hlt' : s.re < 1 / 2 - ε₀ := not_le.mp hlt
    obtain ⟨hz', _, h1'⟩ := criticalStrip_zero_reflection h0 h1 hs.1
    have hlow' : 1 / 2 + ε₀ < (1 - s).re := by
      rw [Complex.sub_re, Complex.one_re]
      linarith
    exact abscissa_implies_zero_free h_adm (1 - s) hlow' h1' hz'
  · by_contra hgt
    have hgt' : 1 / 2 + ε₀ < s.re := not_le.mp hgt
    exact abscissa_implies_zero_free h_adm s hgt' h1 hs.1

/-- Master Single-Hypothesis Theorem (ε₀ = 0 rung):
    `LaplaceAdmissible primeSignal` ALONE implies Mathlib's official `RiemannHypothesis`. -/
theorem primeSignal_laplaceAdmissible_implies_RH
    (h_adm : LaplaceAdmissible primeSignal) :
    RiemannHypothesis := by
  rw [riemannHypothesis_iff_no_right_half_zeros]
  intro ρ hhalf h1
  exact abscissa_implies_zero_free h_adm ρ (by linarith) h1

/-- Infimum formulation of the ε₀-ladder: driving the admissible abscissa down to `0`
    (`∀ ε₀ > 0, LaplaceAdmissibleAt primeSignal ε₀`) implies Mathlib's `RiemannHypothesis`. -/
theorem abscissa_inf_zero_implies_RH
    (h_inf : ∀ ε₀ : ℝ, 0 < ε₀ → LaplaceAdmissibleAt primeSignal ε₀) :
    RiemannHypothesis := by
  apply primeSignal_laplaceAdmissible_implies_RH
  intro ε hε
  exact h_inf (ε / 2) (by linarith) ε (by linarith)


/-!
=========================================================================================
PART 5: PRIME-SIDE DIRICHLET / MARCHENKO QUADRATIC FORM `M_N` ON MATHLIB'S `vonMangoldt`
=========================================================================================
-/

/-- Normalized von Mangoldt prime weight `Λ(n) / √n`, built directly on Mathlib's `vonMangoldt`. -/
noncomputable def primeWeight (n : ℕ) : ℝ :=
  ArithmeticFunction.vonMangoldt n / Real.sqrt (n : ℝ)

theorem primeWeight_zero : primeWeight 0 = 0 := by
  unfold primeWeight
  rw [ArithmeticFunction.map_zero, zero_div]

theorem primeWeight_one : primeWeight 1 = 0 := by
  unfold primeWeight
  rw [ArithmeticFunction.vonMangoldt_apply_one, zero_div]

theorem primeWeight_nonneg (n : ℕ) : 0 ≤ primeWeight n :=
  div_nonneg ArithmeticFunction.vonMangoldt_nonneg (Real.sqrt_nonneg _)

/-- Hermitian quadratic form `Q_A(c) = ∑ i, ∑ j, star (c i) * A i j * c j`. -/
def quadForm {m : ℕ} (A : Matrix (Fin m) (Fin m) ℂ) (c : Fin m → ℂ) : ℂ :=
  ∑ i : Fin m, ∑ j : Fin m, star (c i) * A i j * c j

/-- Exact equivalence with Mathlib's matrix-vector quadratic form `star c ⬝ᵥ A *ᵥ c`. -/
theorem quadForm_eq_dotProduct_mulVec {m : ℕ}
    (A : Matrix (Fin m) (Fin m) ℂ) (c : Fin m → ℂ) :
    quadForm A c = dotProduct (star c) (A.mulVec c) := by
  unfold quadForm Matrix.mulVec
  simp only [dotProduct, Pi.star_apply, Finset.mul_sum, mul_assoc]

private lemma re_finset_sum {ι : Type*} (s : Finset ι) (f : ι → ℂ) :
    (∑ i ∈ s, f i).re = ∑ i ∈ s, (f i).re :=
  map_sum Complex.reCLM f s

private lemma im_finset_sum {ι : Type*} (s : Finset ι) (f : ι → ℂ) :
    (∑ i ∈ s, f i).im = ∑ i ∈ s, (f i).im :=
  map_sum Complex.imCLM f s

private lemma star_mul_self_re (z : ℂ) : (star z * z).re = z.re ^ 2 + z.im ^ 2 := by
  rw [Complex.star_def, Complex.mul_re, Complex.conj_re, Complex.conj_im]
  ring

private lemma star_mul_self_re_nonneg (z : ℂ) : 0 ≤ (star z * z).re := by
  rw [star_mul_self_re]
  positivity

private lemma quadForm_add {m : ℕ} (A B : Matrix (Fin m) (Fin m) ℂ) (c : Fin m → ℂ) :
    quadForm (A + B) c = quadForm A c + quadForm B c := by
  unfold quadForm
  simp only [Matrix.add_apply, mul_add, add_mul, Finset.sum_add_distrib]

private lemma quadForm_sub {m : ℕ} (A B : Matrix (Fin m) (Fin m) ℂ) (c : Fin m → ℂ) :
    quadForm (A - B) c = quadForm A c - quadForm B c := by
  unfold quadForm
  simp only [Matrix.sub_apply, mul_sub, sub_mul, Finset.sum_sub_distrib]

private lemma quadForm_smul {m : ℕ} (a : ℂ) (A : Matrix (Fin m) (Fin m) ℂ) (c : Fin m → ℂ) :
    quadForm (a • A) c = a * quadForm A c := by
  unfold quadForm
  rw [Finset.mul_sum]
  refine Finset.sum_congr rfl fun i _ => ?_
  rw [Finset.mul_sum]
  refine Finset.sum_congr rfl fun j _ => ?_
  simp only [Matrix.smul_apply, smul_eq_mul]
  ring

private lemma quadForm_one_re {m : ℕ} (c : Fin m → ℂ) :
    (quadForm (1 : Matrix (Fin m) (Fin m) ℂ) c).re =
      ∑ i : Fin m, ((c i).re ^ 2 + (c i).im ^ 2) := by
  unfold quadForm
  rw [re_finset_sum]
  refine Finset.sum_congr rfl fun i _ => ?_
  have hrow :
      (∑ j : Fin m, star (c i) * (1 : Matrix (Fin m) (Fin m) ℂ) i j * c j) = star (c i) * c i := by
    rw [Finset.sum_eq_single i]
    · simp
    · intro j _ hji
      simp [Ne.symm hji]
    · intro hi
      exact absurd (Finset.mem_univ i) hi
  rw [hrow, star_mul_self_re]

/-- Every Hermitian matrix has a conjugation-invariant quadratic form. -/
theorem quadForm_conj_eq_of_isHermitian {m : ℕ}
    {A : Matrix (Fin m) (Fin m) ℂ} (hA : A.IsHermitian) (c : Fin m → ℂ) :
    star (quadForm A c) = quadForm A c := by
  unfold quadForm
  rw [star_sum]
  have h1 :
      (∑ i : Fin m, star (∑ j : Fin m, star (c i) * A i j * c j)) =
        ∑ i : Fin m, ∑ j : Fin m, star (c j) * A j i * c i := by
    refine Finset.sum_congr rfl fun i _ => ?_
    rw [star_sum]
    refine Finset.sum_congr rfl fun j _ => ?_
    have hji : star (A i j) = A j i := by
      have h := congr_fun (congr_fun hA j) i
      simpa [Matrix.conjTranspose_apply] using h
    rw [star_mul, star_mul, star_star, hji]
    ring
  rw [h1, Finset.sum_comm]

/-- Consequently, the quadratic form of any Hermitian matrix is purely real (`Im = 0`). -/
theorem quadForm_im_zero_of_isHermitian {m : ℕ}
    {A : Matrix (Fin m) (Fin m) ℂ} (hA : A.IsHermitian) (c : Fin m → ℂ) :
    (quadForm A c).im = 0 := by
  have hconj := quadForm_conj_eq_of_isHermitian hA c
  rw [Complex.star_def] at hconj
  have him := congr_arg Complex.im hconj
  rw [Complex.conj_im] at him
  linarith

/-- Positive semidefiniteness (`A ⪰ 0`): Hermitian with nonnegative real quadratic form. -/
def IsPSD {m : ℕ} (A : Matrix (Fin m) (Fin m) ℂ) : Prop :=
  A.IsHermitian ∧ ∀ c : Fin m → ℂ, 0 ≤ (quadForm A c).re

/-- Autocorrelation symmetry `K(j, i, x) = conj(K(i, j, -x))`, satisfied identically by
    any pairwise convolution `(e_i * ẽ_j)(x) = ∫ e_i(y) conj(e_j(y - x)) dy`. -/
def IsAutocorrSym {m : ℕ} (K : Fin m → Fin m → ℝ → ℂ) : Prop :=
  ∀ (i j : Fin m) (x : ℝ), K j i x = star (K i j (-x))

/-- Finite-cutoff prime scattering matrix `P_N` built directly from Mathlib's `vonMangoldt`:
    `(P_N)_{ij} = ∑_{1 ≤ n ≤ N} (Λ(n) / √n) * (K i j (log n) + K i j (-log n))`. -/
noncomputable def primeMatrix {m : ℕ} (N : ℕ) (K : Fin m → Fin m → ℝ → ℂ) :
    Matrix (Fin m) (Fin m) ℂ :=
  Matrix.of fun i j =>
    ∑ n ∈ Finset.Icc 1 N,
      (primeWeight n : ℂ) * (K i j (Real.log (n : ℝ)) + K i j (-Real.log (n : ℝ)))

/-- Unconditional Hermiticity of the finite-cutoff von Mangoldt prime matrix `P_N`. -/
theorem primeMatrix_isHermitian {m : ℕ} (N : ℕ) {K : Fin m → Fin m → ℝ → ℂ}
    (hK : IsAutocorrSym K) :
    (primeMatrix N K).IsHermitian := by
  ext i j
  simp only [Matrix.conjTranspose_apply, primeMatrix, Matrix.of_apply, star_sum]
  refine Finset.sum_congr rfl fun n _ => ?_
  have hpw : star (primeWeight n : ℂ) = (primeWeight n : ℂ) := by
    rw [Complex.star_def, Complex.conj_ofReal]
  have h1 : star (K j i (Real.log (n : ℝ))) = K i j (-Real.log (n : ℝ)) := by
    rw [hK i j (Real.log (n : ℝ)), star_star]
  have h2 : star (K j i (-Real.log (n : ℝ))) = K i j (Real.log (n : ℝ)) := by
    rw [hK i j (-Real.log (n : ℝ)), star_star, neg_neg]
  rw [star_mul, star_add, hpw, h1, h2]
  ring

/-- Exact quadratic-form expansion of `c* P_N c` as a `Λ(n)/√n`-weighted sum over `1 ≤ n ≤ N`. -/
theorem primeMatrix_quadForm_eq {m : ℕ} (N : ℕ) (K : Fin m → Fin m → ℝ → ℂ) (c : Fin m → ℂ) :
    quadForm (primeMatrix N K) c =
      ∑ n ∈ Finset.Icc 1 N,
        (primeWeight n : ℂ) *
          (∑ i : Fin m, ∑ j : Fin m,
            star (c i) * (K i j (Real.log (n : ℝ)) + K i j (-Real.log (n : ℝ))) * c j) := by
  unfold quadForm primeMatrix
  simp only [Matrix.of_apply, Finset.mul_sum, Finset.sum_mul]
  rw [Finset.sum_comm]
  have hswap :
      (∑ j : Fin m, ∑ i : Fin m, ∑ n ∈ Finset.Icc 1 N,
          star (c i) *
            ((primeWeight n : ℂ) * (K i j (Real.log (n : ℝ)) + K i j (-Real.log (n : ℝ)))) * c j) =
        ∑ n ∈ Finset.Icc 1 N, ∑ j : Fin m, ∑ i : Fin m,
          star (c i) *
            ((primeWeight n : ℂ) * (K i j (Real.log (n : ℝ)) + K i j (-Real.log (n : ℝ)))) * c j := by
    have hstep1 :
        (∑ j : Fin m, ∑ i : Fin m, ∑ n ∈ Finset.Icc 1 N,
            star (c i) *
              ((primeWeight n : ℂ) * (K i j (Real.log (n : ℝ)) + K i j (-Real.log (n : ℝ)))) * c j) =
          ∑ j : Fin m, ∑ n ∈ Finset.Icc 1 N, ∑ i : Fin m,
            star (c i) *
              ((primeWeight n : ℂ) * (K i j (Real.log (n : ℝ)) + K i j (-Real.log (n : ℝ)))) * c j :=
      Finset.sum_congr rfl fun j _ => Finset.sum_comm
    rw [hstep1, Finset.sum_comm]
  rw [hswap]
  refine Finset.sum_congr rfl fun n _ => ?_
  rw [Finset.sum_comm]
  refine Finset.sum_congr rfl fun i _ => ?_
  refine Finset.sum_congr rfl fun j _ => ?_
  ring

/-- The Weil pole counterterm Gram matrix `G_pole = v₀ v₀* + v₁ v₁*`, corresponding to the
    `s = 0` and `s = 1` pole contributions `ĝ(0) + ĝ(1)` in the explicit formula. -/
def poleGramMatrix {m : ℕ} (v₀ v₁ : Fin m → ℂ) : Matrix (Fin m) (Fin m) ℂ :=
  Matrix.of fun i j => v₀ i * star (v₀ j) + v₁ i * star (v₁ j)

/-- Unconditional Hermiticity of the Weil pole Gram matrix. -/
theorem poleGramMatrix_isHermitian {m : ℕ} (v₀ v₁ : Fin m → ℂ) :
    (poleGramMatrix v₀ v₁).IsHermitian := by
  ext i j
  simp only [Matrix.conjTranspose_apply, poleGramMatrix, Matrix.of_apply,
    star_add, star_mul, star_star]

/-- Exact rank-2 Gram decomposition of the pole quadratic form. -/
theorem poleGramMatrix_quadForm_eq {m : ℕ} (v₀ v₁ c : Fin m → ℂ) :
    quadForm (poleGramMatrix v₀ v₁) c =
      star (∑ j : Fin m, star (v₀ j) * c j) * (∑ j : Fin m, star (v₀ j) * c j) +
      star (∑ j : Fin m, star (v₁ j) * c j) * (∑ j : Fin m, star (v₁ j) * c j) := by
  unfold quadForm poleGramMatrix
  simp only [Matrix.of_apply, mul_add, add_mul, Finset.sum_add_distrib]
  congr 1
  · rw [star_sum, Finset.sum_mul]
    refine Finset.sum_congr rfl fun i _ => ?_
    rw [Finset.mul_sum]
    refine Finset.sum_congr rfl fun j _ => ?_
    rw [star_mul, star_star]
    ring
  · rw [star_sum, Finset.sum_mul]
    refine Finset.sum_congr rfl fun i _ => ?_
    rw [Finset.mul_sum]
    refine Finset.sum_congr rfl fun j _ => ?_
    rw [star_mul, star_star]
    ring

/-- Unconditional positive semidefiniteness of the Weil pole Gram matrix `v₀ v₀* + v₁ v₁*`. -/
theorem poleGramMatrix_isPSD {m : ℕ} (v₀ v₁ : Fin m → ℂ) :
    IsPSD (poleGramMatrix v₀ v₁) := by
  refine ⟨poleGramMatrix_isHermitian v₀ v₁, fun c => ?_⟩
  rw [poleGramMatrix_quadForm_eq, Complex.add_re]
  exact add_nonneg (star_mul_self_re_nonneg _) (star_mul_self_re_nonneg _)

/-- The finite-cutoff prime-side Weil-Marchenko Dirichlet matrix:
    `M_N = poleGramMatrix v₀ v₁ + W_inf - primeMatrix N K`. -/
noncomputable def weilMarchenkoMatrix {m : ℕ} (N : ℕ)
    (v₀ v₁ : Fin m → ℂ) (W_inf : Matrix (Fin m) (Fin m) ℂ)
    (K : Fin m → Fin m → ℝ → ℂ) : Matrix (Fin m) (Fin m) ℂ :=
  poleGramMatrix v₀ v₁ + W_inf - primeMatrix N K

/-- Unconditional Hermiticity of `M_N` whenever `W_inf` is Hermitian and `K` is autocorrelation-symmetric. -/
theorem weilMarchenkoMatrix_isHermitian {m : ℕ} (N : ℕ)
    (v₀ v₁ : Fin m → ℂ) {W_inf : Matrix (Fin m) (Fin m) ℂ}
    {K : Fin m → Fin m → ℝ → ℂ}
    (hW : W_inf.IsHermitian) (hK : IsAutocorrSym K) :
    (weilMarchenkoMatrix N v₀ v₁ W_inf K).IsHermitian := by
  ext i j
  have hP := congr_fun (congr_fun (poleGramMatrix_isHermitian v₀ v₁) i) j
  have hWi := congr_fun (congr_fun hW i) j
  have hPr := congr_fun (congr_fun (primeMatrix_isHermitian N hK) i) j
  simp only [Matrix.conjTranspose_apply] at hP hWi hPr
  simp only [Matrix.conjTranspose_apply, weilMarchenkoMatrix, Matrix.sub_apply, Matrix.add_apply,
    star_sub, star_add, hP, hWi, hPr]

/-- Exact equivalence characterizing `M_N ⪰ 0` as the prime-side Weil inequality:
    the prime scattering form `Re(c* P_N c)` never exceeds the pole + archimedean form. -/
theorem weilMarchenkoMatrix_isPSD_iff {m : ℕ} (N : ℕ)
    (v₀ v₁ : Fin m → ℂ) {W_inf : Matrix (Fin m) (Fin m) ℂ}
    {K : Fin m → Fin m → ℝ → ℂ}
    (hW : W_inf.IsHermitian) (hK : IsAutocorrSym K) :
    IsPSD (weilMarchenkoMatrix N v₀ v₁ W_inf K) ↔
      ∀ c : Fin m → ℂ,
        (quadForm (primeMatrix N K) c).re ≤
          (quadForm (poleGramMatrix v₀ v₁) c).re + (quadForm W_inf c).re := by
  constructor
  · intro hPSD c
    have h0 := hPSD.2 c
    unfold weilMarchenkoMatrix at h0
    rw [quadForm_sub, quadForm_add, Complex.sub_re, Complex.add_re] at h0
    linarith
  · intro hineq
    refine ⟨weilMarchenkoMatrix_isHermitian N v₀ v₁ hW hK, fun c => ?_⟩
    unfold weilMarchenkoMatrix
    rw [quadForm_sub, quadForm_add, Complex.sub_re, Complex.add_re]
    linarith [hineq c]

/-- ACI Spectral-Gap Coercivity Theorem: if the pole + archimedean form dominates the prime
    matrix with uniform gap `λ_min ≥ 0`, then both `M_N - λ_min I ⪰ 0` and `M_N ⪰ 0`. -/
theorem weilMarchenkoMatrix_spectral_gap_isPSD {m : ℕ} (N : ℕ)
    (v₀ v₁ : Fin m → ℂ) {W_inf : Matrix (Fin m) (Fin m) ℂ}
    {K : Fin m → Fin m → ℝ → ℂ} {gap : ℝ}
    (hW : W_inf.IsHermitian) (hK : IsAutocorrSym K) (hgap_nonneg : 0 ≤ gap)
    (hgap : ∀ c : Fin m → ℂ,
      (quadForm (primeMatrix N K) c).re + gap * (∑ i : Fin m, ((c i).re ^ 2 + (c i).im ^ 2)) ≤
        (quadForm (poleGramMatrix v₀ v₁) c).re + (quadForm W_inf c).re) :
    IsPSD (weilMarchenkoMatrix N v₀ v₁ W_inf K - ((gap : ℝ) : ℂ) • (1 : Matrix (Fin m) (Fin m) ℂ)) ∧
    IsPSD (weilMarchenkoMatrix N v₀ v₁ W_inf K) := by
  have hM_herm := weilMarchenkoMatrix_isHermitian N v₀ v₁ hW hK
  have hI_herm : (((gap : ℝ) : ℂ) • (1 : Matrix (Fin m) (Fin m) ℂ)).IsHermitian := by
    ext i j
    simp only [Matrix.conjTranspose_apply, Matrix.smul_apply, smul_eq_mul, Matrix.one_apply,
      star_mul, Complex.star_def, Complex.conj_ofReal]
    by_cases hij : i = j
    · subst hij
      simp
    · have hji : j ≠ i := Ne.symm hij
      simp [hij, hji]
  have hDiff_herm :
      (weilMarchenkoMatrix N v₀ v₁ W_inf K -
        ((gap : ℝ) : ℂ) • (1 : Matrix (Fin m) (Fin m) ℂ)).IsHermitian := by
    ext i j
    have h1 := congr_fun (congr_fun hM_herm i) j
    have h2 := congr_fun (congr_fun hI_herm i) j
    simp only [Matrix.conjTranspose_apply] at h1 h2
    simp only [Matrix.conjTranspose_apply, Matrix.sub_apply, star_sub, h1, h2]
  constructor
  · refine ⟨hDiff_herm, fun c => ?_⟩
    rw [quadForm_sub, quadForm_smul, Complex.sub_re]
    have hmul_re :
        (((gap : ℝ) : ℂ) * quadForm (1 : Matrix (Fin m) (Fin m) ℂ) c).re =
          gap * (quadForm (1 : Matrix (Fin m) (Fin m) ℂ) c).re := by
      rw [Complex.mul_re, Complex.ofReal_re, Complex.ofReal_im, zero_mul, sub_zero]
    rw [hmul_re, quadForm_one_re]
    unfold weilMarchenkoMatrix
    rw [quadForm_sub, quadForm_add, Complex.sub_re, Complex.add_re]
    linarith [hgap c]
  · rw [weilMarchenkoMatrix_isPSD_iff N v₀ v₁ hW hK]
    intro c
    have hnorm_nonneg : 0 ≤ ∑ i : Fin m, ((c i).re ^ 2 + (c i).im ^ 2) :=
      Finset.sum_nonneg fun i _ => by positivity
    have hprod_nonneg : 0 ≤ gap * (∑ i : Fin m, ((c i).re ^ 2 + (c i).im ^ 2)) :=
      mul_nonneg hgap_nonneg hnorm_nonneg
    linarith [hgap c]

/-!
#### Concrete Shifted-Gaussian Basis Realization on Mathlib's `vonMangoldt`
For shifted Gaussians `e_i(y) = exp(-β (y - t_i)^2)` on any finite grid `t : Fin m → ℝ` (`β > 0`):
  * Cross-correlation: `(e_i * ẽ_j)(x) = √(π / (2β)) * exp(-(β / 2) * (x - (t_i - t_j))^2)`
  * Pole Laplace evaluations: `v₀(i) = √(π / β) * exp(1/(16β) + t_i / 2)` and
                              `v₁(i) = √(π / β) * exp(1/(16β) - t_i / 2)`
-/

/-- Exact shifted-Gaussian cross-correlation kernel `K_gauss(β, t, i, j, x)`. -/
noncomputable def gaussianCorr {m : ℕ} (β : ℝ) (t : Fin m → ℝ) (i j : Fin m) (x : ℝ) : ℂ :=
  ((Real.sqrt (Real.pi / (2 * β)) * Real.exp (-(β / 2) * (x - (t i - t j)) ^ 2) : ℝ) : ℂ)

/-- Exact shifted-Gaussian pole vector at `s = 0` (`e^{y/2}` pairing). -/
noncomputable def gaussianPoleV0 {m : ℕ} (β : ℝ) (t : Fin m → ℝ) (i : Fin m) : ℂ :=
  ((Real.sqrt (Real.pi / β) * Real.exp (1 / (16 * β) + t i / 2) : ℝ) : ℂ)

/-- Exact shifted-Gaussian pole vector at `s = 1` (`e^{-y/2}` pairing). -/
noncomputable def gaussianPoleV1 {m : ℕ} (β : ℝ) (t : Fin m → ℝ) (i : Fin m) : ℂ :=
  ((Real.sqrt (Real.pi / β) * Real.exp (1 / (16 * β) - t i / 2) : ℝ) : ℂ)

/-- Concrete Gaussian-basis von Mangoldt prime scattering matrix `P_N(β, t)`. -/
noncomputable def gaussianPrimeMatrix {m : ℕ} (N : ℕ) (β : ℝ) (t : Fin m → ℝ) :
    Matrix (Fin m) (Fin m) ℂ :=
  primeMatrix N (gaussianCorr β t)

/-- Concrete Gaussian-basis Weil-Marchenko Dirichlet matrix `M_N(β, t, W_inf)`. -/
noncomputable def gaussianWeilMarchenkoMatrix {m : ℕ} (N : ℕ) (β : ℝ) (t : Fin m → ℝ)
    (W_inf : Matrix (Fin m) (Fin m) ℂ) : Matrix (Fin m) (Fin m) ℂ :=
  weilMarchenkoMatrix N (gaussianPoleV0 β t) (gaussianPoleV1 β t) W_inf (gaussianCorr β t)

/-- Unconditional autocorrelation symmetry of the shifted-Gaussian kernel. -/
theorem gaussianCorr_isAutocorrSym {m : ℕ} (β : ℝ) (t : Fin m → ℝ) :
    IsAutocorrSym (gaussianCorr β t) := by
  intro i j x
  unfold gaussianCorr
  rw [Complex.star_def, Complex.conj_ofReal]
  have hsq : -(β / 2) * (x - (t j - t i)) ^ 2 = -(β / 2) * (-x - (t i - t j)) ^ 2 := by ring
  rw [hsq]

/-- Unconditional Hermiticity of the concrete Gaussian von Mangoldt prime matrix `P_N(β, t)`. -/
theorem gaussianPrimeMatrix_isHermitian {m : ℕ} (N : ℕ) (β : ℝ) (t : Fin m → ℝ) :
    (gaussianPrimeMatrix N β t).IsHermitian :=
  primeMatrix_isHermitian N (gaussianCorr_isAutocorrSym β t)

/-- Unconditional Hermiticity of the concrete Gaussian Weil-Marchenko matrix `M_N(β, t, W_inf)`. -/
theorem gaussianWeilMarchenkoMatrix_isHermitian {m : ℕ} (N : ℕ) (β : ℝ) (t : Fin m → ℝ)
    {W_inf : Matrix (Fin m) (Fin m) ℂ} (hW : W_inf.IsHermitian) :
    (gaussianWeilMarchenkoMatrix N β t W_inf).IsHermitian :=
  weilMarchenkoMatrix_isHermitian N (gaussianPoleV0 β t) (gaussianPoleV1 β t) hW
    (gaussianCorr_isAutocorrSym β t)

/-- Exact closed form of the diagonal entries of `gaussianPrimeMatrix`:
    purely real (`Im = 0`), nonnegative, and monotone increasing in the prime cutoff `N`. -/
theorem gaussianPrimeMatrix_diag_im_zero {m : ℕ} (N : ℕ) (β : ℝ) (t : Fin m → ℝ) (i : Fin m) :
    (gaussianPrimeMatrix N β t i i).im = 0 := by
  unfold gaussianPrimeMatrix primeMatrix gaussianCorr
  simp only [Matrix.of_apply, sub_self, sub_zero]
  rw [im_finset_sum]
  refine Finset.sum_eq_zero fun n _ => ?_
  rw [← Complex.ofReal_add, ← Complex.ofReal_mul, Complex.ofReal_im]

private lemma gaussianPrimeMatrix_diag_re_eq {m : ℕ} (N : ℕ) (β : ℝ) (t : Fin m → ℝ) (i : Fin m) :
    (gaussianPrimeMatrix N β t i i).re =
      ∑ n ∈ Finset.Icc 1 N,
        primeWeight n *
          (2 * (Real.sqrt (Real.pi / (2 * β)) * Real.exp (-(β / 2) * (Real.log (n : ℝ)) ^ 2))) := by
  unfold gaussianPrimeMatrix primeMatrix gaussianCorr
  simp only [Matrix.of_apply, sub_self, sub_zero]
  rw [re_finset_sum]
  refine Finset.sum_congr rfl fun n _ => ?_
  rw [← Complex.ofReal_add, ← Complex.ofReal_mul, Complex.ofReal_re]
  have hneg : (-Real.log (n : ℝ)) ^ 2 = (Real.log (n : ℝ)) ^ 2 := neg_sq _
  rw [hneg]
  ring

theorem gaussianPrimeMatrix_diag_nonneg {m : ℕ} (N : ℕ) (β : ℝ) (t : Fin m → ℝ) (i : Fin m) :
    0 ≤ (gaussianPrimeMatrix N β t i i).re := by
  rw [gaussianPrimeMatrix_diag_re_eq]
  refine Finset.sum_nonneg fun n _ => ?_
  refine mul_nonneg (primeWeight_nonneg n) ?_
  have h1 : 0 ≤ Real.sqrt (Real.pi / (2 * β)) := Real.sqrt_nonneg _
  have h2 : 0 ≤ Real.exp (-(β / 2) * (Real.log (n : ℝ)) ^ 2) := le_of_lt (Real.exp_pos _)
  nlinarith

theorem gaussianPrimeMatrix_diag_mono {m : ℕ} {N₁ N₂ : ℕ} (hN : N₁ ≤ N₂)
    (β : ℝ) (t : Fin m → ℝ) (i : Fin m) :
    (gaussianPrimeMatrix N₁ β t i i).re ≤ (gaussianPrimeMatrix N₂ β t i i).re := by
  rw [gaussianPrimeMatrix_diag_re_eq, gaussianPrimeMatrix_diag_re_eq]
  refine Finset.sum_le_sum_of_subset_of_nonneg (Finset.Icc_subset_Icc_right hN) ?_
  intro n _ _
  refine mul_nonneg (primeWeight_nonneg n) ?_
  have h1 : 0 ≤ Real.sqrt (Real.pi / (2 * β)) := Real.sqrt_nonneg _
  have h2 : 0 ≤ Real.exp (-(β / 2) * (Real.log (n : ℝ)) ^ 2) := le_of_lt (Real.exp_pos _)
  nlinarith

/-!
=========================================================================================
PART 5B: EXACT ARCHIMEDEAN DIGAMMA / LOG-π BLOCK `W_∞(β, t)` & PARAMETER-FREE `M_N(β, t)`
Eliminates the last abstract matrix parameter `W_inf`. Using the exact Barner-Weil
identity (with Euler-Mascheroni γ absorbed analytically via
`γ = ∫₀^∞ (e^{-u}/(1 - e^{-u}) - e^{-u}/u) du`):

  W_∞(K)_{ij} = -K(i, j, 0) * log π
                + ∫_{x ∈ (0, ∞)} ( K(i, j, 0) * e^{-2x}/x
                                 - e^{-x/2} * (K(i, j, x) + K(i, j, -x)) / (1 - e^{-2x}) ) dx

For the shifted-Gaussian basis `e_i(y) = exp(-β (y - t_i)^2)` (`β > 0`), the exact
Weil explicit-formula matrix has ZERO abstract parameters:

  M_N(β, t) = poleCrossMatrix v₀ v₁ + gaussianArchimedeanMatrix β t - gaussianPrimeMatrix N β t.
=========================================================================================
-/

/-- Exact Weil pole cross-pairing matrix `G_pole^{exact}(i, j) = v₀(i) conj(v₁(j)) + v₁(i) conj(v₀(j))`.
    Matches `Φ_{ij}(1) + Φ_{ij}(0)` identically for arbitrary (not necessarily even) basis functions
    `e_i`, and collapses to `poleGramMatrix v₀ v₀` when `e_i` is even (`v₀ = v₁`). -/
def poleCrossMatrix {m : ℕ} (v₀ v₁ : Fin m → ℂ) : Matrix (Fin m) (Fin m) ℂ :=
  Matrix.of fun i j => v₀ i * star (v₁ j) + v₁ i * star (v₀ j)

/-- Unconditional Hermiticity of the exact Weil pole cross-pairing matrix. -/
theorem poleCrossMatrix_isHermitian {m : ℕ} (v₀ v₁ : Fin m → ℂ) :
    (poleCrossMatrix v₀ v₁).IsHermitian := by
  ext i j
  simp only [Matrix.conjTranspose_apply, poleCrossMatrix, Matrix.of_apply,
    star_add, star_mul, star_star]
  exact add_comm _ _

/-- For even test functions (`v₀ = v₁`), `poleCrossMatrix` equals the PSD `poleGramMatrix`. -/
theorem poleCrossMatrix_eq_poleGramMatrix_of_eq {m : ℕ} (v : Fin m → ℂ) :
    poleCrossMatrix v v = poleGramMatrix v v := by
  ext i j
  rfl

/-- Exact factored quadratic form of `poleCrossMatrix`. -/
theorem poleCrossMatrix_quadForm_eq {m : ℕ} (v₀ v₁ c : Fin m → ℂ) :
    quadForm (poleCrossMatrix v₀ v₁) c =
      star (∑ j : Fin m, star (v₀ j) * c j) * (∑ j : Fin m, star (v₁ j) * c j) +
      star (∑ j : Fin m, star (v₁ j) * c j) * (∑ j : Fin m, star (v₀ j) * c j) := by
  unfold quadForm poleCrossMatrix
  simp only [Matrix.of_apply, mul_add, add_mul, Finset.sum_add_distrib]
  congr 1
  · rw [star_sum, Finset.sum_mul]
    refine Finset.sum_congr rfl fun i _ => ?_
    rw [Finset.mul_sum]
    refine Finset.sum_congr rfl fun j _ => ?_
    rw [star_mul, star_star]
    ring
  · rw [star_sum, Finset.sum_mul]
    refine Finset.sum_congr rfl fun i _ => ?_
    rw [Finset.mul_sum]
    refine Finset.sum_congr rfl fun j _ => ?_
    rw [star_mul, star_star]
    ring

/-- The exact Barner-Weil archimedean integrand on `(0, ∞)` (with Euler-Mascheroni γ
    absorbed analytically so the `1/x` singularity cancels identically at `x = 0⁺`). -/
noncomputable def archimedeanIntegrand {m : ℕ} (K : Fin m → Fin m → ℝ → ℂ)
    (i j : Fin m) (x : ℝ) : ℂ :=
  K i j 0 * (((Real.exp (-2 * x) / x : ℝ) : ℂ)) -
    (((Real.exp (-x / 2) / (1 - Real.exp (-2 * x)) : ℝ) : ℂ)) * (K i j x + K i j (-x))

/-- The exact Weil archimedean matrix `W_∞(K)` defined by Lebesgue integration over `(0, ∞)`. -/
noncomputable def archimedeanMatrix {m : ℕ} (K : Fin m → Fin m → ℝ → ℂ) :
    Matrix (Fin m) (Fin m) ℂ :=
  Matrix.of fun i j =>
    -(K i j 0) * ((Real.log Real.pi : ℝ) : ℂ) +
      ∫ x in Ioi (0 : ℝ), archimedeanIntegrand K i j x

/-- Unconditional Hermiticity of the exact archimedean matrix `W_∞(K)` for any
    autocorrelation-symmetric kernel `K`. -/
theorem archimedeanMatrix_isHermitian {m : ℕ} {K : Fin m → Fin m → ℝ → ℂ}
    (hK : IsAutocorrSym K) :
    (archimedeanMatrix K).IsHermitian := by
  ext i j
  simp only [Matrix.conjTranspose_apply, archimedeanMatrix, Matrix.of_apply,
    star_add, star_mul, star_neg]
  have h0 : star (K j i 0) = K i j 0 := by
    have h := hK i j 0
    rw [neg_zero] at h
    rw [h, star_star]
  have hlog : star ((Real.log Real.pi : ℝ) : ℂ) = ((Real.log Real.pi : ℝ) : ℂ) := by
    rw [Complex.star_def, Complex.conj_ofReal]
  have hint :
      star (∫ x in Ioi (0 : ℝ), archimedeanIntegrand K j i x) =
        ∫ x in Ioi (0 : ℝ), archimedeanIntegrand K i j x := by
    rw [Complex.star_def, ← integral_conj]
    congr 1
    ext x
    rw [← Complex.star_def]
    unfold archimedeanIntegrand
    have h1 : star (K j i x) = K i j (-x) := by
      rw [hK i j x, star_star]
    have h2 : star (K j i (-x)) = K i j x := by
      rw [hK i j (-x), star_star, neg_neg]
    have hr1 : star (((Real.exp (-2 * x) / x : ℝ) : ℂ)) = ((Real.exp (-2 * x) / x : ℝ) : ℂ) := by
      rw [Complex.star_def, Complex.conj_ofReal]
    have hr2 :
        star (((Real.exp (-x / 2) / (1 - Real.exp (-2 * x)) : ℝ) : ℂ)) =
          ((Real.exp (-x / 2) / (1 - Real.exp (-2 * x)) : ℝ) : ℂ) := by
      rw [Complex.star_def, Complex.conj_ofReal]
    rw [star_sub, star_mul, star_mul, star_add, h0, h1, h2, hr1, hr2]
    ring
  rw [h0, hlog, hint]
  ring

private lemma exp_neg_le_one_sub_add_sq {u : ℝ} (hu : 0 ≤ u) :
    Real.exp (-u) ≤ 1 - u + u ^ 2 := by
  have h1 : 1 + u ≤ Real.exp u := by linarith [Real.add_one_le_exp u]
  have hpos : 0 < 1 - u + u ^ 2 := by nlinarith [sq_nonneg (u - 1 / 2)]
  have hcube : 0 ≤ u ^ 3 := pow_nonneg hu 3
  have hprod : 1 ≤ (1 - u + u ^ 2) * Real.exp u := by
    have h2 : (1 - u + u ^ 2) * (1 + u) ≤ (1 - u + u ^ 2) * Real.exp u :=
      mul_le_mul_of_nonneg_left h1 (le_of_lt hpos)
    have hid : (1 - u + u ^ 2) * (1 + u) = 1 + u ^ 3 := by ring
    linarith
  have hexp_inv : Real.exp u * Real.exp (-u) = 1 := by
    rw [← Real.exp_add, add_neg_cancel, Real.exp_zero]
  have hmul := mul_le_mul_of_nonneg_right hprod (le_of_lt (Real.exp_pos (-u)))
  rw [one_mul, mul_assoc, hexp_inv, mul_one] at hmul
  exact hmul

private lemma exp_sub_one_le_mul_exp {u : ℝ} :
    Real.exp u - 1 ≤ u * Real.exp u := by
  have h1 : 1 - u ≤ Real.exp (-u) := by linarith [Real.add_one_le_exp (-u)]
  have hexp_inv : Real.exp (-u) * Real.exp u = 1 := by
    rw [← Real.exp_add, neg_add_cancel, Real.exp_zero]
  have hmul := mul_le_mul_of_nonneg_right h1 (le_of_lt (Real.exp_pos u))
  rw [hexp_inv] at hmul
  linarith

private lemma two_thirds_mul_le_one_sub_exp_neg_two {x : ℝ} (hx0 : 0 ≤ x) (hx1 : x ≤ 1) :
    (2 / 3 : ℝ) * x ≤ 1 - Real.exp (-2 * x) := by
  have h1 : 1 + 2 * x ≤ Real.exp (2 * x) := by linarith [Real.add_one_le_exp (2 * x)]
  have hpos : 0 < 1 - (2 / 3 : ℝ) * x := by linarith
  have hprod : 1 ≤ (1 - (2 / 3 : ℝ) * x) * Real.exp (2 * x) := by
    have h2 : (1 - (2 / 3 : ℝ) * x) * (1 + 2 * x) ≤ (1 - (2 / 3 : ℝ) * x) * Real.exp (2 * x) :=
      mul_le_mul_of_nonneg_left h1 (le_of_lt hpos)
    have h3 : 1 ≤ (1 - (2 / 3 : ℝ) * x) * (1 + 2 * x) := by nlinarith
    linarith
  have hexp_inv : Real.exp (2 * x) * Real.exp (-2 * x) = 1 := by
    rw [← Real.exp_add]
    ring_nf
    exact Real.exp_zero
  have hmul := mul_le_mul_of_nonneg_right hprod (le_of_lt (Real.exp_pos (-2 * x)))
  rw [one_mul, mul_assoc, hexp_inv, mul_one] at hmul
  linarith

private lemma real_archimedean_pole_cancel_bound {x : ℝ} (hx0 : 0 < x) (hx1 : x ≤ 1) :
    |Real.exp (-2 * x) / x - 2 * Real.exp (-x / 2) / (1 - Real.exp (-2 * x))| ≤ 27 / 2 := by
  have hden_ge : (2 / 3 : ℝ) * x ≤ 1 - Real.exp (-2 * x) :=
    two_thirds_mul_le_one_sub_exp_neg_two (le_of_lt hx0) hx1
  have hden_pos : 0 < 1 - Real.exp (-2 * x) := by linarith
  have hx_ne : x ≠ 0 := ne_of_gt hx0
  have hden_ne : 1 - Real.exp (-2 * x) ≠ 0 := ne_of_gt hden_pos
  have hfrac :
      Real.exp (-2 * x) / x - 2 * Real.exp (-x / 2) / (1 - Real.exp (-2 * x)) =
        (Real.exp (-2 * x) * (1 - Real.exp (-2 * x)) - 2 * x * Real.exp (-x / 2)) /
          (x * (1 - Real.exp (-2 * x))) := by
    rw [div_sub_div _ _ hx_ne hden_ne]
    ring
  rw [hfrac, abs_div, abs_of_pos (mul_pos hx0 hden_pos)]
  have he2_lo : 1 - 2 * x ≤ Real.exp (-2 * x) := by linarith [Real.add_one_le_exp (-2 * x)]
  have he2_hi : Real.exp (-2 * x) ≤ 1 - 2 * x + 4 * x ^ 2 := by
    have h := exp_neg_le_one_sub_add_sq (u := 2 * x) (by linarith)
    have hneg : -(2 * x) = -2 * x := by ring
    rw [hneg] at h
    linarith [show (2 * x) ^ 2 = 4 * x ^ 2 by ring]
  have he2_le1 : Real.exp (-2 * x) ≤ 1 := Real.exp_le_one_iff.mpr (by linarith)
  have heh_lo : 1 - x / 2 ≤ Real.exp (-x / 2) := by linarith [Real.add_one_le_exp (-x / 2)]
  have heh_le1 : Real.exp (-x / 2) ≤ 1 := Real.exp_le_one_iff.mpr (by linarith)
  have h1m_le : 1 - Real.exp (-2 * x) ≤ 2 * x := by linarith
  have h1m_ge : 2 * x - 4 * x ^ 2 ≤ 1 - Real.exp (-2 * x) := by linarith
  have h_e2_sub_abs : |Real.exp (-2 * x) - 1| ≤ 2 * x := by
    rw [abs_le]
    constructor <;> linarith
  have h_num1 : |(Real.exp (-2 * x) - 1) * (1 - Real.exp (-2 * x))| ≤ 4 * x ^ 2 := by
    rw [abs_mul, abs_of_pos hden_pos]
    have hmul := mul_le_mul h_e2_sub_abs h1m_le (le_of_lt hden_pos) (by linarith)
    linarith [show 2 * x * (2 * x) = 4 * x ^ 2 by ring]
  have h_num2 : |(1 - Real.exp (-2 * x)) - 2 * x| ≤ 4 * x ^ 2 := by
    rw [abs_le]
    constructor <;> linarith
  have h_num3 : |2 * x * (1 - Real.exp (-x / 2))| ≤ x ^ 2 := by
    rw [abs_mul, abs_of_pos (by linarith : 0 < 2 * x), abs_of_nonneg (by linarith)]
    have hmul : 2 * x * (1 - Real.exp (-x / 2)) ≤ 2 * x * (x / 2) :=
      mul_le_mul_of_nonneg_left (by linarith) (by linarith)
    linarith [show 2 * x * (x / 2) = x ^ 2 by ring]
  have h_num_split :
      Real.exp (-2 * x) * (1 - Real.exp (-2 * x)) - 2 * x * Real.exp (-x / 2) =
        (Real.exp (-2 * x) - 1) * (1 - Real.exp (-2 * x)) +
          ((1 - Real.exp (-2 * x)) - 2 * x) +
          2 * x * (1 - Real.exp (-x / 2)) := by
    ring
  have h_num_le :
      |Real.exp (-2 * x) * (1 - Real.exp (-2 * x)) - 2 * x * Real.exp (-x / 2)| ≤ 9 * x ^ 2 := by
    rw [h_num_split]
    have ht1 := abs_add_le
      ((Real.exp (-2 * x) - 1) * (1 - Real.exp (-2 * x)) + ((1 - Real.exp (-2 * x)) - 2 * x))
      (2 * x * (1 - Real.exp (-x / 2)))
    have ht2 := abs_add_le
      ((Real.exp (-2 * x) - 1) * (1 - Real.exp (-2 * x)))
      ((1 - Real.exp (-2 * x)) - 2 * x)
    linarith
  have hden_prod : (2 / 3 : ℝ) * x ^ 2 ≤ x * (1 - Real.exp (-2 * x)) := by
    have hmul := mul_le_mul_of_nonneg_left hden_ge (le_of_lt hx0)
    linarith [show x * ((2 / 3 : ℝ) * x) = (2 / 3 : ℝ) * x ^ 2 by ring]
  rw [div_le_iff₀ (mul_pos hx0 hden_pos)]
  linarith [show (27 / 2 : ℝ) * ((2 / 3 : ℝ) * x ^ 2) = 9 * x ^ 2 by ring,
    mul_le_mul_of_nonneg_left hden_prod (by norm_num : (0 : ℝ) ≤ 27 / 2)]

/-- Concrete real-valued Barner-Weil archimedean integrand for the shifted-Gaussian kernel. -/
private noncomputable def gaussianArchimedeanReal {m : ℕ} (β : ℝ) (t : Fin m → ℝ)
    (i j : Fin m) (x : ℝ) : ℝ :=
  let g : ℝ → ℝ := fun y =>
    Real.sqrt (Real.pi / (2 * β)) * Real.exp (-(β / 2) * (y - (t i - t j)) ^ 2)
  g 0 * (Real.exp (-2 * x) / x) - (Real.exp (-x / 2) / (1 - Real.exp (-2 * x))) * (g x + g (-x))

private lemma gaussianArchimedeanIntegrand_eq_ofReal {m : ℕ} (β : ℝ) (t : Fin m → ℝ)
    (i j : Fin m) (x : ℝ) :
    archimedeanIntegrand (gaussianCorr β t) i j x =
      ((gaussianArchimedeanReal β t i j x : ℝ) : ℂ) := by
  unfold archimedeanIntegrand gaussianArchimedeanReal gaussianCorr
  simp only [Complex.ofReal_sub, Complex.ofReal_mul, Complex.ofReal_add]

private lemma abs_sub_le_abs_add_abs (p q : ℝ) : |p - q| ≤ |p| + |q| := by
  rw [sub_eq_add_neg, ← abs_neg q]
  exact abs_add_le p (-q)

private lemma gaussian_diff_abs_bound {a b x : ℝ} (ha : 0 < a) (hb : 0 ≤ b)
    (hx0 : 0 < x) (hx1 : x ≤ 1) :
    |2 - Real.exp (-a * x ^ 2) * (Real.exp (b * x) + Real.exp (-(b * x)))| ≤
      (a + b) * (Real.exp b + 1) * x := by
  have h_bx_nn : 0 ≤ b * x := mul_nonneg hb (le_of_lt hx0)
  have h_bx_le : b * x ≤ b := by
    have hmul := mul_le_mul_of_nonneg_left hx1 hb
    rwa [mul_one] at hmul
  have h_ebx_le : Real.exp (b * x) ≤ Real.exp b := Real.exp_le_exp.mpr h_bx_le
  have h_enbx_le1 : Real.exp (-(b * x)) ≤ 1 := Real.exp_le_one_iff.mpr (by linarith only [h_bx_nn])
  have hxsq_le_x : x ^ 2 ≤ x := by
    have hmul := mul_le_mul_of_nonneg_left hx1 (le_of_lt hx0)
    have h1 : x * x = x ^ 2 := by ring
    have h2 : x * 1 = x := by ring
    linarith only [hmul, h1, h2]
  have h_eax_lo : 1 - a * x ^ 2 ≤ Real.exp (-a * x ^ 2) := by
    have h := Real.add_one_le_exp (-a * x ^ 2)
    linarith only [h]
  have h_eax_le1 : Real.exp (-a * x ^ 2) ≤ 1 := by
    apply Real.exp_le_one_iff.mpr
    have hsq : 0 ≤ a * x ^ 2 := mul_nonneg (le_of_lt ha) (sq_nonneg x)
    linarith only [hsq]
  have h_eax_abs : |1 - Real.exp (-a * x ^ 2)| ≤ a * x := by
    rw [abs_of_nonneg (by linarith only [h_eax_le1])]
    have hmul := mul_le_mul_of_nonneg_left hxsq_le_x (le_of_lt ha)
    linarith only [h_eax_lo, hmul]
  have h_ebx_sub : |Real.exp (b * x) - 1| ≤ b * Real.exp b * x := by
    have hge1 : 1 ≤ Real.exp (b * x) := Real.one_le_exp h_bx_nn
    rw [abs_of_nonneg (by linarith only [hge1])]
    have hstep := exp_sub_one_le_mul_exp (u := b * x)
    have hmul := mul_le_mul_of_nonneg_left h_ebx_le h_bx_nn
    have hid : b * x * Real.exp b = b * Real.exp b * x := by ring
    linarith only [hstep, hmul, hid]
  have h_enbx_sub : |1 - Real.exp (-(b * x))| ≤ b * x := by
    have hlo : 1 - b * x ≤ Real.exp (-(b * x)) := by
      have h := Real.add_one_le_exp (-(b * x))
      linarith only [h]
    rw [abs_of_nonneg (by linarith only [h_enbx_le1])]
    linarith only [hlo]
  have h_gdiff_id :
      2 - Real.exp (-a * x ^ 2) * (Real.exp (b * x) + Real.exp (-(b * x))) =
        (1 - Real.exp (-a * x ^ 2)) * (Real.exp (b * x) + Real.exp (-(b * x))) -
          (Real.exp (b * x) - 1) + (1 - Real.exp (-(b * x))) := by
    ring
  rw [h_gdiff_id]
  have ht1 := abs_add_le
    ((1 - Real.exp (-a * x ^ 2)) * (Real.exp (b * x) + Real.exp (-(b * x))) -
      (Real.exp (b * x) - 1))
    (1 - Real.exp (-(b * x)))
  have ht2 := abs_sub_le_abs_add_abs
    ((1 - Real.exp (-a * x ^ 2)) * (Real.exp (b * x) + Real.exp (-(b * x))))
    (Real.exp (b * x) - 1)
  have hprod_abs :
      |(1 - Real.exp (-a * x ^ 2)) * (Real.exp (b * x) + Real.exp (-(b * x)))| ≤
        a * x * (Real.exp b + 1) := by
    have hpos_sum : 0 < Real.exp (b * x) + Real.exp (-(b * x)) :=
      add_pos (Real.exp_pos _) (Real.exp_pos _)
    rw [abs_mul, abs_of_pos hpos_sum]
    have hsum_le : Real.exp (b * x) + Real.exp (-(b * x)) ≤ Real.exp b + 1 := by
      linarith only [h_ebx_le, h_enbx_le1]
    exact mul_le_mul h_eax_abs hsum_le (le_of_lt hpos_sum)
      (mul_nonneg (le_of_lt ha) (le_of_lt hx0))
  have hid_rhs :
      a * x * (Real.exp b + 1) + b * Real.exp b * x + b * x =
        (a + b) * (Real.exp b + 1) * x := by ring
  linarith only [ht1, ht2, hprod_abs, h_ebx_sub, h_enbx_sub, hid_rhs]

private lemma gaussian_archimedean_kernel_Ioc_bound {g0 a b x : ℝ}
    (hg0 : 0 ≤ g0) (ha : 0 < a) (hb : 0 ≤ b) (hx0 : 0 < x) (hx1 : x ≤ 1) :
    |g0 * (Real.exp (-2 * x) / x - 2 * Real.exp (-x / 2) / (1 - Real.exp (-2 * x))) +
      (Real.exp (-x / 2) / (1 - Real.exp (-2 * x))) *
        (g0 * (2 - Real.exp (-a * x ^ 2) * (Real.exp (b * x) + Real.exp (-(b * x)))))| ≤
      g0 * (27 / 2 + (3 / 2) * (a + b) * (Real.exp b + 1)) := by
  have hden_ge : (2 / 3 : ℝ) * x ≤ 1 - Real.exp (-2 * x) :=
    two_thirds_mul_le_one_sub_exp_neg_two (le_of_lt hx0) hx1
  have hden_pos : 0 < 1 - Real.exp (-2 * x) := by linarith only [hx0, hden_ge]
  have h_p1 :
      |g0 * (Real.exp (-2 * x) / x - 2 * Real.exp (-x / 2) / (1 - Real.exp (-2 * x)))| ≤
        g0 * (27 / 2) := by
    rw [abs_mul, abs_of_nonneg hg0]
    exact mul_le_mul_of_nonneg_left (real_archimedean_pole_cancel_bound hx0 hx1) hg0
  have h_ratio_le :
      Real.exp (-x / 2) / (1 - Real.exp (-2 * x)) ≤ (3 / 2 : ℝ) / x := by
    have heh_le1 : Real.exp (-x / 2) ≤ 1 := Real.exp_le_one_iff.mpr (by linarith only [hx0])
    rw [div_le_div_iff₀ hden_pos hx0]
    have hmul1 : Real.exp (-x / 2) * x ≤ 1 * x := mul_le_mul_of_nonneg_right heh_le1 (le_of_lt hx0)
    have hmul2 : (3 / 2 : ℝ) * ((2 / 3 : ℝ) * x) ≤ (3 / 2 : ℝ) * (1 - Real.exp (-2 * x)) :=
      mul_le_mul_of_nonneg_left hden_ge (by norm_num)
    have h1 : (3 / 2 : ℝ) * ((2 / 3 : ℝ) * x) = x := by ring
    have h2 : (1 : ℝ) * x = x := by ring
    linarith only [hmul1, hmul2, h1, h2]
  have h_gdiff_abs := gaussian_diff_abs_bound ha hb hx0 hx1
  have h_p2 :
      |(Real.exp (-x / 2) / (1 - Real.exp (-2 * x))) *
        (g0 * (2 - Real.exp (-a * x ^ 2) * (Real.exp (b * x) + Real.exp (-(b * x)))))| ≤
        g0 * ((3 / 2) * (a + b) * (Real.exp b + 1)) := by
    rw [abs_mul, abs_mul, abs_of_pos (div_pos (Real.exp_pos _) hden_pos), abs_of_nonneg hg0]
    have hmul1 :
        (Real.exp (-x / 2) / (1 - Real.exp (-2 * x))) *
            (g0 * |2 - Real.exp (-a * x ^ 2) * (Real.exp (b * x) + Real.exp (-(b * x)))|) ≤
          ((3 / 2 : ℝ) / x) * (g0 * ((a + b) * (Real.exp b + 1) * x)) := by
      refine mul_le_mul h_ratio_le
        (mul_le_mul_of_nonneg_left h_gdiff_abs hg0)
        (mul_nonneg hg0 (abs_nonneg _))
        (div_nonneg (by norm_num) (le_of_lt hx0))
    have hcancel :
        ((3 / 2 : ℝ) / x) * (g0 * ((a + b) * (Real.exp b + 1) * x)) =
          g0 * ((3 / 2) * (a + b) * (Real.exp b + 1)) := by
      field_simp [ne_of_gt hx0]
    linarith only [hmul1, hcancel]
  have htri := abs_add_le
    (g0 * (Real.exp (-2 * x) / x - 2 * Real.exp (-x / 2) / (1 - Real.exp (-2 * x))))
    ((Real.exp (-x / 2) / (1 - Real.exp (-2 * x))) *
      (g0 * (2 - Real.exp (-a * x ^ 2) * (Real.exp (b * x) + Real.exp (-(b * x))))))
  have hsum_id :
      g0 * (27 / 2) + g0 * ((3 / 2) * (a + b) * (Real.exp b + 1)) =
        g0 * (27 / 2 + (3 / 2) * (a + b) * (Real.exp b + 1)) := by ring
  linarith only [htri, h_p1, h_p2, hsum_id]

private lemma gaussianArchimedeanReal_bound_Ioc {m : ℕ} {β : ℝ} (hβ : 0 < β)
    (t : Fin m → ℝ) (i j : Fin m) {x : ℝ} (hx0 : 0 < x) (hx1 : x ≤ 1) :
    |gaussianArchimedeanReal β t i j x| ≤
      (Real.sqrt (Real.pi / (2 * β)) * Real.exp (-(β / 2) * (t i - t j) ^ 2)) *
        (27 / 2 + (3 / 2) * (β / 2 + 2 * (β / 2) * |t i - t j|) *
          (Real.exp (2 * (β / 2) * |t i - t j|) + 1)) := by
  have ha : 0 < β / 2 := by linarith only [hβ]
  have hb : 0 ≤ 2 * (β / 2) * |t i - t j| :=
    mul_nonneg (by linarith only [hβ]) (abs_nonneg _)
  have hg0 : 0 ≤ Real.sqrt (Real.pi / (2 * β)) * Real.exp (-(β / 2) * (t i - t j) ^ 2) :=
    mul_nonneg (Real.sqrt_nonneg _) (le_of_lt (Real.exp_pos _))
  have hg0_eq :
      Real.sqrt (Real.pi / (2 * β)) * Real.exp (-(β / 2) * (0 - (t i - t j)) ^ 2) =
        Real.sqrt (Real.pi / (2 * β)) * Real.exp (-(β / 2) * (t i - t j) ^ 2) := by
    congr 2
    ring
  have hg_sum_eq :
      (Real.sqrt (Real.pi / (2 * β)) * Real.exp (-(β / 2) * (x - (t i - t j)) ^ 2)) +
      (Real.sqrt (Real.pi / (2 * β)) * Real.exp (-(β / 2) * (-x - (t i - t j)) ^ 2)) =
        (Real.sqrt (Real.pi / (2 * β)) * Real.exp (-(β / 2) * (t i - t j) ^ 2)) *
          (Real.exp (-(β / 2) * x ^ 2) *
            (Real.exp (2 * (β / 2) * |t i - t j| * x) +
             Real.exp (-(2 * (β / 2) * |t i - t j| * x)))) := by
    have hpos_exp :
        Real.exp (-(β / 2) * (x - (t i - t j)) ^ 2) =
          Real.exp (-(β / 2) * (t i - t j) ^ 2) *
            (Real.exp (-(β / 2) * x ^ 2) * Real.exp (2 * (β / 2) * (t i - t j) * x)) := by
      rw [← Real.exp_add, ← Real.exp_add]
      congr 1
      ring
    have hneg_exp :
        Real.exp (-(β / 2) * (-x - (t i - t j)) ^ 2) =
          Real.exp (-(β / 2) * (t i - t j) ^ 2) *
            (Real.exp (-(β / 2) * x ^ 2) * Real.exp (-(2 * (β / 2) * (t i - t j) * x))) := by
      rw [← Real.exp_add, ← Real.exp_add]
      congr 1
      ring
    have hsym :
        Real.exp (2 * (β / 2) * (t i - t j) * x) + Real.exp (-(2 * (β / 2) * (t i - t j) * x)) =
          Real.exp (2 * (β / 2) * |t i - t j| * x) + Real.exp (-(2 * (β / 2) * |t i - t j| * x)) := by
      rcases le_or_gt 0 (t i - t j) with hd_nn | hd_neg
      · rw [abs_of_nonneg hd_nn]
      · rw [abs_of_neg hd_neg]
        have h1 : 2 * (β / 2) * -(t i - t j) * x = -(2 * (β / 2) * (t i - t j) * x) := by ring
        rw [h1, neg_neg, add_comm]
    rw [hpos_exp, hneg_exp, ← hsym]
    ring
  have h_split :
      gaussianArchimedeanReal β t i j x =
        (Real.sqrt (Real.pi / (2 * β)) * Real.exp (-(β / 2) * (t i - t j) ^ 2)) *
            (Real.exp (-2 * x) / x - 2 * Real.exp (-x / 2) / (1 - Real.exp (-2 * x))) +
          (Real.exp (-x / 2) / (1 - Real.exp (-2 * x))) *
            ((Real.sqrt (Real.pi / (2 * β)) * Real.exp (-(β / 2) * (t i - t j) ^ 2)) *
              (2 - Real.exp (-(β / 2) * x ^ 2) *
                (Real.exp (2 * (β / 2) * |t i - t j| * x) +
                 Real.exp (-(2 * (β / 2) * |t i - t j| * x))))) := by
    unfold gaussianArchimedeanReal
    dsimp only
    rw [hg0_eq, hg_sum_eq]
    ring
  rw [h_split]
  exact gaussian_archimedean_kernel_Ioc_bound hg0 ha hb hx0 hx1

private lemma gaussianArchimedeanReal_bound_Ioi1 {m : ℕ} {β : ℝ} (hβ : 0 < β)
    (t : Fin m → ℝ) (i j : Fin m) {x : ℝ} (hx1 : 1 < x) :
    |gaussianArchimedeanReal β t i j x| ≤
      (Real.sqrt (Real.pi / (2 * β)) +
        2 * Real.sqrt (Real.pi / (2 * β)) / (1 - Real.exp (-2))) *
        Real.exp (-(1 / 2 : ℝ) * x) := by
  set C : ℝ := Real.sqrt (Real.pi / (2 * β)) with hC_def
  have hC : 0 ≤ C := Real.sqrt_nonneg _
  have hden1_pos : 0 < 1 - Real.exp (-2) := by
    have hlt : Real.exp (-2) < 1 := Real.exp_lt_one_iff.mpr (by norm_num)
    linarith
  have hg_le : ∀ y : ℝ,
      0 ≤ Real.sqrt (Real.pi / (2 * β)) * Real.exp (-(β / 2) * (y - (t i - t j)) ^ 2) ∧
      Real.sqrt (Real.pi / (2 * β)) * Real.exp (-(β / 2) * (y - (t i - t j)) ^ 2) ≤ C := by
    intro y
    constructor
    · exact mul_nonneg (Real.sqrt_nonneg _) (le_of_lt (Real.exp_pos _))
    · rw [hC_def]
      have hsq_nn : 0 ≤ (β / 2) * (y - (t i - t j)) ^ 2 :=
        mul_nonneg (by linarith) (sq_nonneg _)
      have he_le1 : Real.exp (-(β / 2) * (y - (t i - t j)) ^ 2) ≤ 1 :=
        Real.exp_le_one_iff.mpr (by linarith [show -(β / 2) * (y - (t i - t j)) ^ 2 =
          -((β / 2) * (y - (t i - t j)) ^ 2) by ring])
      have hmul := mul_le_mul_of_nonneg_left he_le1 (Real.sqrt_nonneg (Real.pi / (2 * β)))
      rwa [mul_one] at hmul
  have hden_ge1 : 1 - Real.exp (-2) ≤ 1 - Real.exp (-2 * x) := by
    have hle : Real.exp (-2 * x) ≤ Real.exp (-2) := Real.exp_le_exp.mpr (by linarith)
    linarith
  have hden_pos : 0 < 1 - Real.exp (-2 * x) := by linarith
  have he2_le_eh : Real.exp (-2 * x) ≤ Real.exp (-(1 / 2 : ℝ) * x) :=
    Real.exp_le_exp.mpr (by linarith)
  have hneg_half : -x / 2 = -(1 / 2 : ℝ) * x := by ring
  unfold gaussianArchimedeanReal
  dsimp only
  have ht1 :
      |(Real.sqrt (Real.pi / (2 * β)) * Real.exp (-(β / 2) * (0 - (t i - t j)) ^ 2)) *
          (Real.exp (-2 * x) / x)| ≤ C * Real.exp (-(1 / 2 : ℝ) * x) := by
    rw [abs_of_nonneg (mul_nonneg (hg_le 0).1 (div_nonneg (le_of_lt (Real.exp_pos _)) (by linarith)))]
    have hdiv_le : Real.exp (-2 * x) / x ≤ Real.exp (-2 * x) :=
      div_le_self (le_of_lt (Real.exp_pos _)) (le_of_lt hx1)
    calc (Real.sqrt (Real.pi / (2 * β)) * Real.exp (-(β / 2) * (0 - (t i - t j)) ^ 2)) *
            (Real.exp (-2 * x) / x)
        ≤ C * Real.exp (-2 * x) :=
          mul_le_mul (hg_le 0).2 hdiv_le (div_nonneg (le_of_lt (Real.exp_pos _)) (by linarith)) hC
      _ ≤ C * Real.exp (-(1 / 2 : ℝ) * x) := mul_le_mul_of_nonneg_left he2_le_eh hC
  have ht2 :
      |(Real.exp (-x / 2) / (1 - Real.exp (-2 * x))) *
        ((Real.sqrt (Real.pi / (2 * β)) * Real.exp (-(β / 2) * (x - (t i - t j)) ^ 2)) +
         (Real.sqrt (Real.pi / (2 * β)) * Real.exp (-(β / 2) * (-x - (t i - t j)) ^ 2)))| ≤
        (2 * C / (1 - Real.exp (-2))) * Real.exp (-(1 / 2 : ℝ) * x) := by
    have hsum_nn :
        0 ≤ (Real.sqrt (Real.pi / (2 * β)) * Real.exp (-(β / 2) * (x - (t i - t j)) ^ 2)) +
            (Real.sqrt (Real.pi / (2 * β)) * Real.exp (-(β / 2) * (-x - (t i - t j)) ^ 2)) :=
      add_nonneg (hg_le x).1 (hg_le (-x)).1
    have hsum_le :
        (Real.sqrt (Real.pi / (2 * β)) * Real.exp (-(β / 2) * (x - (t i - t j)) ^ 2)) +
        (Real.sqrt (Real.pi / (2 * β)) * Real.exp (-(β / 2) * (-x - (t i - t j)) ^ 2)) ≤ 2 * C := by
      linarith [(hg_le x).2, (hg_le (-x)).2]
    rw [abs_of_nonneg (mul_nonneg (div_nonneg (le_of_lt (Real.exp_pos _)) (le_of_lt hden_pos)) hsum_nn),
      hneg_half]
    have hfrac_le :
        Real.exp (-(1 / 2 : ℝ) * x) / (1 - Real.exp (-2 * x)) ≤
          Real.exp (-(1 / 2 : ℝ) * x) / (1 - Real.exp (-2)) :=
      div_le_div_of_nonneg_left (le_of_lt (Real.exp_pos _)) hden1_pos hden_ge1
    have hmul := mul_le_mul hfrac_le hsum_le hsum_nn
      (div_nonneg (le_of_lt (Real.exp_pos _)) (le_of_lt hden1_pos))
    have hrw :
        Real.exp (-(1 / 2 : ℝ) * x) / (1 - Real.exp (-2)) * (2 * C) =
          2 * C / (1 - Real.exp (-2)) * Real.exp (-(1 / 2 : ℝ) * x) := by ring
    linarith
  have htri := abs_sub_le_abs_add_abs
    ((Real.sqrt (Real.pi / (2 * β)) * Real.exp (-(β / 2) * (0 - (t i - t j)) ^ 2)) *
      (Real.exp (-2 * x) / x))
    ((Real.exp (-x / 2) / (1 - Real.exp (-2 * x))) *
      ((Real.sqrt (Real.pi / (2 * β)) * Real.exp (-(β / 2) * (x - (t i - t j)) ^ 2)) +
       (Real.sqrt (Real.pi / (2 * β)) * Real.exp (-(β / 2) * (-x - (t i - t j)) ^ 2))))
  rw [← hC_def, add_mul]
  linarith

/-- Concrete archimedean digamma/log-π matrix `W_∞(β, t)` for the shifted-Gaussian basis. -/
noncomputable def gaussianArchimedeanMatrix {m : ℕ} (β : ℝ) (t : Fin m → ℝ) :
    Matrix (Fin m) (Fin m) ℂ :=
  archimedeanMatrix (gaussianCorr β t)

/-- Unconditional Lebesgue integrability of the exact Barner-Weil archimedean integrand on
    `(0, ∞)` for every `β > 0`, grid `t : Fin m → ℝ`, and entry `(i, j)`. -/
theorem gaussianArchimedeanIntegrand_integrableOn {m : ℕ} {β : ℝ} (hβ : 0 < β)
    (t : Fin m → ℝ) (i j : Fin m) :
    IntegrableOn (archimedeanIntegrand (gaussianCorr β t) i j) (Ioi (0 : ℝ)) volume := by
  have h_meas_real : Measurable (gaussianArchimedeanReal β t i j) := by
    unfold gaussianArchimedeanReal
    have hg_meas :
        Measurable (fun y : ℝ =>
          Real.sqrt (Real.pi / (2 * β)) * Real.exp (-(β / 2) * (y - (t i - t j)) ^ 2)) :=
      measurable_const.mul
        (Real.continuous_exp.measurable.comp
          (measurable_const.mul ((measurable_id.sub measurable_const).pow_const 2)))
    have h1 : Measurable (fun x : ℝ =>
        (Real.sqrt (Real.pi / (2 * β)) * Real.exp (-(β / 2) * (0 - (t i - t j)) ^ 2)) *
          (Real.exp (-2 * x) / x)) :=
      measurable_const.mul
        ((Real.continuous_exp.measurable.comp (measurable_const.mul measurable_id)).div
          measurable_id)
    have h2 : Measurable (fun x : ℝ =>
        (Real.exp (-x / 2) / (1 - Real.exp (-2 * x))) *
          ((Real.sqrt (Real.pi / (2 * β)) * Real.exp (-(β / 2) * (x - (t i - t j)) ^ 2)) +
           (Real.sqrt (Real.pi / (2 * β)) * Real.exp (-(β / 2) * (-x - (t i - t j)) ^ 2)))) :=
      ((Real.continuous_exp.measurable.comp (measurable_id.neg.div_const 2)).div
        (measurable_const.sub
          (Real.continuous_exp.measurable.comp (measurable_const.mul measurable_id)))).mul
        (hg_meas.add (hg_meas.comp measurable_neg))
    exact h1.sub h2
  have h_meas_C : Measurable (archimedeanIntegrand (gaussianCorr β t) i j) := by
    have hfun :
        archimedeanIntegrand (gaussianCorr β t) i j =
          fun x => ((gaussianArchimedeanReal β t i j x : ℝ) : ℂ) := by
      ext x
      exact gaussianArchimedeanIntegrand_eq_ofReal β t i j x
    rw [hfun]
    exact Complex.continuous_ofReal.measurable.comp h_meas_real
  have h_Ioc :
      IntegrableOn (archimedeanIntegrand (gaussianCorr β t) i j) (Ioc (0 : ℝ) 1) volume := by
    let M : ℝ :=
      (Real.sqrt (Real.pi / (2 * β)) * Real.exp (-(β / 2) * (t i - t j) ^ 2)) *
        (27 / 2 + (3 / 2) * (β / 2 + 2 * (β / 2) * |t i - t j|) *
          (Real.exp (2 * (β / 2) * |t i - t j|) + 1))
    have h_const : IntegrableOn (fun _ : ℝ => M) (Ioc (0 : ℝ) 1) volume := by
      rw [integrableOn_const_iff]
      exact Or.inr measure_Ioc_lt_top
    refine h_const.mono' h_meas_C.aestronglyMeasurable ?_
    filter_upwards [ae_restrict_mem measurableSet_Ioc] with x hx
    rw [gaussianArchimedeanIntegrand_eq_ofReal, Complex.norm_real, Real.norm_eq_abs]
    exact gaussianArchimedeanReal_bound_Ioc hβ t i j hx.1 hx.2
  have h_Ioi1 :
      IntegrableOn (archimedeanIntegrand (gaussianCorr β t) i j) (Ioi (1 : ℝ)) volume := by
    let K_tail : ℝ :=
      Real.sqrt (Real.pi / (2 * β)) + 2 * Real.sqrt (Real.pi / (2 * β)) / (1 - Real.exp (-2))
    have h_exp : IntegrableOn (fun x : ℝ => Real.exp (-(1 / 2 : ℝ) * x)) (Ioi (1 : ℝ)) volume :=
      integrableOn_exp_mul_Ioi (a := -(1 / 2 : ℝ)) (by norm_num) 1
    have h_dom :
        IntegrableOn (fun x : ℝ => K_tail * Real.exp (-(1 / 2 : ℝ) * x)) (Ioi (1 : ℝ)) volume :=
      h_exp.const_mul K_tail
    refine h_dom.mono' h_meas_C.aestronglyMeasurable ?_
    filter_upwards [ae_restrict_mem measurableSet_Ioi] with x hx
    rw [gaussianArchimedeanIntegrand_eq_ofReal, Complex.norm_real, Real.norm_eq_abs]
    exact gaussianArchimedeanReal_bound_Ioi1 hβ t i j hx
  have hunion : Ioc (0 : ℝ) 1 ∪ Ioi (1 : ℝ) = Ioi (0 : ℝ) := Set.Ioc_union_Ioi_eq_Ioi (by norm_num)
  rw [← hunion]
  exact h_Ioc.union h_Ioi1

/-- Unconditional Hermiticity of the concrete Gaussian archimedean matrix `W_∞(β, t)`. -/
theorem gaussianArchimedeanMatrix_isHermitian {m : ℕ} (β : ℝ) (t : Fin m → ℝ) :
    (gaussianArchimedeanMatrix β t).IsHermitian :=
  archimedeanMatrix_isHermitian (gaussianCorr_isAutocorrSym β t)

/-- Every entry of `gaussianArchimedeanMatrix β t` is purely real (`Im = 0`). -/
theorem gaussianArchimedeanMatrix_im_zero {m : ℕ} (β : ℝ) (t : Fin m → ℝ) (i j : Fin m) :
    (gaussianArchimedeanMatrix β t i j).im = 0 := by
  unfold gaussianArchimedeanMatrix archimedeanMatrix
  simp only [Matrix.of_apply, Complex.add_im]
  have h1 : (-(gaussianCorr β t i j 0) * ((Real.log Real.pi : ℝ) : ℂ)).im = 0 := by
    unfold gaussianCorr
    rw [← Complex.ofReal_neg, ← Complex.ofReal_mul, Complex.ofReal_im]
  have h2 : (∫ x in Ioi (0 : ℝ), archimedeanIntegrand (gaussianCorr β t) i j x).im = 0 := by
    have hconj :
        starRingEnd ℂ (∫ x in Ioi (0 : ℝ), archimedeanIntegrand (gaussianCorr β t) i j x) =
          ∫ x in Ioi (0 : ℝ), archimedeanIntegrand (gaussianCorr β t) i j x := by
      rw [← integral_conj]
      congr 1
      ext x
      rw [gaussianArchimedeanIntegrand_eq_ofReal, Complex.conj_ofReal]
    have him := congr_arg Complex.im hconj
    rw [Complex.conj_im] at him
    linarith
  linarith

/-- Every concrete Gaussian archimedean matrix is real-symmetric: `W_∞(β, t)_{ij} = W_∞(β, t)_{ji}`. -/
theorem gaussianArchimedeanMatrix_symm {m : ℕ} (β : ℝ) (t : Fin m → ℝ) (i j : Fin m) :
    gaussianArchimedeanMatrix β t i j = gaussianArchimedeanMatrix β t j i := by
  have hh := congr_fun (congr_fun (gaussianArchimedeanMatrix_isHermitian β t) i) j
  simp only [Matrix.conjTranspose_apply] at hh
  have him : (gaussianArchimedeanMatrix β t j i).im = 0 :=
    gaussianArchimedeanMatrix_im_zero β t j i
  have hstar : star (gaussianArchimedeanMatrix β t j i) = gaussianArchimedeanMatrix β t j i := by
    rw [Complex.star_def]
    exact Complex.ext (by simp) (by simp [him])
  rw [← hh, hstar]

/-- The 100% concrete, zero-free-parameter Gaussian Weil-Marchenko Dirichlet matrix:
    `M_N(β, t) = poleCrossMatrix v₀ v₁ + W_∞(β, t) - P_N(β, t)`.
    Every entry is constructed directly from Mathlib's `vonMangoldt`, `Real.pi`,
    `Real.log`, `Real.exp`, and Lebesgue integration over `(0, ∞)`. -/
noncomputable def concreteGaussianWeilMatrix {m : ℕ} (N : ℕ) (β : ℝ) (t : Fin m → ℝ) :
    Matrix (Fin m) (Fin m) ℂ :=
  poleCrossMatrix (gaussianPoleV0 β t) (gaussianPoleV1 β t) +
    gaussianArchimedeanMatrix β t -
    gaussianPrimeMatrix N β t

/-- Unconditional Hermiticity of the parameter-free concrete Gaussian Weil-Marchenko matrix. -/
theorem concreteGaussianWeilMatrix_isHermitian {m : ℕ} (N : ℕ) (β : ℝ) (t : Fin m → ℝ) :
    (concreteGaussianWeilMatrix N β t).IsHermitian := by
  ext i j
  have hP := congr_fun (congr_fun (poleCrossMatrix_isHermitian (gaussianPoleV0 β t) (gaussianPoleV1 β t)) i) j
  have hW := congr_fun (congr_fun (gaussianArchimedeanMatrix_isHermitian β t) i) j
  have hPr := congr_fun (congr_fun (gaussianPrimeMatrix_isHermitian N β t) i) j
  simp only [Matrix.conjTranspose_apply] at hP hW hPr
  simp only [Matrix.conjTranspose_apply, concreteGaussianWeilMatrix, Matrix.sub_apply,
    Matrix.add_apply, star_sub, star_add, hP, hW, hPr]

/-- Every entry of the concrete Gaussian Weil-Marchenko matrix `M_N(β, t)` is purely real (`Im = 0`). -/
theorem concreteGaussianWeilMatrix_im_zero {m : ℕ} (N : ℕ) (β : ℝ) (t : Fin m → ℝ) (i j : Fin m) :
    (concreteGaussianWeilMatrix N β t i j).im = 0 := by
  unfold concreteGaussianWeilMatrix
  simp only [Matrix.sub_apply, Matrix.add_apply, Complex.sub_im, Complex.add_im]
  have hP_im : (poleCrossMatrix (gaussianPoleV0 β t) (gaussianPoleV1 β t) i j).im = 0 := by
    unfold poleCrossMatrix gaussianPoleV0 gaussianPoleV1
    simp only [Matrix.of_apply, Complex.star_def, Complex.conj_ofReal,
      ← Complex.ofReal_mul, ← Complex.ofReal_add, Complex.ofReal_im]
  have hW_im : (gaussianArchimedeanMatrix β t i j).im = 0 :=
    gaussianArchimedeanMatrix_im_zero β t i j
  have hPr_im : (gaussianPrimeMatrix N β t i j).im = 0 := by
    unfold gaussianPrimeMatrix primeMatrix gaussianCorr
    simp only [Matrix.of_apply]
    rw [im_finset_sum]
    refine Finset.sum_eq_zero fun n _ => ?_
    rw [← Complex.ofReal_add, ← Complex.ofReal_mul, Complex.ofReal_im]
  linarith

/-- Exact equivalence characterizing `M_N(β, t) ⪰ 0` on the concrete parameter-free matrix. -/
theorem concreteGaussianWeilMatrix_isPSD_iff {m : ℕ} (N : ℕ) (β : ℝ) (t : Fin m → ℝ) :
    IsPSD (concreteGaussianWeilMatrix N β t) ↔
      ∀ c : Fin m → ℂ,
        (quadForm (gaussianPrimeMatrix N β t) c).re ≤
          (quadForm (poleCrossMatrix (gaussianPoleV0 β t) (gaussianPoleV1 β t)) c).re +
            (quadForm (gaussianArchimedeanMatrix β t) c).re := by
  constructor
  · intro hPSD c
    have h0 := hPSD.2 c
    unfold concreteGaussianWeilMatrix at h0
    rw [quadForm_sub, quadForm_add, Complex.sub_re, Complex.add_re] at h0
    linarith
  · intro hineq
    refine ⟨concreteGaussianWeilMatrix_isHermitian N β t, fun c => ?_⟩
    unfold concreteGaussianWeilMatrix
    rw [quadForm_sub, quadForm_add, Complex.sub_re, Complex.add_re]
    linarith [hineq c]

/-- ACI Spectral-Gap Coercivity directly on the 100% concrete parameter-free matrix `M_N(β, t)`:
    any uniform gap `gap ≥ 0` implies both `M_N(β, t) - gap * I ⪰ 0` and `M_N(β, t) ⪰ 0`. -/
theorem concreteGaussianWeilMatrix_spectral_gap_isPSD {m : ℕ} (N : ℕ) (β : ℝ) (t : Fin m → ℝ)
    {gap : ℝ} (hgap_nonneg : 0 ≤ gap)
    (hgap : ∀ c : Fin m → ℂ,
      (quadForm (gaussianPrimeMatrix N β t) c).re +
          gap * (∑ i : Fin m, ((c i).re ^ 2 + (c i).im ^ 2)) ≤
        (quadForm (poleCrossMatrix (gaussianPoleV0 β t) (gaussianPoleV1 β t)) c).re +
          (quadForm (gaussianArchimedeanMatrix β t) c).re) :
    IsPSD (concreteGaussianWeilMatrix N β t - ((gap : ℝ) : ℂ) • (1 : Matrix (Fin m) (Fin m) ℂ)) ∧
    IsPSD (concreteGaussianWeilMatrix N β t) := by
  have hM_herm := concreteGaussianWeilMatrix_isHermitian N β t
  have hI_herm : (((gap : ℝ) : ℂ) • (1 : Matrix (Fin m) (Fin m) ℂ)).IsHermitian := by
    ext i j
    simp only [Matrix.conjTranspose_apply, Matrix.smul_apply, smul_eq_mul, Matrix.one_apply,
      star_mul, Complex.star_def, Complex.conj_ofReal]
    by_cases hij : i = j
    · subst hij
      simp
    · have hji : j ≠ i := Ne.symm hij
      simp [hij, hji]
  have hDiff_herm :
      (concreteGaussianWeilMatrix N β t -
        ((gap : ℝ) : ℂ) • (1 : Matrix (Fin m) (Fin m) ℂ)).IsHermitian := by
    ext i j
    have h1 := congr_fun (congr_fun hM_herm i) j
    have h2 := congr_fun (congr_fun hI_herm i) j
    simp only [Matrix.conjTranspose_apply] at h1 h2
    simp only [Matrix.conjTranspose_apply, Matrix.sub_apply, star_sub, h1, h2]
  constructor
  · refine ⟨hDiff_herm, fun c => ?_⟩
    rw [quadForm_sub, quadForm_smul, Complex.sub_re]
    have hmul_re :
        (((gap : ℝ) : ℂ) * quadForm (1 : Matrix (Fin m) (Fin m) ℂ) c).re =
          gap * (quadForm (1 : Matrix (Fin m) (Fin m) ℂ) c).re := by
      rw [Complex.mul_re, Complex.ofReal_re, Complex.ofReal_im, zero_mul, sub_zero]
    rw [hmul_re, quadForm_one_re]
    unfold concreteGaussianWeilMatrix
    rw [quadForm_sub, quadForm_add, Complex.sub_re, Complex.add_re]
    linarith [hgap c]
  · rw [concreteGaussianWeilMatrix_isPSD_iff N β t]
    intro c
    have hnorm_nonneg : 0 ≤ ∑ i : Fin m, ((c i).re ^ 2 + (c i).im ^ 2) :=
      Finset.sum_nonneg fun i _ => by positivity
    have hprod_nonneg : 0 ≤ gap * (∑ i : Fin m, ((c i).re ^ 2 + (c i).im ^ 2)) :=
      mul_nonneg hgap_nonneg hnorm_nonneg
    linarith [hgap c]

/-!
=========================================================================================
PART 5C: UNTRUNCATED INFINITE PRIME OPERATOR `P_∞(β, t)` & EXACT WEIL OPERATOR `M_∞(β, t)`
Pushes the prime cutoff `N → ∞` unconditionally for every `β > 0`:
  * Absolute convergence `∑' n, ‖gaussianPrimeTerm β t i j n‖ < ∞` via `O(1 / n²)` dominance.
  * Entrywise convergence `P_N(β, t) → P_∞(β, t)` and `M_N(β, t) → M_∞(β, t)`.
  * Unconditional Hermiticity, real-valuedness (`Im = 0`), and real-symmetry of both
    `P_∞(β, t)` and `M_∞(β, t)`.
  * Limit-stability of positive semidefiniteness: `∀ᶠ N, IsPSD (M_N) → IsPSD (M_∞)`.
=========================================================================================
-/

/-- The `n`-th von Mangoldt summand of the shifted-Gaussian prime matrix. -/
noncomputable def gaussianPrimeTerm {m : ℕ} (β : ℝ) (t : Fin m → ℝ)
    (i j : Fin m) (n : ℕ) : ℂ :=
  (primeWeight n : ℂ) *
    (gaussianCorr β t i j (Real.log (n : ℝ)) + gaussianCorr β t i j (-Real.log (n : ℝ)))

private lemma gaussianPrimeTerm_zero {m : ℕ} (β : ℝ) (t : Fin m → ℝ) (i j : Fin m) :
    gaussianPrimeTerm β t i j 0 = 0 := by
  unfold gaussianPrimeTerm
  rw [primeWeight_zero, Complex.ofReal_zero, zero_mul]

private lemma gaussianPrimeTerm_im_zero {m : ℕ} (β : ℝ) (t : Fin m → ℝ) (i j : Fin m) (n : ℕ) :
    (gaussianPrimeTerm β t i j n).im = 0 := by
  unfold gaussianPrimeTerm gaussianCorr
  rw [← Complex.ofReal_add, ← Complex.ofReal_mul, Complex.ofReal_im]

private lemma sum_range_succ_eq_sum_Icc {α : Type*} [AddCommMonoid α] (N : ℕ) (f : ℕ → α) :
    (∑ k ∈ Finset.range N, f (k + 1)) = ∑ n ∈ Finset.Icc 1 N, f n := by
  induction N with
  | zero => simp
  | succ n ih =>
    have hIcc : Finset.Icc 1 (n + 1) = insert (n + 1) (Finset.Icc 1 n) := by
      ext x
      simp only [Finset.mem_Icc, Finset.mem_insert]
      omega
    have hnotmem : n + 1 ∉ Finset.Icc 1 n := by
      simp only [Finset.mem_Icc]
      omega
    rw [Finset.sum_range_succ, ih, hIcc, Finset.sum_insert hnotmem, add_comm]

private lemma gaussianPrimeMatrix_eq_sum_range {m : ℕ} (N : ℕ) (β : ℝ) (t : Fin m → ℝ)
    (i j : Fin m) :
    gaussianPrimeMatrix N β t i j = ∑ n ∈ Finset.range (N + 1), gaussianPrimeTerm β t i j n := by
  unfold gaussianPrimeMatrix primeMatrix
  simp only [Matrix.of_apply]
  rw [Finset.sum_range_succ', gaussianPrimeTerm_zero, add_zero, sum_range_succ_eq_sum_Icc]
  rfl

private lemma exp_neg_quad_mul_exp_three_le {a d u : ℝ} (ha : 0 < a) :
    Real.exp (-a * (u - d) ^ 2) * Real.exp (3 * u) ≤ Real.exp (3 * |d| + 9 / (4 * a)) := by
  rw [← Real.exp_add]
  apply Real.exp_le_exp.mpr
  have hsq : 0 ≤ a * (u - d - 3 / (2 * a)) ^ 2 := mul_nonneg (le_of_lt ha) (sq_nonneg _)
  have habs : d ≤ |d| := le_abs_self d
  have h4a : (4 * a) ≠ 0 := by linarith
  have h2a : (2 * a) ≠ 0 := by linarith
  have hid :
      (3 * |d| + 9 / (4 * a)) - (-a * (u - d) ^ 2 + 3 * u) =
        a * (u - d - 3 / (2 * a)) ^ 2 + 3 * (|d| - d) := by
    field_simp [h4a, h2a]
    ring
  linarith

private lemma exp_neg_quad_neg_mul_exp_three_le {a d u : ℝ} (ha : 0 < a) :
    Real.exp (-a * (-u - d) ^ 2) * Real.exp (3 * u) ≤ Real.exp (3 * |d| + 9 / (4 * a)) := by
  have h := exp_neg_quad_mul_exp_three_le (a := a) (d := -d) (u := u) ha
  have hsq : (-u - d) ^ 2 = (u - -d) ^ 2 := by ring
  rw [abs_neg] at h
  rwa [hsq]

/-- Unconditional absolute summability of the shifted-Gaussian von Mangoldt series
    `∑' n, ‖gaussianPrimeTerm β t i j n‖ < ∞` for every `β > 0`. -/
theorem gaussianPrimeTerm_norm_summable {m : ℕ} {β : ℝ} (hβ : 0 < β)
    (t : Fin m → ℝ) (i j : Fin m) :
    Summable (fun n : ℕ => ‖gaussianPrimeTerm β t i j n‖) := by
  have ha : 0 < β / 2 := by linarith
  let C : ℝ := Real.sqrt (Real.pi / (2 * β))
  let M0 : ℝ := Real.exp (3 * |t i - t j| + 9 / (4 * (β / 2)))
  have hC : 0 ≤ C := Real.sqrt_nonneg _
  have hM0 : 0 ≤ M0 := le_of_lt (Real.exp_pos _)
  have h_inv_sq : Summable (fun n : ℕ => (1 : ℝ) / (n : ℝ) ^ 2) :=
    Real.summable_one_div_nat_pow.mpr (by norm_num : 1 < 2)
  have h_dom : Summable (fun n : ℕ => (2 * C * M0) * ((1 : ℝ) / (n : ℝ) ^ 2)) :=
    h_inv_sq.mul_left (2 * C * M0)
  refine Summable.of_nonneg_of_le (fun _ => norm_nonneg _) (fun n => ?_) h_dom
  by_cases hn0 : n = 0
  · subst hn0
    rw [gaussianPrimeTerm_zero, norm_zero]
    positivity
  · have hn_pos : (0 : ℝ) < (n : ℝ) := Nat.cast_pos.mpr (Nat.pos_of_ne_zero hn0)
    have hn_ge1 : (1 : ℝ) ≤ (n : ℝ) := by exact_mod_cast Nat.one_le_iff_ne_zero.mpr hn0
    have hsqrt_ge1 : (1 : ℝ) ≤ Real.sqrt (n : ℝ) := by
      rw [← Real.sqrt_one]
      exact Real.sqrt_le_sqrt hn_ge1
    have hlog_le_n : Real.log (n : ℝ) ≤ (n : ℝ) := by
      linarith [Real.log_le_sub_one_of_pos hn_pos]
    have hpw_le : primeWeight n ≤ (n : ℝ) := by
      unfold primeWeight
      have hlam : ArithmeticFunction.vonMangoldt n ≤ (n : ℝ) :=
        ArithmeticFunction.vonMangoldt_le_log.trans hlog_le_n
      exact (div_le_self ArithmeticFunction.vonMangoldt_nonneg hsqrt_ge1).trans hlam
    have hexp3 : Real.exp (3 * Real.log (n : ℝ)) = (n : ℝ) ^ 3 := by
      rw [show 3 * Real.log (n : ℝ) = ((3 : ℕ) : ℝ) * Real.log (n : ℝ) by norm_num,
        ← Real.log_pow, Real.exp_log (pow_pos hn_pos 3)]
    have hpos_bound :
        Real.exp (-(β / 2) * (Real.log (n : ℝ) - (t i - t j)) ^ 2) ≤ M0 / (n : ℝ) ^ 3 := by
      rw [le_div_iff₀ (pow_pos hn_pos 3), ← hexp3]
      have h := exp_neg_quad_mul_exp_three_le (a := β / 2) (d := t i - t j) (u := Real.log (n : ℝ)) ha
      have hneg : -(β / 2) * (Real.log (n : ℝ) - (t i - t j)) ^ 2 =
          -(β / 2) * (Real.log (n : ℝ) - (t i - t j)) ^ 2 := rfl
      exact h
    have hneg_bound :
        Real.exp (-(β / 2) * (-Real.log (n : ℝ) - (t i - t j)) ^ 2) ≤ M0 / (n : ℝ) ^ 3 := by
      rw [le_div_iff₀ (pow_pos hn_pos 3), ← hexp3]
      exact exp_neg_quad_neg_mul_exp_three_le (a := β / 2) (d := t i - t j) (u := Real.log (n : ℝ)) ha
    have hnorm_eq :
        ‖gaussianPrimeTerm β t i j n‖ =
          primeWeight n *
            (C * Real.exp (-(β / 2) * (Real.log (n : ℝ) - (t i - t j)) ^ 2) +
             C * Real.exp (-(β / 2) * (-Real.log (n : ℝ) - (t i - t j)) ^ 2)) := by
      unfold gaussianPrimeTerm gaussianCorr
      rw [← Complex.ofReal_add, ← Complex.ofReal_mul, Complex.norm_real, Real.norm_eq_abs,
        abs_of_nonneg]
      exact mul_nonneg (primeWeight_nonneg n)
        (add_nonneg (mul_nonneg hC (le_of_lt (Real.exp_pos _)))
          (mul_nonneg hC (le_of_lt (Real.exp_pos _))))
    rw [hnorm_eq]
    have hsum_le :
        C * Real.exp (-(β / 2) * (Real.log (n : ℝ) - (t i - t j)) ^ 2) +
        C * Real.exp (-(β / 2) * (-Real.log (n : ℝ) - (t i - t j)) ^ 2) ≤
          2 * C * (M0 / (n : ℝ) ^ 3) := by
      have h1 := mul_le_mul_of_nonneg_left hpos_bound hC
      have h2 := mul_le_mul_of_nonneg_left hneg_bound hC
      linarith
    have hmul :
        primeWeight n *
          (C * Real.exp (-(β / 2) * (Real.log (n : ℝ) - (t i - t j)) ^ 2) +
           C * Real.exp (-(β / 2) * (-Real.log (n : ℝ) - (t i - t j)) ^ 2)) ≤
          (n : ℝ) * (2 * C * (M0 / (n : ℝ) ^ 3)) :=
      mul_le_mul hpw_le hsum_le
        (add_nonneg (mul_nonneg hC (le_of_lt (Real.exp_pos _)))
          (mul_nonneg hC (le_of_lt (Real.exp_pos _))))
        (le_of_lt hn_pos)
    have hid : (n : ℝ) * (2 * C * (M0 / (n : ℝ) ^ 3)) = (2 * C * M0) * ((1 : ℝ) / (n : ℝ) ^ 2) := by
      field_simp [ne_of_gt hn_pos]
    linarith

/-- Unconditional summability of the complex shifted-Gaussian von Mangoldt series for every `β > 0`. -/
theorem gaussianPrimeTerm_summable {m : ℕ} {β : ℝ} (hβ : 0 < β)
    (t : Fin m → ℝ) (i j : Fin m) :
    Summable (gaussianPrimeTerm β t i j) :=
  (gaussianPrimeTerm_norm_summable hβ t i j).of_norm

/-- The exact untruncated infinite prime scattering matrix `P_∞(β, t)`. -/
noncomputable def gaussianPrimeMatrixInf {m : ℕ} (β : ℝ) (t : Fin m → ℝ) :
    Matrix (Fin m) (Fin m) ℂ :=
  Matrix.of fun i j => ∑' n : ℕ, gaussianPrimeTerm β t i j n

/-- Unconditional entrywise convergence `P_N(β, t) → P_∞(β, t)` as `N → ∞`. -/
theorem gaussianPrimeMatrix_tendsto_inf {m : ℕ} {β : ℝ} (hβ : 0 < β)
    (t : Fin m → ℝ) (i j : Fin m) :
    Tendsto (fun N : ℕ => gaussianPrimeMatrix N β t i j)
      atTop (𝓝 (gaussianPrimeMatrixInf β t i j)) := by
  have hsum : HasSum (gaussianPrimeTerm β t i j) (gaussianPrimeMatrixInf β t i j) := by
    unfold gaussianPrimeMatrixInf
    simp only [Matrix.of_apply]
    exact (gaussianPrimeTerm_summable hβ t i j).hasSum
  have htend := hsum.tendsto_sum_nat
  have hshift : Tendsto (fun N : ℕ => ∑ n ∈ Finset.range (N + 1), gaussianPrimeTerm β t i j n)
      atTop (𝓝 (gaussianPrimeMatrixInf β t i j)) :=
    htend.comp (tendsto_add_atTop_nat 1)
  refine hshift.congr fun N => ?_
  exact (gaussianPrimeMatrix_eq_sum_range N β t i j).symm

/-- Unconditional Hermiticity of the exact untruncated prime matrix `P_∞(β, t)`. -/
theorem gaussianPrimeMatrixInf_isHermitian {m : ℕ} {β : ℝ} (hβ : 0 < β) (t : Fin m → ℝ) :
    (gaussianPrimeMatrixInf β t).IsHermitian := by
  ext i j
  simp only [Matrix.conjTranspose_apply]
  have h1 :
      Tendsto (fun N : ℕ => star (gaussianPrimeMatrix N β t j i))
        atTop (𝓝 (star (gaussianPrimeMatrixInf β t j i))) :=
    (Complex.continuous_conj.tendsto _).comp (gaussianPrimeMatrix_tendsto_inf hβ t j i)
  have h2 :
      Tendsto (fun N : ℕ => gaussianPrimeMatrix N β t i j)
        atTop (𝓝 (gaussianPrimeMatrixInf β t i j)) :=
    gaussianPrimeMatrix_tendsto_inf hβ t i j
  have h_eq : (fun N : ℕ => star (gaussianPrimeMatrix N β t j i)) =
      (fun N : ℕ => gaussianPrimeMatrix N β t i j) := by
    ext N
    have hh := congr_fun (congr_fun (gaussianPrimeMatrix_isHermitian N β t) i) j
    simpa [Matrix.conjTranspose_apply] using hh
  rw [h_eq] at h1
  exact tendsto_nhds_unique h1 h2

/-- Every entry of `P_∞(β, t)` is purely real (`Im = 0`). -/
theorem gaussianPrimeMatrixInf_im_zero {m : ℕ} {β : ℝ} (hβ : 0 < β)
    (t : Fin m → ℝ) (i j : Fin m) :
    (gaussianPrimeMatrixInf β t i j).im = 0 := by
  have h1 :
      Tendsto (fun N : ℕ => (gaussianPrimeMatrix N β t i j).im)
        atTop (𝓝 (gaussianPrimeMatrixInf β t i j).im) :=
    (Complex.continuous_im.tendsto _).comp (gaussianPrimeMatrix_tendsto_inf hβ t i j)
  have hzero : ∀ N : ℕ, (gaussianPrimeMatrix N β t i j).im = 0 := by
    intro N
    rw [gaussianPrimeMatrix_eq_sum_range, im_finset_sum]
    exact Finset.sum_eq_zero fun n _ => gaussianPrimeTerm_im_zero β t i j n
  have h2 : Tendsto (fun N : ℕ => (gaussianPrimeMatrix N β t i j).im) atTop (𝓝 (0 : ℝ)) := by
    simp only [hzero]
    exact tendsto_const_nhds
  exact tendsto_nhds_unique h1 h2

/-- Unconditional real-symmetry of the exact untruncated prime matrix: `P_∞(β, t)_{ij} = P_∞(β, t)_{ji}`. -/
theorem gaussianPrimeMatrixInf_symm {m : ℕ} {β : ℝ} (hβ : 0 < β)
    (t : Fin m → ℝ) (i j : Fin m) :
    gaussianPrimeMatrixInf β t i j = gaussianPrimeMatrixInf β t j i := by
  have hh := congr_fun (congr_fun (gaussianPrimeMatrixInf_isHermitian hβ t) i) j
  simp only [Matrix.conjTranspose_apply] at hh
  have him : (gaussianPrimeMatrixInf β t j i).im = 0 := gaussianPrimeMatrixInf_im_zero hβ t j i
  have hstar : star (gaussianPrimeMatrixInf β t j i) = gaussianPrimeMatrixInf β t j i := by
    rw [Complex.star_def]
    exact Complex.ext (by simp) (by simp [him])
  rw [← hh, hstar]

/-- The exact, untruncated, zero-free-parameter Gaussian Weil-Marchenko operator `M_∞(β, t)`:
    `M_∞(β, t) = poleCrossMatrix v₀ v₁ + W_∞(β, t) - P_∞(β, t)`. -/
noncomputable def concreteGaussianWeilMatrixInf {m : ℕ} (β : ℝ) (t : Fin m → ℝ) :
    Matrix (Fin m) (Fin m) ℂ :=
  poleCrossMatrix (gaussianPoleV0 β t) (gaussianPoleV1 β t) +
    gaussianArchimedeanMatrix β t -
    gaussianPrimeMatrixInf β t

/-- Unconditional entrywise convergence `M_N(β, t) → M_∞(β, t)` as `N → ∞`. -/
theorem concreteGaussianWeilMatrix_tendsto_inf {m : ℕ} {β : ℝ} (hβ : 0 < β)
    (t : Fin m → ℝ) (i j : Fin m) :
    Tendsto (fun N : ℕ => concreteGaussianWeilMatrix N β t i j)
      atTop (𝓝 (concreteGaussianWeilMatrixInf β t i j)) := by
  unfold concreteGaussianWeilMatrix concreteGaussianWeilMatrixInf
  simp only [Matrix.sub_apply, Matrix.add_apply]
  exact tendsto_const_nhds.sub (gaussianPrimeMatrix_tendsto_inf hβ t i j)

/-- Unconditional Hermiticity of the exact untruncated operator `M_∞(β, t)`. -/
theorem concreteGaussianWeilMatrixInf_isHermitian {m : ℕ} {β : ℝ} (hβ : 0 < β) (t : Fin m → ℝ) :
    (concreteGaussianWeilMatrixInf β t).IsHermitian := by
  ext i j
  have hP := congr_fun (congr_fun (poleCrossMatrix_isHermitian (gaussianPoleV0 β t) (gaussianPoleV1 β t)) i) j
  have hW := congr_fun (congr_fun (gaussianArchimedeanMatrix_isHermitian β t) i) j
  have hPr := congr_fun (congr_fun (gaussianPrimeMatrixInf_isHermitian hβ t) i) j
  simp only [Matrix.conjTranspose_apply] at hP hW hPr
  simp only [Matrix.conjTranspose_apply, concreteGaussianWeilMatrixInf, Matrix.sub_apply,
    Matrix.add_apply, star_sub, star_add, hP, hW, hPr]

/-- Every entry of the exact untruncated operator `M_∞(β, t)` is purely real (`Im = 0`). -/
theorem concreteGaussianWeilMatrixInf_im_zero {m : ℕ} {β : ℝ} (hβ : 0 < β)
    (t : Fin m → ℝ) (i j : Fin m) :
    (concreteGaussianWeilMatrixInf β t i j).im = 0 := by
  unfold concreteGaussianWeilMatrixInf
  simp only [Matrix.sub_apply, Matrix.add_apply, Complex.sub_im, Complex.add_im]
  have hP_im : (poleCrossMatrix (gaussianPoleV0 β t) (gaussianPoleV1 β t) i j).im = 0 := by
    unfold poleCrossMatrix gaussianPoleV0 gaussianPoleV1
    simp only [Matrix.of_apply, Complex.star_def, Complex.conj_ofReal,
      ← Complex.ofReal_mul, ← Complex.ofReal_add, Complex.ofReal_im]
  have hW_im : (gaussianArchimedeanMatrix β t i j).im = 0 :=
    gaussianArchimedeanMatrix_im_zero β t i j
  have hPr_im : (gaussianPrimeMatrixInf β t i j).im = 0 :=
    gaussianPrimeMatrixInf_im_zero hβ t i j
  linarith

/-- Unconditional real-symmetry of the exact untruncated operator: `M_∞(β, t)_{ij} = M_∞(β, t)_{ji}`. -/
theorem concreteGaussianWeilMatrixInf_symm {m : ℕ} {β : ℝ} (hβ : 0 < β)
    (t : Fin m → ℝ) (i j : Fin m) :
    concreteGaussianWeilMatrixInf β t i j = concreteGaussianWeilMatrixInf β t j i := by
  have hh := congr_fun (congr_fun (concreteGaussianWeilMatrixInf_isHermitian hβ t) i) j
  simp only [Matrix.conjTranspose_apply] at hh
  have him : (concreteGaussianWeilMatrixInf β t j i).im = 0 :=
    concreteGaussianWeilMatrixInf_im_zero hβ t j i
  have hstar : star (concreteGaussianWeilMatrixInf β t j i) = concreteGaussianWeilMatrixInf β t j i := by
    rw [Complex.star_def]
    exact Complex.ext (by simp) (by simp [him])
  rw [← hh, hstar]

/-- Exact PSD equivalence on the untruncated operator `M_∞(β, t)`. -/
theorem concreteGaussianWeilMatrixInf_isPSD_iff {m : ℕ} {β : ℝ} (hβ : 0 < β) (t : Fin m → ℝ) :
    IsPSD (concreteGaussianWeilMatrixInf β t) ↔
      ∀ c : Fin m → ℂ,
        (quadForm (gaussianPrimeMatrixInf β t) c).re ≤
          (quadForm (poleCrossMatrix (gaussianPoleV0 β t) (gaussianPoleV1 β t)) c).re +
            (quadForm (gaussianArchimedeanMatrix β t) c).re := by
  constructor
  · intro hPSD c
    have h0 := hPSD.2 c
    unfold concreteGaussianWeilMatrixInf at h0
    rw [quadForm_sub, quadForm_add, Complex.sub_re, Complex.add_re] at h0
    linarith
  · intro hineq
    refine ⟨concreteGaussianWeilMatrixInf_isHermitian hβ t, fun c => ?_⟩
    unfold concreteGaussianWeilMatrixInf
    rw [quadForm_sub, quadForm_add, Complex.sub_re, Complex.add_re]
    linarith [hineq c]

private lemma tendsto_finset_sum_complex {ι : Type*} [DecidableEq ι] (s : Finset ι)
    {f : ι → ℕ → ℂ} {a : ι → ℂ}
    (hf : ∀ i ∈ s, Tendsto (f i) atTop (𝓝 (a i))) :
    Tendsto (fun N : ℕ => ∑ i ∈ s, f i N) atTop (𝓝 (∑ i ∈ s, a i)) := by
  induction s using Finset.induction_on with
  | empty =>
    simp only [Finset.sum_empty]
    exact tendsto_const_nhds
  | @insert x s hx ih =>
    simp only [Finset.sum_insert hx]
    exact (hf x (Finset.mem_insert_self x s)).add
      (ih fun i hi => hf i (Finset.mem_insert_of_mem hi))

/-- Limit-stability of positive semidefiniteness: if `M_N(β, t) ⪰ 0` for all sufficiently
    large prime cutoffs `N`, then the exact untruncated operator `M_∞(β, t)` is PSD. -/
theorem concreteGaussianWeilMatrixInf_isPSD_of_eventually_isPSD {m : ℕ} {β : ℝ} (hβ : 0 < β)
    (t : Fin m → ℝ)
    (h_ev : ∀ᶠ N in atTop, IsPSD (concreteGaussianWeilMatrix N β t)) :
    IsPSD (concreteGaussianWeilMatrixInf β t) := by
  refine ⟨concreteGaussianWeilMatrixInf_isHermitian hβ t, fun c => ?_⟩
  have h_quad_tend :
      Tendsto (fun N : ℕ => (quadForm (concreteGaussianWeilMatrix N β t) c).re)
        atTop (𝓝 (quadForm (concreteGaussianWeilMatrixInf β t) c).re) := by
    apply (Complex.continuous_re.tendsto _).comp
    unfold quadForm
    refine tendsto_finset_sum_complex Finset.univ fun i _ => ?_
    refine tendsto_finset_sum_complex Finset.univ fun j _ => ?_
    exact (tendsto_const_nhds.mul (concreteGaussianWeilMatrix_tendsto_inf hβ t i j)).mul
      tendsto_const_nhds
  exact ge_of_tendsto h_quad_tend (h_ev.mono fun N hN => hN.2 c)

end RiemannMarchenkoAudit

/-!
=========================================================================================
PART 6: COMPLETE AXIOM AUDIT LEDGER (75 THEOREMS)
Every single theorem depends strictly on Lean's core axioms
`[propext, Classical.choice, Quot.sound]`, with ZERO custom axioms and ZERO `sorryAx`.
=========================================================================================
-/

-- PART 1: Mathlib `riemannZeta` & Full Critical-Strip Localization
#print axioms RiemannMarchenkoAudit.riemannHypothesis_iff_nontrivialZeros
#print axioms RiemannMarchenkoAudit.nontrivialZero_ne_zero
#print axioms RiemannMarchenkoAudit.nontrivialZero_re_lt_one
#print axioms RiemannMarchenkoAudit.nontrivialZero_re_pos
#print axioms RiemannMarchenkoAudit.nontrivialZero_in_criticalStrip
#print axioms RiemannMarchenkoAudit.criticalStrip_zero_reflection
#print axioms RiemannMarchenkoAudit.criticalStrip_RH_iff_no_right_half_zeros
#print axioms RiemannMarchenkoAudit.riemannHypothesis_iff_no_right_half_zeros

-- PART 2: Modal Rigidity, Positive Lower Density & Restored `e^v` Jacobian
#print axioms RiemannMarchenkoAudit.zeroMode_integrableOn_finite_interval
#print axioms RiemannMarchenkoAudit.not_integrableOn_of_pos_lower_bound_on_infinite_set
#print axioms RiemannMarchenkoAudit.volume_eq_top_of_pos_lower_density
#print axioms RiemannMarchenkoAudit.not_integrableOn_exp_Ioi_of_nonneg
#print axioms RiemannMarchenkoAudit.single_mode_pair_bounded_iff_critical
#print axioms RiemannMarchenkoAudit.jacobian_change_of_variables_integrand
#print axioms RiemannMarchenkoAudit.not_integrableOn_korobov_with_jacobian

-- PART 3: Concrete Chebyshev Prime Signal Built on `vonMangoldt`
#print axioms RiemannMarchenkoAudit.chebyshevPsi_nonneg
#print axioms RiemannMarchenkoAudit.chebyshevPsi_mono
#print axioms RiemannMarchenkoAudit.chebyshevPsi_le_mul_log
#print axioms RiemannMarchenkoAudit.primeSignal_norm_le
#print axioms RiemannMarchenkoAudit.primeSignal_aestronglyMeasurable
#print axioms RiemannMarchenkoAudit.primeSignal_laplace_integrable_of_gt_half

-- PART 4: The ε₀-Ladder & Single-Hypothesis Mellin-Laplace Closure
#print axioms RiemannMarchenkoAudit.laplaceAdmissibleAt_mono
#print axioms RiemannMarchenkoAudit.primeSignal_laplaceAdmissibleAt_half
#print axioms RiemannMarchenkoAudit.laplaceAdmissible_of_bounded
#print axioms RiemannMarchenkoAudit.primeLaplace_differentiableOn_at
#print axioms RiemannMarchenkoAudit.primeLaplace_differentiableOn
#print axioms RiemannMarchenkoAudit.primeLaplace_eq_on_re_gt_one
#print axioms RiemannMarchenkoAudit.abscissa_implies_zero_free
#print axioms RiemannMarchenkoAudit.abscissa_implies_critical_strip_bound
#print axioms RiemannMarchenkoAudit.primeSignal_laplaceAdmissible_implies_RH
#print axioms RiemannMarchenkoAudit.abscissa_inf_zero_implies_RH

-- PART 5: Prime-Side Dirichlet / Marchenko Quadratic Form `M_N` on `vonMangoldt`
#print axioms RiemannMarchenkoAudit.primeWeight_zero
#print axioms RiemannMarchenkoAudit.primeWeight_one
#print axioms RiemannMarchenkoAudit.primeWeight_nonneg
#print axioms RiemannMarchenkoAudit.quadForm_eq_dotProduct_mulVec
#print axioms RiemannMarchenkoAudit.quadForm_conj_eq_of_isHermitian
#print axioms RiemannMarchenkoAudit.quadForm_im_zero_of_isHermitian
#print axioms RiemannMarchenkoAudit.primeMatrix_isHermitian
#print axioms RiemannMarchenkoAudit.primeMatrix_quadForm_eq
#print axioms RiemannMarchenkoAudit.poleGramMatrix_isHermitian
#print axioms RiemannMarchenkoAudit.poleGramMatrix_quadForm_eq
#print axioms RiemannMarchenkoAudit.poleGramMatrix_isPSD
#print axioms RiemannMarchenkoAudit.weilMarchenkoMatrix_isHermitian
#print axioms RiemannMarchenkoAudit.weilMarchenkoMatrix_isPSD_iff
#print axioms RiemannMarchenkoAudit.weilMarchenkoMatrix_spectral_gap_isPSD
#print axioms RiemannMarchenkoAudit.gaussianCorr_isAutocorrSym
#print axioms RiemannMarchenkoAudit.gaussianPrimeMatrix_isHermitian
#print axioms RiemannMarchenkoAudit.gaussianWeilMarchenkoMatrix_isHermitian
#print axioms RiemannMarchenkoAudit.gaussianPrimeMatrix_diag_im_zero
#print axioms RiemannMarchenkoAudit.gaussianPrimeMatrix_diag_nonneg
#print axioms RiemannMarchenkoAudit.gaussianPrimeMatrix_diag_mono

-- PART 5B: Exact Pole Cross-Pairing, Concrete Archimedean Block `W_∞(β, t)` & Parameter-Free `M_N(β, t)`
#print axioms RiemannMarchenkoAudit.poleCrossMatrix_isHermitian
#print axioms RiemannMarchenkoAudit.poleCrossMatrix_eq_poleGramMatrix_of_eq
#print axioms RiemannMarchenkoAudit.poleCrossMatrix_quadForm_eq
#print axioms RiemannMarchenkoAudit.archimedeanMatrix_isHermitian
#print axioms RiemannMarchenkoAudit.gaussianArchimedeanIntegrand_integrableOn
#print axioms RiemannMarchenkoAudit.gaussianArchimedeanMatrix_isHermitian
#print axioms RiemannMarchenkoAudit.gaussianArchimedeanMatrix_im_zero
#print axioms RiemannMarchenkoAudit.gaussianArchimedeanMatrix_symm
#print axioms RiemannMarchenkoAudit.concreteGaussianWeilMatrix_isHermitian
#print axioms RiemannMarchenkoAudit.concreteGaussianWeilMatrix_im_zero
#print axioms RiemannMarchenkoAudit.concreteGaussianWeilMatrix_isPSD_iff
#print axioms RiemannMarchenkoAudit.concreteGaussianWeilMatrix_spectral_gap_isPSD

-- PART 5C: Untruncated Infinite Prime Operator `P_∞(β, t)` & Exact Weil Operator `M_∞(β, t)`
#print axioms RiemannMarchenkoAudit.gaussianPrimeTerm_norm_summable
#print axioms RiemannMarchenkoAudit.gaussianPrimeTerm_summable
#print axioms RiemannMarchenkoAudit.gaussianPrimeMatrix_tendsto_inf
#print axioms RiemannMarchenkoAudit.gaussianPrimeMatrixInf_isHermitian
#print axioms RiemannMarchenkoAudit.gaussianPrimeMatrixInf_im_zero
#print axioms RiemannMarchenkoAudit.gaussianPrimeMatrixInf_symm
#print axioms RiemannMarchenkoAudit.concreteGaussianWeilMatrix_tendsto_inf
#print axioms RiemannMarchenkoAudit.concreteGaussianWeilMatrixInf_isHermitian
#print axioms RiemannMarchenkoAudit.concreteGaussianWeilMatrixInf_im_zero
#print axioms RiemannMarchenkoAudit.concreteGaussianWeilMatrixInf_symm
#print axioms RiemannMarchenkoAudit.concreteGaussianWeilMatrixInf_isPSD_iff
#print axioms RiemannMarchenkoAudit.concreteGaussianWeilMatrixInf_isPSD_of_eventually_isPSD
