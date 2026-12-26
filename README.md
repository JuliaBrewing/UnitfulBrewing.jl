# UnitfulBrewing

[![Docs](https://img.shields.io/badge/docs-dev-blue.svg)](https://JuliaBrewing.github.io/UnitfulBrewing.jl/dev/) [![CI](https://github.com/JuliaBrewing/UnitfulBrewing.jl/actions/workflows/ci.yml/badge.svg)](https://github.com/JuliaBrewing/UnitfulBrewing.jl/actions/workflows/ci.yml)  [![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](https://opensource.org/licenses/MIT) ![GitHub repo size](https://img.shields.io/github/repo-size/JuliaBrewing/UnitfulBrewing.jl) 

A supplemental units package for [Unitful.jl](https://github.com/JuliaPhysics/Unitful.jl), with units used in the beer brewing process.

This package is still **under development** and not yet registered.

See the [documentation](https://JuliaBrewing.github.io/UnitfulBrewing.jl/dev/) for the full list of units and equivalences, with examples.

## Defined dimensions and units

We add the following dimensions and units in this package:

- Dimensions:
  - 𝐂𝐋 for Color
  - 𝐃𝐏 for Diastatic Power
  - 𝐁𝐓 for Bitterness
  - 𝐒𝐂 for Sugar Contents
  - 𝐂𝐁 for Carbonation (dissolved CO₂)
  - 𝐍𝐆 for Nitrogenation (dissolved N₂)
  - 𝐃𝐆 for Dissolved Gas (any gas)

- Units:
  - Sugar contents:
    - `°P` standing for degrees Plato, as the reference unit for dimension 𝐒𝐂
    - `Brix`, which currently is equal to `°P`
    - `Balling`, which currently is equal to `°P`
  - Specific gravity:
    - `sg`, standing for specific gravity, a nondimensional quantity.
    - `gu`, standing for gravity unit, an affine unit related to `sg` by `gu = 1000 (sg - 1)`, i.e. a specific gravity of 1.040 equals 40 gravity units.
    - `gp` is *gravity point*, which equals `gu`.
  - Bitterness:
    - `IBU`, for *International Bitterness Unit*, as the reference unit for dimension 𝐁𝐓
  - Color units:
    - `SRM` is the *Standard Reference Method*, which is taken as the reference unit for beer color dimension 𝐂𝐋.
    - `EBC`, for *European Brewery Convention*, which is related to `SRM` by `EBC = 1.97 SRM`.
    - `°L`, standing for *degree Lovibond*, an affine unit related to `SRM` by `SRM = 1.3546 °L - 0.76`.
  - Diastatic power:
    - `°Lintner`, standing for degrees Lintner, as the reference unit for diastatic power dimension 𝐃𝐏.
    - `°WK`, standing for Windisch–Kolbach units, an affine unit which is related to degrees Lintner by `°WK = 3.5 °Lintner - 16`.
  - Concentration units:
    - Concentration units such as `percent`, `permille`, `pertenthousand`, `ppm` (*parts per million*), `ppb` (*parts per billion*) and `ppt` (*parts per trillion*) are already defined in [Unitful.jl](https://github.com/JuliaPhysics/Unitful.jl) (since v1.19), and are used here as they are.
  - Dissolved gases (volumes of gas, at 0 °C and 1 atm, dissolved per volume of beer):
    - `volsCO2` (or `volsCO₂`), standing for *volumes of CO₂*, as the reference unit for dimension 𝐂𝐁. This is what the BeerJSON unit `"vols"` measures.
    - `volsN2` (or `volsN₂`), standing for *volumes of N₂*, as in nitro beers, as the reference unit for dimension 𝐍𝐆.
    - `vols`, standing for *volumes of gas* of any kind, as the reference unit for dimension 𝐃𝐆.
    - Each gas has a dimension of its own, so that volumes of different gases cannot be added or converted into each other by accident; the equivalence `GasVolume` converts them to and from `vols`.
  - pH:
    - `pH⁺` is a logarithmic unit standing for the *power of hydrogen*.
    - `pwrH` serves as an alias for `pH⁺`
    - The classic symbol `pH` is already taken in [Unitful.jl](https://github.com/JuliaPhysics/Unitful.jl), with `Unitful.pH` representing picoHenry, where Henry (H) is the SI unit of electrical inductance, with dimension 𝐋² 𝐌 𝐈⁻² 𝐓⁻²
  - Time units (just aliases relating the notation used in the [BeerJSON format standard](https://github.com/beerjson/beerjson) (under development) to those defined in [Unitful.jl](https://github.com/JuliaPhysics/Unitful.jl)):
    - `sec` equals `Unitful.s`
    - `min` equals `Unitful.minute`
    - `day` equals `Unitful.d`
    - `week` equals `Unitful.wk`
  - US volumes
    - `gal` for a *US gallon*
    - `qt` for a *US quart*
    - `pt` for a *US pint*
    - `floz` for *US fluid ounce*
    - `bbl` for a *US beer barrel* (31 US gallons; not the 42-gallon oil barrel)
  - Imperial volumes
    - `ifloz` for *imperial fluid ounce*
    - `gi` for a *gill* (5 imperial fluid ounces)
    - `ipt` for an *imperial pint*
    - `iqt` for an *imperial quart*
    - `igal` for an *imperial gallon*
    - `ibbl` for an *imperial beer barrel* (36 imperial gallons)
  - Culinary volumes
    - `cup` for a *cup*
    - `floz` for *US fluid ounce*
    - `tbsp` for a *tablespoon*
    - `tsp` for a *teaspoon*

## References

The sources of the unit definitions and of the relations used in the equivalences (NIST
Handbook 44, 27 CFR § 25.11, the UK Weights and Measures Act 1985, the ASBC and EBC color
methods, and others) are listed in the
[References](https://JuliaBrewing.github.io/UnitfulBrewing.jl/dev/references/) page of the
documentation, and next to each definition in the source code.

## Equivalences

Although degrees Plato and specific gravity measure different things, they are both used for estimating the amount of fermentables in the wort. In fact, it is common to treat them interchangeably, according to suitable nonlinear relations between them. In order to account for that, we use here the package [UnitfulEquivalences.jl](https://github.com/sostock/UnitfulEquivalences.jl). We implement two equivalences, one according to a rational equation and another according to a quadratic equation.

The bitterness in beer, in turn, is usually expressed in the `IBU` scale, which stands for *International Bitterness Units*. This is usually associated with `mg/l` of iso-alpha acids. With this in mind, we also implement an equivalence relation between these quantities, with `1 IBU` being equivalent to `1 mg/l` (of iso-alpha acids).

Similarly, as it is commonly done in the brewing community (and in other fields considering small quantities of solutes dissolved in water), `ppm` and `mg/l` are also treated interchangeably.

### Sugar contents and gravity equivalence

Using the [UnitfulEquivalences.jl](https://github.com/sostock/UnitfulEquivalences.jl) package, we define two *equivalence types*, `SugarGravity` and `SugarGravityQuad`, to relate degrees Plato to specific gravity and gravity units.

The equivalence `SugarGravity` relates a quantity `plato` in degrees Plato to a quantity `sg` in specific gravity according to

$$
\text{Plato} = 259\left(1 - \frac{1}{\text{sg}}\right)
$$

The equivalence `SugarGravityQuad` relates such quantities according to the quadratic equation

$$
\text{Plato} = 668.72\,\text{sg} - 463.37 - 205.35\,\text{sg}^2
$$

With these equivalence types, the conversions between the above quantities are done as in the folowing examples:

```julia
julia> using Unitful
julia> using UnitfulBrewing

julia> uconvert(u"°P", 1.040u"sg", SugarGravity())
9.961538461538483 °P

julia> uconvert(u"sg", 10u"°P", SugarGravity())
1.0401606425702812 sg

julia> uconvert(u"gu", 10u"°P", SugarGravityQuad())
40.032121145872225 gu
```

The relative difference between these two equivalences, in the range of interest, say from 0°P up to 30°P, is of less than 0.4%.

### Density and concentration equivalence

For the equivalence between density and concentration, we define the *equivalence type* `DensityConcentration`, so that, for example

```julia
julia> uconvert(u"mg/l", 10u"ppm", DensityConcentration())
10 mg L⁻¹

julia> uconvert(u"ppm", 1u"g/l", DensityConcentration())
1000.0 ppm
```

### Dissolved gases and density equivalences

Carbonation is usually given in volumes of CO₂ per volume of beer, but sometimes as the mass of dissolved CO₂ per volume, in g/l. For the equivalence between these, we define the *equivalence type* `CarbonationDensity`, based on the density of CO₂ at 0 °C and 1 atm, so that 1 volsCO2 is equivalent to 1.977 g/l. Similarly, for the N₂ in nitro beers, `NitrogenationDensity` is based on the density of N₂ at 0 °C and 1 atm, so that 1 volsN2 is equivalent to 1.2506 g/l. For example

```julia
julia> uconvert(u"g/l", 2.5u"volsCO2", CarbonationDensity())
4.9425 g L⁻¹

julia> uconvert(u"volsCO2", 5u"g/l", CarbonationDensity())
2.529084471421345 volsCO₂

julia> uconvert(u"mg/l", 0.02u"volsN2", NitrogenationDensity())
25.012 mg L⁻¹
```

The equivalence `GasVolume` relates the volumes of each gas to the volumes of dissolved gas of any kind, `vols`, for instance to get the total volume of gas in a nitro beer:

```julia
julia> uconvert(u"vols", 1.2u"volsCO2", GasVolume()) + uconvert(u"vols", 0.02u"volsN2", GasVolume())
1.22 vols
```

### Bitterness and density equivalence

The IBU is defined by an absorbance measurement, with a factor chosen so that it approximately equals the concentration of iso-alpha acids in mg/l. For the equivalence between these, we define the *equivalence type* `BitternessDensity`, so that 1 IBU is equivalent to 1 mg/l of iso-alpha acids. For example

```julia
julia> uconvert(u"mg/l", 35u"IBU", BitternessDensity())
35 mg L⁻¹

julia> uconvert(u"IBU", 0.02u"g/l", BitternessDensity())
20.0 IBU
```

This is an approximation: other compounds also absorb at the wavelength used, so the IBU tends to overestimate the iso-alpha acids, for instance in aged or heavily dry-hopped beers.

## Things to do

- [x] Proper documentation.

- [x] Implement carbonation units (`volsCO2`, volumes of CO₂ per volume of beer) and their equivalence with density (g/l).

- [x] Volumes of other gases, such as N₂, for nitro beers (`volsN2`), and of dissolved gas in total (`vols`).

- [x] Equivalence between `mg/l` and `IBU`.

- [ ] Maybe more quantities and units, see for instance the Appendix in [Brewing Science and practice, by D. E. Briggs, C. A. Boulton, P. A. Brookes and R. Stevens, Woodhead Publishing Limited and CRC Press LLC 2004](https://www.amazon.com/Brewing-Practice-Publishing-Technology-Nutrition/dp/1855734907).

- [x] Github actions with tests.

- [x] Wait for [UnitfulEquivalences.jl](https://github.com/sostock/UnitfulEquivalences.jl) to be registered.

## License

This package is licensed under the [MIT license](https://opensource.org/licenses/MIT). See the file [LICENSE](LICENSE) in the root directory of the project.
