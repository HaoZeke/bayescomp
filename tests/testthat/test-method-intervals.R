test_that("each method has a visible estimate and its full posterior interval", {
  fit <- readRDS(testthat::test_path("fixtures", "tiny_brmsfit.rds"))
  for (data in list(NULL, fit$data)) {
    p <- bc_plot_conditional(fit, effects = "method", data = data, log_y = FALSE)
    ranges <- vapply(p$layers, function(layer) {
      inherits(layer$geom, "GeomPointrange")
    }, logical(1))
    expect_equal(sum(ranges), 1L)
    points <- ggplot2::ggplot_build(p)$data[[which(ranges)]]
    expect_equal(nrow(points), length(unique(fit$data$method)))
    expect_equal(as.numeric(points$x), as.numeric(p$data$method))
    expect_equal(points$y, p$data$estimate__)
    expect_equal(points$ymin, p$data$lower__)
    expect_equal(points$ymax, p$data$upper__)
  }
})
