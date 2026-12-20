#' Check if atlas is a unified ggseg_atlas
#'
#' Checks whether an atlas object is a valid `ggseg_atlas` that carries
#' geometry `ggseg3d` can render in 3D: cortical or cerebellar vertices,
#' subcortical meshes, or tract centerlines.
#'
#' This used to reach into the list [ggseg.formats::atlas_data()] returns,
#' because the geometry accessors abort rather than answer when a component is
#' absent and there was no way to ask. [ggseg.formats::has_atlas_3d()] is that
#' way, so nothing in `ggseg3d` inspects an atlas's structure any more.
#'
#' @param atlas An atlas object to check
#'
#' @return Logical indicating if this is a renderable unified ggseg_atlas
#' @noRd
#' @keywords internal
is_unified_atlas <- function(atlas) {
  ggseg.formats::is_ggseg_atlas(atlas) &&
    ggseg.formats::has_atlas_3d(atlas)
}


#' Attach the atlas colours a plot should use
#'
#' Overwrites the `colour` column with [ggseg.formats::atlas_plot_palette()],
#' which substitutes distinguishable colours when the atlas palette gives
#' every region the same colour. Reading [ggseg.formats::atlas_palette()]
#' instead renders such atlases as a single indistinguishable silhouette.
#'
#' @inheritParams prepare_brain_meshes
#' @param atlas_data Data frame with a `label` column
#'
#' @return `atlas_data` with a `colour` column
#' @keywords internal
#' @noRd
with_plot_colours <- function(atlas, atlas_data) {
  atlas_data <- drop_duplicate_labels(atlas_data)
  palette <- ggseg.formats::atlas_plot_palette(atlas)
  atlas_data$colour <- unname(palette[atlas_data$label])
  atlas_data
}


#' Keep one geometry row per label
#'
#' `label` is the key the palette and every geometry slot join on, so a
#' duplicated label fans one region into several rows: the renderer draws it
#' twice, doubling its vertex count and double-darkening it under alpha
#' compositing. ggseg.formats warns about this at construction, but only once
#' per session, so an atlas restored from a package `.rda` reaches the plot
#' silently. Legend assembly already de-duplicates on `label`; this does the
#' same for the geometry.
#'
#' @param atlas_data Data frame with a `label` column
#'
#' @return `atlas_data` with at most one row per `label`
#' @keywords internal
#' @noRd
drop_duplicate_labels <- function(atlas_data) {
  if (!"label" %in% names(atlas_data)) {
    return(atlas_data)
  }

  is_duplicate <- duplicated(atlas_data$label)
  if (!any(is_duplicate)) {
    return(atlas_data)
  }

  dupes <- unique(atlas_data$label[is_duplicate]) # nolint: object_usage_linter.
  cli::cli_warn(c(
    "Dropping {sum(is_duplicate)} duplicated atlas row{?s}: {.val {dupes}}.",
    "i" = "{.field label} must be unique; a duplicate draws the same region
           more than once."
  ))

  atlas_data[!is_duplicate, , drop = FALSE]
}


#' Prepare atlas data
#'
#' Extracts and prepares data from a ggseg_atlas object for rendering.
#' Joins vertices with core region info and plot palette colours.
#'
#' @param atlas A ggseg_atlas object
#' @param .data Optional user data to merge
#' @param fun Function reducing each region's numeric values to one value
#'
#' @return Prepared data frame with hemi, region, label, colour, and vertices
#' @keywords internal
#' @noRd
prepare_atlas_data <- function(atlas, .data, fun = mean) {
  atlas_data <- with_plot_colours(
    atlas,
    ggseg.formats::atlas_vertices(atlas)
  )

  join_user_data(atlas_data, .data, fun)
}


