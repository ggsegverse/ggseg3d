#' Plot 3D brain parcellations
#'
#' `ggseg3d` creates and returns an interactive Three.js brain mesh
#' visualization. Dispatches to atlas-type-specific methods via
#' [prepare_brain_meshes()].
#'
#' @author Athanasia Mowinckel and Didac Piñeiro
#'
#' @param data A data.frame to use for plot aesthetics. Must include a
#'   column called "region" corresponding to regions.
#' @param atlas A `ggseg_atlas` object containing 3D vertex mappings, or a
#'   string naming an atlas function (deprecated).
#' @param label_by String. Column name used as hover label for each region.
#' @param text_by String. Column name for extra hover text shown below the
#'   region label.
#' @param colour_by String. Column name mapped to mesh colours.
#' @param label,text,colour `r lifecycle::badge("deprecated")` Use
#'   `label_by`, `text_by`, and `colour_by` instead.
#' @param .data `r lifecycle::badge("deprecated")` Use `data` instead.
#' @param palette Character vector of colour names or hex colours. May
#'   instead be a named numeric vector whose names are the colours and whose
#'   values are the breakpoints those colours sit at.
#' @param na_colour String. Colour drawn for regions with no value in
#'   `data`, as a colour name or a hex code.
#' @param na_alpha Numeric between 0 and 1. Opacity of regions with no
#'   value in `data`: `1` (default) draws them opaque in `na_colour`,
#'   lower values fade them. Cortical and cerebellar surfaces fade
#'   per vertex, subcortical structures and tracts per mesh.
#' @param fun Function used to combine multiple `data` rows that map to the
#'   same atlas region. Defaults to [mean()], matching
#'   [ggseg::geom_brain()], so the same data gives the same value in 2D and
#'   in 3D. Any function reducing a vector to a single value works (e.g.
#'   [median()], [max()]). It applies to numeric columns only; non-numeric
#'   ones take the first value of the group. `NA` values propagate: pass
#'   `fun = function(x) mean(x, na.rm = TRUE)` to drop them instead of
#'   drawing the whole region in `na_colour`.
#' @param ... Type-specific arguments passed to the atlas method.
#'   See section **Type-specific arguments** below.
#'
#' @template type-specific-args
#'
#' @return an htmlwidget object for interactive 3D brain visualization
#'
#' @seealso [pan_camera()] for camera position, [set_background()] for
#'   background colour, [set_legend()] for legend visibility
#'
#' @importFrom dplyr filter full_join select distinct summarise mutate
#' @importFrom tidyr unite
#' @importFrom htmlwidgets createWidget sizingPolicy
#' @importFrom lifecycle deprecate_warn deprecated
#' @importFrom rlang %||%
#'
#' @examples
#' ggseg3d()
#' ggseg3d(hemisphere = "left") |> pan_camera("left lateral")
#' ggseg3d() |> set_legend(FALSE)
#' ggseg3d() |> set_background("black")
#'
#' @family brain plots
#' @export
ggseg3d <- function(
  data = NULL,
  atlas = dk(),
  label_by = "region",
  text_by = NULL,
  colour_by = "colour",
  palette = NULL,
  na_colour = "darkgrey",
  na_alpha = 1,
  fun = mean,
  ...,
  label = deprecated(),
  text = deprecated(),
  colour = deprecated(),
  .data = deprecated()
) {
  if (lifecycle::is_present(.data)) {
    lifecycle::deprecate_warn("3.0.0", "ggseg3d(.data)", "ggseg3d(data)")
    data <- .data
  }
  if (lifecycle::is_present(label)) {
    lifecycle::deprecate_warn("2.1.0", "ggseg3d(label=)", "ggseg3d(label_by=)")
    label_by <- label
  }
  if (lifecycle::is_present(text)) {
    lifecycle::deprecate_warn("2.1.0", "ggseg3d(text=)", "ggseg3d(text_by=)")
    text_by <- text
  }
  if (lifecycle::is_present(colour)) {
    lifecycle::deprecate_warn(
      "2.1.0",
      "ggseg3d(colour=)",
      "ggseg3d(colour_by=)"
    )
    colour_by <- colour
  }

  atlas <- if (is.character(atlas)) {
    lifecycle::deprecate_warn(
      "2.0.0",
      "ggseg3d(atlas = 'must be a ggseg_atlas object')",
      details = "Pass atlas objects directly, e.g. `atlas = dk()`."
    )
    tryCatch(match.fun(atlas)(), error = function(e) {
      cli::cli_abort("Could not find atlas {.val {atlas}}.")
    })
  } else {
    atlas
  }

  # Upgraded first: atlas packages still ship the pre-3.0.0 tagged list.
  atlas <- ggseg.formats::as_ggseg_atlas(atlas)

  if (!is_unified_atlas(atlas)) {
    cli::cli_abort(c(
      "Atlas must be a {.cls ggseg_atlas} object with 3D data.",
      "i" = "Use atlases from {.pkg ggseg.formats}.",
      "i" = "Create atlases with
             {.fn ggseg.extra::create_cortical_from_labels}."
    ))
  }

  prepared <- prepare_brain_meshes(
    atlas,
    data = data,
    label_by = label_by,
    text_by = text_by,
    colour_by = colour_by,
    palette = palette,
    na_colour = na_colour,
    na_alpha = na_alpha,
    fun = fun,
    ...
  )

  create_ggseg3d_widget(
    prepared$meshes,
    prepared$legend_data,
    space = atlas_coordinate_space(atlas)
  )
}


