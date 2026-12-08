# Run from the workshop folder to refit this family and inspect its results.
source("models/fit-mixture.R")
weekly <- read.csv("data/weekly-intimacy.csv")
fits <- lapply(1:4, function(k) fit_mixture(weekly, "GMM-2", classes = k))
fits
