sensors <- function(n = 3) {
  # paste0() treats a zero-length argument as "".
  out <- data.frame(
    x = (1:3) * 10,
    y = (1:3) * -5,
    z = (1:3) * 2,
    name = paste0("S", 1:3),
    stringsAsFactors = FALSE
  )
  out[seq_len(n), , drop = FALSE]
}

sphere_vertices <- nrow(unit_sphere()$vertices)

describe("unit_sphere()", {
  it("is a closed unit sphere", {
    s <- unit_sphere()
    expect_equal(
      range(sqrt(rowSums(s$vertices^2))),
      c(1, 1),
      tolerance = 1e-12
    )
  })

  it("indexes only vertices it has", {
    s <- unit_sphere()
    expect_true(all(unlist(s$faces) %in% seq_len(nrow(s$vertices))))
  })
})

describe("add_points()", {
  base <- function() ggseg3d(atlas = dk(), hemisphere = "left")

  it("adds one mesh holding every marker", {
    p <- add_points(base(), sensors(3), x = x, y = y, z = z)
    added <- p$x$meshes[[length(p$x$meshes)]]
    expect_identical(added$name, "points")
    expect_length(added$vertices$x, 3L * sphere_vertices)
    # A marker with vertices and no faces is invisible.
    expect_length(added$faces$i, 3L * nrow(unit_sphere()$faces))
    expect_true(all(unlist(added$faces) < 3L * sphere_vertices))
    expect_setequal(
      unique(added$faces$i %/% sphere_vertices),
      0:2
    )
  })

  it("draws one sphere per row even when a coordinate is constant", {
    # A scalar coordinate used to leave every marker but the first faceless.
    p <- add_points(base(), sensors(3), x = 0, y = y, z = z)
    added <- p$x$meshes[[length(p$x$meshes)]]
    expect_length(added$faces$i, 3L * nrow(unit_sphere()$faces))
    expect_length(added$colors, 3L * sphere_vertices)
  })

  it("colours every vertex it draws", {
    # A short colour vector leaves trailing vertices black in the renderer.
    p <- add_points(base(), sensors(3), x = x, y = y, z = z)
    added <- p$x$meshes[[length(p$x$meshes)]]
    expect_length(added$colors, length(added$vertices$x))
  })

  it("refuses a non-numeric coordinate", {
    d <- sensors(2)
    d$x <- factor(c("a", "b"))
    expect_error(add_points(base(), d, x = x, y = y, z = z), "must be numeric")
  })

  it("drops markers with missing coordinates, and says so", {
    d <- sensors(3)
    d$x[2] <- NA
    out <- NULL
    expect_warning(
      out <- add_points(base(), d, x = x, y = y, z = z),
      "missing coordinates"
    )
    added <- out$x$meshes[[length(out$x$meshes)]]
    expect_length(added$vertices$x, 2L * sphere_vertices)
  })

  it("rejects an opacity that is not a fraction", {
    expect_error(
      add_points(base(), sensors(1), x = x, y = y, z = z, opacity = 50),
      "between 0 and 1"
    )
  })

  it("carries opacity onto the entry", {
    p <- add_points(base(), sensors(1), x = x, y = y, z = z, opacity = 0.5)
    expect_equal(p$x$meshes[[length(p$x$meshes)]]$opacity, 0.5)
  })

  it("refuses a missing colour rather than drawing it white", {
    expect_error(
      add_points(
        base(),
        sensors(2),
        x = x,
        y = y,
        z = z,
        colour = c("red", NA)
      ),
      "missing value"
    )
  })

  it("refuses a malformed hex colour", {
    expect_error(
      add_points(base(), sensors(1), x = x, y = y, z = z, colour = "#GGGGGG"),
      "not a valid hex"
    )
  })

  it("leaves the brain meshes in place", {
    before <- length(base()$x$meshes)
    p <- add_points(base(), sensors(2), x = x, y = y, z = z)
    expect_length(p$x$meshes, before + 1L)
  })

  it("puts each marker at its own coordinates", {
    p <- add_points(base(), sensors(2), x = x, y = y, z = z, size = 1)
    v <- p$x$meshes[[length(p$x$meshes)]]$vertices
    first <- seq_len(sphere_vertices)
    # A UV sphere repeats poles and seam, so the vertex mean is not centre.
    midpoint <- function(v) mean(range(v))
    expect_equal(midpoint(v$x[first]), 10, tolerance = 1e-6)
    expect_equal(midpoint(v$y[first]), -5, tolerance = 1e-6)
    expect_equal(midpoint(v$z[first]), 2, tolerance = 1e-6)

    second <- sphere_vertices + first
    expect_equal(midpoint(v$x[second]), 20, tolerance = 1e-6)
    expect_equal(midpoint(v$z[second]), 4, tolerance = 1e-6)
  })

  it("scales a marker by size", {
    small <- add_points(base(), sensors(1), x = x, y = y, z = z, size = 1)
    big <- add_points(base(), sensors(1), x = x, y = y, z = z, size = 5)
    spread <- function(p) {
      diff(range(p$x$meshes[[length(p$x$meshes)]]$vertices$x))
    }
    expect_equal(spread(big) / spread(small), 5, tolerance = 1e-6)
  })

  it("accepts a colour per marker and converts names to hex", {
    p <- add_points(
      base(),
      sensors(2),
      x = x,
      y = y,
      z = z,
      colour = c("red", "#00FF00")
    )
    cols <- unique(p$x$meshes[[length(p$x$meshes)]]$colors)
    expect_setequal(toupper(cols), c("#FF0000", "#00FF00"))
  })

  it("errors when a per-marker argument is the wrong length", {
    expect_error(
      add_points(
        base(),
        sensors(3),
        x = x,
        y = y,
        z = z,
        colour = c("red", "blue")
      ),
      "length 1 or 3"
    )
    expect_error(
      add_points(base(), sensors(3), x = x, y = y, z = z, size = c(1, 2)),
      "length 1 or 3"
    )
  })

  it("carries hover text on the field the renderer reads", {
    # vertexTexts is read only inside a vertexLabels branch.
    p <- add_points(base(), sensors(2), x = x, y = y, z = z, text = name)
    added <- p$x$meshes[[length(p$x$meshes)]]
    expect_setequal(unique(added$vertexLabels), c("S1", "S2"))
    expect_length(added$vertexLabels, length(added$vertices$x))
  })

  it("adds no text when none is asked for", {
    p <- add_points(base(), sensors(2), x = x, y = y, z = z)
    expect_null(p$x$meshes[[length(p$x$meshes)]]$vertexLabels)
  })

  it("warns and changes nothing when data has no rows", {
    before <- length(base()$x$meshes)
    p <- NULL
    expect_warning(
      p <- add_points(base(), sensors(0), x = x, y = y, z = z),
      "no rows"
    )
    expect_length(p$x$meshes, before)
  })

  it("rejects something that is not a data frame", {
    expect_error(
      add_points(base(), list(x = 1, y = 2, z = 3), x = x, y = y, z = z),
      "data.frame"
    )
  })

  it("rejects something that is not a ggseg3d plot", {
    expect_error(
      add_points(list(), sensors(1), x = x, y = y, z = z),
      "ggseg3d"
    )
  })
})

