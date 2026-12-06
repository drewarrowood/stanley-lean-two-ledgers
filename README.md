# Two Ledgers: the price is an input

Every force-free policy on the game’s sweep grid is recalled before 1908 at the placeholder rubber price 1.0, while at the higher grid price 1.5 a force-free policy survives to 1908.

The certificate checks the steps from the model and its numbers; it does not check that the model matches the game’s JavaScript exactly beyond what MODEL.md states, that the game matches history, or that the placeholder rubber price is true — the price has not been checked against Casement 1904 or the 1905 Commission.

Written for the Henry Morton Stanley working likeness in Drew Arrowood’s house of likenesses.

## What is proved

The Lean development in `TwoLedgers/` is an integer model of the yearly quota, revenue, and recall loop in the browser game `game/index.html`. Coefficients are design values from that game, not historical data. `MODEL.md` cites the line each one comes from and lists every simplification.

| | |
| --- | --- |
| Placeholder price | **1.0** (`#price` default `value="1"`), written `1000` thousandths |
| Higher price | **1.5**, the smallest price on the sweep `0.5, 0.75, 1, 1.5, 2, 3` at which a force-free policy survives in the game and in this model |
| Witness at 1.5 | quota 0.40, pay 0.67, levy 0, medical 0, openness 0, force 0 |
| Grid | the game’s `sweep` arrays: 6 quotas × 4 pay rates × 3 levies × 3 medical settings × 2 openness settings (432 policies), force fixed at 0 |
| Recall | three missed targets in a row, or company standing ≤ 0, on a turn from 1885 through 1908 |

`no_clean_path_at_placeholder` says every grid policy is recalled at price 1.0.
`clean_path_exists_at_higher_price` says the witness is still in post after 1908 at price 1.5.
Together they are a fact about an input number. The number is not certified.

The grid check and the witness are kernel evaluation (`rfl` on the model). The `∀` packages that check with `List.all_eq_true`. There is no `native_decide` and no `sorry`.

## Axioms

From `lake env lean` (`axioms.txt`). There is no `sorry` and no `native_decide`,
so `Lean.ofReduceBool` does not appear.

```
'TwoLedgers.no_clean_path_at_placeholder' depends on axioms: [propext, Quot.sound]
'TwoLedgers.clean_path_exists_at_higher_price' does not depend on any axioms
```

`propext` and `Quot.sound` come from `List.all_eq_true`, which turns the
kernel's `List.all … = true` into a `∀`. The evaluation itself
(`allRecalledAtPlaceholder_eq`, `witness_survives`) depends on no axioms.
`clean_path_exists_at_higher_price` is that witness plus list-membership
constructors.

## Build

[Lean](https://lean-lang.org/) **4.36.0** (the `lean-toolchain` file). With [elan](https://github.com/leanprover/elan):

```sh
lake build
```

The check of all 432 policies is a kernel computation and takes about half a minute. That is the certificate running, not a download.

GitHub Actions runs the same `lake build` (`.github/workflows/lean_action_ci.yml`).

A one-page summary is in `docs/index.html`. GitHub Pages can serve it from the `/docs` folder on `main`.
