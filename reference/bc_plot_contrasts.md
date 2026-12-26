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
#> Error in .fun(model_code = .x1): Boost not found; call install.packages('BH')
contrasts <- bc_pairwise_contrasts(model)
#> Error: object 'model' not found
bc_plot_contrasts(contrasts)
#> Error in bc_plot_contrasts(contrasts): `contrasts` must have columns: contrast, estimate, lower, upper.
# }
```
