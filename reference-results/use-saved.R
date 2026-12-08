# A page can reuse every saved result, or select cells by availability of inputs.
use_saved_results <- function(file, use_saved) {
  blocks <- jsonlite::read_json(file, simplifyVector = FALSE)
  saved <- if (is.function(use_saved)) use_saved else function(key) use_saved
  knitr::opts_hooks$set(reference = function(options) {
    if (saved(options$reference)) options$eval <- FALSE
    options
  })
  knitr::knit_hooks$set(reference = function(before, options, envir) {
    if (before || !saved(options$reference)) return("")
    paste0("\n\n", blocks[[options$reference]], "\n\n")
  })
}
