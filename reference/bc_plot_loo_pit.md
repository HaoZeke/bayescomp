# LOO-PIT QQ plot

Generates a LOO-PIT (Probability Integral Transform) QQ plot for
assessing model calibration.

## Usage

``` r
bc_plot_loo_pit(model, loo_result, y)
```

## Arguments

- model:

  A `brmsfit` object.

- loo_result:

  A `loo` object from
  [`bc_loo()`](https://haozeke.github.io/bayescomp/reference/bc_loo.md).

- y:

  Observed response vector.

## Value

A ggplot object.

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
#>         0.751 seconds (Total)
#> Chain 2: 
#> Chain 1: Iteration: 3000 / 4000 [ 75%]  (Sampling)
#> Chain 1: Iteration: 3400 / 4000 [ 85%]  (Sampling)
#> Chain 1: Iteration: 3800 / 4000 [ 95%]  (Sampling)
#> Chain 1: Iteration: 4000 / 4000 [100%]  (Sampling)
#> Chain 1: 
#> Chain 1:  Elapsed Time: 0.343 seconds (Warm-up)
#> Chain 1:                0.664 seconds (Sampling)
#> Chain 1:                1.007 seconds (Total)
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
bc_plot_loo_pit(model, loo_result, y = model$data$count)

# }
```