describe("add_atlas()", {
  base <- function() ggseg3d(atlas = dk(), hemisphere = "left")

  it("appends the added atlas's meshes", {
    before <- length(base()$x$meshes)
    p <- add_atlas(base(), aseg())
    expect_gt(length(p$x$meshes), before)
  })

  it("keeps the original atlas's meshes first", {
    p <- add_atlas(base(), aseg())
    expect_identical(p$x$meshes[[1]]$name, base()$x$meshes[[1]]$name)
  })

  it("passes arguments through to the added atlas", {
    both <- add_atlas(base(), dk(), hemisphere = c("left", "right"))
    one <- add_atlas(base(), dk(), hemisphere = "left")
    expect_gt(length(both$x$meshes), length(one$x$meshes))
  })

  it("rejects something that is not an atlas", {
    expect_error(add_atlas(base(), list()), "ggseg_atlas")
  })

  it("refuses a flat atlas being added to an anatomical plot", {
    # It is the *added* atlas that is checked here.
    local_mocked_bindings(
      prepare_brain_meshes = function(...) {
        list(meshes = list(list(name = "flat", isFlatmap = TRUE)))
      }
    )
    out <- NULL
    expect_warning(out <- add_atlas(base(), aseg()), "flat")
    expect_length(out$x$meshes, length(base()$x$meshes))
  })

  it("warns and changes nothing when the atlas produces no meshes", {
    local_mocked_bindings(
      prepare_brain_meshes = function(...) list(meshes = list())
    )
    out <- NULL
    expect_warning(out <- add_atlas(base(), aseg()), "no meshes")
    expect_length(out$x$meshes, length(base()$x$meshes))
  })

  it("draws the added atlas on the surface the plot already uses", {
    host <- ggseg3d(atlas = dk(), hemisphere = "left", surface = "pial")
    out <- add_atlas(host, dk(), hemisphere = "left")
    names <- vapply(out$x$meshes, function(m) m$name, character(1))
    expect_true(all(grepl("pial$", names)))
  })

  it("refuses to combine a flat surface with anatomical meshes", {
    p <- base()
    p$x$meshes[[1]]$isFlatmap <- TRUE
    out <- NULL
    expect_warning(out <- add_atlas(p, aseg()), "flat")
    expect_length(out$x$meshes, length(p$x$meshes))
  })
})


describe("the rgl path", {
  it("accepts points and leaves a ggsegray a ggsegray", {
    p <- ggsegray(hemisphere = "left", atlas = dk()) |>
      add_points(sensors(2), x = x, y = y, z = z)
    expect_s3_class(p, "ggsegray")
    rgl::close3d()
  })

  it("accepts a second atlas", {
    p <- ggsegray(hemisphere = "left", atlas = dk()) |>
      add_atlas(aseg())
    expect_s3_class(p, "ggsegray")
    rgl::close3d()
  })
})


