#' @srrstats {BS4.3} bc_check_convergence() with configurable thresholds.
#' @srrstats {BS4.5} bc_check_convergence() warns on non-convergence.
#' @srrstats {BS5.3} bc_check_convergence() returns convergence statistics.
#' @srrstats {BS5.5} bc_check_convergence()$problems returns diagnostics.
#' @srrstats {RE3.0} bc_check_convergence() warns on non-convergence.
#' @srrstats {RE3.2} Default thresholds: max_rhat=1.01, min_ess=400.
#' @srrstats {RE3.3} bc_check_convergence() allows explicit threshold setting.
#' Check convergence diagnostics for a brmsfit
#'
#' Examines Rhat and effective sample size (ESS) for all parameters and
#' returns a structured summary with pass/fail flags.
#'
#' @param model A `brmsfit` object.
#' @param max_rhat Maximum acceptable Rhat (default 1.01).
#' @param min_ess Minimum acceptable bulk ESS (default 400).
#' @return A list with components:
#'   \describe{
#'     \item{passed}{Logical. `TRUE` if all diagnostics pass.}
#'     \item{summary}{Data frame from [posterior::summarise_draws()] with
#'       rhat, ess_bulk, ess_tail per parameter.}
#'     \item{max_rhat}{Observed maximum Rhat.}
#'     \item{min_ess}{Observed minimum bulk ESS.}
#'     \item{problems}{Character vector describing any issues.}
#'   }
#' @examples
#' \donttest{
#' model <- bc_fit(bc_simulate_benchmark(), response = "count", cores = 2)
#' bc_check_convergence(model)
#' }
#' @family diagnostics
#' @export
bc_check_convergence <- function(model, max_rhat = 1.01, min_ess = 400) {
  if (!inherits(model, "brmsfit")) {
    cli::cli_abort("{.arg model} must be a brmsfit object.")
  }

  summ <- posterior::summarise_draws(
    posterior::as_draws(model),
    "rhat", "ess_bulk", "ess_tail"
  )

  problems <- character(0)
  if (nrow(summ) == 0) {
    problems <- c(problems, "No parameters returned by summarise_draws().")
    obs_max_rhat <- NA_real_
    obs_min_ess <- NA_real_
  } else {
    bad_r <- summ$variable[!is.finite(summ$rhat) | summ$rhat > max_rhat]
    if (length(bad_r)) {
      problems <- c(problems, sprintf(
        "Rhat > %.3f or non-finite for: %s",
        max_rhat, paste(bad_r, collapse = ", ")
      ))
    }
    bad_e <- summ$variable[!is.finite(summ$ess_bulk) | summ$ess_bulk < min_ess]
    if (length(bad_e)) {
      problems <- c(problems, sprintf(
        "Bulk ESS < %d or non-finite for: %s",
        min_ess, paste(bad_e, collapse = ", ")
      ))
    }
    finite_r <- summ$rhat[is.finite(summ$rhat)]
    finite_e <- summ$ess_bulk[is.finite(summ$ess_bulk)]
    obs_max_rhat <- if (length(finite_r)) max(finite_r) else NA_real_
    obs_min_ess <- if (length(finite_e)) min(finite_e) else NA_real_
  }

  passed <- length(problems) == 0
  if (passed) {
    cli::cli_inform(c(
      "v" = paste0(
        "All convergence diagnostics passed ",
        "(Rhat <= {max_rhat}, ESS >= {min_ess})."
      )
    ))
  } else {
    cli::cli_warn(c("!" = "Convergence issues detected:", problems))
  }

  list(
    passed = passed,
    summary = summ,
    max_rhat = obs_max_rhat,
    min_ess = obs_min_ess,
    problems = problems
  )
}

#' Compute LOO-CV with optional reloo
#'
#' Calls the brms LOO method with Pareto-k diagnostic reporting. Optionally
#' refits for observations with high Pareto-k values.
#'
#' @param model A `brmsfit` object.
#' @param reloo Logical. If `TRUE`, refits for observations with Pareto k > 0.7
#'   (default `TRUE`).
#' @return A `loo` object with attached summary.
#' @examples
#' \donttest{
#' model <- bc_fit(bc_simulate_benchmark(), response = "count", cores = 2)
#' loo_result <- bc_loo(model)
#' }
#' @family diagnostics
#' @export
bc_loo <- function(model, reloo = TRUE) {
  if (!inherits(model, "brmsfit")) {
    cli::cli_abort("{.arg model} must be a brmsfit object.")
  }

  loo_result <- loo::loo(model, save_psis = TRUE, reloo = reloo)

  pk <- loo_result$diagnostics$pareto_k
  n_bad <- sum(pk > 0.7, na.rm = TRUE)
  n_ok <- sum(pk <= 0.5, na.rm = TRUE)
  n_marginal <- sum(pk > 0.5 & pk <= 0.7, na.rm = TRUE)

  cli::cli_inform(c(
    "i" = paste0(
      "LOO-CV: elpd = ",
      "{round(loo_result$estimates['elpd_loo', 'Estimate'], 1)}"
    ),
    "i" = paste0(
      "Pareto k: {n_ok} good (k <= 0.5), ",
      "{n_marginal} marginal, {n_bad} bad (k > 0.7)"
    )
  ))

  loo_result
}

