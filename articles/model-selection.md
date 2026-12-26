# Model Selection and Prior Sensitivity

## Overview

How does the estimated effect of a method change when you vary the
sampling distribution or the priors? Start with simulated counts so you
know the effect used to generate the data. Inspect the response, compare
models for the same observation and check whether changing the prior
changes the decision.

## Setup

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

We use simulated data so that the ground truth is known. We can check
how closely the fitted effects recover that value.

``` r

set.seed(42)

sim_count <- bc_simulate_benchmark(
  n_systems   = 30,
  n_methods   = 2,
  true_effect = log(0.6),
  family      = "negbinomial",
  shape       = 5,
  intercept   = log(500),
  system_sd   = 0.4
)

head(sim_count)
#> # A tibble: 6 × 3
#>   system_id method   count
#>   <fct>     <fct>    <dbl>
#> 1 sys_01    method_1   976
#> 2 sys_02    method_1   541
#> 3 sys_03    method_1   346
#> 4 sys_04    method_1   740
#> 5 sys_05    method_1   572
#> 6 sys_06    method_1   435
```

The true effect is `log(0.6)`, corresponding to a 40% reduction in
counts for `method_2` relative to `method_1`. The simulation uses a
shape of 5 and a baseline mean of 500 at a system effect of zero.

## How bc_suggest_family() works

