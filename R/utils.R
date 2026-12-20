check_ggseg3d <- function(
  p,
  arg = rlang::caller_arg(p),
  call = rlang::caller_env()
) {
  if (!inherits(p, "ggseg3d")) {
    cli::cli_abort(
      "{.arg {arg}} must be a {.cls ggseg3d} widget, not {.obj_type_friendly {p}}.", # nolint: line_length_linter.
      call = call
    )
  }
}


#' Check that the columns a plot maps actually exist
#'
#' A column name that is not in the prepared atlas data used to fail three
#' different ways: `colour_by` reached `atlas_data[[colour_by]]` as `NULL` and
#' died inside tibble's recycling code, `label_by` silently fell back to
#' `label`, and `text_by` silently produced no hover text. Validating all three
#' here means one message naming the typo and the columns available instead.
#'
#' @param atlas_data Prepared atlas data frame
#' @param colour_by,label_by,text_by Column names, or `NULL` when unset
#' @param call Environment to report the error against
#'
#' @return `invisible()`, called for its side effect
#' @keywords internal
#' @noRd
check_plot_columns <- function(
  atlas_data,
  colour_by = NULL,
  label_by = NULL,
  text_by = NULL,
  call = rlang::caller_env()
) {
  requested <- c(colour_by = colour_by, label_by = label_by, text_by = text_by)
  unknown <- requested[!requested %in% names(atlas_data)]

  if (length(unknown) == 0) {
    return(invisible())
  }

  # Geometry columns are list columns, never colour or label candidates.
  geometry_cols <- c("vertices", "mesh", "points", "tangents")
  available <- setdiff(names(atlas_data), geometry_cols) # nolint: object_usage_linter, line_length_linter.

  cli::cli_abort(
    c(
      "{.arg {names(unknown)}} names {?a column/columns} that the atlas data
       does not have: {.val {unname(unknown)}}.",
      "i" = "Available columns: {.field {available}}."
    ),
    call = call
  )
}


#' Canonical hemisphere names
#'
#' [resolve_brain_mesh()] takes `"lh"`/`"rh"` while the plotting functions take
#' `"left"`/`"right"`, so both spellings reach user-facing arguments. Both are
#' accepted and mapped to the long form the atlas data uses.
#'
#' @param hemisphere Character vector of hemisphere names
#' @param call Environment to report the error against
#'
#' @return Unique character vector of `"left"` and/or `"right"`
#' @keywords internal
#' @noRd
normalize_hemisphere <- function(hemisphere, call = rlang::caller_env()) {
  canonical <- c(
    left = "left",
    right = "right",
    lh = "left",
    rh = "right"
  )

  matched <- canonical[as.character(hemisphere)]

  if (anyNA(matched)) {
    unknown <- unique(hemisphere[is.na(matched)]) # nolint: object_usage_linter.
    cli::cli_abort(
      c(
        "{.arg hemisphere} must be {.val left} or {.val right}, not
         {.val {unknown}}.",
        "i" = "{.val lh} and {.val rh} are accepted as well."
      ),
      call = call
    )
  }

  unique(unname(matched))
}


col2hex <- function(colour) {
  # col2rgb(NA) is white, which would paint unmatched regions as the page.
  if (length(colour) != 1L || is.na(colour)) {
    cli::cli_abort(
      "{.arg na_colour} must be a single colour, not {.val {colour}}."
    )
  }
  col <- grDevices::col2rgb(colour)
  grDevices::rgb(
    red = col[1, ] / 255,
    green = col[2, ] / 255,
    blue = col[3, ] / 255
  )
}


