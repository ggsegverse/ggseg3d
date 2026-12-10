# Fixtures built through ggseg.formats' constructors.

# `display` is part of the core schema.
core_with_display <- function(core) {
  if (!"display" %in% names(core)) {
    core$display <- core$region
  }
  core
}

cerebellar_atlas_fixture <- function(
  core,
  vertices = NULL,
  meshes = NULL,
  palette,
  atlas = "test_cerebellar"
) {
  ggseg.formats::ggseg_atlas(
    atlas = atlas,
    type = "cerebellar",
    core = core_with_display(core),
    data = ggseg.formats::ggseg_data_cerebellar(
      vertices = vertices,
      meshes = meshes
    ),
    palette = palette
  )
}

# Minimal cerebellar atlas for the snapshot tests.
make_test_cerebellar_atlas <- function() {
  vertices_data <- data.frame(
    label = c("left_I-IV", "right_I-IV"),
    stringsAsFactors = FALSE
  )
  vertices_data$vertices <- list(0L:99L, 100L:199L)

  cerebellar_atlas_fixture(
    core = data.frame(
      label = c("left_I-IV", "right_I-IV"),
      region = c("I-IV", "I-IV"),
      hemi = c("left", "right"),
      stringsAsFactors = FALSE
    ),
    vertices = vertices_data,
    palette = c("left_I-IV" = "#FF0000", "right_I-IV" = "#00FF00")
  )
}

subcortical_atlas_fixture <- function(
  core,
  meshes,
  palette,
  atlas = "test_subcortical"
) {
  ggseg.formats::ggseg_atlas(
    atlas = atlas,
    type = "subcortical",
    core = core_with_display(core),
    data = ggseg.formats::ggseg_data_subcortical(meshes = meshes),
    palette = palette
  )
}

# `wm` subclasses `subcortical`, so it carries both class tags.
white_matter_atlas_fixture <- function(
  core,
  meshes,
  palette,
  atlas = "test_white_matter"
) {
  ggseg.formats::ggseg_atlas(
    atlas = atlas,
    type = "white_matter",
    core = core_with_display(core),
    data = ggseg.formats::ggseg_data_white_matter(meshes = meshes),
    palette = palette
  )
}

tract_atlas_fixture <- function(
  core,
  centerlines = NULL,
  meshes = NULL,
  palette,
  atlas = "test_tract"
) {
  ggseg.formats::ggseg_atlas(
    atlas = atlas,
    type = "tract",
    core = core_with_display(core),
    data = ggseg.formats::ggseg_data_tract(
      centerlines = centerlines,
      meshes = meshes
    ),
    palette = palette
  )
}

cortical_atlas_fixture <- function(
  core,
  vertices = NULL,
  geom = NULL,
  palette,
  atlas = "test_cortical"
) {
  ggseg.formats::ggseg_atlas(
    atlas = atlas,
    type = "cortical",
    core = core_with_display(core),
    data = ggseg.formats::ggseg_data_cortical(
      geom = geom,
      vertices = vertices
    ),
    palette = palette
  )
}

# Vertex indices, no 2D geometry.
make_test_cortical_atlas <- function(
  palette = c(lh_bankssts = "#FF0000", lh_precentral = "#00FF00")
) {
  vertices <- data.frame(
    label = c("lh_bankssts", "lh_precentral"),
    stringsAsFactors = FALSE
  )
  vertices$vertices <- list(0L:9L, 10L:19L)

  cortical_atlas_fixture(
    core = data.frame(
      label = c("lh_bankssts", "lh_precentral"),
      region = c("banks sts", "precentral"),
      hemi = c("left", "left"),
      stringsAsFactors = FALSE
    ),
    vertices = vertices,
    palette = palette
  )
}

# 2D geometry only: nothing ggseg3d can render.
make_test_2d_only_atlas <- function() {
  geom <- ggseg.formats::atlas_polygons(dk())
  labels <- unique(geom$label)

  cortical_atlas_fixture(
    core = data.frame(
      label = labels,
      region = sub("^[lr]h_", "", labels),
      hemi = ifelse(startsWith(labels, "lh"), "left", "right"),
      stringsAsFactors = FALSE
    ),
    geom = geom,
    palette = stats::setNames(rep("#FF0000", length(labels)), labels),
    atlas = "test_2d_only"
  )
}

