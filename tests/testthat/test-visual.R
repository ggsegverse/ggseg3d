# Data-level visual regression: snapshots a textual mesh summary.

test_that("dk cortical atlas produces stable mesh layout", {
  skip_on_cran()
  p <- ggseg3d(hemisphere = c("left", "right"))
  expect_snapshot(print(widget_summary(p), row.names = FALSE))
})

test_that("dk single hemisphere has medial edge at midline", {
  skip_on_cran()
  lh <- ggseg3d(hemisphere = "left")
  rh <- ggseg3d(hemisphere = "right")
  expect_snapshot(print(widget_summary(lh), row.names = FALSE))
  expect_snapshot(print(widget_summary(rh), row.names = FALSE))
})

test_that("dk pial surface produces stable mesh layout", {
  skip_on_cran()
  p <- ggseg3d(hemisphere = c("left", "right"), surface = "pial")
  expect_snapshot(print(widget_summary(p), row.names = FALSE))
})

test_that("aseg subcortical atlas produces stable mesh layout", {
  skip_on_cran()
  p <- ggseg3d(atlas = aseg())
  expect_snapshot(print(widget_summary(p), row.names = FALSE))
})

test_that("cerebellar atlas produces stable mesh layout", {
  skip_on_cran()
  p <- ggseg3d(atlas = make_test_cerebellar_atlas())
  expect_snapshot(print(widget_summary(p), row.names = FALSE))
})

test_that("cortical + glassbrain composes as expected", {
  skip_on_cran()
  p <- ggseg3d(hemisphere = c("left", "right")) |>
    add_glassbrain(hemisphere = c("left", "right"), opacity = 0.2)
  expect_snapshot(print(widget_summary(p), row.names = FALSE))
})

test_that("aseg + glassbrain composes as expected", {
  skip_on_cran()
  p <- ggseg3d(atlas = aseg()) |>
    add_glassbrain(hemisphere = c("left", "right"), opacity = 0.15)
  expect_snapshot(print(widget_summary(p), row.names = FALSE))
})

test_that("cerebellar + glassbrain composes as expected", {
  skip_on_cran()
  p <- ggseg3d(atlas = make_test_cerebellar_atlas()) |>
    add_glassbrain(hemisphere = c("left", "right"), opacity = 0.15)
  expect_snapshot(print(widget_summary(p), row.names = FALSE))
})
