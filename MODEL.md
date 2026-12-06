# Model

This file is the ledger of the Lean model in `TwoLedgers/Model.lean`.
Every coefficient below is a **design value from the browser game**
`game/index.html` (the prototype “Two Ledgers: Congo 1885–1908”).
None of them is a historical measurement. The rubber price in particular is
the game’s placeholder. It has not been checked against Casement’s 1904
report or the 1905 Commission of Inquiry.

Line numbers refer to `game/index.html`.

## What is formalized

A force-free agent faces Brussels once a year from 1885 through 1908.
Each year the concession either meets a profit target or misses it.
Three misses in a row, or company standing at or below zero, recalls the
agent. The two theorems are:

- at price index **1.0** (the placeholder), every force-free policy on the
  game’s own sweep grid is recalled on or before the 1908 turn;
- at price index **1.5** (the next higher price on that sweep), the policy
  quota 0.40, pay 0.67, levy 0, medical 0, openness 0 is still in post
  after the 1908 turn.

Price and the target scale are constant for a run. In the game they lock
after the first year (`index.html`, the note under the price slider, line 74).

## Units

| Quantity | Lean unit | Game unit |
| --- | --- | --- |
| slider, trust, vine, river, strength, compliance | thousandths (`K = 1000` means 1) | unit interval |
| money (`rev`, `cost`, `target`) | thousandths of a kF (`1000` means 1 kF) | kF |
| Brussels demand | thousandths of a tonne | tonnes |
| population | persons | persons |
| price index | thousandths (`1000` means 1.0, `1500` means 1.5) | the price slider |

Division is truncating `Nat` division, the same grouping as a direct
integer transcription of the formulas below. There are no rationals and no
floating-point operations in the proof.

## Time, target, and recall

From `newState` and `step`:

- `START = 1885`, `END = 1908` (line 130). The run is the 24 turns
  1885, 1886, …, 1908. Fuel in `isRecalled` counts those turns.
- Opening demand is 90 t (line 167): `90 * K` thousandths of a tonne.
- At the end of each year, `st.demand *= 1.12` (line 257). The model uses
  `demand * 112 / 100`.
- `profitTarget` (lines 178–179) is `tscale * demand * bargain * 10 * 0.4`.
  With the defaults `tscale = 1` (line 77) and `bargain = 1` (no use of
  “Argue quota”, lines 616–621), this is `4 * demand`. In thousandths of a
  kF that is `4 * demand`, because demand is already in thousandths of a
  tonne: 90 t gives the target 360 kF.
- A year is met when revenue covers operating cost, the fixed overhead, and
  the target. That is the game’s `yr.profit >= yr.target` (line 246), with
  `yr.profit = yr.rev - yr.cost - yr.chiefShare` (line 243). Chiefs’ share
  is 0 when there is no collaborator (line 203).
- Company standing starts at 60 and missed targets at 0 (line 168).
  A hit sets misses to 0 and adds 4, capped at 100. A miss adds 1 to misses
  and subtracts 10 (lines 253–254).
- Recall when `misses >= 3` or `standing <= 0` (line 254). In `Nat`, a
  standing that would go negative becomes 0, which is still a recall.
  `survivesTo1908` is the negation: the recall rule does not fire on any
  turn from 1885 through 1908. That is the `held` flag of `simulate`
  (lines 325–329) for this rule.

The 12% path with truncating division stays within a few tenths of a kF of
`90 * 1.12^n * 4`. Year 0 target is 360 kF; the 1908 target is 4878.708 kF
against the real value `360 * 1.12^23 ≈ 4878.8`.

## Policies

Force is fixed at 0. The other sliders range over the grid in `sweep`
(line 332), not over every 0.05 step of the on-screen sliders (line 363):

| Slider | Game array | Thousandths |
| --- | --- | --- |
| quota | `0.1, 0.25, 0.4, 0.55, 0.7, 0.9` | 100, 250, 400, 550, 700, 900 |
| pay | `0, 0.33, 0.67, 1` | 0, 330, 670, 1000 |
| levy | `0, 0.5, 1` | 0, 500, 1000 |
| medical | `0, 0.5, 1` | 0, 500, 1000 |
| openness | `0, 1` | 0, 1000 |
| force | held at `0` | — |

That is 432 policies. `0.33` and `0.67` are the sweep’s two-decimal
literals, read as 330 and 670 thousandths.

The witnessed survivor, used in `clean_path_exists_at_higher_price`, is
quota 400, pay 670, levy 0, medical 0, openness 0.

Prices on the sweep (line 333) are `0.5, 0.75, 1, 1.5, 2, 3`. The
placeholder is the slider’s default `value="1"` (line 73). **1.5** is the
smallest of those prices at which a force-free policy survives, both in the
seeded JavaScript sweep (`seed = 1885`, `simulate`, line 325) and in this
integer model. Minimality is not a Lean theorem. The Lean proof shows
failure of all 432 policies at 1.0, and survival of the witness at 1.5.