#' Prepare mesh-based atlas data
#'
#' Extracts and prepares data from a mesh-based ggseg_atlas object
#' (subcortical/tract) for rendering. Joins meshes with core region info
#' and plot palette colours.
#'
#' @param atlas A mesh-based ggseg_atlas object
#' @param .data Optional user data to merge
#' @param fun Function reducing each region's numeric values to one value
#'
#' @return Prepared data frame with hemi, region, label, colour, and mesh
#' @keywords internal
#' @noRd
prepare_mesh_atlas_data <- function(atlas, .data, fun = mean) {
  base_data <- if (ggseg.formats::has_atlas_centerlines(atlas)) {
    centerline_metadata(atlas)
  } else {
    ggseg.formats::atlas_meshes(atlas)
  }

  join_user_data(with_plot_colours(atlas, base_data), .data, fun)
}


#' Collapse user data to one row per region, then join it to the geometry
#'
#' A left join fans an atlas row into one copy per matching data row, and
#' a user column that shadows an atlas one renames the atlas's to
#' `atlas_<name>` -- which the renderer never looks for, so a `hemi` column
#' in `.data` draws nothing at all for the other hemisphere. ggseg collapses
#' and drops before joining, and the same data has to give the same number
#' in 3D as it does in 2D.
#'
#' @param atlas_data Geometry rows, already carrying plot colours
#' @param .data Optional user data
#' @param fun Function reducing each region's numeric values to one value
#'
#' @return `atlas_data` with the user columns joined on
#' @keywords internal
#' @noRd
join_user_data <- function(atlas_data, .data, fun) {
  if (is.null(.data)) {
    return(atlas_data)
  }

  keys <- ggseg.formats::resolve_join_keys(.data, atlas_data, arg = ".data")
  ggseg.formats::join_atlas_data(
    ggseg.formats::aggregate_brain_values(
      .data,
      keys,
      fun = fun,
      ignore = intersect(names(.data), setdiff(names(atlas_data), keys))
    ),
    atlas_data,
    keys = keys,
    arg = ".data"
  )
}


#' Tract centerline rows without their geometry columns
#'
#' Tract meshes are swept from the centerlines separately, so the prepared
#' data carries only the region metadata.
#'
#' @param atlas A tract `ggseg_atlas` object
#'
#' @return Data frame of centerline metadata
#' @keywords internal
#' @noRd
centerline_metadata <- function(atlas) {
  centerlines <- ggseg.formats::atlas_centerlines(atlas)
  geometry_cols <- c("points", "tangents")
  centerlines[, setdiff(names(centerlines), geometry_cols), drop = FALSE]
}


#' Atlas rows without their geometry
#'
#' Colouring reads the metadata columns only, so the surface and nuclei rows
#' of a cerebellar atlas can be stacked into one frame -- and so share one
#' colour scale -- once the geometry each carries is set aside.
#'
#' @param atlas_data Prepared atlas data frame, or `NULL`
#'
#' @return `atlas_data` without its `vertices` or `mesh` column
#' @keywords internal
#' @noRd
mesh_metadata <- function(atlas_data) {
  atlas_data[setdiff(names(atlas_data), c("vertices", "mesh"))]
}


#' Report data rows that matched neither geometry slot
#'
#' A cerebellar atlas carrying deep nuclei joins its surface and its nuclei
#' separately, so each join sees only half the labels and would report the
#' other half as unmatched. Only rows matching neither slot are really
#' unmatched.
#'
#' @param .data Optional user data, as passed to the renderer.
#' @param ... Prepared geometry frames, `NULL` entries ignored.
#'
#' @return `invisible(NULL)`, called for the warning.
#' @keywords internal
#' @noRd
warn_unmatched_across_slots <- function(.data, ...) {
  slots <- Filter(Negate(is.null), list(...))
  if (is.null(.data) || !length(slots)) {
    return(invisible(NULL))
  }

  keys <- ggseg.formats::resolve_join_keys(.data, slots[[1]], arg = ".data")
  drawn <- unique(do.call(
    rbind,
    lapply(slots, function(slot) as.data.frame(slot)[keys])
  ))

  ggseg.formats::warn_unmatched_atlas_data(.data, drawn, keys, arg = ".data")
}
