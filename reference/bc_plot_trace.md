# Trace plots for MCMC diagnostics

Generates trace plots for key model parameters showing chain mixing and
convergence. Wraps
[`bayesplot::mcmc_trace()`](https://mc-stan.org/bayesplot/reference/MCMC-traces.html)
with the bayescomp theme.

## Usage

``` r
bc_plot_trace(model, pars = NULL)
```

## Arguments

- model:

  A `brmsfit` object.

- pars:

  Character vector of parameter names to plot. If `NULL`, plots the
  intercept, method effects, and random effect SD.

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
#> n 1:                1.073 seconds (Sampling)
#> Chain 1:                1.626 seconds (Total)
#> Chain 1: 
#> ✔ All convergence diagnostics passed (Rhat <= 1.01, ESS >= 400).
#> ℹ NB shape: 48 [21.3, 100.4] -- high overdispersion
bc_plot_trace(model)

# }
```
