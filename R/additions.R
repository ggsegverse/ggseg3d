#' Add glass brain to ggseg3d plot
#'
#' Adds a translucent brain surface to a ggseg3d plot for anatomical reference.
#' Particularly useful for subcortical and tract visualizations where spatial
#' context helps interpretation. Works with both htmlwidget (`ggseg3d`) and
#' rgl (`ggsegray`) objects. The default `"inflated"` surface ships with
#' `ggseg.formats`; every other surface is drawn from `ggseg.meshes`.
#'
#' @param p A `ggseg3d` widget or `ggsegray` rgl object.
#' @param hemisphere Character vector. Hemispheres to add: `"left"`,
#'   `"right"`, or both. `"lh"` and `"rh"` are accepted as well. The order
#'   given is the order the hemispheres are drawn in.
#' @param colour Character. Colour for the glass brain surface (hex or named).
#' @param opacity Numeric. Transparency of the glass brain (0-1).
#' @param fit Whether to scale an `"inflated"` glass brain onto the extent a
#'   real cortex occupies. `NULL`, the default, fits it when the plot it is
#'   joining carries anatomical coordinates of its own -- a mesh or centerline
#'   atlas -- and leaves it alone otherwise. An inflated surface has no
#'   anatomical position, so drawn raw around a mesh atlas it sits off-centre
#'   and 47 mm too long front to back. Ignored for anatomical surfaces, which
#'   are never moved, and for `ggsegray` objects, whose contents cannot be
#'   inspected.
#' @inheritParams resolve_brain_mesh
#'
#' @return The input object (modified), for piping.
#' @family brain modifiers
#' @export
#'
#' @examples
#' \donttest{
#' ggseg3d(atlas = aseg()) |>
#'   add_glassbrain("left", opacity = 0.2)
#' }
#' \dontrun{
#' # rgl requires OpenGL; not run in check environments.
#' ggsegray(atlas = aseg()) |>
#'   add_glassbrain(opacity = 0.15) |>
#'   pan_camera("right lateral")
#' }
add_glassbrain <- function(
  p,
  hemisphere = c("left", "right"),
  surface = "inflated",
  colour = "#CCCCCC",
  opacity = 0.3,
  brain_meshes = NULL,
  fit = NULL
) {
  is_rgl <- inherits(p, "ggsegray")

  if (is_rgl) {
    check_ggsegray(p)
  } else {
    check_ggseg3d(p)
    fit <- fit %||% !is.null(p$x$space)
    existing <- p$x$meshes %||% list()
    if (any(vapply(existing, function(m) isTRUE(m$isFlatmap), logical(1)))) {
      cli::cli_warn(c(
        "Skipping glassbrain: widget contains a flat (2D) mesh.",
        "i" = "Flatmap surfaces share no coordinate frame with anatomical
          meshes; combining them produces misaligned geometry."
      ))
      return(p)
    }
  }

  colour <- if (grepl("^#", colour)) colour else col2hex(colour)
  hemi_map <- c("left" = "lh", "right" = "rh")

  entries <- lapply(normalize_hemisphere(hemisphere), function(hemi) {
    hemi_short <- hemi_map[hemi]
    mesh <- resolve_brain_mesh(
      hemisphere = hemi_short,
      surface = surface,
      brain_meshes = brain_meshes
    )

    if (is.null(mesh)) {
      cli::cli_warn(
        "Brain mesh not available for {.val {hemi}} {.val {surface}}. Skipping."
      )
      return(NULL)
    }

    make_mesh_entry(
      name = paste("glass brain", hemi),
      vertices = mesh$vertices,
      faces = mesh$faces,
      colors = rep(colour, nrow(mesh$vertices)),
      color_mode = "vertexcolor",
      opacity = opacity
    )
  })
  entries <- Filter(Negate(is.null), entries)

  if (!is_rgl && isTRUE(fit) && is_inflated_surface(surface)) {
    entries <- fit_to_anatomical_extent(entries)
  }

  if (is_rgl) {
    lapply(entries, function(entry) {
      mesh3d <- mesh_entry_to_mesh3d(entry)
      rgl::shade3d(mesh3d)
    })
  } else {
    p$x$meshes <- c(entries, p$x$meshes)
  }

  p
}