#' @export
#' @keywords internal
prepare_brain_meshes.default <- function(atlas, ...) {
  cls <- paste(class(atlas), collapse = "/") # nolint: object_usage_linter.
  cli::cli_abort(c(
    "No method for atlas of class {.val {cls}}.",
    "i" = "Expected {.cls cortical_atlas}, {.cls subcortical_atlas},
    {.cls tract_atlas}, {.cls cerebellar_atlas}, or {.cls hippocampal_atlas}."
  ))
}

#' @method prepare_brain_meshes cortical_atlas
#' @inheritParams ggseg3d
#' @param hemisphere Character vector of hemispheres: `"left"`, `"right"`.
#'   `"lh"` and `"rh"` are accepted as well. The order given is the order the
#'   hemispheres are drawn in.
#' @param edge_by Column name for region boundary edge grouping
#' @param split_boundaries Draw parcel borders where the parcellation puts
#'   them, rather than on the nearest mesh edge (`TRUE`, the default). Faces
#'   straddling a border are cut along the crossed edges' midpoints, which
#'   removes the roughly one-triangle-wide fringe along every border -- about
#'   3 mm on an fsaverage5 surface. It costs around half the vertices again on
#'   the surfaces it touches; set `FALSE` for the smaller widget.
#' @inheritParams resolve_brain_mesh
#' @export
#' @rdname prepare_brain_meshes
#' @keywords internal
prepare_brain_meshes.cortical_atlas <- function(
  atlas,
  data = NULL,
  surface = "LCBC",
  hemisphere = c("left", "right"),
  label_by = "region",
  text_by = NULL,
  colour_by = "colour",
  palette = NULL,
  na_colour = "darkgrey",
  na_alpha = 1,
  edge_by = NULL,
  brain_meshes = NULL,
  split_boundaries = TRUE,
  fun = mean,
  ...
) {
  # An unknown argument used to land in `...` and vanish: asking a subcortical
  # atlas for `hemisphere` -- which only the cortical method takes -- returned
  # both hemispheres and said nothing.
  rlang::check_dots_empty()

  surface <- if (surface == "LCBC") "inflated" else surface
  hemisphere <- normalize_hemisphere(hemisphere)

  atlas_data <- prepare_atlas_data(atlas, data, fun)
  result <- apply_colours_and_legend(
    atlas_data,
    colour_by,
    palette,
    na_colour,
    label_by,
    na_alpha,
    text_by = text_by
  )
  meshes <- build_cortical_meshes(
    result$atlas_data,
    hemisphere,
    surface,
    na_colour,
    edge_by,
    brain_meshes,
    text_by = text_by,
    label_by = label_by,
    na_alpha = na_alpha,
    split_boundaries = split_boundaries
  )

  list(meshes = meshes, legend_data = result$legend_data)
}

