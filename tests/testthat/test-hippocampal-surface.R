hippocampal_atlas_fixture <- function() {
  vertices <- data.frame(
    label = c("left_CA1", "left_Subiculum", "right_CA1"),
    stringsAsFactors = FALSE
  )
  vertices$vertices <- list(0L:99L, 100L:199L, 0L:49L)
  ggseg.formats::ggseg_atlas(
    atlas = "test_hippocampal",
    type = "hippocampal",
    core = data.frame(
      hemi = c("left", "left", "right"),
      region = c("ca1", "subiculum", "ca1"),
      label = c("left_CA1", "left_Subiculum", "right_CA1"),
      display = c("CA1", "subiculum", "CA1")
    ),
    data = ggseg.formats::ggseg_data_hippocampal(vertices = vertices),
    palette = c(
      left_CA1 = "#FF0000",
      left_Subiculum = "#0000FF",
      right_CA1 = "#00FF00"
    )
  )
}

describe("prepare_brain_meshes.hippocampal_atlas", {
  it("draws one HippUnfold midthickness mesh per hemisphere", {
    prepared <- prepare_brain_meshes(
      hippocampal_atlas_fixture(),
      split_boundaries = FALSE
    )

    expect_length(prepared$meshes, 2L)
    expect_identical(
      vapply(prepared$meshes, function(m) m$name, character(1)),
      c("left hippunfold", "right hippunfold")
    )
    n_template <- nrow(ggseg.formats::get_hippocampal_mesh("lh")$vertices)
    for (mesh in prepared$meshes) {
      expect_identical(length(mesh$colors), n_template)
      expect_identical(mesh$colorMode, "vertexcolor")
    }
  })

  it("colours the vertices each label claims and leaves the rest na_colour", {
    prepared <- prepare_brain_meshes(
      hippocampal_atlas_fixture(),
      hemisphere = "left",
      na_colour = "#CCCCCC",
      split_boundaries = FALSE
    )

    colors <- prepared$meshes[[1]]$colors
    expect_identical(unique(colors[1:100]), "#FF0000")
    expect_identical(unique(colors[101:200]), "#0000FF")
    expect_identical(unique(colors[201:length(colors)]), "#CCCCCC")
  })

  it("keeps the meshes at their MNI positions, left negative and right positive", {
    prepared <- prepare_brain_meshes(
      hippocampal_atlas_fixture(),
      split_boundaries = FALSE
    )
    x_of <- function(i) unlist(prepared$meshes[[i]]$vertices[[1]])
    expect_lt(max(x_of(1)), 0)
    expect_gt(min(x_of(2)), 0)
  })

  it("rejects an argument it does not take", {
    expect_error(
      prepare_brain_meshes(hippocampal_atlas_fixture(), surface = "pial"),
      "surface"
    )
  })

  it("renders through ggseg3d()", {
    expect_s3_class(ggseg3d(atlas = hippocampal_atlas_fixture()), "ggseg3d")
  })
})
