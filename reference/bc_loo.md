# Compute LOO-CV with optional reloo

Calls the brms LOO method with Pareto-k diagnostic reporting. Optionally
refits for observations with high Pareto-k values.

## Usage

``` r
bc_loo(model, reloo = TRUE)
```

## Arguments

- model:

  A `brmsfit` object.

- reloo:

  Logical. If `TRUE`, refits for observations with Pareto k \> 0.7
  (default `TRUE`).

## Value

A `loo` object with attached summary.

## See also

Other diagnostics:
[`bc_check_convergence()`](https://haozeke.github.io/bayescomp/reference/bc_check_convergence.md),
[`bc_loo_compare()`](https://haozeke.github.io/bayescomp/reference/bc_loo_compare.md),
[`bc_pp_check()`](https://haozeke.github.io/bayescomp/reference/bc_pp_check.md),
[`bc_report()`](https://haozeke.github.io/bayescomp/reference/bc_report.md)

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
#> Error in .fun(model_code = .x1): Boost not found; call install.packages('BH')
loo_result <- bc_loo(model)
#> Error: object 'model' not found
# }
```
