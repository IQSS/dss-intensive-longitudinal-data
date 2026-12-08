# Extract the mean trajectory and both levels of variability for one arm.
group_estimates <- function(model, arm) {
  suffix <- if (arm == "Control") "_C" else "_T"
  fixed <- broom.mixed::tidy(model, effects = "fixed")
  fixed_terms <- c("beta_1", "beta_2")
  if (!all(fixed_terms %in% fixed$term)) {
    fixed_terms <- paste0(fixed_terms, suffix)
  }
  fixed <- fixed[match(fixed_terms, fixed$term), ]

  # nlme stores the participant covariance relative to residual variance.
  cov <- as.matrix(model$modelStruct$reStruct[[1]]) * sigma(model)^2
  terms <- c("d_1i", "d_2i")
  if (!all(terms %in% rownames(cov))) terms <- paste0(terms, suffix)
  cov <- cov[terms, terms]
  weights <- model$modelStruct$varStruct
  ratio <- if (is.null(weights)) 1 else {
    coef(weights, unconstrained = FALSE, allCoef = TRUE)[
      if (arm == "Control") "0" else "1"
    ]
  }
  rho <- coef(model$modelStruct$corStruct, unconstrained = FALSE)
  tibble::tibble(
    Arm = arm,
    Parameter = c("Starting intimacy", "15-week change",
                  "Participant intercept SD", "Participant slope SD",
                  "Intercept–slope correlation", "Residual SD",
                  "Weekly residual correlation"),
    Estimate = c(fixed$estimate, sqrt(diag(cov)), cov2cor(cov)[1, 2],
                 sigma(model) * ratio, rho),
    SE = c(fixed$std.error, rep(NA_real_, 5))
  )
}