make_mesh_entry <- function(
  name,
  vertices,
  faces,
  colors,
  color_mode = "vertexcolor",
  opacity = 1,
  hover_text = NULL,
  boundary_edges = NULL,
  edge_color = NULL,
  edge_width = NULL,
  vertex_labels = NULL,
  vertex_texts = NULL,
  vertex_alphas = NULL
) {
  entry <- list(
    name = name,
    vertices = list(
      x = unname(as.numeric(vertices$x)),
      y = unname(as.numeric(vertices$y)),
      z = unname(as.numeric(vertices$z))
    ),
    faces = list(
      i = unname(as.integer(faces$i - 1L)),
      j = unname(as.integer(faces$j - 1L)),
      k = unname(as.integer(faces$k - 1L))
    ),
    colors = unname(colors),
    colorMode = color_mode,
    opacity = opacity,
    hoverText = hover_text
  )

  if (!is.null(boundary_edges)) {
    entry$boundaryEdges <- boundary_edges
  }

  if (!is.null(edge_color)) {
    entry$edgeColor <- edge_color
    entry$edgeWidth <- edge_width %||% 1
  }

  if (!is.null(vertex_labels)) {
    entry$vertexLabels <- unname(vertex_labels)
  }

  if (!is.null(vertex_texts)) {
    entry$vertexTexts <- unname(vertex_texts)
  }

  # An all-opaque mesh keeps the renderer on the cheaper 3-component path.
  if (!is.null(vertex_alphas) && any(vertex_alphas < 1)) {
    entry$vertexAlphas <- unname(as.numeric(vertex_alphas))
  }

  entry
}


find_boundary_edges <- function(faces, vertex_colors) {
  i <- faces$i
  j <- faces$j
  k <- faces$k

  all_v1 <- c(i, j, k)
  all_v2 <- c(j, k, i)

  color1 <- vertex_colors[all_v1]
  color2 <- vertex_colors[all_v2]
  is_boundary <- color1 != color2
  is_boundary[is.na(is_boundary)] <- FALSE

  boundary_v1 <- all_v1[is_boundary]
  boundary_v2 <- all_v2[is_boundary]

  if (length(boundary_v1) == 0) {
    return(list())
  }

  min_v <- pmin(boundary_v1, boundary_v2)
  max_v <- pmax(boundary_v1, boundary_v2)

  # In doubles, not integers: the key is a vertex pair packed into one
  # number, and `(max_v - 1) * n_vertices` overflows past ~46,341 vertices.
  # An overflowed key is NA, and `duplicated()` calls every NA after the
  # first a duplicate -- so the edges are dropped rather than deduplicated.
  # Measured on a 169,628-vertex mesh: 7 of 2,000 boundary edges survived.
  n_vertices <- as.double(max(c(boundary_v1, boundary_v2)))
  edge_keys <- as.double(min_v) + (as.double(max_v) - 1) * n_vertices

  unique_idx <- !duplicated(edge_keys)
  unique_v1 <- boundary_v1[unique_idx]
  unique_v2 <- boundary_v2[unique_idx]

  mapply(
    function(a, b) c(a - 1L, b - 1L),
    unique_v1,
    unique_v2,
    SIMPLIFY = FALSE,
    USE.NAMES = FALSE
  )
}


get_palette <- function(palette) {
  if (is.null(palette)) {
    palette <- c("#440154", "#21918c", "#fde725")
  }

  if (!is.null(names(palette))) {
    pal_colours <- names(palette)
    pal_values <- unname(palette)
    pal_norm <- range_norm(pal_values)
  } else {
    pal_colours <- palette
    pal_norm <- seq(0, 1, length.out = length(pal_colours))
    pal_values <- seq(0, 1, length.out = length(pal_colours))
  }

  pal_colours <- if (length(palette) == 1) {
    data.frame(
      values = c(pal_values, pal_values + 1),
      norm = c(0, 1),
      orig = c(pal_colours, pal_colours),
      stringsAsFactors = FALSE
    )
  } else {
    data.frame(
      values = pal_values,
      norm = pal_norm,
      orig = pal_colours,
      stringsAsFactors = FALSE
    )
  }

  pal_colours
}

range_norm <- function(x) {
  (x - min(x)) / (max(x) - min(x))
}
