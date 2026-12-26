# Pareto-k diagnostic plot

Plots the Pareto-k values from LOO-CV, highlighting observations with
high influence (k \> 0.7) or marginal influence (k \> 0.5). Based on the
diagnostic framework in Vehtari, Gelman, and Gabry (2017).

## Usage

``` r
bc_plot_pareto_k(loo_result, label_threshold = 0.7)
```

## Arguments

- loo_result:

  A `loo` object from
  [`bc_loo()`](https://haozeke.github.io/bayescomp/reference/bc_loo.md).

- label_threshold:

  Threshold above which to label points with their observation index
  (default 0.7).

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
bc_plot_pareto_k(loo_result)
#> Error: object 'loo_result' not found
# }
```
