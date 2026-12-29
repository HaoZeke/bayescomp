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
#> Error in compileCode(f, code, language = language, verbose = verbose): me/runner/work/_temp/Library/StanHeaders/include/src/stan/mcmc/hmc/hamiltonians/dense_e_metric.hpp:22:52:   required from ‘double stan::mcmc::dense_e_metric<Model, BaseRNG>::T(stan::mcmc::dense_e_point&) [with Model = model1ab3eaec51c__namespace::model1ab3eaec51c_; BaseRNG = boost::random::mixmax_engine<17, 36, 0>]’
#>    22 |     return 0.5 * z.p.transpose() * z.inv_e_metric_ * z.p;
#>       |            ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~^~~~~
#> /home/runner/work/_temp/Library/StanHeaders/include/src/stan/mcmc/hmc/hamiltonians/dense_e_metric.hpp:21:10:   required from here
#>    21 |   double T(dense_e_point& z) {
#>       |          ^
#> /home/runner/work/_temp/Library/RcppEigen/include/Eigen/src/Core/DenseCoeffsBase.h:62:7: warning: ignoring attributes on template argument ‘Eigen::internal::packet_traits<double>::type’ {aka ‘__m256d’} [-Wignored-attributes]
#>    62 |       PacketReturnType;
#>       |       ^~~~~~~~~~~~~~~~
#> make: *** [/opt/R/4.6.2/lib/R/etc/Makeconf:199: file1ab36633ade2.o] Error 1
#> Error in sink(type = "output"): invalid connection
bc_plot_shape(model)
#> Error: object 'model' not found
# }
```
