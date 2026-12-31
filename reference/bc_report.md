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
#> Start sampling
#> tion: 3400 / 4000 [ 85%]  (Sampling)
#> Chain 1: Iteration: 2600 / 4000 [ 65%]  (Sampling)
#> Chain 2: Iteration: 3800 / 4000 [ 95%]  (Sampling)
#> Chain 2: Iteration: 4000 / 4000 [100%]  (Sampling)
#> Chain 2: 
#> Chain 2:  Elapsed Time: 0.249 seconds (Warm-up)
#> Chain 2:                0.531 seconds (Sampling)
#> Chain 2:                0.78 seconds (Total)
#> Chain 2: 
#> Chain 1: Iteration: 3000 / 4000 [ 75%]  (Sampling)
#> Chain 1: Iteration: 3400 / 4000 [ 85%]  (Sampling)
#> Chain 1: Iteration: 3800 / 4000 [ 95%]  (Sampling)
#> Chain 1: Iteration: 4000 / 4000 [100%]  (Sampling)
#> Chain 1: 
#> Chain 1:  Elapsed Time: 0.37 seconds (Warm-up)
#> Chain 1:                0.708 seconds (Sampling)
#> Chain 1:                1.078 seconds (Total)
#> Chain 1: 
#> ✔ All convergence diagnostics passed (Rhat <= 1.01, ESS >= 400).
#> ℹ NB shape: 48 [21.3, 100.4] -- high overdispersion
bc_report(model)
#> 
#> ── bayescomp Analysis Report ───────────────────────────────────────────────────
#> ℹ Family: negbinomial
#> ℹ Observations: 40
#> ℹ Formula: count ~ method + (1 | system_id)
#> 
#> ── Convergence ──
#> 
#> ✔ All convergence diagnostics passed (Rhat <= 1.01, ESS >= 400).
#> 
#> ── Method Effects ──
#> 
#> Expected Response (Baseline): 537.55 [446.51, 646.34]
#> Multiplicative Factor (method_2): 0.48 [0.44, 0.53]
#> Percentage Change (method_2): -51.8% [-56.4%, -46.6%]
#> 
#> ── Overdispersion ──
#> 
#> ℹ NB shape: 48 [21.3, 100.4] -- high overdispersion
#> 
#> ── LOO-CV ──
#> 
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
#> ────────────────────────────────────────────────────────────────────────────────
#> ✔ Report complete.
# }
```
