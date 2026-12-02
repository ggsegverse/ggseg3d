test_that("camera_preset_to_position returns correct vectors", {
  expect_identical(camera_preset_to_position("left lateral"), c(-350, 0, 0))
  expect_identical(camera_preset_to_position("right lateral"), c(350, 0, 0))
  expect_identical(camera_preset_to_position("left medial"), c(350, 0, 0))
  expect_identical(camera_preset_to_position("right medial"), c(-350, 0, 0))
  expect_identical(camera_preset_to_position("left superior"), c(-120, 0, 330))
  expect_identical(camera_preset_to_position("right inferior"), c(120, 0, -330))
  expect_identical(camera_preset_to_position("left anterior"), c(-120, 330, 0))
  expect_identical(
    camera_preset_to_position("right posterior"),
    c(120, -330, 0)
  )
})

test_that("camera_preset_to_position accepts underscore variants", {
  expect_identical(
    camera_preset_to_position("left_lateral"),
    camera_preset_to_position("left lateral")
  )
  expect_identical(
    camera_preset_to_position("right_superior"),
    camera_preset_to_position("right superior")
  )
})

test_that("camera_preset_to_position errors on unknown preset", {
  expect_error(
    camera_preset_to_position("top down"),
    "Unknown camera preset"
  )
})

test_that("look_at_origin produces orthonormal rotation matrix", {
  m <- look_at_origin(c(-350, 0, 0))
  expect_identical(dim(m), c(4L, 4L))
  expect_identical(m[4, ], c(0, 0, 0, 1))
  expect_identical(m[1:3, 4], c(0, 0, 0))

  rows <- m[1:3, 1:3]
  expect_equal(rows %*% t(rows), diag(3), tolerance = 1e-10)
})

test_that("look_at_origin handles vertical eye positions", {
  m <- look_at_origin(c(0, 0, 330))
  expect_identical(dim(m), c(4L, 4L))

  rows <- m[1:3, 1:3]
  expect_equal(rows %*% t(rows), diag(3), tolerance = 1e-10)
})

test_that("mesh_entry_to_mesh3d converts vertex-colored mesh", {
  entry <- make_mesh_entry(
    name = "test",
    vertices = data.frame(
      x = c(0, 1, 0, 1),
      y = c(0, 0, 1, 1),
      z = c(0, 0, 0, 1)
    ),
    faces = data.frame(i = c(1L, 2L), j = c(2L, 3L), k = c(3L, 4L)),
    colors = c("#FF0000", "#00FF00", "#0000FF", "#FFFFFF"),
    color_mode = "vertexcolor",
    opacity = 0.8
  )

  mesh3d <- mesh_entry_to_mesh3d(entry)

  expect_s3_class(mesh3d, "mesh3d")
  expect_identical(ncol(mesh3d$vb), 4L)
  expect_identical(ncol(mesh3d$it), 2L)
  expect_equal(mesh3d$material$alpha, 0.8)
  expect_length(mesh3d$material$color, 4)
  expect_identical(mesh3d$meshColor, "vertices")
})

test_that("mesh_entry_to_mesh3d handles 0-indexed faces from make_mesh_entry", {
  entry <- make_mesh_entry(
    name = "test",
    vertices = data.frame(
      x = c(0, 1, 0),
      y = c(0, 0, 1),
      z = c(0, 0, 0)
    ),
    faces = data.frame(i = 1L, j = 2L, k = 3L),
    colors = c("#FF0000", "#00FF00", "#0000FF"),
    color_mode = "vertexcolor"
  )

  expect_identical(entry$faces$i, 0L)
  expect_identical(entry$faces$j, 1L)
  expect_identical(entry$faces$k, 2L)

  mesh3d <- mesh_entry_to_mesh3d(entry)
  expect_identical(mesh3d$it[1, 1], 1L)
  expect_identical(mesh3d$it[2, 1], 2L)
  expect_identical(mesh3d$it[3, 1], 3L)
})

test_that("mesh_entry_to_mesh3d converts face-colored mesh", {
  entry <- make_mesh_entry(
    name = "test",
    vertices = data.frame(
      x = c(0, 1, 0, 1),
      y = c(0, 0, 1, 1),
      z = c(0, 0, 0, 1)
    ),
    faces = data.frame(i = c(1L, 2L), j = c(2L, 3L), k = c(3L, 4L)),
    colors = c("#FF0000", "#00FF00"),
    color_mode = "facecolor"
  )

  mesh3d <- mesh_entry_to_mesh3d(entry)
  expect_identical(mesh3d$meshColor, "faces")
  expect_length(mesh3d$material$color, 2)
})

test_that("prepare_brain_meshes returns meshes and legend_data", {
  prepared <- prepare_brain_meshes(
    dk(),
    hemisphere = "left",
    surface = "inflated"
  )

  expect_type(prepared, "list")
  expect_true("meshes" %in% names(prepared))
  expect_true("legend_data" %in% names(prepared))
  expect_gt(length(prepared$meshes), 0)
})