#' @method prepare_brain_meshes subcortical_atlas
#' @export
#' @rdname prepare_brain_meshes
#' @keywords internal
prepare_brain_meshes.subcortical_atlas <- function(
  atlas,
  data = NULL,
  label_by = "region",
  text_by = NULL,
  colour_by = "colour",
  palette = NULL,
  na_colour = "darkgrey",
  na_alpha = 1,
  fun = mean,
  ...
) {
  # An unknown argument used to land in `...` and vanish: asking a subcortical
  # atlas for `hemisphere` -- which only the cortical method takes -- returned
  # both hemispheres and said nothing.
  rlang::check_dots_empty()

  atlas_data <- prepare_mesh_atlas_data(atlas, data, fun)
  result <- apply_colours_and_legend(
    atlas_data,
    colour_by,
    palette,
    na_colour,
    label_by,
    na_alpha,
    text_by = text_by
  )
  meshes <- build_subcortical_meshes(
    result$atlas_data,
    na_colour,
    text_by = text_by,
    label_by = label_by
  )

  list(meshes = meshes, legend_data = result$legend_data)
}

#' @method prepare_brain_meshes cerebellar_atlas
#' @param split_boundaries Draw parcel borders where the parcellation puts
#'   them, rather than on the nearest mesh edge (`TRUE`, the default). Faces
#'   straddling a border are cut along the crossed edges' midpoints, which
#'   removes the roughly one-triangle-wide fringe along every border -- about
#'   3 mm on an fsaverage5 surface. It costs around half the vertices again on
#'   the surfaces it touches; set `FALSE` for the smaller widget.
#' @param surface For a cerebellar atlas, `"suit"` (the default) draws the
#'   3D SUIT surface and `"suit_flat"` the SUIT flatmap, which needs
#'   ggseg.meshes. For a cortical atlas, see [resolve_brain_mesh()].
#' @param surface_opacity Numeric opacity for the cerebellar surface mesh.
#'   Defaults to `0.3` when deep nuclei are present and `1` otherwise.
#' @export
#' @rdname prepare_brain_meshes
#' @keywords internal
prepare_brain_meshes.cerebellar_atlas <- function(
  atlas,
  data = NULL,
  surface = c("suit", "suit_flat"),
  label_by = "region",
  text_by = NULL,
  colour_by = "colour",
  palette = NULL,
  na_colour = "darkgrey",
  na_alpha = 1,
  surface_opacity = NULL,
  split_boundaries = TRUE,
  fun = mean,
  ...
) {
  # An unknown argument used to land in `...` and vanish: asking a subcortical
  # atlas for `hemisphere` -- which only the cortical method takes -- returned
  # both hemispheres and said nothing.
  rlang::check_dots_empty()
  surface <- match.arg(surface)

  has_deep <- ggseg.formats::has_atlas_meshes(atlas)
  surface_opacity <- surface_opacity %||% if (has_deep) 0.3 else 1

  if (has_deep) {
    # Each slot joins separately, so on its own each reports the other's
    # labels as unmatched while both are drawn. Warn once, against the union.
    muffle <- function(cnd) invokeRestart("muffleWarning")
    atlas_data <- withCallingHandlers(
      prepare_atlas_data(atlas, data, fun),
      ggseg_unmatched_data = muffle
    )
    deep_data <- withCallingHandlers(
      prepare_mesh_atlas_data(atlas, data, fun),
      ggseg_unmatched_data = muffle
    )
    warn_unmatched_across_slots(data, atlas_data, deep_data)
  } else {
    atlas_data <- prepare_atlas_data(atlas, data, fun)
    deep_data <- NULL
  }

  # One pass over surface and nuclei: separately, each got its own range.
  result <- apply_colours_and_legend(
    dplyr::bind_rows(mesh_metadata(atlas_data), mesh_metadata(deep_data)),
    colour_by,
    palette,
    na_colour,
    label_by,
    na_alpha,
    text_by = text_by
  )
  coloured <- result$atlas_data
  # `coloured[-surface_rows, ]` selects nothing when surface_rows is empty.
  surface_rows <- seq_len(nrow(atlas_data))
  atlas_data[names(coloured)] <- coloured[surface_rows, ]

  meshes <- build_cerebellar_meshes(
    atlas_data,
    na_colour,
    text_by = text_by,
    label_by = label_by,
    opacity = surface_opacity,
    na_alpha = na_alpha,
    split_boundaries = split_boundaries,
    surface = surface
  )

  if (has_deep) {
    deep_data[names(coloured)] <- coloured[
      nrow(atlas_data) + seq_len(nrow(deep_data)),
    ]
    meshes <- c(
      meshes,
      build_subcortical_meshes(
        deep_data,
        na_colour,
        text_by = text_by,
        label_by = label_by
      )
    )
  }

  list(meshes = meshes, legend_data = result$legend_data)
}

