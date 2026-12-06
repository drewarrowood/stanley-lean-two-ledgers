import TwoLedgers.Model

namespace TwoLedgers

/-!
`allRecalledAtPlaceholder_eq` and `witness_survives` are `rfl`: the kernel
evaluates the model. Neither uses `native_decide`.

`no_clean_path_at_placeholder` turns that Boolean into a `∀` with
`List.all_eq_true`. That lemma is where `propext` and `Quot.sound` enter.
The kernel computation itself depends on no axioms.
-/

theorem bool_not_eq_false_of_eq_true {b : Bool} (h : b = true) : (!b) = false :=
  Eq.subst (motive := fun x => (!x) = false) h.symm (show (!true) = false from rfl)

/-! ## (B) A force-free policy survives at price 1.5 -/

theorem witness_quota : 400 ∈ quotas :=
  List.Mem.tail 100 (List.Mem.tail 250 (List.Mem.head [550, 700, 900]))

theorem witness_pay : 670 ∈ pays :=
  List.Mem.tail 0 (List.Mem.tail 330 (List.Mem.head [1000]))

theorem witness_levy : 0 ∈ levies :=
  List.Mem.head [500, 1000]

theorem witness_medical : 0 ∈ medicals :=
  List.Mem.head [500, 1000]

theorem witness_open : 0 ∈ opens :=
  List.Mem.head [1000]

theorem witness_survives : survivesTo1908 witnessPolicy priceHigher = true :=
  rfl

/-- At price index 1.5 there is a force-free policy on the sweep grid that is
still in post after the 1908 turn. -/
theorem clean_path_exists_at_higher_price :
    ∃ q pay levy med opn,
      q ∈ quotas ∧ pay ∈ pays ∧ levy ∈ levies ∧ med ∈ medicals ∧ opn ∈ opens ∧
        survivesTo1908 ⟨q, pay, levy, med, opn⟩ priceHigher = true :=
  Exists.intro 400 <|
  Exists.intro 670 <|
  Exists.intro 0 <|
  Exists.intro 0 <|
  Exists.intro 0 <|
  And.intro witness_quota <|
  And.intro witness_pay <|
  And.intro witness_levy <|
  And.intro witness_medical <|
  And.intro witness_open witness_survives

/-! ## (A) No force-free sweep policy survives at the placeholder price -/

/-- Every force-free sweep policy is recalled at price index 1. -/
def allRecalledAtPlaceholder : Bool :=
  quotas.all fun q =>
    pays.all fun pay =>
      levies.all fun levy =>
        medicals.all fun med =>
          opens.all fun opn =>
            isRecalled ⟨q, pay, levy, med, opn⟩ pricePlaceholder

set_option maxHeartbeats 2000000000
set_option maxRecDepth 20000

theorem allRecalledAtPlaceholder_eq : allRecalledAtPlaceholder = true :=
  rfl

private theorem recalled_at_placeholder
    (q pay levy med opn : Nat)
    (hq : q ∈ quotas) (hpay : pay ∈ pays) (hlevy : levy ∈ levies)
    (hmed : med ∈ medicals) (hop : opn ∈ opens) :
    isRecalled ⟨q, pay, levy, med, opn⟩ pricePlaceholder = true :=
  List.all_eq_true.mp
    (List.all_eq_true.mp
      (List.all_eq_true.mp
        (List.all_eq_true.mp
          (List.all_eq_true.mp allRecalledAtPlaceholder_eq q hq)
          pay hpay)
        levy hlevy)
      med hmed)
    opn hop

/-- At the placeholder price 1.0, every force-free policy on the game's sweep
grid is recalled on or before the 1908 turn. -/
theorem no_clean_path_at_placeholder
    (q pay levy med opn : Nat)
    (hq : q ∈ quotas) (hpay : pay ∈ pays) (hlevy : levy ∈ levies)
    (hmed : med ∈ medicals) (hop : opn ∈ opens) :
    survivesTo1908 ⟨q, pay, levy, med, opn⟩ pricePlaceholder = false :=
  bool_not_eq_false_of_eq_true
    (recalled_at_placeholder q pay levy med opn hq hpay hlevy hmed hop)

end TwoLedgers
