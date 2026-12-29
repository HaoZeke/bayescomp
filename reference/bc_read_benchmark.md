# Read and validate benchmark data

Reads a CSV file containing benchmark results for two or more
computational methods. Supports wide format (one row per system,
method-specific columns with suffixes) and long format (one row per
system-method observation).

## Usage

``` r
bc_read_benchmark(
  path,
  format = c("wide", "long"),
  method_suffixes = NULL,
  system_col = "System",
  count_col = "Calls",
  time_col = NULL,
  success_col = NULL
)
```

## Arguments

- path:

  Path to CSV file.

- format:

  One of `"wide"` or `"long"`.

- method_suffixes:

  Character vector of method suffixes for wide format (e.g.,
  `c("CINEB", "OCINEB")`). Required when `format = "wide"`.

- system_col:

  Name of the system/test-problem column.

- count_col:

  Name or prefix of count column(s) (e.g., `"Calls"`).

- time_col:

  Name or prefix of time column(s) (optional).

- success_col:

  Name or prefix of success/termination column(s) (optional).

## Value

A tibble with the system column converted to a factor. In wide format
the method suffixes stay on the columns.
[`bc_pivot_long()`](https://haozeke.github.io/bayescomp/reference/bc_pivot_long.md)
uses the stored column prefixes to identify counts, timings and
outcomes.

## See also

Other data-prep:
[`bc_filter_matching()`](https://haozeke.github.io/bayescomp/reference/bc_filter_matching.md),
[`bc_pivot_long()`](https://haozeke.github.io/bayescomp/reference/bc_pivot_long.md),
[`bc_validate()`](https://haozeke.github.io/bayescomp/reference/bc_validate.md)

## Examples

``` r
path <- system.file("extdata", "baker_bench.csv", package = "bayescomp",
                    mustWork = TRUE)
raw <- bc_read_benchmark(path, method_suffixes = c("CINEB", "MMF"),
                         success_col = "Term")
# The two counts belong to the same system, 01_hcn.
raw[1, c("System", "Calls_CINEB", "Calls_MMF")]
#> # A tibble: 1 × 3
#>   System Calls_CINEB Calls_MMF
#>   <fct>        <int>     <int>
#> 1 01_hcn         754       163
```