#' Pan camera position of ggseg3d plot
#'
#' Sets the camera position for a ggseg3d widget or ggsegray rgl scene
#' to standard anatomical views or custom positions.
#'
#' @inheritParams add_glassbrain
#' @param camera string, list, or numeric vector. Camera position preset
#'   name, custom eye position list, or `c(x, y, z)` for rgl.
#'
#' \strong{Available camera presets:}
#' \itemize{
#' \item `left lateral` or `left_lateral`
#' \item `left medial` or `left_medial`
#' \item `right lateral` or `right_lateral`
#' \item `right medial` or `right_medial`
#' \item `left superior` or `left_superior`
#' \item `right superior` or `right_superior`
#' \item `left inferior` or `left_inferior`
#' \item `right inferior` or `right_inferior`
#' \item `left anterior` or `left_anterior`
#' \item `right anterior` or `right_anterior`
#' \item `left posterior` or `left_posterior`
#' \item `right posterior` or `right_posterior`
#' }
#'
#' @return The input object (modified), for piping.
#' @family brain modifiers
#' @export
#'
#' @examples
#' ggseg3d() |> pan_camera("right lateral")
#' \dontrun{
#' # rgl requires OpenGL; not run in check environments.
#' ggsegray(atlas = dk(), hemisphere = "left") |>
#'   pan_camera("left lateral")
#' }
pan_camera <- function(p, camera) {
  if (inherits(p, "ggsegray")) {
    check_ggsegray(p)

    cam_pos <- if (is.numeric(camera)) {
      camera
    } else if (is.character(camera)) {
      camera_preset_to_position(camera)
    } else {
      cli::cli_abort(c(
        "{.arg camera} must be a character string or numeric vector,",
        "not {.obj_type_friendly {camera}}."
      ))
    }

    um <- look_at_origin(cam_pos)
    rgl::view3d(userMatrix = um, fov = 0)
    return(p)
  }

  check_ggseg3d(p)
  if (!is.character(camera) && !is.list(camera)) {
    cli::cli_abort(c(
      "{.arg camera} must be a character string or list,",
      "not {.obj_type_friendly {camera}}."
    ))
  }

  p$x$options$camera <- camera
  p
}


#' Set background colour of ggseg3d plot
#'
#' Changes the background colour of a ggseg3d widget or ggsegray rgl scene.
#'
#' @inheritParams add_glassbrain
#' @param colour string. Background colour (hex or named colour)
#'
#' @return The input object (modified), for piping.
#' @family brain modifiers
#' @export
#'
#' @examples
#' ggseg3d() |> set_background("black")
#' \dontrun{
#' # rgl requires OpenGL; not run in check environments.
#' ggsegray(atlas = dk()) |> set_background("black")
#' }
set_background <- function(p, colour = "#ffffff") {
  if (inherits(p, "ggsegray")) {
    check_ggsegray(p)
    if (!grepl("^#", colour)) {
      colour <- col2hex(colour)
    }
    rgl::bg3d(color = colour)
    return(p)
  }

  check_ggseg3d(p)

  if (!grepl("^#", colour)) {
    colour <- col2hex(colour)
  }

  p$x$options$backgroundColor <- colour
  p
}


#' Set legend visibility
#'
#' For htmlwidget output, toggles legend visibility. For rgl output,
#' draws or removes the legend overlay.
#'
#' @inheritParams add_glassbrain
#' @param show logical. Whether to show the legend (default: TRUE)
#'
#' @return The input object, modified
#' @family brain modifiers
#' @export
#'
#' @examples
#' ggseg3d() |> set_legend(FALSE)
#' \dontrun{
#' # rgl requires OpenGL; not run in check environments.
#' ggsegray(hemisphere = "left") |> set_legend()
#' }
set_legend <- function(p, show = TRUE) {
  if (inherits(p, "ggsegray")) {
    check_ggsegray(p)
    if (show && !is.null(p$legend_data)) {
      render_legend_rgl(p$legend_data)
    }
    return(p)
  }

  check_ggseg3d(p)
  p$x$options$showLegend <- show
  p
}


#' Set widget dimensions
#'
#' Changes the width and height of a ggseg3d widget.
#'
#' @param p ggseg3d widget object
#' @param width numeric. Widget width in pixels (NULL for default)
#' @param height numeric. Widget height in pixels (NULL for default)
#'
#' @return ggseg3d widget object with updated dimensions
#' @family brain modifiers
#' @export
#'
#' @examples
#' ggseg3d() |>
#'   set_dimensions(width = 800, height = 600)
set_dimensions <- function(p, width = NULL, height = NULL) {
  check_ggseg3d(p)
  if (!is.null(width)) {
    p$width <- width
  }
  if (!is.null(height)) {
    p$height <- height
  }
  p
}


