# Intensive Longitudinal Data Analysis

An IQSS Data Science Services tutorial for researchers working with repeated measurements. Three R chapters cover change over time, differences in growth across people, and within-person processes. Two Stata appendices use the same weekly intimacy scores and daily diary data as their companion chapters.

## Preview the tutorial

From the project directory, run `just preview` and open <http://127.0.0.1:4377/>. Use `just render` for a static build in `_site/`. Both use Quarto and the included DSS theme 0.12.0. The saved Quarto results let a fresh checkout render the site without running the R analyses or starting Stata.

## Follow the examples

Download the CSVs from the tutorial overview, or use the `data/` directory in this project. Start R or Stata in the project directory. Run each chapter’s examples in order. The Stata appendices write graphs and intermediate datasets into chapter-specific output folders.

To execute the R chapters, restore the packages with `Rscript -e 'renv::restore()'`. The R version and package versions are recorded in `renv.lock`. To refresh a chapter’s saved output after editing it or an external R script it displays, render the chapter directly, for example `quarto render growth-differences.qmd`, then run `just render`.

### Fit the Chapter 2 mixture models

Run `just fit-mixtures` to fit the one- through four-class models in each of the three families. The standalone scripts in `models/` also supply the code shown in the chapter. The multiclass fits use 100 random starts. Completed families are cached in `_targets/`; repeat the same command after an interruption to reuse them. In R, inspect a family with `targets::tar_read(lcga)`, `targets::tar_read(gmm_intercept)`, or `targets::tar_read(gmm_slope)`. For example, `summary(targets::tar_read(lcga)$lcga2)` prints the two-class fit.

The chapter displays the original tutorial’s saved mixture results, so running a new search leaves the teaching examples reproducible against the supplied HTML.

### Chapter 3 group assignments

The two-level diary models use the supplied `data/process.csv`. Until the author’s `cfs_1.csv`, `cfs_2.csv`, and `dt.csv` are available, the R chapter displays the original three-level results. To check those examples once the files arrive, place them in `data/`, run `quarto render within-person-process.qmd`, and compare the refreshed outputs with the originals before updating the site. The Stata three-level examples use the first two assignment files.

## License

The project uses the [MIT License](LICENSE) for code and [Creative Commons Attribution 4.0 International](LICENSE-content) for tutorial content.
