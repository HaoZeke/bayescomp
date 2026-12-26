# Compare models via LOO-CV

Compares two or more fitted models using approximate leave-one-out
cross-validation via
[`loo::loo_compare()`](https://mc-stan.org/loo/reference/loo_compare.html).

## Usage

``` r
bc_loo_compare(..., model_names = NULL)
```

## Arguments

- ...:

  Two or more `brmsfit` objects, or a single named list of brmsfit
  objects.

- model_names:

  Optional character vector of model names. If `NULL`, uses the argument
  names or `"model_1"`, `"model_2"`, etc.

## Value

A tibble with columns: model, elpd_diff, se_diff.

## See also

Other diagnostics:
[`bc_check_convergence()`](https://haozeke.github.io/bayescomp/reference/bc_check_convergence.md),
[`bc_loo()`](https://haozeke.github.io/bayescomp/reference/bc_loo.md),
[`bc_pp_check()`](https://haozeke.github.io/bayescomp/reference/bc_pp_check.md),
[`bc_report()`](https://haozeke.github.io/bayescomp/reference/bc_report.md)

## Examples

``` r
# \donttest{
data <- bc_simulate_benchmark(n_systems = 20)
m1 <- bc_fit(data, response = "count", cores = 2)
#> cmdstanr not found, falling back to rstan backend.
#> ℹ Count data detected. Using negative binomial (log link).
#> ℹ Gaussian models produce misleading results for count data.
#> ℹ Variance = 50718.7, mean = 425.
#> Fitting negbinomial model with 4 chains x 4000 iterations...
#> Compiling Stan program...
#> Error in .fun(model_code = .x1): Boost not found; call install.packages('BH')
m2 <- bc_fit(data, response = "count", model_shape = TRUE, cores = 2)
#> cmdstanr not found, falling back to rstan backend.
#> ℹ Count data detected. Using negative binomial (log link).
#> ℹ Gaussian models produce misleading results for count data.
#> ℹ Variance = 50718.7, mean = 425.
#> Fitting negbinomial model with 4 chains x 4000 iterations...
#> Compiling Stan program...
#> Error in .fun(model_code = .x1): Boost not found; call install.packages('BH')
bc_loo_compare(m1, m2, model_names = c("fixed_shape", "varying_shape"))
#> Error: object 'm1' not found
# }
```