test_that("ggsegray errors on invalid atlas", {
  expect_error(
    ggsegray(atlas = list()),
    "ggseg_atlas"
  )
})

test_that("ggsegray errors when rgl not installed", {
  local_mocked_bindings(
    check_installed = function(pkg, ...) {
      if ("rgl" %in% pkg) {
        stop("rgl is required")
      }
    },
    .package = "rlang"
  )

  expect_error(ggsegray(hemisphere = "left"), "rgl")
})

test_that("ggsegray creates rgl scene", {
  p <- ggsegray(hemisphere = "left", atlas = dk())

  expect_s3_class(p, "ggsegray")
  expect_type(p$device, "integer")
  rgl::close3d()
})

test_that("ggsegray works with aseg atlas", {
  p <- ggsegray(atlas = aseg())

  expect_s3_class(p, "ggsegray")
  rgl::close3d()
})

test_that("pan_camera works with ggsegray", {
  p <- ggsegray(hemisphere = "left", atlas = dk()) |>
    pan_camera("left lateral")

  expect_s3_class(p, "ggsegray")
  rgl::close3d()
})

test_that("pan_camera with numeric vector works for ggsegray", {
  p <- ggsegray(hemisphere = "left", atlas = dk()) |>
    pan_camera(c(-400, 0, 0))

  expect_s3_class(p, "ggsegray")
  rgl::close3d()
})

test_that("set_background works with ggsegray", {
  p <- ggsegray(hemisphere = "left", atlas = dk()) |>
    set_background("black")

  expect_s3_class(p, "ggsegray")
  rgl::close3d()
})

test_that("add_glassbrain works with ggsegray", {
  p <- ggsegray(hemisphere = "left", atlas = dk()) |>
    add_glassbrain(hemisphere = "left")

  expect_s3_class(p, "ggsegray")
  rgl::close3d()
})

test_that("ggsegray piping chain works", {
  p <- ggsegray(atlas = aseg()) |>
    add_glassbrain(opacity = 0.15) |>
    pan_camera("right lateral") |>
    set_background("black")

  expect_s3_class(p, "ggsegray")
  rgl::close3d()
})

test_that("render_edges_rgl draws boundary edges", {
  entry <- make_mesh_entry(
    name = "test",
    vertices = data.frame(
      x = c(0, 1, 0, 1),
      y = c(0, 0, 1, 1),
      z = c(0, 0, 0, 0)
    ),
    faces = data.frame(i = c(1L, 2L), j = c(2L, 3L), k = c(3L, 4L)),
    colors = c("#FF0000", "#00FF00", "#0000FF", "#FF0000"),
    color_mode = "vertexcolor",
    boundary_edges = list(c(0L, 1L), c(1L, 2L)),
    edge_color = "#000000"
  )

  rgl::open3d()
  expect_silent(render_edges_rgl(entry))
  rgl::close3d()
})

test_that("render_edges_rgl skips when no edges", {
  entry <- make_mesh_entry(
    name = "test",
    vertices = data.frame(x = c(0, 1, 0), y = c(0, 0, 1), z = c(0, 0, 0)),
    faces = data.frame(i = 1L, j = 2L, k = 3L),
    colors = c("#FF0000", "#00FF00", "#0000FF"),
    color_mode = "vertexcolor"
  )

  expect_silent(render_edges_rgl(entry))
})

test_that("ggsegray renders edges when edge_by is set", {
  p <- ggsegray(
    atlas = dk(),
    hemisphere = "left",
    edge_by = "region"
  )

  expect_s3_class(p, "ggsegray")
  rgl::close3d()
})

test_that("check_ggsegray rejects non-ggsegray objects", {
  expect_error(check_ggsegray(list()), "ggsegray")
  expect_error(check_ggsegray("not a scene"), "ggsegray")
})

test_that("ggsegray errors on non-unified atlas", {
  expect_error(ggsegray(atlas = make_test_2d_only_atlas()), "no 3D data")
})

# This used to be asserted with a hand-built list carrying only `core` and an
# empty `data`, and it reported "no 3D data" -- which is not what is wrong
# with it. Now that the atlas is upgraded at the door, the structural
# complaint comes first, as it already did in `ggseg3d()`.
test_that("ggsegray names a structurally broken atlas as such", {
  broken <- structure(
    list(
      core = data.frame(label = "a", region = "r", hemi = "left"),
      data = structure(list(), class = "ggseg_atlas_data")
    ),
    class = "ggseg_atlas"
  )

  expect_error(
    ggsegray(atlas = broken),
    class = "ggseg.formats_invalid_atlas"
  )
})

test_that("pan_camera rejects bad type for ggsegray", {
  p <- ggsegray(hemisphere = "left", atlas = dk())

  expect_error(
    pan_camera(p, list(x = 1)),
    "character string or numeric"
  )
  rgl::close3d()
})