#' Run posterior predictive check suite
#'
#' Generates a set of posterior predictive check plots for visual model
#' assessment.
#'
#' @param model A `brmsfit` object.
#' @param group_col Column name for grouped checks (default `"method"`).
#' @param ndraws Number of posterior draws for density overlay (default 50).
#' @return A named list of ggplot objects.
#' @examples
#' \donttest{
#' model <- bc_fit(bc_simulate_benchmark(), response = "count", cores = 2)
#' plots <- bc_pp_check(model)
#' }
#' @family diagnostics
#' @export
bc_pp_check <- function(model, group_col = "method", ndraws = 50) {
  if (!inherits(model, "brmsfit")) {
    cli::cli_abort("{.arg model} must be a brmsfit object.")
  }

  plots <- list()

  plots$density <- bayesplot::pp_check(model, ndraws = ndraws)
  plots$grouped <- bayesplot::pp_check(model,
    type = "intervals_grouped",
    group = group_col
  )

  plots
}

#' Compare models via LOO-CV
#'
#' Compares two or more fitted models using approximate leave-one-out
#' cross-validation via [loo::loo_compare()].
#'
#' @param ... Two or more `brmsfit` objects, or a single named list of
#'   brmsfit objects.
#' @param model_names Optional character vector of model names. If `NULL`,
#'   uses the argument names or `"model_1"`, `"model_2"`, etc.
#' @return A tibble with columns: model, elpd_diff, se_diff.
#' @examples
#' \donttest{
#' data <- bc_simulate_benchmark(n_systems = 20)
#' m1 <- bc_fit(data, response = "count", cores = 2)
#' m2 <- bc_fit(data, response = "count", model_shape = TRUE, cores = 2)
#' bc_loo_compare(m1, m2, model_names = c("fixed_shape", "varying_shape"))
#' }
#' @family diagnostics
#' @export
bc_loo_compare <- function(..., model_names = NULL) {
  models <- list(...)

  # Handle named list input
  if (length(models) == 1 && is.list(models[[1]]) &&
      !inherits(models[[1]], "brmsfit")) {
    models <- models[[1]]
  }

  if (length(models) < 2) {
    cli::cli_abort(paste0(
      "Need at least 2 models for comparison, ",
      "got {length(models)}."
    ))
  }

  for (i in seq_along(models)) {
    if (!inherits(models[[i]], "brmsfit")) {
      cli::cli_abort("Model {i} is not a brmsfit object.")
    }
  }

  # Set names
  if (!is.null(model_names)) {
    if (length(model_names) != length(models)) {
      cli::cli_abort(
        "{.arg model_names} must have length {length(models)}."
      )
    }
    names(models) <- model_names
  }
  if (is.null(names(models)) || any(!nzchar(names(models)))) {
    nm <- names(models)
    if (is.null(nm)) nm <- rep("", length(models))
    blanks <- !nzchar(nm)
    nm[blanks] <- paste0("model_", seq_along(nm))[blanks]
    names(models) <- nm
  }

  # Compute LOO for each (without reloo for speed)
  cli::cli_inform("Computing LOO-CV for {length(models)} models...")
  loo_list <- lapply(models, loo::loo)

  # The list names supply the model labels in the comparison table.
  comp <- loo::loo_compare(x = loo_list)
  comp_df <- as.data.frame(comp)
  # Older releases return a matrix with the model labels in the row names.
  if (!"model" %in% names(comp_df)) {
    comp_df$model <- rownames(comp_df)
  }

  result <- dplyr::tibble(
    model = comp_df$model,
    elpd_diff = comp_df$elpd_diff,
    se_diff = comp_df$se_diff
  )

  best <- result$model[1]
  cli::cli_inform(c("v" = "Preferred model: {.val {best}}"))

  result
}

#' @srrstats {BS4.2} bc_pp_check() overlays posterior predictions on the
#'   observed density and compares predictive intervals by group.
#' @srrstats {RE7.3} test-brmsfit-paths.R applies bc_check_convergence(),
#'   bc_pp_check() and bc_loo() to the saved fit.
#' @srrstats {BS5.3} bc_check_convergence returns convergence statistics.
#' @srrstats {BS5.5} bc_check_convergence()$problems returns diagnostics.
#' @srrstats {BS4.5} bc_check_convergence warns on non-convergence.
#' @srrstats {BS4.7} Convergence thresholds tested in test suite.
#' @srrstats {RE4.7} bc_check_convergence returns convergence stats.
#' @srrstats {RE4.11} bc_loo provides elpd goodness-of-fit.
#' @noRd
NULL