#' @method prepare_brain_meshes hippocampal_atlas
#' @description For a hippocampal atlas the surface is always the HippUnfold
#'   midthickness of each hemisphere, from
#'   [ggseg.formats::get_hippocampal_mesh()], drawn where MNI space puts it.
#' @export
#' @rdname prepare_brain_meshes
#' @keywords internal
prepare_brain_meshes.hippocampal_atlas <- function(
  atlas,
  data = NULL,
  hemisphere = c("left", "right"),
  label_by = "region",
  text_by = NULL,
  colour_by = "colour",
  palette = NULL,
  na_colour = "darkgrey",
  na_alpha = 1,
  edge_by = NULL,
  split_boundaries = TRUE,
  fun = mean,
  ...
) {
  rlang::check_dots_empty()
  hemisphere <- normalize_hemisphere(hemisphere)

  atlas_data <- prepare_atlas_data(atlas, data, fun)
  result <- apply_colours_and_legend(
    atlas_data,
    colour_by,
    palette,
    na_colour,
    label_by,
    na_alpha,
    text_by = text_by
  )
  meshes <- build_cortical_meshes(
    result$atlas_data,
    hemisphere,
    surface = "hippunfold",
    na_colour,
    edge_by,
    text_by = text_by,
    label_by = label_by,
    na_alpha = na_alpha,
    split_boundaries = split_boundaries,
    resolve_mesh = resolve_hippocampal_mesh
  )

  list(meshes = meshes, legend_data = result$legend_data)
}

#' @method prepare_brain_meshes tract_atlas
#' @param tract_color `"palette"` (default) or `"orientation"`
#'   (direction-based RGB colouring)
#' @param tube_radius Numeric tube radius.
#' @param tube_segments Integer tube segment count.
#' @export
#' @rdname prepare_brain_meshes
#' @keywords internal
prepare_brain_meshes.tract_atlas <- function(
  atlas,
  data = NULL,
  label_by = "region",
  text_by = NULL,
  colour_by = "colour",
  palette = NULL,
  na_colour = "darkgrey",
  na_alpha = 1,
  tract_color = c("palette", "orientation"),
  tube_radius = 2,
  tube_segments = 10,
  fun = mean,
  ...
) {
  # An unknown argument used to land in `...` and vanish: asking a subcortical
  # atlas for `hemisphere` -- which only the cortical method takes -- returned
  # both hemispheres and said nothing.
  rlang::check_dots_empty()

  tract_color <- match.arg(tract_color)
  color_by <- if (tract_color == "orientation") "orientation" else "colour"

  atlas_data <- prepare_mesh_atlas_data(atlas, data, fun)
  result <- apply_colours_and_legend(
    atlas_data,
    colour_by,
    palette,
    na_colour,
    label_by,
    na_alpha,
    text_by = text_by
  )
  atlas_data <- result$atlas_data
  atlas_centerlines <- build_centerline_data(atlas, tube_radius, tube_segments)
  meshes <- build_tract_meshes(
    atlas_data,
    na_colour,
    color_by,
    atlas_centerlines,
    text_by = text_by,
    label_by = label_by
  )

  list(meshes = meshes, legend_data = result$legend_data)
}


