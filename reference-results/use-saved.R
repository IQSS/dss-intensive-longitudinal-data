# Add the author's saved output to selected cells while previewing their code.
use_saved_results <- function(file, use_saved) {
  blocks <- jsonlite::read_json(file, simplifyVector = FALSE)
  knitr::opts_hooks$set(reference = function(options) {
    if (use_saved) options$eval <- FALSE
    options
  })
  knitr::knit_hooks$set(reference = function(before, options, envir) {
    if (before || !use_saved) return("")
    paste0("\n\n", blocks[[options$reference]], "\n\n")
  })
}
