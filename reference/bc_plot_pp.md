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
#> Error in .fun(model_code = .x1): Boost not found; call install.packages('BH')
bc_plot_pp(model)
#> Error: object 'model' not found
# }
```
