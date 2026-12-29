# Summarize treatment effects on the response scale

Extracts posterior draws for the method effect and transforms them to
the response scale (multiplicative factor and percentage change).

## Usage

``` r
bc_summarize_effects(model, width = 0.95, method_col = "method")
```

## Arguments

- model:

  A `brmsfit` object.

- width:

  Credible interval width (default 0.95).

- method_col:

  Method column name used to select population-level effects.

## Value

A tibble with columns: effect_type, median, lower, upper, formatted. For
log-link models: baseline expected value, multiplicative factors,
percentage changes. For logit-link: baseline probability, odds ratios.
For identity-link: baseline value, additive effects.

## See also

Other effects:
[`bc_effect_table()`](https://haozeke.github.io/bayescomp/reference/bc_effect_table.md),
[`bc_pairwise_contrasts()`](https://haozeke.github.io/bayescomp/reference/bc_pairwise_contrasts.md)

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
#> tion: 2600 / 4000 [ 65%]  (Sampling)
#> Chain 2: Iteration: 3400 / 4000 [ 85%]  (Sampling)
#> Chain 2: Iteration: 3800 / 4000 [ 95%]  (Sampling)
#> Chain 1: Iteration: 3000 / 4000 [ 75%]  (Sampling)
#> Chain 2: Iteration: 4000 / 4000 [100%]  (Sampling)
#> Chain 2: 
#> Chain 2:  Elapsed Time: 0.247 seconds (Warm-up)
#> Chain 2:                0.55 seconds (Sampling)
#> Chain 2:                0.797 seconds (Total)
#> Chain 2: 
#> Chain 1: Iteration: 3400 / 4000 [ 85%]  (Sampling)
#> Chain 1: Iteration: 3800 / 4000 [ 95%]  (Sampling)
#> Chain 1: Iteration: 4000 / 4000 [100%]  (Sampling)
#> Chain 1: 
#> Chain 1:  Elapsed Time: 0.358 seconds (Warm-up)
#> Chain 1:                0.71 seconds (Sampling)
#> Chain 1:                1.068 seconds (Total)
#> Chain 1: 
#> ✔ All convergence diagnostics passed (Rhat <= 1.01, ESS >= 400).
#> ℹ NB shape: 48 [21.3, 100.4] -- high overdispersion
bc_summarize_effects(model)
# }
```