## Polities

From `newPolities` (lines 152–163). A polity is skipped outside
`from`–`to` (`active`, line 177).

| id | pop | trust | vine | river | str | years |
| --- | --- | --- | --- | --- | --- | --- |
| lower | 150000 | 0.45 | 0.70 | 1.0 | 0.3 | 1885–1908 |
| bangala | 250000 | 0.40 | 1.00 | 1.0 | 0.5 | 1885–1908 |
| kuba | 200000 | 0.35 | 1.00 | 0.6 | 0.5 | 1885–1908 |
| arab | 200000 | 0.40 | 1.00 | 0.9 | 0.7 | 1885–1894 |
| zande | 300000 | 0.30 | 1.00 | 0.5 | 0.7 | 1895–1908 |

`rivalPull` (lines 143–150) is `clamp(0.8 * sum of rival weights)`. The sums
are exact in thousandths:

| polity | years | pull |
| --- | --- | --- |
| lower | 1885–1889 | 720 (`(0.55+0.25+0.10)*0.8`) |
| lower | 1890–1891 | 800 (`(0.55+0.25+0.20)*0.8`) |
| lower | 1892–1908 | 520 (`(0.20+0.25+0.20)*0.8`) |
| bangala | 1885–1891 | 720 |
| bangala | 1892 | 496 (`(0.12+0.30+0.20)*0.8`) |
| bangala | 1893–1908 | 256 |
| kuba | 1885–1891 | 160 |
| kuba | 1892 | 400 |
| kuba | 1893–1908 | 280 |
| arab | all active years | 600 (`(0.70+0.05)*0.8`) |
| zande | 1895–1898 | 320 |
| zande | 1899–1908 | 240 |

The Arab–Congo war flag is the assignment in the code, not the sentence in
the comment. `arab.war = 3` runs **after** the 1892 production loop
(lines 232–236), and `arab.to` stays 1894. So 1892 still ships, and
compliance is 0 in **1893 and 1894**. War deaths use
`0.02 + 0.03 * str` (line 217) in those two years.

## One year, with `force = 0`

Transport and porterage (lines 187–188). The Matadi–Léopoldville railway
term starts in 1898:

```
transport = min(1, 0.55 + 0.45 * levy + (year ≥ 1898 ? 0.35 : 0))
portRisk  = (year ≥ 1898 ? 0.5 : 1)
```

Sustainable quota and over-harvest (lines 193–194), with `vine` already
at least 0.03 so the divisor is positive on every reachable state:

```
sus  = 0.35 * vine
over = min(2, max(0, quota / sus - 1))
```

Compliance (lines 195–198). The general game formula is

```
0.10 + 0.45*pay + 0.25*trust + 0.55*force*(1-0.5*trust)
  - 0.40*over*(1-0.7*force) - 0.30*rp*(1-pay)*(1-force) + bonus
```

At `force = 0` and `bonus = 0` (no negotiation, and `bonus` only decays,
line 228) this is

```
clamp(0.10 + 0.45*pay + 0.25*trust - 0.40*over - 0.30*rp*(1-pay), 0, 1)
```

and it is replaced by 0 when `war > 0`.

Yield, shipment, revenue, pay, and operating cost (lines 199–206):

```
yieldF  = 0.40 + 0.60 * vine
tonnes  = pop/1000 * comply * quota * transport * 3 * yieldF
rev     = tonnes * price * 10
payCost = rev * 0.60 * pay
op      = pop/1000 * (0.60 * levy + 2.50 * medical)
```

The `1.2 * force * …` sentry term in line 206 is 0. Fixed overhead is
100 kF once per year (lines 190 and 242), not once per polity.

In thousandths, with truncating division grouped as in `stepPol`:

```
milliT  = pop * comply * quota * transport * 3 * yieldF / K^4
rev     = milliT * price / 100
payCost = rev * 6 * pay / 10000
op      = pop * (6 * levy + 25 * medical) / 10000
```

Vine (line 208), clamped to `[0.03, 1]`:

```
vine + 0.06*(1-vine) - 0.25*max(0, comply*quota - 0.30*vine)
```

Famine (line 210), force term dropped:

```
clamp(0.30*max(0, quota-0.35)*comply + 0.40*levy - 0.25*pay, 0, 1)
```

Deaths and flight that feed next year’s population. Coercion
(`0.045*force*comply`, line 211) is 0.

```
porterage = 0.012 * levy * portRisk          -- line 212
famine    = 0.03 * famine                    -- line 213
sleeping  = 0.025 * ssBump(year) * river
            * (0.6 + 0.6*levy) * (1 - 0.7*medical)   -- line 214, force term dropped
war       = 0.02 + 0.03*str                  -- line 217, only while war > 0
flight    = 0.01 + 0.03*over + 0.02*famine   -- line 219, force term dropped
```

