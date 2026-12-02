describe("join_atlas_data()", {
  atlas_data <- data.frame(
    label = c("a", "b", "a"),
    region = c("region a", "region b", "region a"),
    hemi = c("left", "left", "right"),
    stringsAsFactors = FALSE
  )

  it("joins the user's values onto the atlas rows", {
    user_data <- data.frame(
      label = c("a", "b"),
      value = c(10, 20),
      stringsAsFactors = FALSE
    )

    result <- join_atlas_data(user_data, atlas_data)

    expect_true("value" %in% names(result))
    expect_identical(unique(result$value[result$label == "a"]), 10)
    expect_identical(result$value[result$label == "b"], 20)
  })

  it("joins on every key both frames carry", {
    user_data <- data.frame(
      label = c("a", "a"),
      hemi = c("left", "right"),
      value = c(100, 200),
      stringsAsFactors = FALSE
    )

    result <- join_atlas_data(user_data, atlas_data)

    expect_identical(
      result$value[result$label == "a" & result$hemi == "left"],
      100
    )
    expect_identical(
      result$value[result$label == "a" & result$hemi == "right"],
      200
    )
  })

  it("warns about a row that matches no region", {
    user_data <- data.frame(
      label = c("a", "nowhere"),
      value = c(10, 20),
      stringsAsFactors = FALSE
    )

    expect_warning(
      join_atlas_data(user_data, atlas_data),
      class = "ggseg3d_unmatched_data"
    )
    expect_warning(join_atlas_data(user_data, atlas_data), "nowhere")
  })

  it("warns when the keys are right individually but wrong together", {
    # The old check tested the first shared column only, so this row passed:
    # label "b" exists, hemi "right" exists, but not together. left_join()
    # then dropped the value with nothing said.
    user_data <- data.frame(
      label = "b",
      hemi = "right",
      value = 7,
      stringsAsFactors = FALSE
    )

    expect_warning(
      join_atlas_data(user_data, atlas_data),
      class = "ggseg3d_unmatched_data"
    )
  })

  it("says nothing when every row matches", {
    user_data <- data.frame(
      label = c("a", "b"),
      hemi = c("left", "left"),
      value = c(1, 2),
      stringsAsFactors = FALSE
    )

    expect_no_warning(join_atlas_data(user_data, atlas_data))
  })

  it("keeps the atlas's own value for a column both frames carry", {
    # dk() carries `lobe`, and a caller may pass one too. Joining BY it (the
    # old vertices behaviour) made a disagreeing value an unmatched row that
    # nothing reported; keeping both suffixes to lobe.x/lobe.y and breaks
    # edge_by = "lobe". The atlas wins and the caller is told.
    with_lobe <- atlas_data
    with_lobe$lobe <- c("frontal", "parietal", "frontal")
    user_data <- data.frame(
      label = "a",
      lobe = "occipital",
      value = 5,
      stringsAsFactors = FALSE
    )

    expect_warning(
      result <- join_atlas_data(user_data, with_lobe),
      class = "ggseg3d_shadowed_columns"
    )

    expect_false(any(grepl("lobe.", names(result), fixed = TRUE)))
    expect_identical(unique(result$lobe[result$label == "a"]), "frontal")
    expect_identical(unique(result$value[result$label == "a"]), 5)
  })

  it("aborts when there is no key to join by", {
    user_data <- data.frame(unrelated = "x", stringsAsFactors = FALSE)

    expect_error(
      join_atlas_data(user_data, atlas_data),
      "no column to join the atlas by"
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
