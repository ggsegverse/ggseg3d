describe("ggseg3d routes user data through the shared join", {
  # The join itself is tested in ggseg.formats.
  atlas <- ggseg.formats::dk()

  it("lands the caller's values on the vertices path", {
    values <- data.frame(
      region = sort(unique(ggseg.formats::atlas_regions(atlas)))[1:2],
      p = c(1, 2),
      stringsAsFactors = FALSE
    )

    prepared <- prepare_atlas_data(atlas, values)

    expect_true("p" %in% names(prepared))
    expect_setequal(stats::na.omit(unique(prepared$p)), c(1, 2))
  })

  it("averages repeated rows for a region instead of drawing it twice", {
    # The same data has to give the same number in 3D as it does in 2D,
    # where ggseg aggregates with mean by default.
    region <- sort(unique(ggseg.formats::atlas_regions(atlas)))[1]
    values <- data.frame(
      region = c(region, region),
      p = c(1, 3),
      stringsAsFactors = FALSE
    )

    # The warning is part of the contract: a silent numeric change is worse
    # than the overplotting it replaces. It fires once per session, so it is
    # claimed here and the later tests legitimately expect silence.
    expect_warning(
      prepared <- prepare_atlas_data(atlas, values),
      class = "ggseg_collapsed_rows"
    )

    expect_identical(unique(stats::na.omit(prepared$p)), 2)
    # The harm is the fan-out itself: two rows for one region draw its mesh
    # twice. Duplicates carrying the same value would pass the check above.
    expect_identical(
      nrow(prepared),
      nrow(ggseg.formats::atlas_vertices(atlas))
    )
  })

  it("honours fun, so the pre-aggregation behaviour is reachable", {
    region <- sort(unique(ggseg.formats::atlas_regions(atlas)))[1]
    values <- data.frame(
      region = c(region, region),
      p = c(1, 3),
      stringsAsFactors = FALSE
    )

    prepared <- prepare_atlas_data(atlas, values, fun = max)

    expect_identical(unique(stats::na.omit(prepared$p)), 3)
  })

  it("averages repeated rows on the mesh path too", {
    mesh_atlas <- ggseg.formats::aseg()
    label <- ggseg.formats::atlas_labels(mesh_atlas)[1]
    values <- data.frame(
      label = c(label, label),
      p = c(10, 20),
      stringsAsFactors = FALSE
    )

    prepared <- prepare_mesh_atlas_data(mesh_atlas, values)

    expect_identical(unique(stats::na.omit(prepared$p)), 15)
  })

  it("keeps the mesh path to one row per label as well", {
    mesh_atlas <- ggseg.formats::aseg()
    label <- ggseg.formats::atlas_labels(mesh_atlas)[1]
    values <- data.frame(
      label = c(label, label),
      p = c(10, 10),
      stringsAsFactors = FALSE
    )

    prepared <- prepare_mesh_atlas_data(mesh_atlas, values)

    expect_identical(
      nrow(prepared),
      nrow(ggseg.formats::atlas_meshes(mesh_atlas))
    )
  })

  it("reports a region that is not in the atlas", {
    expect_warning(
      prepare_atlas_data(atlas, data.frame(region = "nowhere", p = 1)),
      class = "ggseg_unmatched_data"
    )
  })

  it("aborts when the caller's data has no key to join by", {
    expect_error(
      prepare_atlas_data(atlas, data.frame(roi = "a", p = 1)),
      class = "ggseg_no_join_keys"
    )
  })

  it("lets the atlas keep its own column when the caller shadows it", {
    # dk() carries `lobe`; the atlas's values win, as they do in 2D.
    values <- data.frame(
      region = sort(unique(ggseg.formats::atlas_regions(atlas)))[1:2],
      lobe = c("mine", "mine"),
      stringsAsFactors = FALSE
    )

    prepared <- prepare_atlas_data(atlas, values)

    expect_false("atlas_lobe" %in% names(prepared))
    expect_false("mine" %in% prepared$lobe)
    expect_setequal(
      unique(prepared$lobe),
      unique(
        ggseg.formats::atlas_core(
          atlas
        )$lobe
      )
    )
  })

  it("draws both hemispheres when the caller's data names one", {
    # The renderer filters on `hemi`. A caller's `hemi` column used to
    # shadow the atlas's, leaving it NA on every unmatched row, and the
    # other hemisphere drew nothing at all.
    labels <- grep(
      "^lh_",
      ggseg.formats::atlas_labels(atlas),
      value = TRUE
    )[1:3]
    values <- data.frame(
      label = labels,
      hemi = "left",
      p = 1:3,
      stringsAsFactors = FALSE
    )

    prepared <- prepare_atlas_data(atlas, values)

    expect_false(anyNA(prepared$hemi))
    expect_setequal(unique(prepared$hemi), c("left", "right"))
  })

  it("lands the caller's values on the mesh path", {
    mesh_atlas <- ggseg.formats::aseg()
    values <- data.frame(
      label = ggseg.formats::atlas_labels(mesh_atlas)[1:2],
      p = c(10, 20),
      stringsAsFactors = FALSE
    )

    prepared <- prepare_mesh_atlas_data(mesh_atlas, values)

    expect_true("p" %in% names(prepared))
    expect_setequal(stats::na.omit(unique(prepared$p)), c(10, 20))
  })

  it("aborts on mesh data with no key, where it used to carry on", {
    # This warned and returned the atlas untouched, so a typo drew nothing.
    expect_error(
      prepare_mesh_atlas_data(
        ggseg.formats::aseg(),
        data.frame(roi = "a", p = 1)
      ),
      class = "ggseg_no_join_keys"
    )
  })
})

