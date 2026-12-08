# Shared colors keep observations, fitted trajectories, and class labels
# recognizable when a reader switches the DSS site's appearance.
plot_palettes <- list(
  light = list(
    paper = "#E9E1D1", ink = "#463D35", participant = "#6C675E",
    grid = "#CFC6B6", band = "#BDB2A0", fitted = "#97442F",
    highlight = "#315D78", classes = c("#315D78", "#965020", "#725477")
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
      axis.title = ggplot2::element_text(size = base_size + 3),
      axis.text = ggplot2::element_text(size = base_size + 1.5),
      strip.text = ggplot2::element_text(size = base_size + 2),
      plot.background = ggplot2::element_rect(fill = pal$paper, color = NA),
      panel.grid.major = ggplot2::element_line(color = pal$grid),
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
