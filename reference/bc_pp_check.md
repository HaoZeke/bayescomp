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
#> Start sampling
#> tion: 3400 / 4000 [ 85%]  (Sampling)
#> Chain 1: Iteration: 2600 / 4000 [ 65%]  (Sampling)
#> Chain 2: Iteration: 3800 / 4000 [ 95%]  (Sampling)
#> Chain 2: Iteration: 4000 / 4000 [100%]  (Sampling)
#> Chain 2: 
#> Chain 2:  Elapsed Time: 0.245 seconds (Warm-up)
#> Chain 2:                0.524 seconds (Sampling)
#> Chain 2:                0.769 seconds (Total)
#> Chain 2: 
#> Chain 1: Iteration: 3000 / 4000 [ 75%]  (Sampling)
#> Chain 1: Iteration: 3400 / 4000 [ 85%]  (Sampling)
#> Chain 1: Iteration: 3800 / 4000 [ 95%]  (Sampling)
#> Chain 1: Iteration: 4000 / 4000 [100%]  (Sampling)
#> Chain 1: 
#> Chain 1:  Elapsed Time: 0.356 seconds (Warm-up)
#> Chain 1:                0.69 seconds (Sampling)
#> Chain 1:                1.046 seconds (Total)
#> Chain 1: 
#> ✔ All convergence diagnostics passed (Rhat <= 1.01, ESS >= 400).
#> ℹ NB shape: 48 [21.3, 100.4] -- high overdispersion
plots <- bc_pp_check(model)
#> Using all posterior draws for ppc type 'intervals_grouped' by default.
# }
```