test_that("check_ggseg3d passes for valid widget", {
  p <- ggseg3d()
  expect_silent(check_ggseg3d(p))
})

test_that("check_ggseg3d errors for non-widget", {
  expect_error(
    check_ggseg3d(list()),
    "ggseg3d"
  )

  expect_error(
    check_ggseg3d(data.frame()),
    "ggseg3d"
  )

  expect_error(
    check_ggseg3d("not a widget"),
    "ggseg3d"
  )
})

test_that("check_ggseg3d reports correct argument name", {
  my_var <- list()
  expect_error(
    check_ggseg3d(my_var),
    "my_var"
  )
})

test_that("range_norm normalizes to 0-1 range", {
  result <- range_norm(c(0, 5, 10))
  expect_equal(result, c(0, 0.5, 1))

  result <- range_norm(c(10, 20, 30, 40))
  expect_identical(result, c(0, 1 / 3, 2 / 3, 1))
})

test_that("range_norm handles single value", {
  result <- range_norm(c(5, 5))
  expect_true(is.nan(result[1]) || result[1] == 0)
})


describe("fun reaches the aggregation from the user's call", {
  # Mutation-proven: `fun` can be dropped at any of the five forwarding
  # sites and the rest of the suite stays green, while the user who asked
  # for `max` silently gets the mean.
  counting_fun <- function(env) {
    function(x) {
      env$calls <- env$calls + 1L
      max(x)
    }
  }

  doubled <- function(atlas) {
    label <- ggseg.formats::atlas_labels(atlas)[1]
    data.frame(label = c(label, label), p = c(1, 3), stringsAsFactors = FALSE)
  }

  calls_via <- function(atlas, plot) {
    env <- new.env()
    env$calls <- 0L
    suppressWarnings(plot(atlas, doubled(atlas), counting_fun(env)))
    env$calls
  }

  it("through ggseg3d() itself", {
    expect_gt(
      calls_via(ggseg.formats::dk(), function(atlas, values, fun) {
        ggseg3d(atlas = atlas, .data = values, colour_by = "p", fun = fun)
      }),
      0L
    )
  })

  it("through each atlas type's method", {
    atlases <- list(
      cortical = ggseg.formats::dk(),
      subcortical = ggseg.formats::aseg(),
      tract = ggseg.formats::tracula()
    )

    reached <- vapply(
      atlases,
      calls_via,
      integer(1),
      plot = function(atlas, values, fun) {
        prepare_brain_meshes(atlas, .data = values, fun = fun)
      }
    )

    expect_true(all(reached > 0L))
  })

  it("on the cerebellar surface and its deep nuclei separately", {
    # The cerebellar method aggregates twice, once per geometry slot. A
    # forward dropped on one of them gives the surface and the nuclei
    # different numbers from the same data.
    atlas <- cerebellar_with_nuclei()

    expect_identical(
      calls_via(atlas, function(atlas, values, fun) {
        prepare_brain_meshes(atlas, .data = values, fun = fun)
      }),
      2L
    )
  })
})
