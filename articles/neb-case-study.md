# NEB Method Comparison

## Compare call counts on the Baker systems

The Baker file contains paired counts for 24 transition-state search
problems. Each row records both CI-NEB and OCI-NEB. The suffix `MMF`
denotes OCI-NEB. This analysis adds method-specific smooth curves to the
count model in the getting started vignette.

Check the data before fitting. Then inspect convergence, predictive
accuracy and the simulated counts before interpreting method effects.

## Data preparation

``` r

library(bayescomp)
library(dplyr)
#> 
#> Attaching package: 'dplyr'
#> The following objects are masked from 'package:stats':
#> 
#>     filter, lag
#> The following objects are masked from 'package:base':
#> 
#>     intersect, setdiff, setequal, union
```

``` r

path <- system.file("extdata", "baker_bench.csv", package = "bayescomp")

bench_raw <- bc_read_benchmark(
  path,
  format          = "wide",
  method_suffixes = c("CINEB", "MMF"),
  system_col      = "System",
  count_col       = "Calls",
  time_col        = "Time",
  success_col     = "Term"
)
```

Pivot to long format, adding a binary censoring indicator for systems
that hit the maximum iteration count. The `cens_value` argument flags
any observation whose termination status matches the given string.

``` r

bench_long <- bc_pivot_long(
  bench_raw,
  method_pattern = "_(CINEB|MMF)$",
  method_levels  = c("CINEB", "MMF"),
  count_col      = "count",
  time_col       = "time",
  success_col    = "success",
  success_value  = "GOOD",
  cens_value     = "BAD_MAX_ITERATIONS"
)
```

The root mean square displacement (RMSD) between the endpoint geometries
is recorded for each method. Check the number of rows, their termination
status and whether any times were recorded.

``` r

stopifnot("RMSD_Init_Final" %in% names(bench_long))
table(bench_long$method, bench_long$censored, useNA = "always")
#>        
#>          0 <NA>
#>   CINEB 24    0
#>   MMF   24    0
#>   <NA>   0    0
sum(!is.na(bench_long$time))
#> [1] 0
```

The file contains 24 observations per method. Every run ended with
`GOOD`, so the censoring column marks no censored observations. The
estimate below describes the supplied counts. A file with
`BAD_MAX_ITERATIONS` would also contribute right-censored observations.

## Model fitting

The count model has five components.

- A fixed effect for `method` (CI-NEB vs OCI-NEB)
- A method-varying thin plate spline on `RMSD_Init_Final`
- A random intercept per test system
- A shape submodel (`shape ~ method`) so overdispersion can differ
- Right-censoring via the `censored` column

``` r

dir.create("models", showWarnings = FALSE)
fit <- bc_fit(
  bench_long,
  response         = "count",
  spline_by_method = "RMSD_Init_Final",
  model_shape      = TRUE,
  cens_col         = "censored",
  chains           = 4,
  iter             = 4000,
  warmup           = 1000,
  seed             = 1995,
  file             = "models/baker_full"
)
```

## Diagnostic 1. Convergence check

