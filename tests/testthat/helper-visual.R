# Textual mesh summary for expect_snapshot().

# Short digest of the region -> colour pairing, which `n_colors` cannot see:
# any permutation of the palette across regions leaves the count identical.
# shortcut: digests the exact hex, so a snapshot of an interpolated (gradient)
# fill could differ marginally by platform; swap in a rank-coded pairing if a
# continuous-fill plot is ever snapshotted.
colour_join_digest <- function(m) {
  colors <- m$colors %||% character(0)
  if (length(colors) == 0) {
    return(NA_character_)
  }
  labels <- m$vertexLabels %||% rep(m$name %||% NA_character_, length(colors))
  pairs <- sort(unique(paste(labels, colors, sep = "=")))
  substr(rlang::hash(pairs), 1, 8)
}

widget_summary <- function(p, coord_digits = 1) {
  meshes <- p$x$meshes
  if (length(meshes) == 0) {
    return(data.frame())
  }

  rows <- lapply(meshes, function(m) {
    v <- m$vertices
    f <- m$faces
    x_range <- round(range(v$x), coord_digits)
    y_range <- round(range(v$y), coord_digits)
    z_range <- round(range(v$z), coord_digits)

    colors <- m$colors %||% character(0)
    colors <- colors[!is.na(colors)]

    data.frame(
      name = m$name %||% NA_character_,
      n_vertices = length(v$x),
      n_faces = if (is.null(f)) NA_integer_ else length(f$i),
      x_min = x_range[1],
      x_max = x_range[2],
      y_min = y_range[1],
      y_max = y_range[2],
      z_min = z_range[1],
      z_max = z_range[2],
      color_mode = m$colorMode %||% NA_character_,
      n_colors = length(unique(colors)),
      colour_join = colour_join_digest(m),
      opacity = m$opacity %||% 1,
      is_flatmap = isTRUE(m$isFlatmap),
      stringsAsFactors = FALSE
    )
  })

  do.call(rbind, rows)
}
