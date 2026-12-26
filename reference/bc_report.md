# Generate a complete analysis report

Produces a formatted text summary combining convergence diagnostics,
effect estimates, overdispersion assessment, and LOO-CV results from a
fitted benchmark model. Designed to be copy-pasted into a paper draft or
shared with collaborators.

## Usage

``` r
bc_report(model, width = 0.95, loo = TRUE)
```

## Arguments

- model:

  A `brmsfit` object from
  [`bc_fit()`](https://haozeke.github.io/bayescomp/reference/bc_fit.md)
  or
  [`bc_fit_design()`](https://haozeke.github.io/bayescomp/reference/bc_fit_design.md).

- width:

  Credible interval width (default 0.95).

- loo:

  Logical. Run LOO-CV? (default `TRUE`). Set `FALSE` to skip the
  expensive computation.

## Value

Invisibly returns a list with components: convergence, effects,
loo_result. Prints a formatted report as a side effect.

## See also

Other diagnostics:
[`bc_check_convergence()`](https://haozeke.github.io/bayescomp/reference/bc_check_convergence.md),
[`bc_loo()`](https://haozeke.github.io/bayescomp/reference/bc_loo.md),
[`bc_loo_compare()`](https://haozeke.github.io/bayescomp/reference/bc_loo_compare.md),
[`bc_pp_check()`](https://haozeke.github.io/bayescomp/reference/bc_pp_check.md)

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
bc_report(model)
#> Error: object 'model' not found
# }
```
