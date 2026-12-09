test_that("get_palette works", {
  expect_identical(
    get_palette("blue"),
    data.frame(
      values = c(0, 1),
      norm = c(0, 1),
      orig = "blue",
      stringsAsFactors = FALSE
    )
  )

  expect_identical(
    get_palette(c("blue" = 1)),
    data.frame(
      values = c(1, 2),
      norm = c(0, 1),
      orig = "blue",
      stringsAsFactors = FALSE
    )
  )

  expect_identical(
    get_palette(NULL),
    structure(
      list(
        values = c(0, 0.5, 1),
        norm = c(0, 0.5, 1),
        orig = c("#440154", "#21918c", "#fde725")
      ),
      row.names = c(NA, -3L),
      class = "data.frame"
    )
  )

  expect_identical(
    get_palette(c("firebrick", "white", "goldenrod")),
    structure(
      list(
        values = c(0, 0.5, 1),
        norm = c(0, 0.5, 1),
        orig = c("firebrick", "white", "goldenrod")
      ),
      row.names = c(NA, -3L),
      class = "data.frame"
    )
  )

  expect_identical(
    get_palette(c("#ffffff", "#d3d3d3", "#32f303")),
    structure(
      list(
        values = c(0, 0.5, 1),
        norm = c(0, 0.5, 1),
        orig = c("#ffffff", "#d3d3d3", "#32f303")
      ),
      row.names = c(NA, -3L),
      class = "data.frame"
    )
  )

  expect_identical(
    get_palette(c("#ffffff" = 0, "#d3d3d3" = 1, "#32f303" = 2)),
    structure(
      list(
        values = c(0, 1, 2),
        norm = c(0, 0.5, 1),
        orig = c("#ffffff", "#d3d3d3", "#32f303")
      ),
      row.names = c(NA, -3L),
      class = "data.frame"
    )
  )
})

test_that("col2hex works", {
  expect_identical(col2hex("red"), "#FF0000")
  expect_identical(col2hex("green"), "#00FF00")
  expect_identical(col2hex("blue"), "#0000FF")
  expect_identical(col2hex("white"), "#FFFFFF")
  expect_identical(col2hex("black"), "#000000")
})

test_that("get_palette with named numeric palette", {
  pal <- get_palette(c("blue" = 0, "white" = 50, "red" = 100))

  expect_identical(pal$values, c(0, 50, 100))
  expect_identical(pal$orig, c("blue", "white", "red"))
  expect_equal(pal$norm, c(0, 0.5, 1))
})

test_that("get_palette handles two colors", {
  pal <- get_palette(c("blue", "red"))

  expect_identical(nrow(pal), 2L)
  expect_identical(pal$orig, c("blue", "red"))
})

test_that("range_norm normalizes correctly", {
  expect_equal(range_norm(c(0, 50, 100)), c(0, 0.5, 1))
  expect_identical(range_norm(c(10, 20)), c(0, 1))
  expect_equal(range_norm(c(-10, 0, 10)), c(0, 0.5, 1))
})


describe("find_boundary_edges() on a large mesh", {
  it("keeps every boundary edge past the integer-overflow threshold", {
    # The edge key packs a vertex pair into one number. In integer
    # arithmetic that overflows above ~46,341 vertices, and an NA key is
    # treated as a duplicate, so the edges vanish instead of deduplicating.
    n <- 169628L
    faces <- data.frame(
      i = c(1L, 3L, 5L),
      j = c(n - 2L, n - 1L, n),
      k = c(2L, 4L, 6L)
    )
    colors <- rep("a", n)
    colors[faces$j] <- "b"

    edges <- find_boundary_edges(faces, colors)

    # Each face contributes two differently-coloured pairs.
    expect_length(edges, 6)
    expect_false(anyNA(unlist(edges)))
  })
})
