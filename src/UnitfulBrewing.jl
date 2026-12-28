"""
    UnitfulBrewing

Module extending [Unitful.jl](https://github.com/JuliaPhysics/Unitful.jl) with
beer brewing units, and with equivalences, via
[UnitfulEquivalences.jl](https://github.com/sostock/UnitfulEquivalences.jl),
between quantities that are used interchangeably in brewing.

The units are available through Unitful's `u"..."` string macro once the
package is loaded, e.g. `u"°P"`, `u"SRM"` or `u"volsCO2"`.

The sources of the definitions and relations are given next to them, in the
docstrings, and in the page "References" of the documentation.
"""
module UnitfulBrewing

using Unitful

using UnitfulEquivalences: Equivalence, dimtype, @eqrelation
import UnitfulEquivalences: edconvert

export DensityConcentration, SugarGravityEquivalence, SugarGravity, SugarGravityQuad,
    CarbonationDensity,
    NitrogenationDensity, GasVolume, BitternessDensity

# New dimensions
@dimension 𝐂𝐋   "𝐂𝐋"     Color
@dimension 𝐃𝐏   "𝐃𝐏"     DiastaticPower
@dimension 𝐁𝐓   "𝐁𝐓"     Bitterness
@dimension 𝐒𝐂   "𝐒𝐂"     SugarContents
@dimension 𝐂𝐁   "𝐂𝐁"     Carbonation
@dimension 𝐍𝐆   "𝐍𝐆"     Nitrogenation
@dimension 𝐃𝐆   "𝐃𝐆"     DissolvedGas

# Time units: adding beerjson symbols as alias to Unitful symbols
const sec = Unitful.s
const min = Unitful.minute
const day = Unitful.d
const week = Unitful.wk

# US volumes
# Ref: NIST Handbook 44, Appendix C, "General Tables of Units of Measurement"
# (1 gal = 231 in³ = 4 qt, 1 qt = 2 pt, 1 pt = 16 fl oz); for the beer barrel,
# 27 CFR § 25.11 (TTB): "Barrel. When used as a unit of measure, the quantity equal
# to 31 U.S. gallons".
@unit gal       "gal"       Gallon      231*(Unitful.inch)^3    false
@unit qt        "qt"        Quart       gal//4                  false
@unit pt        "pt"        Pint        qt//2                   false
@unit floz      "floz"      FluidOunce  pt//16                  false
@unit bbl       "bbl"       Barrel      31gal                   false # US beer barrel (not the 42 gal oil barrel)

# Imperial volumes
# Ref: UK Weights and Measures Act 1985, Schedule 1 (1 gallon = 4.54609 dm³,
# 1 gallon = 8 pints = 160 fluid ounces, 1 gill = 1/4 pint). The beer barrel of
# 36 imperial gallons is the traditional British one.
@unit ifloz     "ifloz"     ImperialFluidOunce  28.4130625*(Unitful.mL)  false
@unit gi        "gi"        Gill                5ifloz                  false
@unit ipt       "ipt"       ImperialPint        20ifloz                 false
@unit iqt       "iqt"       ImperialQuart       2ipt                    false
@unit igal      "igal"      ImperialGallon      8ipt                    false
@unit ibbl      "ibbl"      ImperialBarrel      36igal                  false # imperial beer barrel

# Culinary volumes
# Ref: NIST Handbook 44, Appendix C (1 cup = 8 fl oz, 1 tablespoon = 1/2 fl oz,
# 1 teaspoon = 1/6 fl oz).
@unit cup       "cup"       Cup         pt//2                   false
@unit tbsp      "tbsp"      Tablespoon  cup//16                 false
@unit tsp       "tsp"       Teaspoon    tbsp//3                 false


# Sugar content
# Degrees Plato, Brix and Balling are mass percentages of sucrose (or extract) in
# solution, from the tables of Balling (1843), Brix (1854) and Plato (1900s),
# which differ slightly and are taken here as equal.
@refunit °P     "°P"        Plato               𝐒𝐂          false
@unit Brix      "Brix"      Brix                1°P         false
@unit Balling   "Balling"   Balling             1°P         false

# Specific gravity
# uconvert(Unitful.NoUnits, 1.010u"sg") == 1.01
# uconvert(u"permille", 1.040u"sg") == 1040.0 ‰
# uconvert(u"gu", 1.040u"sg") == 40.0 gu
# uconvert(u"sg", 40u"gu") == 1.04 sg
@unit       sg  "sg"        SpecificGravity     1.0         false
@affineunit gu  "gu"        1000.0 * Unitful.permille
const gp = gu # gravity points

