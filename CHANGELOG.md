# Changelog

## Unreleased

- New exported abstract type `SugarGravityEquivalence`, the supertype of the sugar↔gravity
  equivalences `SugarGravity` and `SugarGravityQuad`. A package can type a field or a method
  signature with it to accept either of them, or a new sugar↔gravity equivalence defined
  as a subtype of it. The conversions are unchanged.
