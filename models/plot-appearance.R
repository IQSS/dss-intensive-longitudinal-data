# Shared colours keep observations, fitted trajectories, and class labels
# recognizable when a reader switches the DSS site's appearance.
plot_palettes <- list(
  light = list(
    paper = "#FFFFFF", ink = "#282B2D", participant = "#737B80",
    grid = "#DADCDD", band = "#D9DFE2", fitted = "#B7472A",
    highlight = "#24648A", classes = c("#24648A", "#AB531B", "#795391")
  ),
  dark = list(
    paper = "#232323", ink = "#F1EAE0", participant = "#AAB4BB",
    grid = "#41474A", band = "#515D65", fitted = "#FF987A",
    highlight = "#87CBEE", classes = c("#87CBEE", "#F2B568", "#D2ADEB")
  )
)

workshop_theme <- function(pal, base_size = 11) {
  ggplot2::theme_minimal(
    base_size = base_size, ink = pal$ink, paper = pal$paper,
    accent = pal$fitted
  ) +
    ggplot2::theme(
      plot.background = ggplot2::element_rect(fill = pal$paper, colour = NA),
      panel.grid.major = ggplot2::element_line(colour = pal$grid),
      panel.grid.minor = ggplot2::element_blank()
    )
}

# Quarto consumes two outputs in the order of its light/dark renderings.
# At the R console draw one figure; mode = "dark" previews the dark palette.
draw_figure <- function(draw, mode = if (isTRUE(getOption("knitr.in.progress"))) {
  c("light", "dark")
} else {
  "light"
}) {
  for (appearance in match.arg(mode, names(plot_palettes), several.ok = TRUE)) {
    pal <- plot_palettes[[appearance]]
    figure <- draw(pal)
    if (inherits(figure, "ggplot")) {
      print(figure)
    } else {
      grid::grid.newpage()
      grid::grid.rect(gp = grid::gpar(fill = pal$paper, col = NA))
      grid::grid.draw(figure)
    }
  }
  invisible(NULL)
}
