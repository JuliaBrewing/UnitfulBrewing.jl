# API reference

```@docs
UnitfulBrewing
```

## Equivalences

```@docs
SugarGravityEquivalence
SugarGravity
SugarGravityQuad
DensityConcentration
CarbonationDensity
NitrogenationDensity
GasVolume
BitternessDensity
```

## Internals

These functions are not exported. They implement the quadratic relation used by [`SugarGravityQuad`](@ref).

```@docs
UnitfulBrewing.gu_to_plato
UnitfulBrewing.plato_to_gu
```
