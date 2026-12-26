# Cached posterior expected predictions

Computes or loads cached posterior expected predictions using
[`tidybayes::add_epred_draws()`](https://mjskay.github.io/tidybayes/reference/add_predicted_draws.html).
Results are saved to a zstd-compressed RDS file for fast reloading.

## Usage

``` r
bc_epred_draws(model, newdata, file = NULL, ndraws = NULL, ...)
```

## Arguments

- model:

  A `brmsfit` object.

- newdata:

  Data frame for predictions.

- file:

  Cache file path (should end in `.rds`). If `NULL`, no caching.

- ndraws:

  Number of posterior draws (default `NULL` for all).

- ...:

  Additional arguments passed to
  [`tidybayes::add_epred_draws()`](https://mjskay.github.io/tidybayes/reference/add_predicted_draws.html).

## Value

A grouped data frame from
[`tidybayes::add_epred_draws()`](https://mjskay.github.io/tidybayes/reference/add_predicted_draws.html).

## Examples

``` r
# \donttest{
data <- bc_simulate_benchmark(n_systems = 20)
model <- bc_fit(data, response = "count", cores = 2)
#> cmdstanr not found, falling back to rstan backend.
#> ℹ Count data detected. Using negative binomial (log link).
#> ℹ Gaussian models produce misleading results for count data.
#> ℹ Variance = 50718.7, mean = 425.
#> Fitting negbinomial model with 4 chains x 4000 iterations...
#> Compiling Stan program...
#> Start sampling
#> psed Time: 0.217 seconds (Warm-up)
#> Chain 2:                0.466 seconds (Sampling)
#> Chain 2:                0.683 seconds (Total)
#> Chain 2: 
#> Chain 1: Iteration: 3000 / 4000 [ 75%]  (Sampling)
#> Chain 1: Iteration: 3400 / 4000 [ 85%]  (Sampling)
#> Chain 1: Iteration: 3800 / 4000 [ 95%]  (Sampling)
#> Chain 1: Iteration: 4000 / 4000 [100%]  (Sampling)
#> Chain 1: 
#> Chain 1:  Elapsed Time: 0.315 seconds (Warm-up)
#> Chain 1:                0.637 seconds (Sampling)
#> Chain 1:                0.952 seconds (Total)
#> Chain 1: 
#> ✔ All convergence diagnostics passed (Rhat <= 1.01, ESS >= 400).
#> ℹ NB shape: 48 [21.3, 100.4] -- high overdispersion
draws <- bc_epred_draws(model, newdata = data)
#> Computing posterior predictions (this may take a while)...
# }
```
