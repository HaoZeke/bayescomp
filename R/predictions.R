#' Cached posterior expected predictions
#'
#' Computes or loads cached posterior expected predictions using
#' [tidybayes::add_epred_draws()]. Results are saved to a zstd-compressed
#' RDS file for fast reloading.
#'
#' @srrstats {BS5.2} bc_epred_draws caches posterior predictions
#' @srrstats {BS5.0} brmsfit includes seed.
#' @srrstats {BS5.1} brmsfit includes input data and formula.
#' @srrstats {G4.0} bc_epred_draws() validates file path for caching.
#' @param model A `brmsfit` object.
#' @param newdata Data frame for predictions.
#' @param file Cache file path (should end in `.rds`). If `NULL`, no caching.
#' @param ndraws Number of posterior draws (default `NULL` for all).
#' @param ... Additional arguments passed to [tidybayes::add_epred_draws()].
#' @return A grouped data frame from `tidybayes::add_epred_draws()`.
#' @examples
#' \donttest{
#' data <- bc_simulate_benchmark(n_systems = 20)
#' model <- bc_fit(data, response = "count", cores = 2)
#' draws <- bc_epred_draws(model, newdata = data)
#' }
#' @export
bc_epred_draws <- function(model, newdata, file = NULL, ndraws = NULL, ...) {
  if (!inherits(model, "brmsfit")) {
    cli::cli_abort("{.arg model} must be a brmsfit object.")
  }
  if (!is.data.frame(newdata)) {
    cli::cli_abort("{.arg newdata} must be a data frame.")
  }

  read_cache <- function(path) {
    con <- archive::file_read(file = path)
    on.exit(close(con), add = TRUE)
    readRDS(con)
  }
  write_cache <- function(object, path) {
    dir <- dirname(path)
    if (!dir.exists(dir)) dir.create(dir, recursive = TRUE)
    con <- archive::file_write(
      file = path, filter = "zstd", options = "compression-level=10"
    )
    on.exit(close(con), add = TRUE)
    saveRDS(object, con)
    invisible(TRUE)
  }

  if (!is.null(file)) {
    if (!is.character(file) || length(file) != 1L || is.na(file) || !nzchar(file)) {
      cli::cli_abort("{.arg file} must be a single path.")
    }
    if (!grepl("\\.[Rr][Dd][Ss]$", file)) {
      cli::cli_abort("{.arg file} must end in {.file .rds}.")
    }
  }

  # Try loading from cache
  if (!is.null(file) && file.exists(file)) {
    cli::cli_inform("Loading cached predictions from {.file {file}}")
    result <- read_cache(file)
    return(result)
  }

  # Compute
  cli::cli_inform("Computing posterior predictions (this may take a while)...")
  args <- list(object = model, newdata = newdata)
  if (!is.null(ndraws)) args$ndraws <- ndraws
  args <- c(args, list(...))
  result <- do.call(tidybayes::add_epred_draws, args)

  # Save to cache
  if (!is.null(file)) {
    cli::cli_inform("Saving predictions to {.file {file}}")
    write_cache(result, file)
  }

  result
}

#' @srrstats {BS5.0} brmsfit includes seed.
#' @srrstats {BS5.1} brmsfit includes input data and formula.
#' @srrstats {BS5.2} brmsfit includes prior specification.
#' @noRd
NULL
