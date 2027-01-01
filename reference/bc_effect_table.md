# Generate a publication-ready effect summary table

Formats the output of
[`bc_summarize_effects()`](https://haozeke.github.io/bayescomp/reference/bc_summarize_effects.md)
for inclusion in manuscripts. Percentage changes are formatted with `%`
signs and credible intervals are in brackets.

## Usage

``` r
bc_effect_table(model, ...)
```

## Arguments

- model:

  A `brmsfit` object.

- ...:

  Arguments passed to
  [`bc_summarize_effects()`](https://haozeke.github.io/bayescomp/reference/bc_summarize_effects.md).

## Value

A data frame with columns: Effect, Median, `95% CrI`.

## See also

Other effects:
[`bc_pairwise_contrasts()`](https://haozeke.github.io/bayescomp/reference/bc_pairwise_contrasts.md),
[`bc_summarize_effects()`](https://haozeke.github.io/bayescomp/reference/bc_summarize_effects.md)

## Examples

``` r
# \donttest{
model <- bc_fit(bc_simulate_benchmark(), response = "count", cores = 2)
#> cmdstanr not found, falling back to rstan backend.
#> ℹ Count data detected. Using negative binomial (log link).
#> ℹ Gaussian models produce misleading results for count data.
#> ℹ Variance = 50718.7, mean = 425.
#> Fitting negbinomial model with 4 chains x 4000 iterations...
#> Compiling Stan program...
#> Start sampling
#> n 1:                1.011 seconds (Total)
#> Chain 1: 
#> ✔ All convergence diagnostics passed (Rhat <= 1.01, ESS >= 400).
#> ℹ NB shape: 48 [21.3, 100.4] -- high overdispersion
bc_effect_table(model)
# }
```
