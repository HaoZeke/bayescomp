# Multi-Method Comparison with Dimer Rotation

## Compare optimizers with and without rotation removal

The dimer rotation benchmark records four runs for each of 500 systems.
Each run pairs one optimizer with one setting for rotation removal. Use
the four method labels to compare each alternative with the same
reference. Use a factorial model to ask whether the effect of rotation
removal depends on the optimizer.

## Read the data

Each row holds one run. The file contains 2,000 rows, with 500 per
method. The fits below use all four methods. Set up CmdStan as described
in the getting started vignette before running the fitting blocks.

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

path <- system.file("extdata", "idrot_bench.csv", package = "bayescomp")

bench <- bc_read_benchmark(
  path,
  format     = "long",
  system_col = "system_id"
)

head(bench)
#> # A tibble: 6 × 10
#>   system_id  method pes_calls tot_time success termination_status
#>   <fct>      <chr>      <int>    <dbl> <chr>   <chr>             
#> 1 0_doublets cg_no         75     333. True    GOOD              
#> 2 0_singlets cg_no        154     583. True    GOOD              
#> 3 1_doublets cg_no        389    1983. True    GOOD              
#> 4 1_singlets cg_no        929    3322. True    GOOD              
#> 5 2_doublets cg_no        244    1405. True    GOOD              
#> 6 2_singlets cg_no        269    1094. True    GOOD              
#> # ℹ 4 more variables: rmsd_init_saddle <dbl>, barrier <dbl>, mol_id <int>,
#> #   spin <chr>
```

`system_id` combines the molecule index (`mol_id`) and spin state
(`spin`). Each `method` label identifies an optimizer and its rotation
setting. `pes_calls` counts evaluations of the potential energy surface.
`tot_time` gives the elapsed time in seconds.

Check what the file records when a run fails.

``` r

with(bench, table(termination_status, success, useNA = "ifany"))
#>                     success
#> termination_status   False True
#>   BAD_HIGH_ENERGY        8    0
#>   BAD_MAX_ITERATIONS    25    0
#>   GOOD                   0 1906
#>   not set               54    0
#>   OPTIMIZER_ERROR        7    0
with(bench, table(success, zero_calls = pes_calls == 0,
                  zero_time = tot_time == 0, useNA = "ifany"))
#> , , zero_time = FALSE
#> 
#>        zero_calls
#> success FALSE TRUE
#>   False     0    0
#>   True   1906    0
#> 
#> , , zero_time = TRUE
#> 
#>        zero_calls
#> success FALSE TRUE
#>   False     0   94
#>   True      0    0
```

The 1,906 successful runs have positive counts and times. The 94
unsuccessful runs have zero in both columns, including the 25 that
reached the iteration limit. Those zeros cannot tell us how many calls
the attempts cost. Keep all 2,000 rows and read the count estimates
alongside the probability of success. A low recorded mean can reflect
more failures.

``` r

bench$method <- factor(
  bench$method,
  levels = c("cg_no", "cg_yes", "lbfgs_no", "lbfgs_yes")
)

table(bench$method)
#> 
#>     cg_no    cg_yes  lbfgs_no lbfgs_yes 
#>       500       500       500       500
```

The reference level is `cg_no` (conjugate gradient without rotation
removal), against which all other methods are compared.

## Validate the data

``` r

bc_validate(
  bench,
  count_col  = "pes_calls",
  method_col = "method",
  system_col = "system_id"
)
```

## Simple model with bc_fit()

For a first pass, you can use
[`bc_fit()`](https://haozeke.github.io/bayescomp/reference/bc_fit.md)
with the count response:

``` r

dir.create("models", showWarnings = FALSE)
fit_simple <- bc_fit(
  bench,
  response    = "pes_calls",
  method_col  = "method",
  system_col  = "system_id",
  model_shape = TRUE,
  file        = "models/idrot_simple"
)

bc_summarize_effects(fit_simple)
```

This fit estimates the percentage change in the expected count for each
alternative relative to `cg_no`. The next fit instead names each factor
and their interaction.

## Factorial design with bc_fit_design()

First, create the factorial columns from the method labels:

``` r

bench <- bench %>%
  mutate(
    optimizer = factor(
      ifelse(grepl("^cg", method), "CG", "LBFGS"),
      levels = c("CG", "LBFGS")
    ),
    rotation_removal = factor(
      ifelse(grepl("_yes$", method), "yes", "no"),
      levels = c("no", "yes")
    )
  )
```

Now specify the interaction formula using
[`brms::bf()`](https://paulbuerkner.com/brms/reference/brmsformula.html):

``` r

library(brms)

design_formula <- bf(
  pes_calls ~ optimizer * rotation_removal + (1 | system_id)
)

fit_design <- bc_fit_design(
  bench,
  formula = design_formula,
  family  = negbinomial(link = "log"),
  file    = "models/idrot_design"
)
```

With the levels above, the coefficient for rotation removal measures its
effect with CG on the log scale. The interaction coefficient measures
how much that log effect changes with L-BFGS. Inspect the coefficient
table for the interaction. The method summary looks for main effects
that start with the method column name.

``` r

brms::fixef(fit_design)
bc_summarize_effects(fit_design, method_col = "optimizer")
```

## Nested random effects

The dimer data has a hierarchical grouping structure: each molecule
(`mol_id`) is tested in two spin states (`spin`), creating the
`system_id = mol_id:spin` compound key. You can model this explicitly:

``` r

nested_formula <- bf(
  pes_calls ~ optimizer * rotation_removal + (1 | mol_id) + (1 | mol_id:spin)
)

fit_nested <- bc_fit_design(
  bench,
  formula = nested_formula,
  family  = negbinomial(link = "log"),
  file    = "models/idrot_nested"
)
```

This partitions the variation between molecules and between spin states
within a molecule. Inspect the diagnostics before interpreting the
variance components.

``` r

