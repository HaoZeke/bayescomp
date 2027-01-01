# Pairwise method contrasts

Computes average differences in predicted responses from posterior
draws. With a factor, each alternative is compared to the reference
level. For four levels this gives three contrasts. Install both
`marginaleffects` and `collapse` to use this function.

## Usage

``` r
bc_pairwise_contrasts(model, method_col = "method", width = 0.95)
```

## Arguments

- model:

  A `brmsfit` object.

- method_col:

  Name of the method column (default `"method"`).

- width:

  Credible interval width (default 0.95).

## Value

A tibble with columns: contrast, estimate, lower, upper, formatted.

## See also

Other effects:
[`bc_effect_table()`](https://haozeke.github.io/bayescomp/reference/bc_effect_table.md),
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
#>  1:  Elapsed Time: 0.363 seconds (Warm-up)
#> Chain 1:                0.703 seconds (Sampling)
#> Chain 1:                1.066 seconds (Total)
#> Chain 1: 
#> ✔ All convergence diagnostics passed (Rhat <= 1.01, ESS >= 400).
#> ℹ NB shape: 48 [21.3, 100.4] -- high overdispersion
bc_pairwise_contrasts(model)
#> Warning: The training data could not be extracted reliably from the model object. Column types, factor levels, or values may have been coerced or altered. It is safer to use `set_modeldata(model, data)` to attach the training data explicitly. Original warning from `insight::get_data()`: Could not recover model data from environment. Please make sure your
#>   data is available in your workspace.
#>   Trying to retrieve data from the model frame now. This warning appears once per session.
# }
```
