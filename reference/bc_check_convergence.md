# Check convergence diagnostics for a brmsfit

Examines Rhat and effective sample size (ESS) for all parameters and
returns a structured summary with pass/fail flags.

## Usage

``` r
bc_check_convergence(model, max_rhat = 1.01, min_ess = 400)
```

## Arguments

- model:

  A `brmsfit` object.

- max_rhat:

  Maximum acceptable Rhat (default 1.01).

- min_ess:

  Minimum acceptable bulk ESS (default 400).

## Value

A list with components:

- passed:

  Logical. `TRUE` if all diagnostics pass.

- summary:

  Data frame from
  [`posterior::summarise_draws()`](https://mc-stan.org/posterior/reference/draws_summary.html)
  with rhat, ess_bulk, ess_tail per parameter.

- max_rhat:

  Observed maximum Rhat.

- min_ess:

  Observed minimum bulk ESS.

- problems:

  Character vector describing any issues.

## See also

Other diagnostics:
[`bc_loo()`](https://haozeke.github.io/bayescomp/reference/bc_loo.md),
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
#> Start sampling
#> tion: 3400 / 4000 [ 85%]  (Sampling)
#> Chain 1: Iteration: 3800 / 4000 [ 95%]  (Sampling)
#> Chain 1: Iteration: 4000 / 4000 [100%]  (Sampling)
#> Chain 1: 
#> Chain 1:  Elapsed Time: 0.33 seconds (Warm-up)
#> Chain 1:                0.635 seconds (Sampling)
#> Chain 1:                0.965 seconds (Total)
#> Chain 1: 
#> ✔ All convergence diagnostics passed (Rhat <= 1.01, ESS >= 400).
#> ℹ NB shape: 48 [21.3, 100.4] -- high overdispersion
bc_check_convergence(model)
#> ✔ All convergence diagnostics passed (Rhat <= 1.01, ESS >= 400).
# }
```
