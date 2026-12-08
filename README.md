# Intensive Longitudinal Data Analysis

An IQSS Data Science Services tutorial for researchers working with repeated measurements. Eight independently runnable R chapters are organized into three parts covering change over time, differences in growth, and within-person associations. Two Stata appendices use the same weekly intimacy scores and daily diary data as their companion chapters.

## Preview the tutorial

From the project directory, run `just preview` and open <http://127.0.0.1:4377/>. Use `just render` for a static build in `_site/`. Both use Quarto and the included DSS theme 0.12.0. The saved Quarto results let a fresh checkout render the site without running the R analyses or starting Stata.

## Follow the examples

Download the CSVs from the tutorial overview, or use the `data/` directory in this project. Start R or Stata in the project directory. Run each chapter’s examples in order. The illustrated Stata graphs were exported by running the displayed do-file blocks on the supplied data. The Stata appendices write graphs and intermediate datasets into chapter-specific output folders.

To execute the R chapters, restore the packages with `Rscript -e 'renv::restore()'`. The R version and package versions are recorded in `renv.lock`. To refresh a chapter’s saved output after editing it or an external R script it displays, render the chapter directly, for example `quarto render growth-differences.qmd`, then run `just render`.

### Fit the Part II mixture models

Run `just fit-mixtures` to fit the one- through four-class models in each of the three families. The standalone scripts in `models/` also supply the code shown in the chapter. The multiclass fits use 100 random starts. Completed families are cached in `_targets/`; repeat the same command after an interruption to reuse them. In R, inspect a family with `targets::tar_read(lcga)`, `targets::tar_read(gmm_intercept)`, or `targets::tar_read(gmm_slope)`. For example, `summary(targets::tar_read(lcga)$lcga2)` prints the two-class fit.

The two class-probability CSVs transcribe the 50 participant rows for each model from the author’s saved output. The two-class diagnostic CSV contains the marginal and participant-specific predictions and residuals from the model refitted on the weekly scores, initialized at the author’s printed coefficients. It reproduced the reported log-likelihood (−1412.610), all 50 assigned classes, and the posterior probabilities to within 0.000002. Chapter 6 reads these tables for its plots. The estimate table reads that verified model from `data/mixture-two-class.rds` and extracts its parameters and standard errors at render time. To use a new fit after checking its likelihood and class labels, save the two-class random-slope object at that path and render `class-membership.qmd`. Chapter 4 constructs its gt tables from the four live known-group fits.

After a new fit, use `tibble::as_tibble(fit$pprob)` for participant-level class probabilities and `tibble::as_tibble(fit$pred)` for observation-level diagnostics. Compare the likelihood and class labels before substituting new results in the tutorial.

### Chapter 8 group assignments

The two-level diary models use the supplied `data/process.csv`. The R chapter displays the author’s saved model summaries and shows the ggplot commands for each three-level section whose assignments are pending. Place `cfs_1.csv` in `data/` to generate the person-randomized figures. The group-randomized figures need both `cfs_2.csv` and `dt.csv`. Render `quarto render three-level.qmd` directly after adding the files and compare the figures and estimates with the originals. The Stata three-level examples use the first two assignment files.

## License

The project uses the [MIT License](LICENSE) for code and [Creative Commons Attribution 4.0 International](LICENSE-content) for tutorial content.
