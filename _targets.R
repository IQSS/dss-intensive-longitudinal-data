library(targets)
source("models/fit-mixture.R")
source("scripts/check-mixture-fit.R")
source("scripts/export-mixtures.R")
list(
  tar_target(weekly_file, "data/weekly-intimacy.csv", format = "file"),
  tar_target(weekly, read.csv(weekly_file)),
  tar_target(candidate, split(expand.grid(
    family = c("LCGA", "GMM-1", "GMM-2"), classes = 1:4,
    stringsAsFactors = FALSE
  ), seq_len(12)), iteration = "list"),
  tar_target(fits, fit_mixture(weekly, candidate$family, candidate$classes,
                              workers = as.integer(Sys.getenv("ILD_WORKERS", "4"))),
             pattern = map(candidate), iteration = "list"),
  tar_target(workshop_results, export_mixtures(fits, weekly), format = "file")
)