# Diastatic Power
# Ref: °WK = 3.5 °Lintner - 16, the usual approximate interconversion of the ASBC
# (°Lintner) and EBC (°WK) values, e.g. G. Oliver (ed.), The Oxford Companion to
# Beer, Oxford University Press, 2011, entry "diastatic power"; Megazyme, data
# sheet E-MASTP, https://prod-docs.megazyme.com/documents/Data_Sheet/E-MASTP_DATA.pdf
@refunit        °Lintner    "°Lintner"  Lintner     𝐃𝐏                  false
@unit           °WK_aux     "°WK_aux"   WK_aux      (10//35)°Lintner    false
@affineunit     °WK         "°WK"       16°WK_aux
const Lintner = °Lintner
const WK = °WK

# Color units
# Refs: SRM (ASBC, adopted in 1950) and EBC are both from the absorbance at 430 nm,
# A430 of a 1 cm cell, as SRM = 12.7 A430 and EBC = 25 A430, hence EBC = (25/12.7)
# SRM ≈ 1.97 SRM (ASBC Methods of Analysis, Beer-10; EBC Analytica). The relation
# SRM = 1.3546 °L - 0.76 is an empirical fit to the EBC and Lovibond values published
# by maltsters, as quoted in the Wikipedia article "Standard Reference Method"; its
# original source was not found.
@refunit    SRM     "SRM"       SRM                 𝐂𝐋                  false      
@unit       EBC     "EBC"       EBC                 (100//197)SRM       false
@unit       L_aux   "L_aux"     L_aux               (13546//10000)SRM    false
@affineunit °L      "°L"        -(7600//13546)L_aux
const srm = SRM
const Lovi = °L
const Lovibond = °L
const ebc = EBC

# Dissolved gas units
# Volumes of gas (at 0 °C and 1 atm) dissolved per volume of beer. Each gas has a
# dimension of its own, so that volumes of different gases cannot be mixed up, and
# `vols` counts volumes of any gas; convert between them with GasVolume.
# The BeerJSON unit "vols" (BeerJSON schema, https://github.com/beerjson/beerjson)
# is for carbonation, i.e. volumes of CO₂, which is volsCO2 here.
@refunit    volsCO2 "volsCO₂"   VolumesOfCO2        𝐂𝐁                  false
@refunit    volsN2  "volsN₂"    VolumesOfN2         𝐍𝐆                  false
@refunit    vols    "vols"      VolumesOfGas        𝐃𝐆                  false
const volsCO₂ = volsCO2
const volsN₂ = volsN2

# International Bitterness Unit
# Ref: ASBC Methods of Analysis, Beer-23 (Beer Bitterness), and EBC Analytica 9.8
# (Bitterness of Beer): 1 IBU (or BU) = 50 × the absorbance at 275 nm of an
# iso-octane extract of acidified beer. The factor 50 makes it approximately equal
# to the concentration of iso-alpha acids in mg/L; see BitternessDensity.
@refunit    IBU     "IBU"       InternationalBitternessUnit 𝐁𝐓      false

# Concentration units
#=
Unitful (since v1.19) already defines percent, permille, pertenthousand,
pcm, ppm, ppb, ppt and ppq, so they are not redefined here.
=#

# pH logarithmic scale
@logscale pH⁺    "pH⁺"       powerofHydrogen      10      10      false
const pwrH = pH⁺ # either pH\^+<ESC> or, with dead keys, pH\^<SPACE>+<ESC>
#=
Using symbols pwrH and pH⁺ since there is a dimensional symbol pH already
defined in Unitful:
```julia-repl
julia> typeof(Unitful.pH)
Unitful.FreeUnits{(pH,),𝐋² 𝐌 𝐈⁻² 𝐓⁻²,nothing}
```
=#

## Define the conversion functions between Plato and gravity units
"""
    gu_to_plato(gu::Number)

Convert a value in gravity units to degrees Plato according to the quadratic
formula

    Plato = 0.25802 gu - 0.00020535 gu^2,

which is equivalent to the formula for specific gravity

    Plato = 668.72 sg - 463.37 - 205.35 sg^2,

with `gu = 1000 (sg - 1)`.

This is the relation used by [`SugarGravityQuad`](@ref).

# References

- "On the relationship between Plato and specific gravity", Brewer's Friend, 2012,
  <https://www.brewersfriend.com/2012/10/31/on-the-relationship-between-plato-and-specific-gravity>,
  which attributes this quadratic fit to Robbins (1975); the original publication was not
  found.
"""
gu_to_plato(gu::Number) = 0.25802gu - 0.00020535gu^2

"""
    plato_to_gu(p::Number)

Convert a value in degrees Plato to gravity units by inverting the quadratic
formula of [`gu_to_plato`](@ref), taking the root in the range of interest:

    gu = e - sqrt(e^2 - g p),

where

    e = 0.25802 / (2 × 0.00020535) = 628.2444606768931,
    g = 1 / 0.00020535 = 4869.734599464329.

For `p > e^2 / g ≈ 81.05`, far beyond any wort, the quadratic has no real
inverse, and `e` is returned just for definiteness, although the conversion is
meaningless there.

This is the relation used by [`SugarGravityQuad`](@ref).
"""
function plato_to_gu(p::Number)
    e = 628.2444606768931
    g = 4869.734599464329
    d = e^2 - g*p
    if d >= 0
        e - sqrt(d)
    else
        e
    end
end

# Define the equivalences

"""
    DensityConcentration()

Equivalence to convert between Density and Concentration for water-based
solutions, with relatively small quantities of solutes, as in water treatment,
so that 1 mg/L is equivalent to 1 ppm (parts per million).

This assumes a density of 1 kg/L for the solution: it is the usual convention in
water treatment and brewing water chemistry, accurate to about 0.2% for water at
room temperature.

# Examples

```jldoctest
julia> uconvert(u"mg/l", 10u"ppm", DensityConcentration())
10 mg L⁻¹
julia> uconvert(u"ppm", 1u"g/l", DensityConcentration())
1000.0 ppm
```
"""
struct DensityConcentration <: Equivalence end

@eqrelation DensityConcentration Unitful.Density / Unitful.DimensionlessQuantity = 1u"kg/l"

"""
    CarbonationDensity()

Equivalence to convert between carbonation, in volumes of CO₂ per volume of
beer (`volsCO2`), and the density of dissolved CO₂, using the density of CO₂ at
0 °C and 1 atm, so that 1 volsCO2 is equivalent to 1.977 g/L.

See also [`NitrogenationDensity`](@ref) and [`GasVolume`](@ref).

# References

- The density of gaseous CO₂ at 0 °C and 1 atm, 1.977 kg/m³, e.g. in the CRC
  Handbook of Chemistry and Physics; it follows from the molar mass 44.009 g/mol.

# Examples

```jldoctest
julia> uconvert(u"g/l", 2.5u"volsCO2", CarbonationDensity())
4.9425 g L⁻¹
julia> uconvert(u"volsCO2", 5u"g/l", CarbonationDensity())
2.529084471421345 volsCO₂
```
"""
struct CarbonationDensity <: Equivalence end

@eqrelation CarbonationDensity Unitful.Density / Carbonation = 1.977u"g/l" / volsCO2

"""
    NitrogenationDensity()

Equivalence to convert between nitrogenation, in volumes of N₂ per volume of
beer (`volsN2`), and the density of dissolved N₂, as in nitro beers, using the
density of N₂ at 0 °C and 1 atm, so that 1 volsN2 is equivalent to 1.2506 g/L.

See also [`CarbonationDensity`](@ref) and [`GasVolume`](@ref).

# References

- The density of gaseous N₂ at 0 °C and 1 atm, 1.2506 kg/m³, e.g. in the CRC
  Handbook of Chemistry and Physics.

# Examples

```jldoctest
julia> uconvert(u"mg/l", 0.02u"volsN2", NitrogenationDensity())
25.012 mg L⁻¹
julia> uconvert(u"volsN2", 25u"mg/l", NitrogenationDensity())
0.019990404605789224 volsN₂
```
"""
struct NitrogenationDensity <: Equivalence end

@eqrelation NitrogenationDensity Unitful.Density / Nitrogenation = 1.2506u"g/l" / volsN2

"""
    GasVolume()

Equivalence to convert between the volumes of a specific dissolved gas, such as
`volsCO2` or `volsN2`, and volumes of dissolved gas of any kind, `vols`, with
1 volsCO2 or 1 volsN2 equivalent to 1 vols.

Each gas has a dimension of its own, so that volumes of different gases cannot
be added or converted into each other by accident. Use this equivalence to
obtain the total volume of dissolved gas, e.g. in a nitro beer, or to state
which gas a quantity in `vols` refers to.

# Examples

```jldoctest
julia> co2, n2 = 1.2u"volsCO2", 0.02u"volsN2";

julia> uconvert(u"vols", co2, GasVolume()) + uconvert(u"vols", n2, GasVolume())
1.22 vols
julia> uconvert(u"volsCO2", 2.5u"vols", GasVolume())
2.5 volsCO₂
```
"""
struct GasVolume <: Equivalence end

@eqrelation GasVolume DissolvedGas / Carbonation = 1vols / volsCO2
@eqrelation GasVolume DissolvedGas / Nitrogenation = 1vols / volsN2

"""
    BitternessDensity()

Equivalence to convert between bitterness, in International Bitterness Units
(`IBU`), and the concentration of iso-alpha acids, so that 1 IBU is equivalent
to 1 mg/L of iso-alpha acids.

This is an approximation. The IBU is defined by an absorbance measurement, with
a factor chosen so that it approximately equals the concentration of iso-alpha
acids in mg/L. Other compounds also absorb at that wavelength, so the IBU tends
to overestimate the iso-alpha acids, for instance in aged or heavily dry-hopped
beers.

# References

- ASBC Methods of Analysis, Beer-23 (Beer Bitterness), and EBC Analytica 9.8
  (Bitterness of Beer): 1 IBU = 50 × the absorbance at 275 nm of an iso-octane
  extract of acidified beer.

# Examples

```jldoctest
julia> uconvert(u"mg/l", 35u"IBU", BitternessDensity())
35 mg L⁻¹
julia> uconvert(u"IBU", 0.02u"g/l", BitternessDensity())
20.0 IBU
```
"""
struct BitternessDensity <: Equivalence end

@eqrelation BitternessDensity Unitful.Density / Bitterness = 1u"mg/l" / IBU

"""
    SugarGravityEquivalence <: Equivalence

Supertype of the equivalences between Sugar Contents and Specific Gravity quantities,
[`SugarGravity`](@ref) and [`SugarGravityQuad`](@ref).

Use it to accept any of them, or a new one defined elsewhere, in a field or a method
signature. A new sugar↔gravity equivalence is a subtype with the two `edconvert`
methods, from gravity to sugar contents and back.

# Examples

```jldoctest
julia> SugarGravityQuad() isa SugarGravityEquivalence
true
julia> struct Models; gravity::SugarGravityEquivalence; end

julia> uconvert(u"°P", 1.040u"sg", Models(SugarGravity()).gravity)
9.961538461538483 °P
```
"""
abstract type SugarGravityEquivalence <: Equivalence end

"""
    SugarGravity()

Equivalence to convert between Sugar Contents and Specific Gravity quantities.

Convert between degrees Plato and specific gravity according to the equation

    Plato = 259 * (1 - 1/sg),

a simple approximation of the Plato tables, with the specific gravity at 60 °F.

# Examples

```jldoctest
julia> uconvert(u"°P", 1.040u"sg", SugarGravity())
9.961538461538483 °P
julia> uconvert(u"sg", 15u"°P", SugarGravity())
1.0614754098360655 sg
julia> uconvert(u"gu", 12u"°P", SugarGravity())
48.58299595141693 gu
julia> uconvert(u"°P", 40u"gu", SugarGravity())
9.961538461538483 °P
```

# References

- T. Foster, "Understanding Specific Gravity vs. Plato", *Brew Your Own*,
  <https://byo.com/?p=14253>, which gives it as one of the simpler of several proposed
  relations; its original source was not found.
"""
struct SugarGravity <: SugarGravityEquivalence end

edconvert(::dimtype(SugarContents), x::Unitful.DimensionlessQuantity,
    ::SugarGravity) = 259 * (1 - 1 / uconvert(sg, x).val) * °P

edconvert(::dimtype(Unitful.DimensionlessQuantity), x::SugarContents,
    ::SugarGravity) = 259 / (259 - uconvert(°P, x).val) * sg

"""
    SugarGravityQuad()

Equivalence to convert between Sugar Contents and Specific Gravity quantities.

Convert between degrees Plato and gravity units according to the quadratic
equation

    Plato = 0.25802gu - 0.00020535gu^2,

which is equivalent to the formula for specific gravity

    Plato = 668.72 * sg - 463.37 - 205.35 * sg^2,

with

    gu = 1000 ( sg - 1.000 ).

# Examples

```jldoctest
julia> uconvert(u"°P", 1.040u"sg", SugarGravityQuad())
9.992240000000002 °P
julia> uconvert(u"sg", 15u"°P", SugarGravityQuad())
1.0611068377146748 sg
julia> uconvert(u"gu", 12u"°P", SugarGravityQuad())
48.370088784473296 gu
julia> uconvert(u"°P", 40u"gu", SugarGravityQuad())
9.992240000000002 °P
```

# References

- "On the relationship between Plato and specific gravity", Brewer's Friend, 2012,
  <https://www.brewersfriend.com/2012/10/31/on-the-relationship-between-plato-and-specific-gravity>,
  which attributes this quadratic fit to Robbins (1975); the original publication was not
  found.
"""
struct SugarGravityQuad <: SugarGravityEquivalence end

edconvert(::dimtype(SugarContents), x::Unitful.DimensionlessQuantity,
    ::SugarGravityQuad) = gu_to_plato(uconvert(gu, x).val) * °P

edconvert(::dimtype(Unitful.DimensionlessQuantity), x::SugarContents,
    ::SugarGravityQuad) = plato_to_gu(uconvert(°P, x).val) * gu

# Register the above units and dimensions in Unitful
const localpromotion = copy(Unitful.promotion) # only needed with new dimensions
function __init__()
    Unitful.register(UnitfulBrewing) # needed for new Units
    merge!(Unitful.promotion, localpromotion) # only needed with new dimensions
end


end # module