[`bc_suggest_family()`](https://haozeke.github.io/bayescomp/reference/bc_suggest_family.md)
first checks for binary data, then for counts, then for positive
continuous values. For example, a vector of zeros and ones takes the
binary branch. When the measurements have been rounded, check that the
suggestion still matches what was recorded.

| Data pattern                     | Suggested family  | Link     |
|----------------------------------|-------------------|----------|
| Non-negative integers            | Negative binomial | log      |
| Strictly positive continuous     | Gamma             | log      |
| Binary (0/1 or TRUE/FALSE)       | Bernoulli         | logit    |
| Real-valued (includes negatives) | Student-t         | identity |

``` r

bc_suggest_family(sim_count$count)
#> ℹ Count data detected. Using negative binomial (log link).
#> ℹ Gaussian models produce misleading results for count data.
#> ℹ Variance = 108909.5, mean = 475.3.
#> 
#> Family: negbinomial 
#> Link function: log
```

The simulated response contains non-negative integer counts. The
function suggests a negative binomial model with a log link. The sample
variance includes variation between systems. To assess whether a Poisson
model captures the remaining variation, compare predictions after
accounting for method and system.

### Why not Gaussian?

A common mistake is modelling counts or positive-only data with a
Gaussian family.
[`bc_suggest_family()`](https://haozeke.github.io/bayescomp/reference/bc_suggest_family.md)
warns against this:

``` r

bc_suggest_family(sim_count$count, type = "gaussian")
#> Warning: ! Data looks like non-negative integer counts.
#> ℹ Gaussian models produce misleading results for count data.
#> ℹ Consider `type = "count"` (negative binomial) instead.
#> 
#> Family: gaussian 
#> Link function: identity
```

    ! Data looks like non-negative integer counts.
    i Gaussian models produce misleading results for count data.
    i Consider `type = "count"` (negative binomial) instead.

A Gaussian model with an identity link can predict negative values. It
also assigns density across the real line, while a count model assigns
probabilities to integers.

## Compare models on the same scale

The following fits illustrate a trap in leave-one-out comparison.
[`bc_loo_compare()`](https://haozeke.github.io/bayescomp/reference/bc_loo_compare.md)
can produce a table for these two models. Their raw log scores use
different units, so the order of the rows cannot settle which model
predicts counts better. See the [cross-validation
FAQ](https://mc-stan.org/loo/articles/online-only/faq.html) on comparing
response distributions.

``` r

dir.create("models", showWarnings = FALSE)
fit_nb <- bc_fit(
  sim_count,
  response = "count",
  family   = brms::negbinomial(link = "log"),
  file     = "models/sim_nb"
)

fit_gaussian <- bc_fit(
  sim_count,
  response = "count",
  family   = brms::brmsfamily("gaussian", link = "identity"),
  file     = "models/sim_gaussian"
)

bc_check_convergence(fit_gaussian)$problems
bc_loo_compare(fit_nb, fit_gaussian, model_names = c("NegBin", "Gaussian"))
```

Read the Gaussian fit as a diagnostic example. If the intercept or
residual scale fails the Rhat or effective sample size check, its
posterior estimates are unreliable. A high Pareto k also warns that an
observation has too much influence for the approximate score to be
trusted. Leave that fit out of decisions about the count models.

### Poisson and negative binomial counts

Both of the following count models assign probabilities to the same
observations. Reuse the negative binomial fit and pass a Poisson family
to [`bc_fit()`](https://haozeke.github.io/bayescomp/reference/bc_fit.md)
for the second fit.

``` r

fit_pois <- bc_fit(
  sim_count,
  response = "count",
  family   = stats::poisson(link = "log"),
  file     = "models/sim_poisson"
)

bc_loo_compare(fit_nb, fit_pois, model_names = c("NegBin", "Poisson"))
```

`elpd_diff` is the estimated difference in expected log predictive
density from the first model in the table. The leading row has
difference zero. Use `se_diff` to judge how precisely the data
distinguish the two scores. Check the Pareto diagnostics before taking a
ranking at face value.

For a negative binomial mean `mu` and shape `phi`, the conditional
variance is `mu + mu^2 / phi`. Compare `mu / phi` with one to see how
large the extra term is relative to the Poisson variance. There is no
single shape threshold that works for all means.

## Prior sensitivity analysis

bayescomp uses weakly informative priors by default. The key priors are:

| Parameter class       | Default prior          | Role                         |
|-----------------------|------------------------|------------------------------|
| Fixed effects         | `normal(0, 1)`         | Method effects (log scale)   |
| Random effects        | `exponential(1)`       | System-level SD              |
| Intercept             | `student_t(3, 0, 2.5)` | Baseline log-count           |
| Shape in Gamma models | `gamma(0.01, 0.01)`    | Dispersion for elapsed times |

The negative binomial fit here has a single shape parameter with the
brms prior. Use `brms::prior_summary(fit_nb)` to inspect the fitted
specification. With a shape submodel, bayescomp sets a `normal(0, 0.5)`
prior on its population slopes.

To check sensitivity, refit the model with tighter and wider priors on
the fixed effects:

``` r

library(brms)

# Tighter priors (more regularization)
priors_tight <- c(
  prior(normal(0, 0.5), class = "b"),
  prior(exponential(1), class = "sd"),
  prior(student_t(3, 0, 2.5), class = "Intercept")
)

# Wider priors (less regularization)
priors_wide <- c(
  prior(normal(0, 2), class = "b"),
  prior(exponential(1), class = "sd"),
  prior(student_t(3, 0, 2.5), class = "Intercept")
)

fit_default <- bc_fit(sim_count, response = "count", file = "models/sim_default")

fit_tight <- bc_fit(
  sim_count,
  response = "count",
  prior    = priors_tight,
  file     = "models/sim_tight"
)

fit_wide <- bc_fit(
  sim_count,
  response = "count",
  prior    = priors_wide,
  file     = "models/sim_wide"
)
```

Compare the effect estimates across prior specifications:

``` r

bind_rows(
  bc_summarize_effects(fit_default) %>% mutate(prior = "default (sd=1)"),
  bc_summarize_effects(fit_tight)   %>% mutate(prior = "tight (sd=0.5)"),
  bc_summarize_effects(fit_wide)    %>% mutate(prior = "wide (sd=2)")
) %>%
  filter(grepl("Percentage", effect_type)) %>%
  select(prior, median, lower, upper)
```

The simulation sets the count ratio to 0.6, a change of -40%. Read the
three medians and both interval endpoints. Record how far they move as
the prior changes. A shift that crosses a threshold you use to choose a
method can matter even when the intervals overlap.

Compare the predictions separately.

``` r

bc_loo_compare(
  fit_default, fit_tight, fit_wide,
  model_names = c("default", "tight", "wide")
)
```

A similar predictive score can accompany different effect estimates.
Report both the predictive comparison and the prior sensitivity.

## When to use Student-t vs Gaussian

Some benchmark responses are real-valued (e.g., energy differences,
barrier errors). These can be negative, so the log link families (NB,
Gamma) do not apply.

``` r

sim_real <- bc_simulate_benchmark(
  n_systems   = 30,
  n_methods   = 2,
  true_effect = -0.5,
  family      = "student",
  intercept   = 0,
  system_sd   = 0.3,
  sigma       = 1
)

head(sim_real)
#> # A tibble: 6 × 3
#>   system_id method    value
#>   <fct>     <fct>     <dbl>
#> 1 sys_01    method_1  0.819
#> 2 sys_02    method_1  1.31 
#> 3 sys_03    method_1 -1.16 
#> 4 sys_04    method_1 -0.700
#> 5 sys_05    method_1  0.517
#> 6 sys_06    method_1 -1.86
```

``` r

bc_suggest_family(sim_real$value)
#> ℹ Real-valued data with negatives detected. Using Student-t (identity link).
#> ℹ Student-t is robust to outliers compared to Gaussian.
#> 
#> Family: student 
#> Link function: identity
```

    i Real-valued data with negatives detected. Using Student-t (identity link).
    i Student-t is robust to outliers compared to Gaussian.

The Student-t distribution allows heavier tails than a Gaussian. The fit
estimates the degrees of freedom `nu`. Large values bring the
distribution closer to a Gaussian. Compare the two fits on the same
signed observations.

``` r

fit_student <- bc_fit(
  sim_real,
  response = "value",
  family   = brms::student(link = "identity"),
  file     = "models/sim_student"
)

fit_gauss <- bc_fit(
  sim_real,
  response = "value",
  family   = brms::brmsfamily("gaussian", link = "identity"),
  file     = "models/sim_gauss"
)

bc_loo_compare(fit_student, fit_gauss, model_names = c("Student-t", "Gaussian"))
```

Compare the difference in scores with its standard error and inspect
predictive checks for extreme observations.

## Summary of family selection guidelines

| Response type | First choice | Alternative | Avoid |
|----|----|----|----|
| Integer counts (\>= 0) | Negative binomial | Poisson (low OD) | Gaussian |
| Positive continuous (time) | Gamma | Log-normal | Gaussian |
| Binary (success/failure) | Bernoulli | – | – |
| Real-valued (signed) | Student-t | Gaussian (no OL) | Log-link families |

OD = overdispersion. OL = outliers.

## Workflow checklist

1.  Call
    [`bc_suggest_family()`](https://haozeke.github.io/bayescomp/reference/bc_suggest_family.md)
    on your response vector to get the recommended family
2.  Fit the recommended model with
    [`bc_fit()`](https://haozeke.github.io/bayescomp/reference/bc_fit.md)
3.  If you suspect an alternative family might work, fit it too
4.  Compare models with
    [`bc_loo_compare()`](https://haozeke.github.io/bayescomp/reference/bc_loo_compare.md)
    on the same observations and the same scale. Inspect the uncertainty
    of the difference.
5.  Refit with fixed-effect prior standard deviations of 0.5, 1 and 2.
6.  Verify that the effect estimate and credible interval do not shift
    substantially across prior specifications
7.  Report the preferred model, its LOO-CV, and any prior sensitivity
    findings

[Org source for this
guide](https://github.com/HaoZeke/bayescomp/blob/main/org/model-selection.org)
