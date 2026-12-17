# Pairwise method contrasts

Computes all pairwise comparisons between method levels using posterior
draws. Requires the `marginaleffects` package.

## Usage

``` r
bc_pairwise_contrasts(model, method_col = "method", width = 0.95)
```

## Arguments

- model:

  A `brmsfit` object.

- method_col:

  Name of the method column (default `"method"`).

- width:

  Credible interval width (default 0.95).

## Value

A tibble with columns: contrast, estimate, lower, upper, formatted.

## Examples

``` r
# \donttest{
model <- bc_fit(bc_simulate_benchmark(), response = "count")
#> cmdstanr not found, falling back to rstan backend.
#> ℹ Count data detected. Using negative binomial (log link).
#> ℹ Gaussian models produce misleading results for count data.
#> ℹ Variance = 50718.7, mean = 425.
#> Fitting negbinomial model with 4 chains x 4000 iterations...
#> Compiling Stan program...
#> Error in .fun(model_code = .x1): Boost not found; call install.packages('BH')
bc_pairwise_contrasts(model)
#> Error: object 'model' not found
# }
```
