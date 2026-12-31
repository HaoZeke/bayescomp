# Compare models via LOO-CV

Compares two or more fitted models using approximate leave-one-out
cross-validation via
[`loo::loo_compare()`](https://mc-stan.org/loo/reference/loo_compare.html).

## Usage

``` r
bc_loo_compare(..., model_names = NULL)
```

## Arguments

- ...:

  Two or more `brmsfit` objects, or a single named list of brmsfit
  objects.

- model_names:

  Optional character vector of model names. If `NULL`, uses the argument
  names or `"model_1"`, `"model_2"`, etc.

## Value

A tibble with columns: model, elpd_diff, se_diff.

## See also

Other diagnostics:
[`bc_check_convergence()`](https://haozeke.github.io/bayescomp/reference/bc_check_convergence.md),
[`bc_loo()`](https://haozeke.github.io/bayescomp/reference/bc_loo.md),
[`bc_pp_check()`](https://haozeke.github.io/bayescomp/reference/bc_pp_check.md),
[`bc_report()`](https://haozeke.github.io/bayescomp/reference/bc_report.md)

## Examples

``` r
# \donttest{
data <- bc_simulate_benchmark(n_systems = 20)
m1 <- bc_fit(data, response = "count", cores = 2)
#> cmdstanr not found, falling back to rstan backend.
#> ℹ Count data detected. Using negative binomial (log link).
#> ℹ Gaussian models produce misleading results for count data.
#> ℹ Variance = 50718.7, mean = 425.
#> Fitting negbinomial model with 4 chains x 4000 iterations...
#> Compiling Stan program...
#> Start sampling
#> in 1:  Elapsed Time: 0.341 seconds (Warm-up)
#> Chain 1:                0.661 seconds (Sampling)
#> Chain 1:                1.002 seconds (Total)
#> Chain 1: 
#> ✔ All convergence diagnostics passed (Rhat <= 1.01, ESS >= 400).
#> ℹ NB shape: 48 [21.3, 100.4] -- high overdispersion
m2 <- bc_fit(data, response = "count", model_shape = TRUE, cores = 2)
#> cmdstanr not found, falling back to rstan backend.
#> ℹ Count data detected. Using negative binomial (log link).
#> ℹ Gaussian models produce misleading results for count data.
#> ℹ Variance = 50718.7, mean = 425.
#> Fitting negbinomial model with 4 chains x 4000 iterations...
#> Compiling Stan program...
#> Error in compileCode(f, code, language = language, verbose = verbose): me/runner/work/_temp/Library/StanHeaders/include/src/stan/mcmc/hmc/hamiltonians/dense_e_metric.hpp:22:52:   required from ‘double stan::mcmc::dense_e_metric<Model, BaseRNG>::T(stan::mcmc::dense_e_point&) [with Model = model19c8546a193__namespace::model19c8546a193_; BaseRNG = boost::random::mixmax_engine<17, 36, 0>]’
#>    22 |     return 0.5 * z.p.transpose() * z.inv_e_metric_ * z.p;
#>       |            ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~^~~~~
#> /home/runner/work/_temp/Library/StanHeaders/include/src/stan/mcmc/hmc/hamiltonians/dense_e_metric.hpp:21:10:   required from here
#>    21 |   double T(dense_e_point& z) {
#>       |          ^
#> /home/runner/work/_temp/Library/RcppEigen/include/Eigen/src/Core/DenseCoeffsBase.h:62:7: warning: ignoring attributes on template argument ‘Eigen::internal::packet_traits<double>::type’ {aka ‘__m256d’} [-Wignored-attributes]
#>    62 |       PacketReturnType;
#>       |       ^~~~~~~~~~~~~~~~
#> make: *** [/opt/R/4.6.2/lib/R/etc/Makeconf:199: file19c8691fcd0c.o] Error 1
#> Error in sink(type = "output"): invalid connection
bc_loo_compare(m1, m2, model_names = c("fixed_shape", "varying_shape"))
#> Error: object 'm2' not found
# }
```