# Every region the same colour.
make_uniform_palette_atlas <- function(colour = "#000000") {
  triangle <- function(offset) {
    list(
      vertices = data.frame(
        x = offset + c(0, 1, 0),
        y = c(0, 0, 1),
        z = c(0, 0, 0)
      ),
      faces = data.frame(i = 1, j = 2, k = 3)
    )
  }

  meshes <- data.frame(
    label = c("Left-Caudate", "Right-Caudate"),
    stringsAsFactors = FALSE
  )
  meshes$mesh <- list(triangle(0), triangle(10))

  subcortical_atlas_fixture(
    core = data.frame(
      label = c("Left-Caudate", "Right-Caudate"),
      region = c("caudate", "caudate"),
      hemi = c("left", "right"),
      stringsAsFactors = FALSE
    ),
    meshes = meshes,
    palette = c("Left-Caudate" = colour, "Right-Caudate" = colour)
  )
}

# Duplicate `label`: used to draw a region once per duplicate.
make_duplicate_label_atlas <- function() {
  triangle <- function(offset) {
    list(
      vertices = data.frame(
        x = offset + c(0, 1, 0),
        y = c(0, 0, 1),
        z = c(0, 0, 0)
      ),
      faces = data.frame(i = 1, j = 2, k = 3)
    )
  }

  labels <- c("Left-Caudate", "Right-Caudate")
  meshes <- data.frame(label = labels, stringsAsFactors = FALSE)
  meshes$mesh <- list(triangle(0), triangle(10))

  atlas <- subcortical_atlas_fixture(
    core = data.frame(
      label = labels,
      region = c("caudate", "caudate"),
      hemi = c("left", "right"),
      stringsAsFactors = FALSE
    ),
    meshes = meshes,
    palette = c("Left-Caudate" = "#123456", "Right-Caudate" = "#654321")
  )

  legacy <- as_legacy_list_atlas(atlas)

  legacy$core <- rbind(
    legacy$core,
    legacy$core[legacy$core$label == "Left-Caudate", ]
  )
  duplicated_mesh <- legacy$data$meshes[
    legacy$data$meshes$label == "Left-Caudate",
  ]
  duplicated_mesh$mesh <- list(triangle(20))
  legacy$data$meshes <- rbind(legacy$data$meshes, duplicated_mesh)

  legacy
}

# Degrade to the legacy tagged list, for state the S7 validator refuses.
as_legacy_list_atlas <- function(
  atlas,
  type = paste0(ggseg.formats::atlas_type(atlas), "_atlas")
) {
  structure(
    list(
      atlas = ggseg.formats::atlas_name(atlas),
      type = ggseg.formats::atlas_type(atlas),
      core = ggseg.formats::atlas_core(atlas),
      palette = ggseg.formats::atlas_palette(atlas),
      data = ggseg.formats::atlas_data(atlas),
      provenance = ggseg.formats::atlas_provenance(atlas)
    ),
    class = c(type, "ggseg_atlas", "list"),
    # An attribute, not a list element: read with `attr()`, not `$`.
    space = ggseg.formats::atlas_space(atlas)
  )
}


# Cerebellar atlas carrying both geometry slots: a surface and deep nuclei,
# which the cerebellar method prepares separately.
cerebellar_with_nuclei <- function() {
  vertices_data <- data.frame(label = "left_I-IV", stringsAsFactors = FALSE)
  vertices_data$vertices <- list(0L:4L)

  deep_meshes <- data.frame(label = "Left-Dentate", stringsAsFactors = FALSE)
  deep_meshes$mesh <- list(
    list(
      # max index == vertex count, so the face base is decisive.
      vertices = data.frame(x = 1:3, y = 1:3, z = 1:3),
      faces = data.frame(i = 1L, j = 2L, k = 3L)
    )
  )

  cerebellar_atlas_fixture(
    atlas = "suit_deep",
    core = data.frame(
      label = c("left_I-IV", "Left-Dentate"),
      region = c("I-IV", "Dentate"),
      hemi = c("left", "left"),
      stringsAsFactors = FALSE
    ),
    vertices = vertices_data,
    meshes = deep_meshes,
    palette = c("left_I-IV" = "#FF0000", "Left-Dentate" = "#0000FF")
  )
}
