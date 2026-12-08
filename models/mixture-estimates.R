# Extract the two-class random-slope model with class 2 as the reference.
mixture_estimates <- function(fit) {
  stopifnot(fit$ng == 2L, fit$conv == 1L)
  b <- fit$best
  # The first coefficient is the membership intercept. The longitudinal
  # coefficients follow it, with class labels repeated across components.
  longitudinal <- b[-1]
  se <- sqrt(diag(lcmm::VarCov(fit)))[-1]
  # nwg scales the reference covariance by the squared fitted multiplier.
  purrr::map_dfr(1:2, function(k) {
    terms <- paste(c("intercept", "time01"), paste0("class", k))
    multiplier <- if (k == 1) b[["varprop class 1"]]^2 else 1
    tibble::tibble(
      Class = k,
      Parameter = c("Starting intimacy", "15-week change",
                    "Intercept variance", "Slope variance",
                    "Intercept–slope covariance", "AR process parameter",
                    "AR process scale", "Measurement error SD"),
      Estimate = c(longitudinal[terms],
                   b[c("varcov 1", "varcov 3", "varcov 2")] * multiplier,
                   b[c("cor1", "cor2", "stderr")]),
      SE = c(se[terms], rep(NA_real_, 6))
    )
  })
}