# prepare_brain_meshes S3 generic ----

#' Prepare brain meshes and legend data
#'
#' S3 generic that dispatches to atlas-type-specific preparation methods.
#' Builds mesh data structures and legend data from a `ggseg_atlas`.
#'
#' @param atlas A `ggseg_atlas` object
#' @param ... Type-specific arguments passed to methods
#'
#' @return List with `meshes` (list of mesh entries) and `legend_data`
#' @rdname prepare_brain_meshes
#' @keywords internal
prepare_brain_meshes <- function(atlas, ...) {
  UseMethod("prepare_brain_meshes")
}


# Shared helpers ----

#' Apply colour palette and build legend data
#'
#' Shared pipeline step for all atlas types: applies colour palette to
#' atlas data and builds the legend data structure.
#'
#' @param atlas_data Prepared atlas data frame, with the columns each helper
#'   needs (label, colour, and either vertices or mesh).
#' @param colour_by Column name for colour values
#' @param label_by Column name for labels
#' @param text_by Column name for hover text, or `NULL`
#' @param na_colour Colour for NA values
#' @param na_alpha Alpha applied to regions with no data
#' @param palette Colour palette specification
#'
#' @return List with `atlas_data` and `legend_data`
#' @keywords internal
#' @noRd
apply_colours_and_legend <- function(
  atlas_data,
  colour_by,
  palette,
  na_colour,
  label_by,
  na_alpha = 1,
  text_by = NULL,
  call = rlang::caller_env()
) {
  check_plot_columns(
    atlas_data,
    colour_by = colour_by,
    label_by = label_by,
    text_by = text_by,
    call = call
  )

  colour_result <- apply_colour_palette(
    atlas_data,
    colour_by,
    palette,
    na_colour,
    na_alpha
  )
  atlas_data <- colour_result$data

  # nolint start: object_usage_linter
  legend_data <- build_legend_data(
    is_numeric = colour_result$is_numeric,
    data_min = colour_result$data_min,
    data_max = colour_result$data_max,
    palette = palette,
    pal_colours = colour_result$palette,
    colour_col = colour_by,
    label_col = label_by,
    fill_col = colour_result$fill,
    data = atlas_data
  )
  # nolint end

  list(atlas_data = atlas_data, legend_data = legend_data)
}


#' Build centerline data for tract atlases
#'
#' Extracts centerline data from a tract atlas and assembles the tube
#' generation parameters.
#'
#' @param atlas A `tract_atlas` object
#' @param tube_radius Optional radius override
#' @param tube_segments Optional segment count override
#'
#' @return List with centerlines, tube_radius, tube_segments, or NULL
#' @keywords internal
#' @noRd
build_centerline_data <- function(
  atlas,
  tube_radius = NULL,
  tube_segments = NULL
) {
  if (!ggseg.formats::has_atlas_centerlines(atlas)) {
    return(NULL)
  }

  list(
    centerlines = ggseg.formats::atlas_centerlines(atlas),
    tube_radius = tube_radius %||% 2,
    tube_segments = tube_segments %||% 10
  )
}