describe("space_mismatch_defect()", {
  it("passes when neither side carries coordinates of its own", {
    # A cortical atlas is indices into a surface this package supplies, so
    # its position is the surface's business, not the atlas's.
    expect_null(space_mismatch_defect(NULL, NULL))
    expect_null(space_mismatch_defect(
      NULL,
      list(space = "mni305", atlas = "a")
    ))
    expect_null(space_mismatch_defect(
      list(space = "mni305", atlas = "a"),
      NULL
    ))
  })

  it("passes when both declare the same space", {
    expect_null(space_mismatch_defect(
      list(space = "mni305", atlas = "aseg"),
      list(space = "mni305", atlas = "tracula")
    ))
  })

  it("refuses when the declared spaces differ, naming both", {
    defect <- space_mismatch_defect(
      list(space = "mni305", atlas = "aseg"),
      list(space = "mni152", atlas = "tracula")
    )

    expect_false(is.null(defect))
    expect_match(cli::ansi_strip(defect[[1]]), "aseg")
    expect_match(cli::ansi_strip(defect[[1]]), "mni152")
  })

  it("refuses when either space is unrecorded", {
    defect <- space_mismatch_defect(
      list(space = NULL, atlas = "aseg"),
      list(space = "mni305", atlas = "tracula")
    )

    expect_false(is.null(defect))
    expect_match(
      cli::ansi_strip(defect[[1]]),
      "do(es)? not record",
      perl = TRUE
    )
  })
})


describe("add_atlas() space handling", {
  it("combines two mesh atlases that agree on their space", {
    # Both record mni305 since ggseg.formats 0.0.4.9053, which is what the
    # space property was added for: this pairing used to be refused.
    p <- ggseg3d(atlas = aseg())
    before <- length(p$x$meshes)

    expect_no_warning(result <- add_atlas(p, tracula()))
    expect_gt(length(result$x$meshes), before)
  })

  it("skips a mesh atlas whose space cannot be compared with the host's", {
    # Built without a space rather than borrowing a bundled atlas that
    # happens to lack one: every bundled mesh atlas now records it.
    unrecorded <- ggseg.formats::ggseg_atlas(
      atlas = "unrecorded",
      type = "subcortical",
      core = ggseg.formats::atlas_core(aseg()),
      data = ggseg.formats::atlas_data(aseg())
    )
    p <- ggseg3d(atlas = unrecorded)
    before <- length(p$x$meshes)

    expect_warning(
      result <- add_atlas(p, tracula()),
      "record which coordinate space"
    )
    expect_length(result$x$meshes, before)
  })

  it("adds a mesh atlas to a surface-drawn host without complaint", {
    # The documented combination: a cortical host is positioned by the
    # surface, so there is no atlas-to-atlas comparison to make.
    p <- ggseg3d(atlas = dk(), hemisphere = "left")
    before <- length(p$x$meshes)

    expect_no_warning(result <- add_atlas(p, aseg()))
    expect_gt(length(result$x$meshes), before)
  })
})


describe("add_glassbrain() fitting", {
  it("fits an inflated surface onto the anatomical extent for a mesh host", {
    # Raw, an inflated surface runs -108 to 108 in y against a real brain's
    # -103 to 66, so it swallows a mesh atlas off-centre.
    p <- ggseg3d(atlas = aseg()) |> add_glassbrain(surface = "inflated")

    glass <- Filter(function(m) grepl("^glass brain", m$name), p$x$meshes)
    y <- range(unlist(lapply(glass, function(e) e$vertices$y)))

    expect_equal(y, anatomical_extent()$y, tolerance = 1e-6)
  })

  it("leaves it alone for a host that carries no coordinates", {
    # A cortical atlas is drawn on the surface, so there is nothing to line
    # the glass brain up with and no reason to move it.
    p <- ggseg3d(atlas = dk(), hemisphere = "left") |>
      add_glassbrain(surface = "inflated")

    glass <- Filter(function(m) grepl("^glass brain", m$name), p$x$meshes)
    y <- range(unlist(lapply(glass, function(e) e$vertices$y)))

    expect_gt(diff(y), diff(anatomical_extent()$y))
  })

  it("honours an explicit fit = FALSE on a mesh host", {
    p <- ggseg3d(atlas = aseg()) |>
      add_glassbrain(surface = "inflated", fit = FALSE)

    glass <- Filter(function(m) grepl("^glass brain", m$name), p$x$meshes)
    y <- range(unlist(lapply(glass, function(e) e$vertices$y)))

    expect_gt(diff(y), diff(anatomical_extent()$y))
  })

  it("never moves an anatomical surface", {
    skip_if_not_installed("ggseg.meshes")
    # white is real anatomy and already lines up; fitting it would be the bug.
    white <- ggseg.meshes::get_cortical_mesh("lh", "white")
    expected <- range(as.data.frame(white$vertices)[, 2])

    p <- ggseg3d(atlas = aseg()) |>
      add_glassbrain(hemisphere = "left", surface = "white")

    glass <- Filter(function(m) grepl("^glass brain", m$name), p$x$meshes)
    y <- range(unlist(lapply(glass, function(e) e$vertices$y)))

    expect_equal(y, expected, tolerance = 1e-6)
  })
})
