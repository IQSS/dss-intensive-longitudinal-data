# Reconstruct the likelihood on the balanced weekly panel, independently of hlme.
# This also checks the AR component, which can be invalid even if adding
# measurement error makes the combined observation covariance invertible.
check_mixture_fit <- function(fit, weekly) {
  observations <- split(weekly[order(weekly$id, weekly$time), ], weekly$id)
  ids <- fit$pprob$id
  observations <- observations[as.character(ids)]
  times <- observations[[1L]]$time
  x <- cbind(1, observations[[1L]]$time01)
  stopifnot(all(vapply(observations, function(d) identical(d$time, times) &&
                         identical(d$time01, x[, 2]), logical(1))))
  y <- vapply(observations, function(d) d$intimacy, numeric(length(times)))
  b <- fit$best
  groups <- fit$ng
  logits <- c(b[seq_len(groups - 1L)], 0)
  weights <- exp(logits - max(logits))
  weights <- weights / sum(weights)
  mean_terms <- matrix(b[groups - 1L + seq_len(2L * groups)], nrow = groups)
  covariance <- b[startsWith(names(b), "varcov")]
  random <- switch(as.character(length(covariance)),
                   "0" = NULL, "1" = matrix(covariance, 1L),
                   "3" = matrix(covariance[c(1, 2, 2, 3)], 2L))
  if (!is.null(random)) {
    stopifnot(min(eigen(random, symmetric = TRUE, only.values = TRUE)$values) >= -1e-7)
  }
  scale <- c(b[startsWith(names(b), "varprop")], 1)
  residual <- diag(b[["stderr"]]^2, nrow(x))
  if ("cor1" %in% names(b)) {
    stopifnot(b[["cor1"]] > 0)
    serial <- b[["cor2"]]^2 * exp(-b[["cor1"]] * abs(outer(times, times, "-")))
    stopifnot(min(eigen(serial, symmetric = TRUE, only.values = TRUE)$values) >= -1e-7)
    residual <- residual + serial
  }
  log_density <- vapply(seq_len(groups), function(k) {
    v <- residual
    if (!is.null(random)) {
      z <- x[, seq_len(ncol(random)), drop = FALSE]
      v <- v + (z %*% random %*% t(z)) * scale[k]^2
    }
    ch <- chol(v)
    centered <- sweep(y, 1L, drop(x %*% mean_terms[k, ]))
    standardized <- forwardsolve(t(ch), centered)
    log(weights[k]) - (length(times) * log(2 * pi) +
      2 * sum(log(diag(ch))) + colSums(standardized^2)) / 2
  }, numeric(length(ids)))
  peak <- apply(log_density, 1L, max)
  relative <- exp(log_density - peak)
  total <- rowSums(relative)
  stopifnot(abs(sum(peak + log(total)) - fit$loglik) < 1e-4)
  if (groups > 1L) {
    pp <- as.matrix(fit$pprob[paste0("prob", seq_len(groups))])
    stopifnot(max(abs(pp - relative / total)) < 1e-5,
              all(max.col(pp, ties.method = "first") == fit$pprob$class))
  }
  invisible(TRUE)
}