check <- bc_check_convergence(fit_nested)
check$problems
```

For example, a bulk effective sample size below 400 for
`sd_mol_id__Intercept` warns that the chains supply too little
information about the spread between molecules. Resolve any sampling
problems before comparing predictions with
[`bc_loo_compare()`](https://haozeke.github.io/bayescomp/reference/bc_loo_compare.md).

## Fitting a suite of models

The negative binomial model accepts zero counts. A Gamma model needs
strictly positive times. Set `time_col = NULL` for this file to fit
counts and success on the same 2,000 rows. A count slope describes a log
ratio of expected recorded calls. A success slope describes a log odds
ratio.

``` r

bench$success_bin <- as.integer(as.logical(bench$success))
stopifnot(!anyNA(bench$success_bin))

suite <- bc_fit_suite(
  bench,
  count_col   = "pes_calls",
  time_col    = NULL,
  success_col = "success_bin",
  method_col  = "method",
  system_col  = "system_id",
  file_prefix = "models/idrot_suite"
)

names(suite)
```

The two list entries identify the fitted responses.

    [1] "count" "success"

Each entry is a `brmsfit` object. Inspect both sets of effects.

``` r

lapply(suite, bc_summarize_effects)
```

### Check elapsed times before fitting

With a separate table of measured times for every attempt, check the
values before requesting a Gamma model. The function below keeps the
same method and system columns. It uses a separate cache prefix for the
new measurements.

``` r

fit_elapsed <- function(timed) {
  stopifnot(is.numeric(timed$tot_time), length(timed$tot_time) > 0L,
            all(is.finite(timed$tot_time)), all(timed$tot_time > 0))
  bc_fit_suite(
    timed, count_col = NULL, time_col = "tot_time", success_col = NULL,
    method_col = "method", system_col = "system_id",
    file_prefix = "models/idrot_measured"
  )
}

sum(bench$tot_time <= 0)
#> [1] 94
```

The check finds 94 nonpositive values in the supplied data. Call
`fit_elapsed(timed)$time` only with complete, positive measurements.
Restricting the file to successes would answer a different question
about time conditional on success.

## Pairwise contrasts

[`bc_pairwise_contrasts()`](https://haozeke.github.io/bayescomp/reference/bc_pairwise_contrasts.md)
uses `marginaleffects` and `collapse`. Use
`install.packages(c("marginaleffects", "collapse"))` if needed. With
`cg_no` as the first factor level, the default comparison gives three
rows, one for each other level against `cg_no`.

``` r

contrasts <- bc_pairwise_contrasts(suite$count, method_col = "method")
print(contrasts)
```

Read the sign in the order shown by the `contrast` column. For
`cg_yes - cg_no`, a negative value means fewer expected calls with
rotation removal. The result is a difference in expected calls. The
effect summary for the log-link model reports a percentage change.

The `lower` and `upper` columns mark the ends of the credible interval.
If the interval covers zero, the posterior admits differences of either
sign. The table does not give a direct comparison of `lbfgs_yes` with
`lbfgs_no`.

## Plotting contrasts

The contrast plot is a horizontal pointrange chart with a vertical
dashed line at zero:

``` r

bc_plot_contrasts(contrasts)
```

## When to use bc_fit() vs bc_fit_design()

| Situation | Function |
|----|----|
| Two methods, simple comparison | [`bc_fit()`](https://haozeke.github.io/bayescomp/reference/bc_fit.md) |
| Two methods with spline covariate | [`bc_fit()`](https://haozeke.github.io/bayescomp/reference/bc_fit.md) |
| Three or more methods, no factorial | [`bc_fit()`](https://haozeke.github.io/bayescomp/reference/bc_fit.md) |
| Factorial design (optimizer x setting) | [`bc_fit_design()`](https://haozeke.github.io/bayescomp/reference/bc_fit_design.md) |
| Custom random effects structure | [`bc_fit_design()`](https://haozeke.github.io/bayescomp/reference/bc_fit_design.md) |
| Interaction terms | [`bc_fit_design()`](https://haozeke.github.io/bayescomp/reference/bc_fit_design.md) |

[`bc_fit()`](https://haozeke.github.io/bayescomp/reference/bc_fit.md)
constructs the formula for you from column names.
[`bc_fit_design()`](https://haozeke.github.io/bayescomp/reference/bc_fit_design.md)
gives you full control over the brms formula while still providing
bayescomp defaults for priors, diagnostics, and backends.

## Summary

Key bayescomp functions demonstrated in this vignette:

- [`bc_read_benchmark()`](https://haozeke.github.io/bayescomp/reference/bc_read_benchmark.md)
  with `format = "long"` for pre-pivoted data
- [`bc_validate()`](https://haozeke.github.io/bayescomp/reference/bc_validate.md)
  to check data structure before fitting
- [`bc_fit_design()`](https://haozeke.github.io/bayescomp/reference/bc_fit_design.md)
  with
  [`brms::bf()`](https://paulbuerkner.com/brms/reference/brmsformula.html)
  for factorial interaction models
- [`bc_fit_suite()`](https://haozeke.github.io/bayescomp/reference/bc_fit_suite.md)
  to fit counts and success on the same rows
- [`bc_pairwise_contrasts()`](https://haozeke.github.io/bayescomp/reference/bc_pairwise_contrasts.md)
  for comparisons with the reference method
- [`bc_plot_contrasts()`](https://haozeke.github.io/bayescomp/reference/bc_plot_contrasts.md)
  for visualizing pairwise differences

[Org source for this
guide](https://github.com/HaoZeke/bayescomp/blob/main/org/dimer-case-study.org)
