/-
Integer model of the revenue, quota, and recall loop in `game/index.html`.

Every coefficient is a design value from that game, not a historical measurement.
Units, the force = 0 specialization, and every departure from the JavaScript are
listed in `MODEL.md`. Arithmetic is `Nat` with truncating division.
-/

namespace TwoLedgers

/-- Rates are thousandths of the game's unit interval (`1000` = 1). Money is
thousandths of a thousand-franc (`1000` = 1 kF). Rubber demand is thousandths
of a tonne (`1000` = 1 t). Populations are persons. -/
abbrev K : Nat := 1000

/-- Placeholder rubber price index. `game/index.html` line 73, `value="1"`. -/
def pricePlaceholder : Nat := 1000

/-- Price index 1.5, in thousandths. Smallest entry of the sweep
`[0.5, 0.75, 1, 1.5, 2, 3]` (`sweep`, line 333) at which a force-free policy
survives. The Lean proof shows survival at this price; it does not prove
minimality. -/
def priceHigher : Nat := 1500

/-- Sweep quotas, thousandths. `sweep`, line 332: `[0.1, 0.25, 0.4, 0.55, 0.7, 0.9]`. -/
def quotas : List Nat := [100, 250, 400, 550, 700, 900]

/-- Sweep pay rates, thousandths. Line 332: `[0, 0.33, 0.67, 1]`. -/
def pays : List Nat := [0, 330, 670, 1000]

/-- Sweep porterage levies, thousandths. Line 332: `[0, 0.5, 1]`. -/
def levies : List Nat := [0, 500, 1000]

/-- Sweep medical spending, thousandths. Line 332: `[0, 0.5, 1]`. -/
def medicals : List Nat := [0, 500, 1000]

/-- Sweep openness, thousandths. Line 332: `[0, 1]`. -/
def opens : List Nat := [0, 1000]

/-- A force-free policy. Force is not a field: this model is the `force = 0`
specialization of `step` (see `MODEL.md`). -/
structure Policy where
  quota : Nat
  pay : Nat
  levy : Nat
  medical : Nat
  openness : Nat
deriving Repr, DecidableEq

/-- The sweep-grid policy that survives at price 1.5:
quota 0.40, pay 0.67, levy 0, medical 0, openness 0. -/
def witnessPolicy : Policy where
  quota := 400
  pay := 670
  levy := 0
  medical := 0
  openness := 0

inductive PolId where
  | lower
  | bangala
  | kuba
  | arab
  | zande
deriving Repr, DecidableEq

/-- One polity. `war` is remaining years of zero compliance, as in `step`. -/
structure Polity where
  id : PolId
  pop : Nat
  trust : Nat
  vine : Nat
  river : Nat
  str : Nat
  war : Nat
  yFrom : Nat
  yTo : Nat
deriving Repr, DecidableEq

structure World where
  lower : Polity
  bangala : Polity
  kuba : Polity
  arab : Polity
  zande : Polity
deriving Repr, DecidableEq

/-- Initial polities. `newPolities`, lines 152–163. Trust, vine, river, and
strength are the game's unit-interval literals converted to thousandths. -/
def initWorld : World where
  lower := { id := .lower, pop := 150000, trust := 450, vine := 700, river := 1000,
             str := 300, war := 0, yFrom := 1885, yTo := 1908 }
  bangala := { id := .bangala, pop := 250000, trust := 400, vine := 1000, river := 1000,
               str := 500, war := 0, yFrom := 1885, yTo := 1908 }
  kuba := { id := .kuba, pop := 200000, trust := 350, vine := 1000, river := 600,
            str := 500, war := 0, yFrom := 1885, yTo := 1908 }
  arab := { id := .arab, pop := 200000, trust := 400, vine := 1000, river := 900,
            str := 700, war := 0, yFrom := 1885, yTo := 1894 }
  zande := { id := .zande, pop := 300000, trust := 300, vine := 1000, river := 500,
             str := 700, war := 0, yFrom := 1895, yTo := 1908 }

