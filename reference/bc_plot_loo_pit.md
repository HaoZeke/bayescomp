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
#> Error in .fun(model_code = .x1): Boost not found; call install.packages('BH')
loo_result <- bc_loo(model)
#> Error: object 'model' not found
bc_plot_loo_pit(model, loo_result, y = model$data$count)
#> Error: object 'model' not found
# }
```
