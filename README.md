# Intensive Longitudinal Data Analysis

An IQSS Data Science Services tutorial for researchers working with repeated measurements. Eight independently runnable R chapters are organized into three parts covering change over time, differences in growth, and within-person associations. Two Stata appendices use the same weekly intimacy scores and daily diary data as their companion chapters.

[Read the workshop](https://iqss.github.io/dss-intensive-longitudinal-data/).

## Preview the tutorial

From the project directory, run `just preview` and open <http://127.0.0.1:4377/>. Use `just render` for a static build in `_site/`. Both use Quarto and the included DSS theme 0.12.0. The saved Quarto results let a fresh checkout render the site without running the R analyses or starting Stata.

For revisions, create a branch, preview your edits locally, and open a pull request. Include updated files from `_freeze/` when you change an R chapter. GitHub Actions builds the workshop on each pull request and publishes it to GitHub Pages after the changes reach `main`.

## Follow the examples

Download the files for your chapter from the tutorial’s **Setup and downloads** page or from the chapter itself. The full project includes the same files in `data/` and `models/`. Start R or Stata in the project directory. Run each chapter’s examples in order. The illustrated Stata graphs were exported by running the displayed do-file blocks on the supplied data. The Stata appendices write graphs and intermediate datasets into chapter-specific output folders.

To execute the R chapters, restore the packages with `Rscript -e 'renv::restore()'`. The R version and package versions are recorded in `renv.lock`. To refresh a chapter’s saved output after editing it or an external R script it displays, render the chapter directly, for example `quarto render growth-differences.qmd`, then run `just render`.

### Fit the Part II mixture models

Run `just fit-mixtures` from the project folder. The pipeline fits all three families with one through four classes on the same 50 weekly trajectories. It saves a no-serial-process fit and a positive-decay profile for every candidate. Each multiclass comparison screens 100 starting trajectories per residual specification. Set `ILD_WORKERS` to change the number of simultaneous fits (default 4 on Unix, serial on Windows). Completed candidates are cached separately in `_targets/`. Run the same command after an interruption to reuse them. In R, `targets::tar_read(fits)` returns all candidates and their likelihood profiles.

Before exporting, the pipeline reconstructs each converged model’s panel likelihood, checks its covariance, and compares the reconstructed class probabilities with the fitted object. The export target writes the Chapter 5 comparison and both Chapter 6 probability files, diagnostics, and fitted object to `data/`. The historical summaries in `reference-results/` document the original materials. Chapters 5 and 6 use the new exports. The worked example uses the two- and three-class random-intercept/random-slope fits with a serial process and independent measurement error. The downloadable model, estimates, and diagnostic rows all come from the same two-class serial fit. Render both chapters after a new fit, check the ranking and the assignment comparison against the independent-residual model, then run `just render` to refresh the full site and ZIPs.

### Chapter 8 group assignments

Chapter 8 fits both designs using `data/nightly-diaries.csv`. The first uses `cfs_1.csv`. The second joins `cfs_2.csv` by participant and checks its condition against `dt.csv` by group. The Stata extension uses the two participant assignment files. Run `quarto render three-level.qmd` to refresh its model summaries and plots after changing the inputs.

## Figure appearance

The R chapters source `models/plot-appearance.R`. Quarto stores light and dark renderings of each figure; running a plot example interactively draws its light version. Pass `mode = "dark"` to `draw_figure()` to inspect the dark version in R. After editing the shared palette, render each chapter that plots individually (for example, `quarto render growth.qmd`), then run `just render` to refresh the site. The light R palette uses the DSS flax page background (`#E9E1D1`). The Stata appendices use monochrome SVGs. CSS blends their white background into the light page and inverts the exports in dark mode.

## License

The project uses the [MIT License](LICENSE) for code and [Creative Commons Attribution 4.0 International](LICENSE-content) for tutorial content.
