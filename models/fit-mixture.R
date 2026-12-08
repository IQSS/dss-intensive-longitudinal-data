# Fit one candidate on the weekly scores. Each random start is reproducible.
fit_mixture <- function(weekly, family, classes, starts = 100L, workers = 1L) {
  stopifnot(family %in% c("LCGA", "GMM-1", "GMM-2"), classes %in% 1:4,
            starts >= 5, workers >= 1)
  weekly <- weekly[order(weekly$id, weekly$time), ]
  command <- quote(lcmm::hlme(intimacy ~ time01, data = weekly, subject = "id"))
  if (family == "GMM-1") command$random <- ~ 1
  if (family == "GMM-2") command$random <- ~ 1 + time01
  one <- eval(command)
  if (classes > 1L) {
    command$ng <- classes
    command$mixture <- ~ time01
    command$nwg <- family != "LCGA"
    command$B <- quote(one)
  }
  template <- command
  template$maxiter <- 0L
  initial <- eval(template)$best

  # Start each class near an observed participant trajectory.
  profiles <- vapply(split(weekly, weekly$id), function(person) {
    unname(coef(lm(intimacy ~ time01, data = person)))
  }, numeric(2))
  set.seed(4000L + classes + 10L * match(family, c("LCGA", "GMM-1", "GMM-2")))
  starting <- lapply(seq_len(starts), function(i) {
    b <- initial
    if (classes > 1L) {
      pick <- sample.int(ncol(profiles), classes)
      b[classes - 1L + seq_len(classes)] <- profiles[1, pick]
      b[2L * classes - 1L + seq_len(classes)] <- profiles[2, pick]
    }
    b
  })

  run <- function(b, rho, iterations) {
    cmd <- command
    cmd$B <- quote(b)
    cmd$maxiter <- iterations
    if (rho > 0) {
      cmd$cor <- quote(AR(time))
      at <- match("cor1", names(b))
      if (is.na(at)) {
        at <- length(b)
        b <- append(b, c(cor1 = -log(rho), cor2 = abs(tail(b, 1)) / 2),
                    after = at - 1L)
      }
      b[at] <- -log(rho)
      cmd$posfix <- at
    }
    tryCatch(suppressWarnings(eval(cmd)), error = function(e) NULL)
  }
  ll <- function(f) {
    if (is.null(f) || !is.finite(f$loglik) || f$loglik < -1e8) return(-Inf)
    f$loglik
  }
  valid <- function(f) is.finite(ll(f)) && f$conv == 1L
  batch <- function(x, fun) {
    if (.Platform$OS.type == "windows" || workers == 1L) return(lapply(x, fun))
    parallel::mclapply(x, fun, mc.cores = min(length(x), workers),
                       mc.set.seed = FALSE, mc.preschedule = TRUE)
  }

  # Screen starts separately in independent batches, then fully optimize
  # each batch winner. Matching final likelihoods provide a repeatability check.
  search <- function(seeds, rho) {
    screen <- batch(seeds, function(b) run(b, rho, 8L))
    scores <- vapply(screen, ll, numeric(1))
    groups <- split(seq_along(seeds), rep_len(1:min(5L, length(seeds)), length(seeds)))
    winners <- lapply(groups, function(i) screen[[i[which.max(scores[i])]]])
    final <- batch(Filter(Negate(is.null), winners), function(f) run(f$best, rho, 400L))
    converged <- Filter(valid, final)
    if (!length(converged)) return(list(fit = NULL, repeats = 0L))
    scores <- vapply(converged, ll, numeric(1))
    list(fit = converged[[which.max(scores)]], repeats = sum(max(scores) - scores < .01))
  }
  simple <- if (classes == 1L) list(fit = one, repeats = NA_integer_) else search(starting, 0)
  # rho is the one-week correlation of the serial process. Holding it fixed
  # in (0,1) prevents negative decay. Re-estimate every other parameter.
  grid <- c(.05, .25, .5, .8, .975)
  profile <- lapply(seq_along(grid), function(i) {
    seeds <- starting[seq(i, starts, by = length(grid))]
    if (valid(simple$fit)) seeds <- c(seeds, list(simple$fit$best))
    search(seeds, grid[i])
  })
  scores <- vapply(profile, function(x) ll(x$fit), numeric(1))
  best <- which.max(scores)
  serial <- profile[[best]]
  rho <- grid[best]
  if (valid(serial$fit)) {
    # Refine the best grid point and explicitly check both ends of its bracket.
    bounds <- c(.0001, grid, .9999)[c(best, best + 2L)]
    warm <- serial$fit$best
    score <- function(r) {
      f <- run(warm, r, 400L)
      if (valid(f)) ll(f) else -1e9
    }
    refined <- optimize(score, bounds, maximum = TRUE, tol = .002)$maximum
    candidates <- c(rho, bounds, refined)
    fits <- c(list(serial$fit), lapply(candidates[-1L], function(r) run(warm, r, 400L)))
    scores2 <- vapply(fits, function(f) if (valid(f)) ll(f) else -Inf, numeric(1))
    best2 <- which.max(scores2)
    rho <- candidates[best2]
    serial$fit <- fits[[best2]]
  }
  list(family = family, classes = classes, independent = simple$fit,
       serial = serial$fit, rho = rho, repeats_independent = simple$repeats,
       repeats_grid = serial$repeats, grid = grid, profile_loglik = scores)
}
