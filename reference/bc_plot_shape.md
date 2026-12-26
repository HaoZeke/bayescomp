# Shape parameter posterior density comparison

For negative binomial models with a shape submodel, plots the posterior
density of the shape parameter for each method level.

## Usage

``` r
bc_plot_shape(model, method_col = "method", colors = NULL)
```

## Arguments

- model:

  A `brmsfit` object with `shape ~ method`.

- method_col:

  Name of the method column (default `"method"`).

- colors:

  Named character vector of method colors.

## Value

A ggplot object.

## Examples

``` r
# \donttest{
model <- bc_fit(bc_simulate_benchmark(), response = "count", cores = 2,
  model_shape = TRUE)
#> cmdstanr not found, falling back to rstan backend.
#> ℹ Count data detected. Using negative binomial (log link).
#> ℹ Gaussian models produce misleading results for count data.
#> ℹ Variance = 50718.7, mean = 425.
#> Fitting negbinomial model with 4 chains x 4000 iterations...
#> Compiling Stan program...
#> Error in .fun(model_code = .x1): Boost not found; call install.packages('BH')
bc_plot_shape(model)
#> Error: object 'model' not found
# }
```
