describe("ggseg3d routes user data through the shared join", {
  # The join is ggseg.formats::join_atlas_data(), and its own tests live
  # there. What belongs here is that both atlas shapes reach it and that its
  # decisions arrive intact in the frame ggseg3d renders from.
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

  it("gives the caller's column the plain name, the atlas's atlas_lobe", {
    # dk() carries `lobe`. Under the shared rule the caller's column keeps the
    # name -- their data is the subject of the plot -- so `edge_by = "lobe"`
    # groups by what they supplied, and the atlas's own stays reachable.
    values <- data.frame(
      region = sort(unique(ggseg.formats::atlas_regions(atlas)))[1:2],
      lobe = c("mine", "mine"),
      stringsAsFactors = FALSE
    )

    expect_warning(
      prepared <- prepare_atlas_data(atlas, values),
      class = "ggseg_shadowed_columns"
    )

    expect_true(all(c("lobe", "atlas_lobe") %in% names(prepared)))
    expect_false(any(grepl("lobe.x", names(prepared), fixed = TRUE)))
    expect_setequal(stats::na.omit(unique(prepared$lobe)), "mine")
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
    # data_merge_mesh() warned and returned the atlas untouched, so a mistyped
    # column meant a plot with none of the caller's values in it.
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