test_that("set_legend works with ggsegray", {
  p <- ggsegray(hemisphere = "left", atlas = dk())
  result <- set_legend(p)
  expect_s3_class(result, "ggsegray")
  rgl::close3d()
})

test_that("set_edges works with ggsegray", {
  p <- ggsegray(
    atlas = dk(),
    hemisphere = "left",
    edge_by = "region"
  )

  p2 <- set_edges(p, "red", width = 2)
  expect_s3_class(p2, "ggsegray")

  p3 <- set_edges(p2, NULL)
  expect_s3_class(p3, "ggsegray")
  expect_length(p3$edge_ids, 0)

  rgl::close3d()
})

test_that("ggsegray stores meshes and edge_ids", {
  p <- ggsegray(hemisphere = "left", atlas = dk())
  expect_true("meshes" %in% names(p))
  expect_true("edge_ids" %in% names(p))
  rgl::close3d()
})

test_that("print.ggsegray renders and returns the object invisibly", {
  p <- ggsegray(hemisphere = "left", atlas = dk())
  returned <- expect_invisible(print(p))
  expect_identical(returned, p)
  rgl::close3d()
})


test_that("set_legend renders continuous legend for numeric data", {
  some_data <- dplyr::tibble(
    region = c("precentral", "postcentral"),
    p = c(0.1, 0.5)
  )

  p <- ggsegray(
    .data = some_data,
    atlas = dk(),
    colour_by = "p",
    hemisphere = "left"
  )
  expect_identical(p$legend_data$type, "continuous")
  result <- set_legend(p)
  expect_s3_class(result, "ggsegray")
  rgl::close3d()
})

test_that("ggsegray deprecated params trigger warnings", {
  lifecycle::expect_deprecated(
    p <- ggsegray(hemisphere = "left", atlas = dk(), colour = "colour")
  )
  rgl::close3d()

  lifecycle::expect_deprecated(
    p <- ggsegray(hemisphere = "left", atlas = dk(), label = "label")
  )
  rgl::close3d()

  some_data <- data.frame(
    region = c("precentral", "insula"),
    p = c(0.1, 0.5),
    stringsAsFactors = FALSE
  )
  lifecycle::expect_deprecated(
    p <- ggsegray(.data = some_data, atlas = dk(), text = "p")
  )
  rgl::close3d()
})

describe("the camera preset vocabulary", {
  # Now exported, so ggseg.extra's snapshot pipeline reads these viewpoints
  # instead of keeping its own copy of the table. These pin the parts of the
  # vocabulary a caller outside this package depends on.
  presets <- c(
    "lateral",
    "medial",
    "superior",
    "inferior",
    "anterior",
    "posterior"
  )

  it("gives every advertised viewpoint a usable position", {
    # A viewpoint added to the table without a value returns NULL and aborts
    # downstream as a subscript error, not here.
    for (hemi in c("left", "right")) {
      for (view in presets) {
        pos <- camera_preset_to_position(paste(hemi, view))
        expect_length(pos, 3L)
        expect_true(all(is.finite(pos)))
      }
    }
  })

  it("names hemispheres left and right, not lh and rh", {
    # The ecosystem's hemi words. A caller holding FreeSurfer's spelling has
    # to translate, and this is what makes that a contract rather than a
    # coincidence.
    expect_error(camera_preset_to_position("lh_lateral"), "Unknown camera")
    expect_error(camera_preset_to_position("rh lateral"), "Unknown camera")
  })

  it("puts each viewpoint on the side its name claims", {
    # The mirror test below passes even if lateral and medial are swapped,
    # because swapping both hemispheres preserves the mirror relation. This is
    # what actually pins the names to directions, in RAS: +x right, +y
    # anterior, +z superior. Confirmed against rendered snapshots -- the
    # fiducial facing the camera matched the preset name in all 12 views.
    sign_of <- function(preset, axis) {
      sign(camera_preset_to_position(preset)[axis])
    }

    # A lateral view sits on the same side as its hemisphere; medial opposite.
    expect_identical(sign_of("left lateral", 1), -1)
    expect_identical(sign_of("left medial", 1), 1)
    expect_identical(sign_of("right lateral", 1), 1)
    expect_identical(sign_of("right medial", 1), -1)

    for (hemi in c("left", "right")) {
      expect_identical(sign_of(paste(hemi, "superior"), 3), 1)
      expect_identical(sign_of(paste(hemi, "inferior"), 3), -1)
      expect_identical(sign_of(paste(hemi, "anterior"), 2), 1)
      expect_identical(sign_of(paste(hemi, "posterior"), 2), -1)
    }
  })

  it("mirrors left and right across x for every viewpoint", {
    for (view in presets) {
      l <- camera_preset_to_position(paste("left", view))
      r <- camera_preset_to_position(paste("right", view))
      expect_identical(l[2:3], r[2:3])
      expect_identical(l[1], -r[1])
    }
  })
})
