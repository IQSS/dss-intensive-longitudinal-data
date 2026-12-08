# Export the comparison and the Chapter 6 examples from the same fitted objects.
export_mixtures <- function(fits, weekly) {
  model_row <- function(candidate, serial) {
    fit <- if (serial) candidate$serial else candidate$independent
    family <- candidate$family
    classes <- candidate$classes
    row <- data.frame(
      family, classes, residual = if (serial) "Serial + error" else "Independent",
      converged = !is.null(fit) && fit$conv == 1L,
      k = NA_integer_, loglik = NA_real_, AIC = NA_real_, BIC = NA_real_,
      rho = NA_real_, process_sd = NA_real_, smallest_class = NA_integer_,
      repeats = if (serial) candidate$repeats_grid else candidate$repeats_independent
    )
    if (classes == 1L) row$repeats <- NA_integer_
    if (!row$converged) return(row)
    check_mixture_fit(fit, weekly)
    b <- fit$best
    # The decay was selected using these data. Count it even though the inner
    # optimizer held it fixed at each point in the likelihood profile.
    row$k <- length(b)
    row$loglik <- fit$loglik
    row$AIC <- -2 * fit$loglik + 2 * row$k
    row$BIC <- -2 * fit$loglik + log(fit$ns) * row$k
    row$smallest_class <- min(tabulate(fit$pprob$class, nbins = classes))
    if (serial) {
      row$rho <- exp(-b[["cor1"]])
      row$process_sd <- abs(b[["cor2"]])
      stopifnot(row$rho > 0, row$rho < 1)
    }
    row
  }
  rows <- lapply(fits, function(x) rbind(model_row(x, FALSE), model_row(x, TRUE)))
  comparison <- do.call(rbind, unname(rows))
  comparison <- comparison[order(comparison$family, comparison$classes,
                                 comparison$residual), ]
  find_worked_fit <- function(k) {
    chosen <- Filter(function(x) x$family == "GMM-2" && x$classes == k, fits)
    stopifnot(length(chosen) == 1L)
    chosen <- chosen[[1L]]
    fit <- chosen$serial
    stopifnot(!is.null(fit), fit$conv == 1L, chosen$repeats_grid >= 2L,
              "cor1" %in% names(fit$best), "cor2" %in% names(fit$best),
              chosen$rho > 0, chosen$rho < 1,
              isTRUE(all.equal(exp(-fit$best[["cor1"]]), chosen$rho)))
    # Store a self-contained call without capturing a fitting worker's frame.
    fit$call$B <- unname(fit$best)
    for (arg in c("fixed", "random", "mixture")) {
      if (inherits(fit$call[[arg]], "formula")) environment(fit$call[[arg]]) <- .GlobalEnv
    }
    fit
  }
  two <- find_worked_fit(2L)
  three <- find_worked_fit(3L)
  destinations <- file.path("data", c(
    "mixture-comparison.csv", "mixture-classes-2.csv", "mixture-classes-3.csv",
    "mixture-diagnostics.csv", "mixture-two-class.rds"
  ))
  contents <- list(comparison, two$pprob, three$pprob,
                   two$pred[c("id", "pred_m", "resid_m", "pred_ss", "resid_ss")], two)
  for (i in seq_along(contents)) {
    stage <- tempfile(tmpdir = "data")
    if (i == length(contents)) saveRDS(contents[[i]], stage) else
      readr::write_csv(contents[[i]], stage)
    stopifnot(file.rename(stage, destinations[i]))
  }
  destinations
}