/-- `rivalPull`, lines 143–150. The products below are exact in thousandths:
`(sum of rival weights) * 0.8`. -/
def rivalPull (id : PolId) (year : Nat) : Nat :=
  match id with
  | .lower =>
    bif Nat.blt year 1890 then 720 else bif Nat.blt year 1892 then 800 else 520
  | .bangala =>
    bif Nat.blt year 1892 then 720 else bif year == 1892 then 496 else 256
  | .kuba =>
    bif Nat.blt year 1892 then 160 else bif year == 1892 then 400 else 280
  | .arab => 600
  | .zande =>
    bif Nat.blt year 1899 then 320 else 240

/-- `ssBump`, lines 180–181, rounded to the nearest thousandth of `exp(-((y-1901)/3)²)`.
Zero outside 1895–1907, matching the game's early return. -/
def ssBump (year : Nat) : Nat :=
  bif year == 1895 then 18
  else bif year == 1896 then 62
  else bif year == 1897 then 169
  else bif year == 1898 then 368
  else bif year == 1899 then 641
  else bif year == 1900 then 895
  else bif year == 1901 then 1000
  else bif year == 1902 then 895
  else bif year == 1903 then 641
  else bif year == 1904 then 368
  else bif year == 1905 then 169
  else bif year == 1906 then 62
  else bif year == 1907 then 18
  else 0

structure Contrib where
  next : Polity
  rev : Nat
  cost : Nat
deriving Repr

/-- One active polity for one year, or a no-op if it is outside its years.
Revenue and operating cost are in thousandths of a kF. -/
def stepPol (year : Nat) (p : Polity) (pol : Policy) (transport portRisk price : Nat) : Contrib :=
  bif Nat.blt year p.yFrom || Nat.blt p.yTo year || p.pop == 0 then
    { next := p, rev := 0, cost := 0 }
  else
    -- `sus` / `over`: lines 193–194. `over` is capped at 2.
    let sus := 350 * p.vine / K
    let over : Nat :=
      bif sus == 0 || Nat.ble pol.quota sus then 0
      else min (2 * K) ((pol.quota - sus) * K / sus)
    -- Lines 195–198 with `force = 0`. A war year forces compliance to 0 (line 198).
    let atWar := Nat.ble 1 p.war
    let comply : Nat :=
      bif atWar then 0
      else
        let pos := 100 + (450 * pol.pay / K) + (250 * p.trust / K)
        let neg := (400 * over / K) + (((300 * rivalPull p.id year / K) * (K - pol.pay)) / K)
        min K (pos - neg)
    -- Lines 199–202 and 206, force term omitted.
    let yieldF := 400 + (600 * p.vine / K)
    let tonneNum := p.pop * comply * pol.quota * transport * 3 * yieldF
    let milliT := tonneNum / (K * K * K * K)
    let rev := milliT * price / 100
    let payCost := rev * 6 * pol.pay / 10000
    let op := p.pop * (6 * pol.levy + 25 * pol.medical) / 10000
    -- Vine, line 208. Floor is 0.03, the game's `clamp` lower bound.
    let growthV := 60 * (K - p.vine) / K
    let harvest := comply * pol.quota / K
    let sustain := 300 * p.vine / K
    let excess := harvest - sustain
    let lossV := 250 * excess / K
    let vine' := min K (max 30 (p.vine + growthV - lossV))
    -- Famine, line 210, force term omitted.
    let qOver := pol.quota - 350
    let fam1 := (300 * qOver / K) * comply / K
    let fam2 := 400 * pol.levy / K
    let fam3 := 250 * pol.pay / K
    let famine := min K (fam1 + fam2 - fam3)
    -- Deaths that change next year's population. Coercion is 0 at force 0 (line 211).
    -- Smallpox (lines 189 and 215) is omitted: it is the only random draw on this path.
    let po := ((p.pop * 12 * pol.levy / K) * portRisk / K) / K
    let fa := (p.pop * 30 * famine / K) / K
    let levyFactor := 600 + (600 * pol.levy / K)
    let medFactor := K - (700 * pol.medical / K)
    let bump := ssBump year
    let ss := ((((p.pop * 25 * bump / K) / K) * p.river / K) * levyFactor / K) * medFactor / K
    let warD :=
      bif atWar then
        p.pop * (20 + (30 * p.str / K)) / K
      else
        0
    let deaths := po + fa + ss + warD
    -- Flight, line 219, force term omitted. Half of flight leaves (line 224).
    let flightRate := 10 + (30 * over / K) + (20 * famine / K)
    let flight := p.pop * flightRate / K
    let removed := flight / 2
    let growth := (p.pop * 10 * (K - famine) / K) / K
    let pop' := p.pop + growth - (deaths + removed)
    -- Trust, line 225, force term omitted.
    let tpos := (50 * pol.pay / K) + (40 * pol.medical / K) + (20 * pol.openness / K)
    let tneg := (50 * pol.levy / K) + (50 * over / K)
    let trust' := min K (p.trust + tpos - tneg)
    let war' := bif atWar then p.war - 1 else p.war
    { next := { p with pop := pop', trust := trust', vine := vine', war := war' }
      rev := rev
      cost := payCost + op }

