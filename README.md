# Intensive Longitudinal Data Analysis

An IQSS Data Science Services tutorial for researchers working with repeated measurements. Eight independently runnable R chapters are organized into three parts covering change over time, differences in growth, and within-person associations. Two Stata appendices use the same weekly intimacy scores and daily diary data as their companion chapters.

## Preview the tutorial

From the project directory, run `just preview` and open <http://127.0.0.1:4377/>. Use `just render` for a static build in `_site/`. Both use Quarto and the included DSS theme 0.12.0. The saved Quarto results let a fresh checkout render the site without running the R analyses or starting Stata.

## Follow the examples

Download the files for your chapter from the tutorial’s **Setup and downloads** page or from the chapter itself. The full project includes the same files in `data/` and `models/`. Start R or Stata in the project directory. Run each chapter’s examples in order. The illustrated Stata graphs were exported by running the displayed do-file blocks on the supplied data. The Stata appendices write graphs and intermediate datasets into chapter-specific output folders.

To execute the R chapters, restore the packages with `Rscript -e 'renv::restore()'`. The R version and package versions are recorded in `renv.lock`. To refresh a chapter’s saved output after editing it or an external R script it displays, render the chapter directly, for example `quarto render growth-differences.qmd`, then run `just render`.

### Fit the Part II mixture models

Run `just fit-mixtures` to fit the one- through four-class models in each of the three families. The standalone scripts in `models/` also supply the code shown in the chapter. The multiclass fits use 100 random starts. Completed families are cached in `_targets/`; repeat the same command after an interruption to reuse them. In R, inspect a family with `targets::tar_read(lcga)`, `targets::tar_read(gmm_intercept)`, or `targets::tar_read(gmm_slope)`. For example, `summary(targets::tar_read(lcga)$lcga2)` prints the two-class fit.

The two class-probability CSVs transcribe the 50 participant rows for each model from the author’s saved output. The two-class diagnostic CSV contains the marginal and participant-specific predictions and residuals from the model refitted on the weekly scores, initialized at the author’s printed coefficients. It reproduced the reported log-likelihood (−1412.610), all 50 assigned classes, and the posterior probabilities to within 0.000002. Chapter 6 reads these tables for its plots. The estimate table reads that verified model from `data/mixture-two-class.rds` and extracts its parameters and standard errors at render time. To use a new fit after checking its likelihood and class labels, save the two-class random-slope object at that path and render `class-membership.qmd`. Chapter 4 constructs its gt tables from the four live known-group fits.

After a new fit, use `tibble::as_tibble(fit$pprob)` for participant-level class probabilities and `tibble::as_tibble(fit$pred)` for observation-level diagnostics. Compare the likelihood and class labels before substituting new results in the tutorial.

### Chapter 8 group assignments

Chapter 8 fits both designs using `data/nightly-diaries.csv`. The first uses `cfs_1.csv`. The second joins `cfs_2.csv` by participant and checks its condition against `dt.csv` by group. The Stata extension uses the two participant assignment files. Run `quarto render three-level.qmd` to refresh its model summaries and plots after changing the inputs.

## Figure appearance

The R chapters source `models/plot-appearance.R`. Quarto stores light and dark renderings of each figure; running a plot example interactively draws its light version. Pass `mode = "dark"` to `draw_figure()` to inspect the dark version in R. After editing the shared palette, render each chapter that plots individually (for example, `quarto render growth.qmd`), then run `just render` to refresh the site. The light R palette uses the DSS flax page background (`#E9E1D1`). The Stata appendices use monochrome SVGs. CSS blends their white background into the light page and inverts the exports in dark mode.

## License

The project uses the [MIT License](LICENSE) for code and [Creative Commons Attribution 4.0 International](LICENSE-content) for tutorial content.
