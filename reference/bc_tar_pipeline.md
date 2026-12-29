# Create a targets-compatible benchmark analysis pipeline

Define the analysis in `_targets.R` with both targets and bayescomp
attached. Inspect the commands with
[`targets::tar_manifest()`](https://docs.ropensci.org/targets/reference/tar_manifest.html).
Fitting starts when you run
[`targets::tar_make()`](https://docs.ropensci.org/targets/reference/tar_make.html).

## Usage

``` r
bc_tar_pipeline(
  data_path,
  method_suffixes,
  method_levels = method_suffixes,
  method_pattern = NULL,
  response = "count",
  system_col = "System",
  count_col = "Calls",
  time_col = NULL,
  success_col = NULL,
  spline_by_method = NULL,
  model_shape = FALSE,
  output_dir = "figures",
  model_file = "data/models/bayescomp_model",
  ...
)
```

## Arguments

- data_path:

  Path to benchmark CSV file.

- method_suffixes:

  Character vector of method suffixes for wide format.

- method_levels:

  Factor levels for method column.

- method_pattern:

  Regex for pivot_longer.

- response:

  Response variable name after pivoting.

- system_col:

  System column name in raw data.

- count_col:

  Count column prefix in raw data.

- time_col:

  Time column prefix (optional).

- success_col:

  Success/termination column prefix (optional).

- spline_by_method:

  Covariate for method-varying spline (optional).

- model_shape:

  Model dispersion by method?

- output_dir:

  Unused. The pipeline creates no figure files.

- model_file:

  Cache path for the fitted model. Choose a fresh path for changed data
  or model settings. Use `NULL` to store the fit only in targets.

- ...:

  Unused. Use
  [`bc_fit()`](https://haozeke.github.io/bayescomp/reference/bc_fit.md)
  directly for additional fit arguments.

## Value

A list of seven targets for the raw and long tables, model fit,
convergence check, leave-one-out analysis, effect summary and effect
table. Requires the targets package.

## Examples

``` r
if (requireNamespace("targets", quietly = TRUE)) {
  path <- system.file("extdata", "baker_bench.csv", package = "bayescomp",
                      mustWork = TRUE)
  plan <- bc_tar_pipeline(path, method_suffixes = c("CINEB", "MMF"),
                          response = "count", success_col = "Term")
  length(plan)
}
#> [1] 7
```
