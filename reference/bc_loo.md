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
#> Start sampling
#> 
#> n: 3400 / 4000 [ 85%]  (Sampling)
#> Chain 1: Iteration: 2600 / 4000 [ 65%]  (Sampling)
#> Chain 2: Iteration: 3800 / 4000 [ 95%]  (Sampling)
#> Chain 2: Iteration: 4000 / 4000 [100%]  (Sampling)
#> Chain 2: 
#> Chain 2:  Elapsed Time: 0.271 seconds (Warm-up)
#> Chain 2:                0.502 seconds (Sampling)
#> Chain 2:                0.773 seconds (Total)
#> Chain 2: 
#> Chain 1: Iteration: 3000 / 4000 [ 75%]  (Sampling)
#> Chain 1: Iteration: 3400 / 4000 [ 85%]  (Sampling)
#> Chain 1: Iteration: 3800 / 4000 [ 95%]  (Sampling)
#> Chain 1: Iteration: 4000 / 4000 [100%]  (Sampling)
#> Chain 1: 
#> Chain 1:  Elapsed Time: 0.38 seconds (Warm-up)
#> Chain 1:                0.659 seconds (Sampling)
#> Chain 1:                1.039 seconds (Total)
#> Chain 1: 
#> ✔ All convergence diagnostics passed (Rhat <= 1.01, ESS >= 400).
#> ℹ NB shape: 48 [21.3, 100.4] -- high overdispersion
loo_result <- bc_loo(model)
#> 4 problematic observation(s) found.
#> The model will be refit 4 times.
#> 
#> Fitting model 1 out of 4 (leaving out observation 9)
#> Start sampling
#> 
#> Fitting model 2 out of 4 (leaving out observation 12)
#> Start sampling
#> 
#> Fitting model 3 out of 4 (leaving out observation 17)
#> Start sampling
#> 
#> Fitting model 4 out of 4 (leaving out observation 37)
#> Start sampling
#> ℹ LOO-CV: elpd = -233.5
#> ℹ Pareto k: 18 good (k <= 0.5), 22 marginal, 0 bad (k > 0.7)
# }
```
