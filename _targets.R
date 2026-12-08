library(targets)

# Mention the input as a dependency so a revised CSV invalidates all three fits.
fit_family <- function(script, input) {
  stopifnot(file.exists(input))
  source(script, local = TRUE)$value
}

list(
  tar_target(weekly_scores, "data/weekly-intimacy.csv", format = "file"),
  tar_target(lcga_script, "models/lcga.R", format = "file"),
  tar_target(intercept_script, "models/gmm-intercept.R", format = "file"),
  tar_target(slope_script, "models/gmm-slope.R", format = "file"),
  tar_target(lcga, fit_family(lcga_script, weekly_scores)),
  tar_target(gmm_intercept, fit_family(intercept_script, weekly_scores)),
  tar_target(gmm_slope, fit_family(slope_script, weekly_scores))
)
