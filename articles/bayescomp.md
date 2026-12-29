# Getting Started with bayescomp

## Compare two methods on the same systems

How many evaluations does each method need to find a transition state?
Start with the 24 systems in the Baker benchmark. Keep the two
measurements on each system together, fit the counts and inspect the
uncertainty in the difference between methods.

The data steps need bayescomp and dplyr. For the fits below, install
cmdstanr and configure CmdStan. Check that `cmdstanr::cmdstan_version()`
returns a version before running the sampling blocks. The package uses
rstan when cmdstanr is absent. That backend compiles models with a C++
compiler and the headers in BH and RcppEigen. Some binary installations
of rstan omit the headers. If the first fit reports missing Boost or
Eigen, run `install.packages(c("BH", "RcppEigen"))` and restart R before
trying the fit again.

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

## Step 1. Read the data

The package ships a CSV with one row per system and 13 columns.
`Calls_CINEB` counts the evaluations for CI-NEB. The file uses `MMF` for
OCI-NEB, so its counts are in `Calls_MMF`.

``` r

path <- system.file("extdata", "baker_bench.csv", package = "bayescomp")

bench_raw <- bc_read_benchmark(
  path,
  format         = "wide",
  method_suffixes = c("CINEB", "MMF"),
  system_col     = "System",
  count_col      = "Calls",
  time_col       = "Time",
  success_col    = "Term"
)

dim(bench_raw)
#> [1] 24 13
names(bench_raw)
#>  [1] "System"                "Reaction"              "Formula"              
#>  [4] "N_Atoms"               "Total_Mass"            "RMSD_Init_Final_CINEB"
#>  [7] "RMSD_Init_Final_MMF"   "Calls_CINEB"           "Time_CINEB"           
#> [10] "Term_CINEB"            "Calls_MMF"             "Time_MMF"             
#> [13] "Term_MMF"
```

