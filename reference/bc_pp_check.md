# Run posterior predictive check suite

Generates a set of posterior predictive check plots for visual model
assessment.

## Usage

``` r
bc_pp_check(model, group_col = "method", ndraws = 50)
```

## Arguments

- model:

  A `brmsfit` object.

- group_col:

  Column name for grouped checks (default `"method"`).

- ndraws:

  Number of posterior draws for density overlay (default 50).

## Value

A named list of ggplot objects.

## See also

Other diagnostics:
[`bc_check_convergence()`](https://haozeke.github.io/bayescomp/reference/bc_check_convergence.md),
[`bc_loo()`](https://haozeke.github.io/bayescomp/reference/bc_loo.md),
[`bc_loo_compare()`](https://haozeke.github.io/bayescomp/reference/bc_loo_compare.md),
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
plots <- bc_pp_check(model)
#> Error: object 'model' not found
# }
```
