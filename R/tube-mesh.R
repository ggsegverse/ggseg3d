#' Generate a tube mesh from a centerline
#'
#' Creates a 3D tube mesh around a centerline path using parallel transport
#' frames,
#' which give smooth geometry without twisting artefacts.
#' Exported for atlas-building packages such as ggseg.extra;
#' it is not part of the plotting interface.
#'
#' @param centerline Matrix with N rows and 3 columns (x, y, z coordinates).
#' @param radius Tube radius, either a single value or a vector of length N
#'   to vary the radius along the path.
#' @param segments Number of segments around the tube circumference. Higher
#'   values make smoother tubes but larger meshes.
#'
#' @return A list with:
#'   \itemize{
#'     \item `vertices`: data.frame with x, y, z columns
#'     \item `faces`: data.frame with i, j, k columns
#'       (1-indexed triangle vertices)
#'     \item `metadata`: list with n_centerline_points, centerline, tangents
#'   }
#'
#' @examples
#' centerline <- cbind(0:9, 0, 0)
#' mesh <- generate_tube_mesh(centerline, radius = 0.5, segments = 8)
#' str(mesh, max.level = 1)
#'
#' @keywords internal
#' @export
generate_tube_mesh <- function(centerline, radius = 0.5, segments = 8) {
  if (!is.matrix(centerline) || nrow(centerline) < 2) {
    cli::cli_abort("centerline must be a matrix with at least 2 rows")
  }

  n_points <- nrow(centerline)
  frames <- compute_parallel_transp_fr(centerline)

  if (length(radius) == 1) {
    radius <- rep(radius, n_points)
  } else if (length(radius) != n_points) {
    cli::cli_abort(
      "radius must be length 1 or {n_points}, got {length(radius)}"
    )
  }

  vertices <- tube_ring_vertices(
    centerline = centerline,
    radius = radius,
    frames = frames,
    segments = segments
  )
  faces <- tube_quad_faces(n_points = n_points, segments = segments)

  list(
    vertices = data.frame(
      x = vertices[, 1],
      y = vertices[, 2],
      z = vertices[, 3]
    ),
    faces = data.frame(i = faces[, 1], j = faces[, 2], k = faces[, 3]),
    metadata = list(
      n_centerline_points = n_points,
      centerline = centerline,
      tangents = frames$tangents
    )
  )
}


#' Offset centerline points into a ring of tube vertices
#' @noRd
tube_ring_vertices <- function(centerline, radius, frames, segments) {
  n_points <- nrow(centerline)
  angles <- seq(0, 2 * pi, length.out = segments + 1)[seq_len(segments)]

  grid <- expand.grid(j = seq_len(segments), i = seq_len(n_points))
  cos_a <- cos(angles[grid$j])
  sin_a <- sin(angles[grid$j])
  r <- radius[grid$i]
  offsets <- r *
    (cos_a * frames$normals[grid$i, ] + sin_a * frames$binormals[grid$i, ])
  centerline[grid$i, ] + offsets
}


#' Triangulate consecutive tube rings into faces
#' @noRd
tube_quad_faces <- function(n_points, segments) {
  n_faces <- (n_points - 1) * segments * 2

  fg <- expand.grid(j = seq_len(segments), i = seq_len(n_points - 1))
  j_next <- ifelse(fg$j == segments, 1L, fg$j + 1L)
  v1 <- (fg$i - 1L) * segments + fg$j
  v2 <- (fg$i - 1L) * segments + j_next
  v3 <- fg$i * segments + fg$j
  v4 <- fg$i * segments + j_next
  faces <- matrix(0L, nrow = n_faces, ncol = 3)
  odds <- seq(1, n_faces, by = 2)
  faces[odds, ] <- cbind(v1, v2, v3)
  faces[odds + 1L, ] <- cbind(v2, v4, v3)
  faces
}


#' Compute parallel transport frames along curve
#' @keywords internal
#' @noRd
compute_parallel_transp_fr <- function(curve) {
  n <- nrow(curve)

  tangents <- matrix(0, nrow = n, ncol = 3)
  for (i in seq_len(n - 1)) {
    tangents[i, ] <- curve[i + 1, ] - curve[i, ]
    len <- sqrt(sum(tangents[i, ]^2))
    if (len > 0) tangents[i, ] <- tangents[i, ] / len
  }
  tangents[n, ] <- tangents[n - 1, ]

  t0 <- tangents[1, ]
  arbitrary <- if (abs(t0[1]) < 0.9) c(1, 0, 0) else c(0, 1, 0)
  n0 <- cross_product(t0, arbitrary)
  n0_norm <- sqrt(sum(n0^2))
  if (n0_norm < 1e-10) {
    # Degenerate leading tangent: any unit vector serves as initial normal.
    n0 <- c(1, 0, 0)
    n0_norm <- 1
  }
  n0 <- n0 / n0_norm

  normals <- matrix(0, nrow = n, ncol = 3)
  binormals <- matrix(0, nrow = n, ncol = 3)

  normals[1, ] <- n0
  binormals[1, ] <- cross_product(t0, n0)

  for (i in seq_len(n - 1)) {
    t_curr <- tangents[i, ]
    t_next <- tangents[i + 1, ]

    cross_t <- cross_product(t_curr, t_next)
    cross_norm <- sqrt(sum(cross_t^2))

    if (cross_norm < 1e-10) {
      normals[i + 1, ] <- normals[i, ]
      binormals[i + 1, ] <- binormals[i, ]
    } else {
      axis <- cross_t / cross_norm
      angle <- acos(max(-1, min(1, sum(t_curr * t_next))))

      normals[i + 1, ] <- rotate_vector(normals[i, ], axis, angle)
      normals[i + 1, ] <- normals[i + 1, ] / sqrt(sum(normals[i + 1, ]^2))
      binormals[i + 1, ] <- cross_product(t_next, normals[i + 1, ])
    }
  }

  list(tangents = tangents, normals = normals, binormals = binormals)
}


#' Cross product of two 3D vectors
#' @keywords internal
#' @noRd
cross_product <- function(a, b) {
  c(
    a[2] * b[3] - a[3] * b[2],
    a[3] * b[1] - a[1] * b[3],
    a[1] * b[2] - a[2] * b[1]
  )
}


#' Rotate vector around axis by angle (Rodrigues' formula)
#' @keywords internal
#' @noRd
rotate_vector <- function(v, axis, angle) {
  cos_a <- cos(angle)
  sin_a <- sin(angle)
  v *
    cos_a +
    cross_product(axis, v) * sin_a +
    axis * sum(axis * v) * (1 - cos_a)
}