[`bc_read_benchmark()`](https://haozeke.github.io/bayescomp/reference/bc_read_benchmark.md)
reads the CSV, converts the system column to a factor, and attaches
metadata attributes that downstream functions use automatically.

## Step 2. Pivot to long format

Most statistical models expect one observation per row.
[`bc_pivot_long()`](https://haozeke.github.io/bayescomp/reference/bc_pivot_long.md)
reshapes the wide data so that each system-method pair becomes its own
row.

``` r

bench_long <- bc_pivot_long(
  bench_raw,
  method_pattern = "_(CINEB|MMF)$",
  method_levels  = c("CINEB", "MMF"),
  count_col      = "count",
  time_col       = "time",
  success_col    = "success",
  success_value  = "GOOD"
)

head(bench_long)
#> # A tibble: 6 × 11
#>   system_id Reaction     Formula N_Atoms Total_Mass method RMSD_Init_Final count
#>   <fct>     <chr>        <chr>     <int>      <dbl> <fct>            <dbl> <int>
#> 1 01_hcn    bold('01:')… CHN           3       27.0 CINEB            0.136   754
#> 2 01_hcn    bold('01:')… CHN           3       27.0 MMF              0.136   163
#> 3 02_hcch   bold('02:')… C2H2          4       26.0 CINEB            0.344   258
#> 4 02_hcch   bold('02:')… C2H2          4       26.0 MMF              0.344   180
#> 5 03_h2co   bold('03:')… CH2O          4       30.0 CINEB            0.314   706
#> 6 03_h2co   bold('03:')… CH2O          4       30.0 MMF              0.314   386
#> # ℹ 3 more variables: time <lgl>, term_reason <chr>, success <lgl>
```

The `method_levels` argument controls factor ordering. The first level
(`"CINEB"`) becomes the reference method in the model, so all treatment
effects are reported relative to CI-NEB.

You can inspect the structure to make sure it looks right:

``` r

str(bench_long[, c("system_id", "method", "count", "time", "success")])
#> tibble [48 × 5] (S3: tbl_df/tbl/data.frame)
#>  $ system_id: Factor w/ 24 levels "01_hcn","02_hcch",..: 1 1 2 2 3 3 4 4 5 5 ...
#>  $ method   : Factor w/ 2 levels "CINEB","MMF": 1 2 1 2 1 2 1 2 1 2 ...
#>  $ count    : int [1:48] 754 163 258 180 706 386 250 86 178 88 ...
#>  $ time     : logi [1:48] NA NA NA NA NA NA ...
#>  $ success  : logi [1:48] TRUE TRUE TRUE TRUE TRUE TRUE ...
```

Check that the table has 48 observations, two per system. The first pair
has 754 and 163 calls. All 48 runs terminated with `GOOD`. Both time
columns in the distributed CSV are empty, so `time` contains only
missing values. This example measures evaluation counts. The dimer
rotation example includes elapsed times.

## Step 3. Fit the model

[`bc_fit()`](https://haozeke.github.io/bayescomp/reference/bc_fit.md)
selects the response family automatically (negative binomial for integer
counts, Gamma for positive continuous times, Bernoulli for binary
success). It sets weakly informative priors and runs four MCMC chains
via cmdstanr.

The count model groups observations by system.

    count ~ method + (1 | system_id)

This is a generalized linear mixed model with a fixed effect for method
and a random intercept per test system, accounting for the fact that
some reactions are inherently harder than others.

``` r

dir.create("models", showWarnings = FALSE)
fit_count <- bc_fit(
  bench_long,
  response  = "count",
  model_shape = TRUE,
  file      = "models/baker_count"
)
```

Setting `model_shape = TRUE` adds a shape submodel (`shape ~ method`) so
that the dispersion parameter can differ between CI-NEB and OCI-NEB.
This is important because one method may produce more variable call
counts than the other.

The fit is saved as `models/baker_count.rds`. Choose a new file name
when changing the data, formula or priors to avoid loading an old fit.

The example below used brms 2.23.0 and CmdStan 2.40.0 with the package
defaults of four chains, 4,000 iterations per chain, 1,000 warm-up
iterations and seed 1995. The fitted parameters passed the package’s
convergence checks. Inspect `bc_check_convergence(fit_count)` on your
own run before interpreting the effect.

## Step 4. Summarize effects

[`bc_summarize_effects()`](https://haozeke.github.io/bayescomp/reference/bc_summarize_effects.md)
extracts the posterior distribution of the method effect and converts it
to interpretable quantities: a multiplicative factor and a percentage
change on the response scale.

``` r

effects <- bc_summarize_effects(fit_count)
print(effects)
```

The row named `Multiplicative Factor (MMF)` gives the ratio of expected
call counts. A ratio of one would mean equal expected counts. For this
fit the posterior median ratio was 0.41. The 95% credible interval ran
from 0.34 to 0.50.

The percentage change is 100 times the difference between the ratio and
one. Use
[`bc_effect_table()`](https://haozeke.github.io/bayescomp/reference/bc_effect_table.md)
to see both quantities with their intervals.

``` r

bc_effect_table(fit_count)
```

    # A tibble: 3 x 3
      Effect                       Median   95% CrI
    1 Expected Response (Baseline) 527.23   [420.38, 662.65]
    2 Multiplicative Factor (MMF)  0.41     [0.34, 0.50]
    3 Percentage Change (MMF)      -58.9%   [-65.9%, -50.2%]

## Step 5. Plot conditional effects

Give each method a colour once. The first two entries in
`bc_colors_discrete` are coral and sky. Choose them by name from
`bc_colors` and label them with the two method names. If a plot puts MMF
first, it still gets sky blue.

``` r

method_colors <- stats::setNames(unname(bc_colors[c("coral", "sky")]),
                                  c("CINEB", "MMF"))
method_colors[c("MMF", "CINEB")]
#>       MMF     CINEB 
#> "#1E88E5" "#FF655D"
```

[`bc_plot_conditional()`](https://haozeke.github.io/bayescomp/reference/bc_plot_conditional.md)
draws the predicted counts over the observations.

``` r

bc_plot_conditional(
  fit_count,
  colors       = method_colors,
  effects      = "method",
  data         = bench_long,
  response_col = "count",
  log_y        = TRUE
)
```

Each large point marks the posterior median of the expected count. The
vertical line spans its 95% credible interval. The smaller points are
the counts for individual systems. Equal distances on the log axis
represent equal ratios.

## Adding covariates

`RMSD_Init_Final` measures the displacement between the reactant and
product geometries. Fit a separate smooth curve for each method to see
how the predicted call counts vary with displacement.

``` r

fit_spline <- bc_fit(
  bench_long,
  response         = "count",
  spline_by_method = "RMSD_Init_Final",
  model_shape      = TRUE,
  file             = "models/baker_count_spline"
)
```

This adds `s(RMSD_Init_Final, by = method, k = 3)` to the formula,
letting each method have its own smooth relationship with the covariate.
The conditional effects plot then shows predicted counts as a function
of RMSD, coloured by method.

``` r

bc_plot_conditional(
  fit_spline,
  colors       = method_colors,
  effects      = "RMSD_Init_Final:method",
  data         = bench_long,
  response_col = "count",
  log_y        = TRUE
)
```

## Using a targets pipeline

Run this pipeline from the project root. Save the code in `_targets.R`
and create the directory `data/models` for the fitted model. The data
path below is relative to the source checkout. In another project, use
`system.file("extdata", "baker_bench.csv", package = "bayescomp")`.

``` r

library(targets)
library(bayescomp)

list(
  bc_tar_pipeline(
    data_path       = "inst/extdata/baker_bench.csv",
    method_suffixes = c("CINEB", "MMF"),
    method_levels   = c("CINEB", "MMF"),
    response        = "count",
    system_col      = "System",
    count_col       = "Calls",
    time_col        = "Time",
    success_col     = "Term",
    model_shape     = FALSE,
    model_file      = "data/models/baker_count"
  )
)
```

Run
[`targets::tar_manifest()`](https://docs.ropensci.org/targets/reference/tar_manifest.html)
to inspect the seven commands before fitting. The first two targets,
`bench_raw` and `bench_long`, prepare the paired observations. Run
[`targets::tar_make()`](https://docs.ropensci.org/targets/reference/tar_make.html)
for the fit, its convergence and leave-one-out checks, and the two
effect summaries. If you replace the CSV at the same path, invalidate
`bench_raw` with `targets::tar_invalidate(bench_raw)` before running the
pipeline again. The read target takes a path string and cannot detect a
change in the file contents on its own.

The fitted model has a separate cache. By default, brms loads an
existing file even when the data have changed. Choose a new `model_file`
for each change to the data, formula or priors. Set `model_file = NULL`
to let targets alone store the fit.

Check the updated counts before fitting. Run these commands in the R
console from the directory that contains `_targets.R`.

``` r

targets::tar_make(names = bench_long)
pairs <- targets::tar_read(bench_long)
pairs[pairs$system_id == "01_hcn", c("method", "count")]
```

## Related guides

For the spline model and its diagnostics, the four-method benchmark and
prior sensitivity, open the corresponding guide in R.

- [`vignette("neb-case-study")`](https://haozeke.github.io/bayescomp/articles/neb-case-study.md)
  for full NEB analysis with diagnostics
- [`vignette("dimer-case-study")`](https://haozeke.github.io/bayescomp/articles/dimer-case-study.md)
  for multi-method comparison (\>2 methods)
- [`vignette("model-selection")`](https://haozeke.github.io/bayescomp/articles/model-selection.md)
  for family selection and prior sensitivity

[Org source for this
guide](https://github.com/HaoZeke/bayescomp/blob/main/org/bayescomp.org)
