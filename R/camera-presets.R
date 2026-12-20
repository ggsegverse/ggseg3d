#' The camera positions the viewers use
#'
#' The named viewpoints a 3D brain is rendered from, as camera positions in
#' the atlas's own coordinates. Each vector is where the camera sits; it looks
#' at the origin. The same vocabulary drives the rgl and rayshader renderers
#' and the Three.js viewer, so a figure made one way frames the brain like a
#' figure made another.
#'
#' Exported because the snapshot pipelines outside this package need the same
#' viewpoints: a second copy of the table drifts silently, and the symptom is
#' a figure framed differently from every other figure in the ecosystem rather
#' than an error.
#'
#' Superior and inferior both lean outward by the same offset, away from the
#' midline. Superior looked straight down until 2026-12-09, on the measured
#' ground that it loses regions: counting regions with a quarter of their
#' vertices visible on `dk`'s left hemisphere, 19 are visible straight down
#' and 15 at this lean.
#'
#' Those four are the medial bank -- cingulate, precuneus, retrosplenial --
#' and the medial view is where they are read. What the straight-down view
#' gave instead was a sliver of the medial wall along the top edge, enough to
#' be seen but not enough to interpret, which made the panel read as a view
#' from somewhere other than above. Seven medial-bank regions intrude at
#' straight down, three at half this lean, none here. The lean costs regions
#' that are covered elsewhere and buys a panel that reads as superior.
#'
#' Hemispheres are named `left` and `right`, the ecosystem's words, and either
#' a space or an underscore separates the two parts. A caller holding
#' FreeSurfer's `lh`/`rh` spelling translates on the way in.
#'
#' @param preset Character naming the viewpoint, such as `"left lateral"` or
#'   `"right_superior"`. Unknown names abort with the available list.
#' @return Numeric vector of length 3, the camera's `x`, `y`, `z`.
#' @export
#' @examples
#' camera_preset_to_position("left lateral")
#'
#' # A space and an underscore name the same viewpoint.
#' identical(
#'   camera_preset_to_position("right superior"),
#'   camera_preset_to_position("right_superior")
#' )
camera_preset_to_position <- function(preset) {
  presets <- list(
    "left lateral" = c(-350, 0, 0),
    "left_lateral" = c(-350, 0, 0),
    "left medial" = c(350, 0, 0),
    "left_medial" = c(350, 0, 0),
    "right lateral" = c(350, 0, 0),
    "right_lateral" = c(350, 0, 0),
    "right medial" = c(-350, 0, 0),
    "right_medial" = c(-350, 0, 0),
    "left superior" = c(-120, 0, 350),
    "left_superior" = c(-120, 0, 350),
    "right superior" = c(120, 0, 350),
    "right_superior" = c(120, 0, 350),
    "left inferior" = c(-120, 0, -330),
    "left_inferior" = c(-120, 0, -330),
    "right inferior" = c(120, 0, -330),
    "right_inferior" = c(120, 0, -330),
    "left anterior" = c(-120, 330, 0),
    "left_anterior" = c(-120, 330, 0),
    "right anterior" = c(120, 330, 0),
    "right_anterior" = c(120, 330, 0),
    "left posterior" = c(-120, -330, 0),
    "left_posterior" = c(-120, -330, 0),
    "right posterior" = c(120, -330, 0),
    "right_posterior" = c(120, -330, 0)
  )

  pos <- presets[[preset]]
  if (is.null(pos)) {
    # nolint next: object_usage_linter.
    available <- unique(gsub("_", " ", names(presets), fixed = TRUE))
    cli::cli_abort(c(
      "Unknown camera preset {.val {preset}}.",
      "i" = "Available presets: {.val {available}}"
    ))
  }

  pos
}
