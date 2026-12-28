# bayescomp

<!-- badges: start -->
[![R-CMD-check](https://github.com/HaoZeke/bayescomp/actions/workflows/R-CMD-check.yaml/badge.svg)](https://github.com/HaoZeke/bayescomp/actions/workflows/R-CMD-check.yaml)
[![pkgcheck](https://github.com/HaoZeke/bayescomp/actions/workflows/pkgcheck.yaml/badge.svg)](https://github.com/HaoZeke/bayescomp/actions/workflows/pkgcheck.yaml)
[![Lifecycle: experimental](https://img.shields.io/badge/lifecycle-experimental-orange.svg)](https://lifecycle.r-lib.org/articles/stages.html#experimental)
[![Codecov](https://codecov.io/gh/HaoZeke/bayescomp/branch/main/graph/badge.svg)](https://app.codecov.io/gh/HaoZeke/bayescomp)
[![Project Status: WIP](https://www.repostatus.org/badges/latest/wip.svg)](https://www.repostatus.org/#wip)
<!-- badges: end -->

On the HCN system in the Baker benchmark, CI-NEB took 754 evaluations
and OCI-NEB took 163. Does the difference hold across all 24 systems?
A difficult system can cost both methods more evaluations. bayescomp
keeps the two counts together and fits a separate intercept for each
system in a hierarchical model.

## Installation

``` r
# install.packages("remotes")
remotes::install_github("HaoZeke/bayescomp")
```

## Inspect the pairs

The package includes the CSV. You can inspect the counts and plot the
pairs before compiling a model. The file calls OCI-NEB `MMF`.

``` r
library(bayescomp)

path <- system.file("extdata", "baker_bench.csv", package = "bayescomp",
                    mustWork = TRUE)
raw <- bc_read_benchmark(path, method_suffixes = c("CINEB", "MMF"),
                         success_col = "Term")
long <- bc_pivot_long(raw, method_pattern = "_(CINEB|MMF)$",
                      method_levels = c("CINEB", "MMF"))

long[long$system_id == "01_hcn", c("method", "count", "success")]
stopifnot(nrow(long) == 48L, all(table(long$system_id, long$method) == 1L),
          all(long$success))
bc_plot_dumbbell(long)
```

Each system contributes one run per method. All 48 runs succeeded.
The CSV contains no elapsed times, so the counts cannot tell you which
method took less time.

## Fit a count model

bayescomp uses [brms](https://paulbuerkner.com/brms/). With [cmdstanr](https://mc-stan.org/cmdstanr/) installed, check that
`cmdstanr::cmdstan_version()` returns a version. Without cmdstanr the
fit uses rstan. Both backends need a C++ compiler. To choose rstan
explicitly, pass `backend = "rstan"` to `bc_fit()`.

``` r
model <- bc_fit(long, response = "count")
bc_report(model)
bc_plot_conditional(model, effects = "method")
```

The first method level makes CI-NEB the reference. A count ratio below
one favours OCI-NEB. Read the interval alongside the estimate. The
report also shows convergence and leave-one-out diagnostics.

## Try a known effect

Generate a second data set where the expected count for the second
method is half that of the first. The sample of 20 systems varies around
that ratio. Compare the fit with the value you supplied.

``` r
sim <- bc_simulate_benchmark(n_systems = 20, n_methods = 2,
                             true_effect = log(0.5))
bc_plot_cactus(sim)
fit <- bc_fit(sim, response = "count")
bc_report(fit)
```

## Guides

- [Getting started](https://haozeke.github.io/bayescomp/articles/bayescomp.html) covers the Baker data and the seven targets in the analysis pipeline.
- [NEB case study](https://haozeke.github.io/bayescomp/articles/neb-case-study.html) compares transition paths.
- [Dimer rotation case study](https://haozeke.github.io/bayescomp/articles/dimer-case-study.html) includes elapsed times.
- [Model selection](https://haozeke.github.io/bayescomp/articles/model-selection.html) explains how to choose a family for counts, times, binary outcomes and signed errors.

## License

GPL (\>= 3)