#' Set region boundary edges
#'
#' Adds coloured outlines around brain regions. This is useful for
#' highlighting region boundaries in figures. Works with both
#' htmlwidget (`ggseg3d`) and rgl (`ggsegray`) objects. For rgl,
#' edges must have been computed at creation time via `edge_by`.
#'
#' @inheritParams add_glassbrain
#' @param colour string. Edge colour (hex or named colour). Set to NULL to
#'   hide edges.
#' @param width numeric. Width of edge lines (default: 1). Note: line width > 1
#'   may not render on all systems due to WebGL limitations.
#'
#' @return The input object (modified), for piping.
#' @family brain modifiers
#' @export
#'
#' @section Lifecycle:
#' `r lifecycle::badge("experimental")`
#'
#' @examples
#' ggseg3d(hemisphere = "left", edge_by = "region") |>
#'   set_edges("black") |>
#'   pan_camera("left lateral")
#' \dontrun{
#' # rgl requires OpenGL; not run in check environments.
#' ggsegray(hemisphere = "left", edge_by = "region") |>
#'   set_edges("red", width = 2) |>
#'   pan_camera("left lateral")
#' }
set_edges <- function(p, colour = "black", width = 1) {
  lifecycle::signal_stage("experimental", "set_edges()")

  if (inherits(p, "ggsegray")) {
    check_ggsegray(p)

    if (length(p$edge_ids) > 0) {
      lapply(p$edge_ids, function(eid) rgl::pop3d(id = eid))
      p$edge_ids <- integer(0)
    }

    if (!is.null(colour)) {
      edge_col <- if (grepl("^#", colour)) colour else col2hex(colour)
      p$edge_ids <- unlist(lapply(p$meshes, function(mesh_entry) {
        render_edges_rgl(mesh_entry, colour = edge_col, width = width)
      }))
    }

    return(p)
  }

  check_ggseg3d(p)

  if (is.null(colour)) {
    p$x$meshes <- lapply(p$x$meshes, function(mesh) {
      mesh$edgeColor <- NULL
      mesh$edgeWidth <- NULL
      mesh
    })
  } else {
    edge_col <- if (grepl("^#", colour)) colour else col2hex(colour)
    p$x$meshes <- lapply(p$x$meshes, function(mesh) {
      mesh$edgeColor <- edge_col
      mesh$edgeWidth <- width
      mesh
    })
  }
  p
}


#' Enable flat shading for ggseg3d plot
#'
#' Disables lighting effects to show colors exactly as specified.
#' Useful for screenshots where accurate colour reproduction is needed,
#' such as atlas creation pipelines that extract contours from images.
#'
#' @inheritParams set_dimensions
#' @param flat logical. Enable flat shading (default: TRUE)
#'
#' @return ggseg3d widget object with updated shading
#' @family brain modifiers
#' @export
#'
#' @examples
#' ggseg3d() |>
#'   set_flat_shading()
set_flat_shading <- function(p, flat = TRUE) {
  check_ggseg3d(p)
  p$x$options$flatShading <- flat
  p
}


#' Enable orthographic camera for ggseg3d plot
#'
#' Uses orthographic projection instead of perspective. This eliminates
#' perspective distortion and ensures consistent sizing across all views.
#'
#' @inheritParams set_dimensions
#' @param ortho logical. Enable orthographic mode (default: TRUE)
#' @param frustum_size numeric. Size of the orthographic frustum. Controls
#'   how much of the scene is visible. Default 220 works well for brain meshes.
#'   Use the same value across all views for consistent sizing.
#'
#' @return ggseg3d widget object with updated camera mode
#' @family brain modifiers
#' @export
#'
#' @examples
#' ggseg3d() |>
#'   set_orthographic()
set_orthographic <- function(p, ortho = TRUE, frustum_size = 220) {
  check_ggseg3d(p)
  p$x$options$orthographic <- ortho
  p$x$options$frustumSize <- frustum_size
  p
}


#' Set hemisphere positioning mode
#'
#' Repositions cortical hemisphere meshes in a ggseg3d widget. Meshes are
#' produced with anatomical positioning by default (medial edges at x = 0).
#' Use this to centre each hemisphere at the origin for atlas-creation
#' snapshots, or to reapply anatomical positioning after manual edits.
#'
#' @inheritParams set_dimensions
#' @param positioning How to position hemispheres:
#'   - "anatomical": Medial surfaces adjacent at midline. Left at negative
#'     x, right at positive x. Default for displaying both hemispheres
#'     together.
#'   - "centered": Centre each hemisphere at the origin. Best for
#'     single-hemisphere snapshots where consistent sizing is needed.
#'
#' @details Only cortical hemisphere meshes are repositioned (those named
#'   `"<hemi> <surface>"`, e.g. `"left inflated"`). Subcortical, cerebellar
#'   and glassbrain meshes are left untouched.
#'
#' @return ggseg3d widget object with repositioned meshes
#' @family brain modifiers
#' @export
#'
#' @examples
#' # View both hemispheres anatomically positioned (default)
#' ggseg3d(hemisphere = c("left", "right")) |>
#'   pan_camera("left lateral")
#'
#' # Atlas creation: centered for consistent sizing
#' ggseg3d(hemisphere = "left") |>
#'   set_positioning("centered") |>
#'   set_orthographic() |>
#'   pan_camera("left lateral")
set_positioning <- function(p, positioning = c("anatomical", "centered")) {
  check_ggseg3d(p)
  positioning <- match.arg(positioning)

  surface_pattern <- paste0(
    "^(left|right) ",
    "(inflated|semi-inflated|white|pial|midthickness|",
    "sphere|smoothwm|orig)$"
  )

  p$x$meshes <- lapply(p$x$meshes, function(mesh) {
    name <- mesh$name %||% ""
    if (!grepl(surface_pattern, name)) {
      return(mesh)
    }

    is_left <- startsWith(name, "left ")
    vertices <- mesh$vertices
    x_range <- range(vertices$x)
    x_center <- mean(x_range)
    half_width <- (x_range[2] - x_range[1]) / 2

    vertices$x <- vertices$x - x_center
    if (positioning == "anatomical") {
      vertices$x <- vertices$x +
        if (is_left) -half_width else half_width
    }

    mesh$vertices <- vertices
    mesh
  })

  p
}