structure YearResult where
  world : World
  demand : Nat
  met : Bool
deriving Repr

/-- One calendar year of `step` for a force-free policy with no negotiation.
`demand` is the year's opening Brussels demand, in thousandths of a tonne. -/
def stepYear (year : Nat) (w : World) (pol : Policy) (demand price : Nat) : YearResult :=
  -- Transport and porterage risk, lines 187–188. The railway opens in 1898.
  let rail := bif Nat.ble 1898 year then 350 else 0
  let transport := min K (550 + (450 * pol.levy / K) + rail)
  let portRisk := bif Nat.ble 1898 year then 500 else K
  let c0 := stepPol year w.lower pol transport portRisk price
  let c1 := stepPol year w.bangala pol transport portRisk price
  let c2 := stepPol year w.kuba pol transport portRisk price
  let c3 := stepPol year w.arab pol transport portRisk price
  let c4 := stepPol year w.zande pol transport portRisk price
  -- Lines 232–236. `arab.war = 3` is assigned after the 1892 production loop,
  -- so 1892 still ships and 1893–1894 have compliance 0.
  let arab := c3.next
  let arab :=
    bif year == 1892 && Nat.ble 1 arab.pop then
      { arab with war := 3 }
    else
      arab
  let rev := c0.rev + c1.rev + c2.rev + c3.rev + c4.rev
  -- Fixed overhead 100 kF, lines 190 and 242, once per year.
  let cost := c0.cost + c1.cost + c2.cost + c3.cost + c4.cost + 100 * K
  -- `profitTarget` at `tscale = 1`, `bargain = 1`: `4 * demand` (lines 178–179).
  let target := 4 * demand
  { world := { lower := c0.next, bangala := c1.next, kuba := c2.next, arab := arab, zande := c4.next }
    demand := demand * 112 / 100
    met := Nat.ble (cost + target) rev }

/-- `true` when Brussels recalls the agent on some year from 1885 through 1908.
Recall rule, lines 253–254: three missed targets in a row, or company standing
at or below 0. Standing starts at 60 (line 168); a miss is −10, a hit is +4
capped at 100. -/
def isRecalled (pol : Policy) (price : Nat) : Bool :=
  go 24 1885 initWorld (90 * K) 60 0
where
  go (fuel year : Nat) (w : World) (demand standing misses : Nat) : Bool :=
    match fuel with
    | 0 => false
    | n + 1 =>
      let r := stepYear year w pol demand price
      let standing' := bif r.met then min 100 (standing + 4) else standing - 10
      let misses' := bif r.met then 0 else misses + 1
      bif Nat.ble 3 misses' || standing' == 0 then
        true
      else
        go n (year + 1) r.world r.demand standing' misses'

/-- Still in post after the 1908 turn. This is the game's `held` flag in
`simulate` (lines 325–329), restricted to the recall rule. -/
def survivesTo1908 (pol : Policy) (price : Nat) : Bool :=
  !isRecalled pol price

end TwoLedgers
