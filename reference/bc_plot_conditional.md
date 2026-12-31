# Conditional effects plot with raw data overlay

A discrete predictor gets a point and a credible interval at each level.
For a continuous predictor, a curve and a band show how the predicted
response varies. Pass `data` to overlay the observed values.

## Usage

``` r
bc_plot_conditional(
  model,
  effects,
  data = NULL,
  response_col = "count",
  covariate_col = NULL,
  method_col = "method",
  log_y = TRUE,
  show_extrapolation = FALSE,
  colors = NULL
)
```

## Arguments

- model:

  A `brmsfit` object.

- effects:

  Character string specifying the conditional effects (e.g.,
  `"RMSD_Init_Final:method"`).

- data:

  Original data for raw point overlay (optional).

- response_col:

  Response variable name in `data` for overlay.

- covariate_col:

  Name of the covariate column for extrapolation boundary detection
  (optional). Required when `show_extrapolation = TRUE`.

- method_col:

  Name of the method column in `data` (default `"method"`).

- log_y:

  Logical. Use log scale on y-axis? (default `TRUE`).

- show_extrapolation:

  Logical. If `TRUE`, marks the boundary between interpolation (observed
  range) and extrapolation (beyond observed range) per method. Requires
  `data` and `covariate_col`.

- colors:

  Named character vector of method colors. If `NULL`, uses the bayescomp
  palette.

## Value

A ggplot object.

## Details

When `show_extrapolation = TRUE` and original `data` is provided, the
plot marks the maximum observed covariate value per method with a
vertical dashed line and switches the prediction line from solid to
dashed beyond the observed range. This is important when ML-enhanced
methods converge with far fewer evaluations than classical baselines,
leaving no observed data in the high-effort regime (see Goswami 2025,
arXiv:2510.21368, Section 6.4.1).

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
#>         0.504 seconds (Sampling)
#> Chain 2:                0.738 seconds (Total)
#> Chain 2: 
#> Chain 1: Iteration: 3000 / 4000 [ 75%]  (Sampling)
#> Chain 1: Iteration: 3400 / 4000 [ 85%]  (Sampling)
#> Chain 1: Iteration: 3800 / 4000 [ 95%]  (Sampling)
#> Chain 1: Iteration: 4000 / 4000 [100%]  (Sampling)
#> Chain 1: 
#> Chain 1:  Elapsed Time: 0.353 seconds (Warm-up)
#> Chain 1:                0.692 seconds (Sampling)
#> Chain 1:                1.045 seconds (Total)
#> Chain 1: 
#> ✔ All convergence diagnostics passed (Rhat <= 1.01, ESS >= 400).
#> ℹ NB shape: 48 [21.3, 100.4] -- high overdispersion
bc_plot_conditional(model, effects = "method")

# }
```
