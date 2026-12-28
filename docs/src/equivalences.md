```@meta
DocTestSetup = :(using Unitful, UnitfulBrewing)
```

# Equivalences

Some quantities used in brewing measure different things but are commonly treated as interchangeable, according to well-established relations. Degrees Plato and specific gravity are the typical example: the first is a mass fraction of sugar and the second a ratio of densities, but both estimate the amount of fermentables in the wort.

Since these quantities have different dimensions, Unitful does not convert between them directly. Instead, UnitfulBrewing defines *equivalences*, using [UnitfulEquivalences.jl](https://github.com/sostock/UnitfulEquivalences.jl). An equivalence is passed as the last argument of `uconvert`:

```julia
uconvert(target_unit, quantity, equivalence)
```

## Sugar contents and gravity

Two equivalences relate degrees Plato (dimension `𝐒𝐂`) to specific gravity and gravity units.

[`SugarGravity`](@ref) uses the rational relation

```math
\text{Plato} = 259\left(1 - \frac{1}{\text{sg}}\right).
```

[`SugarGravityQuad`](@ref) uses the quadratic relation

```math
\text{Plato} = 668.72\,\text{sg} - 463.37 - 205.35\,\text{sg}^2,
```

which, in gravity units ``\text{gu} = 1000(\text{sg} - 1)``, reads

```math
\text{Plato} = 0.25802\,\text{gu} - 0.00020535\,\text{gu}^2.
```

Both are subtypes of [`SugarGravityEquivalence`](@ref), so a field or a method signature
typed with it accepts either of them, or a new sugar↔gravity equivalence defined in another
package as a subtype with its two `edconvert` methods.

Both work in either direction and with any of the units `°P`, `Brix`, `Balling`, `sg` and `gu`:

```jldoctest
julia> uconvert(u"°P", 1.040u"sg", SugarGravity())
9.961538461538483 °P

julia> uconvert(u"sg", 10u"°P", SugarGravity())
1.0401606425702812 sg

julia> uconvert(u"gu", 10u"°P", SugarGravityQuad())
40.032121145872225 gu

julia> uconvert(u"°P", 1.048u"sg", SugarGravityQuad())
11.911833600000001 °P
```

In the range of interest for brewing, from 0 °P to about 30 °P, the two equivalences differ by less than 0.4%.

## Density and concentration

For water-based solutions with small amounts of solutes, as in brewing water treatment, a concentration of 1 ppm (by mass) is treated as equivalent to 1 mg/l. [`DensityConcentration`](@ref) implements this, relating any dimensionless concentration (`ppm`, `ppb`, `percent`, …) to a mass per volume:

```jldoctest
julia> uconvert(u"mg/l", 10u"ppm", DensityConcentration())
10 mg L⁻¹

julia> uconvert(u"ppm", 1u"g/l", DensityConcentration())
1000.0 ppm
```

## Dissolved gases and density

Carbonation is usually given in volumes of CO₂ per volume of beer (`volsCO2`), but sometimes as the mass of dissolved CO₂ per volume, in g/l. [`CarbonationDensity`](@ref) relates these using the density of CO₂ at 0 °C and 1 atm, so that 1 volsCO2 is equivalent to 1.977 g/l:

```jldoctest
julia> uconvert(u"g/l", 2.5u"volsCO2", CarbonationDensity())
4.9425 g L⁻¹

julia> uconvert(u"volsCO2", 5u"g/l", CarbonationDensity())
2.529084471421345 volsCO₂
```

Nitro beers also contain dissolved N₂, usually a few tens of mg/l. [`NitrogenationDensity`](@ref) relates volumes of N₂ (`volsN2`) to their mass per volume, using the density of N₂ at 0 °C and 1 atm, so that 1 volsN2 is equivalent to 1.2506 g/l:

```jldoctest
julia> uconvert(u"mg/l", 0.02u"volsN2", NitrogenationDensity())
25.012 mg L⁻¹

julia> uconvert(u"volsN2", 25u"mg/l", NitrogenationDensity())
0.019990404605789224 volsN₂
```

Each of these equivalences applies only to its own gas, so, for instance, volumes of N₂ cannot be converted with the density of CO₂.

## Dissolved gas in total

Since each gas has a dimension of its own, volumes of different gases cannot be added directly. [`GasVolume`](@ref) converts the volumes of each gas to and from volumes of dissolved gas of any kind, `vols`, with 1 volsCO2 or 1 volsN2 equivalent to 1 vols. For example, for the total volume of gas in a nitro beer:

```jldoctest
julia> co2, n2 = 1.2u"volsCO2", 0.02u"volsN2";

julia> uconvert(u"vols", co2, GasVolume()) + uconvert(u"vols", n2, GasVolume())
1.22 vols
```

Converting from `vols` to the volumes of a specific gas states which gas it is:

```jldoctest
julia> uconvert(u"volsCO2", 2.5u"vols", GasVolume())
2.5 volsCO₂
```

## Bitterness and density

The IBU is defined by an absorbance measurement, with a factor chosen so that it approximately equals the concentration of iso-alpha acids in mg/l. [`BitternessDensity`](@ref) implements this, so that 1 IBU is equivalent to 1 mg/l of iso-alpha acids:

```jldoctest
julia> uconvert(u"mg/l", 35u"IBU", BitternessDensity())
35 mg L⁻¹

julia> uconvert(u"IBU", 0.02u"g/l", BitternessDensity())
20.0 IBU
```

This is an approximation: other compounds also absorb at the wavelength used, so the IBU tends to overestimate the iso-alpha acids, for instance in aged or heavily dry-hopped beers.