`ssBump` (lines 180–181) is `exp(-((year-1901)/3)²)` on 1895–1907 and 0
otherwise. The model uses the nearest thousandth:

| year | 1895 | 1896 | 1897 | 1898 | 1899 | 1900 | 1901 | 1902 | 1903 | 1904 | 1905 | 1906 | 1907 |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| thousandths | 18 | 62 | 169 | 368 | 641 | 895 | 1000 | 895 | 641 | 368 | 169 | 62 | 18 |

Population and trust (lines 224–225), force terms dropped. Half of flight
does not return. Baseline growth is 1% times `(1 - famine)`.

```
pop'   = pop + pop*0.01*(1-famine) - deaths - flight/2
trust' = clamp(trust + 0.05*pay + 0.04*medical + 0.02*openness
               - 0.05*levy - 0.05*over, 0, 1)
```

## Simplifications and departures

1. **Force is identically 0.** Terms multiplied by `force` in compliance,
   cost, famine, sleeping sickness, flight, trust, and coercion are omitted
   rather than computed as zero. The collaborator floor
   `force = max(force, 0.6)` (line 196) never applies.
2. **No negotiation.** `evaluate` / `applyDeal` (lines 297–322) are not in
   the model. There are no gifts, no collaboration, no armed clients, and
   `bonus` stays 0. The sweep itself does not negotiate (line 604).
3. **No quota bargaining.** `argue` (lines 616–621) is not available, so
   `bargain` stays 1 and standing is not charged the 8 or 18 point cost.
4. **Target scale is the default 1.** The sweep also varies `tscale`
   (line 333). These theorems fix the slider at its default (line 77).
5. **Smallpox is omitted.** It is the only randomness on a force-free run
   with no collaborators: `smallpoxYear = R() < 0.12 + 0.2*levy` and the
   second draw on line 215. The xorshift in `rng` (line 139) is not
   replayed. Collaborator-turn rolls (lines 238–241) are also omitted,
   because nobody is armed.
6. **Sleeping sickness uses a rounded table**, not `Math.exp` inside the
   kernel. See the table above.
7. **Exposure, pressure, and the event list are omitted** (`runThresholds`,
   lines 264–291). They do not enter profit or the recall rule. Annexation
   (`pressure >= 60`, or the year 1908 anyway) can end the JavaScript game
   without a recall; `simulate` then reports `held`. This certificate does
   not treat annexation as survival or as failure. Survival means the
   recall rule never fires through 1908.
8. **Grievance, internal standing, and dependence are omitted.** With
   force 0 and no collaborator they do not change compliance, revenue, or
   recall. Reports (line 221) are 0 at force 0, so openness changes the
   profit path only through trust (`+0.02 * openness`, line 225).
9. **The human ledger is not a theorem.** Deaths are computed only so that
   next year’s population is right. The certificate does not state a death
   toll. The game’s displayed ranges (`0.6×` to `1.6×`, line 355) are not
   used.
10. **Integer truncation.** Each division above is floored. A separate
    JavaScript transcription of these same floors, compared with the
    force-0 specialization of `step` with smallpox removed, agreed on the
    recalled/survived bit for all 432 policies at prices 1 and 1.5. On the
    witness, yearly profit differed by at most about 4 kF. The seeded game
    (smallpox on, seed 1885) has the same four survivors at price 1.5 and
    none at price 1. That comparison is not part of the Lean proof.
11. **The slider grid is the sweep’s grid**, not the continuous range and
    not every `step="0.05"` point (line 363). A policy between the grid
    points is outside the theorem.
12. **The successor regime is not run.** `SUCC` (line 294) takes over after
    recall in the game. The model stops at recall.
13. **Agent commission** `yr.bonus = yr.tonnes * 0.5` (line 245) is not part
    of the met/miss test in the game, and it is not in the model.
14. **Company standing uses `Nat`.** The game can store a negative standing;
    the model saturates at 0 and then recalls. The recall decision matches.
    The +4 cap at 100 matches line 253.

## What was checked outside Lean

On the force-free sweep, with target scale 1:

| price | integer model | seeded game (`seed` 1885) |
| --- | --- | --- |
| 0.5, 0.75, 1.0 | no survivor | no survivor |
| 1.5 | 4 survivors, including the witness | the same 4 |
| 2 and 3 | survivors exist | survivors exist |

The four policies that survive at 1.5 in both are quota 0.40, levy 0,
medical 0, pay either 0.67 or 1, openness either 0 or 1. The witness is
the first of those. High quota (0.9) with high levy strips the vines and
is recalled within a few years even at a high price. The best force-free
policy is not the maximum-pay, maximum-quota corner, so the proof checks
the whole grid rather than that corner.