#' Save ggseg3d widget as image
#'
#' Takes a screenshot of a ggseg3d widget and saves it as a PNG image.
#' Requires a Chrome-based browser to be installed.
#'
#' @inheritParams set_dimensions
#' @param file string. Output file path (should end in .png)
#' @param width numeric. Image width in pixels (default: 600)
#' @param height numeric. Image height in pixels (default: 500)
#' @param delay numeric. Seconds to wait for widget to render before capture
#'   (default: 1)
#' @param zoom numeric. Zoom factor for higher resolution (default: 2)
#' @param ... Additional arguments passed to webshot2::webshot
#'
#' @return The file path (invisibly)
#' @export
#'
#' @examples
#' \dontrun{
#' ggseg3d() |>
#'   pan_camera("left lateral") |>
#'   snapshot_brain("brain.png")
#' }
# nocov start
snapshot_brain <- function(
  p,
  file,
  width = 600,
  height = 500,
  delay = 1,
  zoom = 2,
  ...
) {
  check_ggseg3d(p)
  rlang::check_installed("webshot2", "to save a widget as a PNG.")

  tmpfile <- tempfile(fileext = ".html")
  on.exit(unlink(tmpfile), add = TRUE)

  htmlwidgets::saveWidget(p, tmpfile, selfcontained = TRUE)

  webshot2::webshot(
    url = tmpfile,
    file = file,
    vwidth = width,
    vheight = height,
    delay = delay,
    zoom = zoom,
    ...
  )

  invisible(file)
}
# nocov end

#' Is this surface one with no anatomical position?
#'
#' Inflation moves every vertex, so an inflated surface describes no position
#' in a brain. It is also the only such surface this package draws -- pial,
#' white and the rest keep the anatomy they were measured from.
#' @noRd
is_inflated_surface <- function(surface) {
  identical(surface, "inflated")
}


#' Extent a real cortical surface occupies, in millimetres
#'
#' Both hemispheres of fsaverage5's white surface, which is a fixed template:
#' the same mesh in every FreeSurfer release, so this cannot drift. Measured
#' once rather than read at draw time, which would make a display convenience
#' depend on `ggseg.meshes` being installed.
#' @noRd
anatomical_extent <- function() {
  list(
    x = c(-65.6492, 66.7748),
    y = c(-102.7059, 66.0226),
    z = c(-44.4652, 76.5374)
  )
}


#' Scale an inflated glass brain onto the extent anatomy occupies
#'
#' An inflated surface is 216 mm front to back against a real 169 mm, and
#' reaches 42 mm further forward than any white-surface vertex, so drawn
#' around a mesh atlas it swallows the anatomy off-centre. Per axis, because
#' inflation does not distort the three evenly.
#'
#' This is positioning for display, which is the renderer's business and not
#' a property of any mesh -- nothing here is written back into an atlas, and
#' an anatomical surface is never touched.
#' @noRd
fit_to_anatomical_extent <- function(entries) {
  if (length(entries) == 0L) {
    return(entries)
  }
  axes <- c("x", "y", "z")
  target <- anatomical_extent()
  source <- lapply(axes, function(axis) {
    range(unlist(lapply(entries, function(e) e$vertices[[axis]])))
  })
  names(source) <- axes

  for (axis in axes) {
    from <- source[[axis]]
    to <- target[[axis]]
    if (diff(from) == 0) {
      next
    }
    scale <- diff(to) / diff(from)
    entries <- lapply(entries, function(e) {
      value <- e$vertices[[axis]]
      # x scales about the origin rather than onto the target box, so the
      # midline stays at zero and a hemisphere cannot drift across it.
      # Mapping the box instead moved it 1.1 mm, which is invisible but puts
      # part of the left hemisphere at positive x.
      e$vertices[[axis]] <- if (identical(axis, "x")) {
        value * scale
      } else {
        (value - from[1]) * scale + to[1]
      }
      e
    })
  }
  entries
}
