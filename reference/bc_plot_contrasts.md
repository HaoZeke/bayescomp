# Plot pairwise method contrasts

Horizontal pointrange plot of all pairwise contrasts with a zero-line.

## Usage

``` r
bc_plot_contrasts(contrasts, colors = NULL)
```

## Arguments

- contrasts:

  A tibble from
  [`bc_pairwise_contrasts()`](https://haozeke.github.io/bayescomp/reference/bc_pairwise_contrasts.md)
  with columns: contrast, estimate, lower, upper.

- colors:

  Character vector of colors for each contrast (optional).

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
#> :                0.616 seconds (Sampling)
#> Chain 1:                0.933 seconds (Total)
#> Chain 1: 
#> ✔ All convergence diagnostics passed (Rhat <= 1.01, ESS >= 400).
#> ℹ NB shape: 48 [21.3, 100.4] -- high overdispersion
contrasts <- bc_pairwise_contrasts(model)
bc_plot_contrasts(contrasts)

# }
```