[`bc_check_convergence()`](https://haozeke.github.io/bayescomp/reference/bc_check_convergence.md)
examines Rhat and effective sample size (ESS) for the parameters. The
package flags Rhat above 1.01 or bulk ESS below 400.

``` r

conv <- bc_check_convergence(fit)
conv$passed
```

Inspect the extrema and any flagged parameters. Also check the sampler
messages for divergences before using the estimates.

``` r

conv$problems
conv$max_rhat
conv$min_ess
```

## Diagnostic 2. LOO-CV

[`bc_loo()`](https://haozeke.github.io/bayescomp/reference/bc_loo.md)
estimates how well a fit predicts a held-out observation. Here one
observation is one method on one system. The other method on that system
can still inform the prediction. This score does not measure performance
on a new system.

``` r

loo_result <- bc_loo(fit)
loo_result$estimates["elpd_loo", ]
loo::pareto_k_ids(loo_result)
```

Check the standard error alongside the expected log predictive density.
A large Pareto k warns that the importance sampling approximation for
that observation can be unreliable. The default `reloo = TRUE` allows a
refit for problematic observations. Read any warnings and check the
[Pareto k
diagnostics](https://mc-stan.org/loo/reference/pareto-k-diagnostic.html)
before comparing models.

## Diagnostic 3. Posterior predictive checks

Posterior predictive checks compare the observed data distribution
against data simulated from the fitted model. If the model is
well-specified, simulated data should look similar to the observed data.

``` r

pp <- bc_pp_check(fit)
pp$density
pp$grouped
```

Compare the centre, spread and tails of the observed counts with the 50
simulated samples in `pp$density`. The grouped intervals in `pp$grouped`
can reveal a problem for one method that the combined density hides.
When the response includes a censoring indicator, check the plotting
warnings. The predictive plot can omit censored observations. The 48
rows here all have observed counts.

## Diagnostic 4. LOO-PIT QQ plot

The quantile plot compares leave-one-out probability integral transform
values with uniform quantiles. Inspect departures from the diagonal.
With integer observations the predictive distribution has jumps, so read
this plot alongside the count and interval checks.

``` r

bc_plot_loo_pit(fit, loo_result, y = bench_long$count)
```

## Diagnostic 5. Posterior predictive density

The standalone PP density plot uses
[`theme_bayescomp()`](https://haozeke.github.io/bayescomp/reference/theme_bayescomp.md)
styling:

``` r

bc_plot_pp(fit, ndraws = 50, type = "dens_overlay")
```

## Diagnostic 6. Shape parameter comparison

For negative binomial models with `model_shape = TRUE`, the shape
parameter captures overdispersion. Lower shape means more overdispersion
(more variance relative to the mean).

``` r

bc_plot_shape(fit)
```

The horizontal axis shows the log of the shape parameter. For the same
expected count, smaller values imply more dispersion. Compare the widths
of the two posterior densities as well as their centres.

## Effect extraction

``` r

effects <- bc_summarize_effects(fit)
print(effects)
```

[`bc_summarize_effects()`](https://haozeke.github.io/bayescomp/reference/bc_summarize_effects.md)
transforms the fixed method coefficient to a multiplier and a percentage
change. The model also has a different smooth curve for each method. The
coefficient alone cannot describe the contrast at every RMSD. Use the
conditional plot below to inspect differences over the observed range.

## Publication table

``` r

bc_effect_table(fit)
```

The table formats the same posterior summaries. Keep the model formula
with the table so readers can distinguish these estimates from those of
the simpler count model.

## Forest plot

The forest plot provides a visual summary of the percentage change with
credible intervals. A vertical dashed line at zero marks no effect.

``` r

bc_plot_forest(fit)
```

## Conditional effects plot

The conditional effects plot shows predicted counts as a function of the
RMSD covariate, with separate curves for each method and raw data points
overlaid.

``` r

bc_plot_conditional(
  fit,
  effects      = "RMSD_Init_Final:method",
  data         = bench_long,
  response_col = "count",
  log_y        = TRUE
)
```

Use the observed points to see where the data support each curve.
Predictions outside a method’s observed RMSD range require
extrapolation.

## Check for elapsed times

The two timing columns in the Baker CSV are empty. The data support a
comparison of call counts, with no measured wall-clock speedup. Use the
following check on a table with recorded times before fitting a Gamma
model. The dimer rotation guide shows how to spot zero times in a file
that also contains positive measurements.

``` r

fit_times <- function(timed) {
  stopifnot(is.numeric(timed$time), length(timed$time) > 0L,
            all(is.finite(timed$time)), all(timed$time > 0))
  bc_fit(timed, response = "time",
         family = brms::brmsfamily("Gamma", link = "log"),
         file = "models/baker_time")
}

sum(is.finite(bench_long$time))
```

For a complete table named `timed`, run `fit_time <- fit_times(timed)`
and inspect `bc_summarize_effects(fit_time)`. Use a new cache file when
the data change.

## Summary of diagnostics

| Diagnostic | What it checks | Inspect |
|----|----|----|
| [`bc_check_convergence()`](https://haozeke.github.io/bayescomp/reference/bc_check_convergence.md) | MCMC mixing | Rhat \<= 1.01, ESS \>= 400 |
| [`bc_loo()`](https://haozeke.github.io/bayescomp/reference/bc_loo.md) | Predictive accuracy | Pareto k and refits |
| [`bc_pp_check()`](https://haozeke.github.io/bayescomp/reference/bc_pp_check.md) | Distributional fit | Visual overlap |
| [`bc_plot_loo_pit()`](https://haozeke.github.io/bayescomp/reference/bc_plot_loo_pit.md) | Calibration | Points near diagonal |
| [`bc_plot_pp()`](https://haozeke.github.io/bayescomp/reference/bc_plot_pp.md) | Density overlap | Simulated matches observed |
| [`bc_plot_shape()`](https://haozeke.github.io/bayescomp/reference/bc_plot_shape.md) | Dispersion structure | Shape separation if expected |

[Org source for this
guide](https://github.com/HaoZeke/bayescomp/blob/main/org/neb-case-study.org)
