#' @srrstats {G5.2b} The cases below match diagnostics for empty inputs,
#'   missing responses and single methods. test-models-validation.R
#'   checks model arguments. These checks match message fragments.
#' @srrstats {G5.9a} The first case adds a tenth of machine epsilon to
#'   each count and calls bc_validate(). Rounding can leave a count
#'   unchanged. The assertion covers validation only.
#' @srrstats {G5.9b} For seeds 100 and 200 the simulator keeps the same
#'   columns, row count and method levels while the sampled counts vary.
#'   This checks the data structure, without measuring sampler stability.
#' @srrstats {RE7.1} test-edge-cases.R checks family selection for five
#'   identical counts. The fits in test-recovery.R use stochastic outcomes.
#' @srrstats {RE7.1a} Fitting uses brms with fixed iteration counts. The
#'   recovery tests make no timing comparison with noiseless responses.

test_that("srr: trivial noise does not affect validation", {
  data <- bc_simulate_benchmark(n_systems = 5, n_methods = 2, seed = 99)
  # Add trivial noise at machine epsilon scale
  data$count <- data$count + .Machine$double.eps * 0.1
  # Should still pass validation (count is still numeric and positive)
  expect_silent(bc_validate(data))
})

test_that("srr: different seeds produce structurally consistent output", {
  d1 <- bc_simulate_benchmark(n_systems = 5, seed = 100)
  d2 <- bc_simulate_benchmark(n_systems = 5, seed = 200)
  # Structure identical, values differ

  expect_equal(names(d1), names(d2))
  expect_equal(nrow(d1), nrow(d2))
  expect_equal(levels(d1$method), levels(d2$method))
  # Values are different (stochastic)
  expect_false(all(d1$count == d2$count))
})

test_that("srr: zero-length data errors informatively", {
  # Zero rows with no factor levels -> single implicit level -> error
  empty <- data.frame(
    count = numeric(0),
    method = factor(),
    system_id = factor()
  )
  expect_error(bc_validate(empty), "at least 2 methods")
})

test_that("srr: all-NA response errors informatively", {
  data <- bc_simulate_benchmark(n_systems = 5, seed = 101)
  data$count <- NA_real_
  expect_error(bc_validate(data), "NA")
})

test_that("srr: single method errors informatively", {
  data <- data.frame(
    count = c(10, 20, 30),
    method = factor(rep("A", 3)),
    system_id = factor(c("s1", "s2", "s3"))
  )
  expect_error(bc_validate(data), "at least 2 methods")
})
