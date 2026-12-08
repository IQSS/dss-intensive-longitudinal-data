# ---- conflict-profiles
conflict_profiles <- function(model, people, usual_conflict) {
  # Hold time and between-person conflict fixed for both predictions.
  expand_grid(people, conflict = 0:1) |>
    mutate(time7c = 0, confcb = 0, confcw = conflict - usual_conflict) ->
  grid

  grid |>
    mutate(
      individual = as.numeric(predict(model, newdata = grid)),
      population = as.numeric(predict(model, newdata = grid, level = 0))
    ) |>
    select(id, category, conflict, individual, population) |>
    pivot_wider(
      names_from = conflict, values_from = c(individual, population)
    ) |>
    transmute(
      id, category,
      intercept = individual_0, slope = individual_1 - individual_0,
      fixed_intercept = population_0,
      fixed_slope = population_1 - population_0
    )
}

# ---- diary-predictions
diary_predictions <- function(diary, profiles) {
  diary |>
    left_join(profiles, by = "id", relationship = "many-to-one") |>
    mutate(
      predicted = intercept + slope * conflict,
      typical = fixed_intercept + fixed_slope * conflict,
      category = factor(category, levels = 0:1, labels = c("Low", "High")),
      panel = fct_reorder(sprintf("ID %s\n%.2f", id, slope), slope)
    ) |>
    arrange(category, slope, id, conflict)
}

# ---- diary-plot-functions
plot_conflict_panels <- function(rows, columns = 6, pal = plot_palettes$light) {
  ggplot(rows, aes(conflict, intimacy)) +
    geom_point(color = pal$participant, alpha = 0.45, size = 1) +
    geom_line(
      data = distinct(rows, panel, conflict, predicted),
      aes(y = predicted, group = panel),
      color = pal$fitted, linewidth = 0.75
    ) +
    facet_wrap(vars(panel), ncol = columns) +
    scale_x_continuous(breaks = 0:1) +
    coord_cartesian(ylim = c(0, 10)) +
    labs(x = "Conflict today (0 = no, 1 = yes)", y = "Intimacy") +
    workshop_theme(pal, base_size = 10)
}

plot_conflict_lines <- function(rows, show_observations = FALSE,
                                pal = plot_palettes$light,
                                group_label = "Relationship quality") {
  individual_lines <- distinct(rows, id, category, conflict, predicted)
  population_lines <- distinct(rows, category, conflict, typical)
  ggplot(rows, aes(conflict, intimacy)) +
    (if (show_observations)
      geom_point(color = pal$participant, size = 1, alpha = 0.35)) +
    geom_line(
      data = individual_lines, aes(y = predicted, group = id),
      color = pal$participant, linewidth = 0.5
    ) +
    geom_line(
      data = population_lines, aes(y = typical, group = category),
      color = pal$fitted, linewidth = 1.2
    ) +
    facet_wrap(vars(category), labeller = labeller(
      category = function(x) paste(group_label, x, sep = ": ")
    )) +
    scale_x_continuous(breaks = 0:1) +
    labs(x = "Conflict today (0 = no, 1 = yes)", y = "Intimacy") +
    workshop_theme(pal)
}
