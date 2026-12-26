# Posterior predictive check plot

Posterior predictive check plot

## Usage

``` r
bc_plot_pp(model, ndraws = 50, type = "dens_overlay")
```

## Arguments

- model:

  A `brmsfit` object.

- ndraws:

  Number of posterior draws (default 50).

- type:

  Type of pp_check (default `"dens_overlay"`).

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
#> : 3400 / 4000 [ 85%]  (Sampling)
#> Chain 1: Iteration: 2600 / 4000 [ 65%]  (Sampling)
#> Chain 2: Iteration: 3800 / 4000 [ 95%]  (Sampling)
#> Chain 1: Iteration: 3000 / 4000 [ 75%]  (Sampling)
#> Chain 2: Iteration: 4000 / 4000 [100%]  (Sampling)
#> Chain 2: 
#> Chain 2:  Elapsed Time: 0.222 seconds (Warm-up)
#> Chain 2:                0.496 seconds (Sampling)
#> Chain 2:                0.718 seconds (Total)
#> Chain 2: 
#> Chain 1: Iteration: 3400 / 4000 [ 85%]  (Sampling)
#> Chain 1: Iteration: 3800 / 4000 [ 95%]  (Sampling)
#> Chain 1: Iteration: 4000 / 4000 [100%]  (Sampling)
#> Chain 1: 
#> Chain 1:  Elapsed Time: 0.324 seconds (Warm-up)
#> Chain 1:                0.646 seconds (Sampling)
#> Chain 1:                0.97 seconds (Total)
#> Chain 1: 
#> ✔ All convergence diagnostics passed (Rhat <= 1.01, ESS >= 400).
#> ℹ NB shape: 48 [21.3, 100.4] -- high overdispersion
bc_plot_pp(model)

# }
```
