describe("re-exported ggseg.formats accessors (ggsegverse/ggseg#183)", {
  accessors <- c(
    "atlas_name",
    "atlas_core",
    "atlas_data",
    "atlas_regions",
    "atlas_labels",
    "atlas_hemi",
    "atlas_display",
    "atlas_type",
    "atlas_views",
    "atlas_context",
    "atlas_undrawn",
    "atlas_views_empty",
    "atlas_region_semantics",
    "atlas_palette",
    "atlas_plot_palette",
    "atlas_geom",
    "atlas_geometry_type",
    "atlas_sf",
    "atlas_polygons",
    "atlas_vertices",
    "atlas_centerlines",
    "atlas_meshes",
    "atlas_provenance",
    "atlas_space",
    "atlas_surface",
    "atlas_schema",
    "atlas_schema_version",
    "atlas_schema_is_current",
    "has_atlas_geom",
    "has_atlas_vertices",
    "has_atlas_meshes",
    "has_atlas_centerlines",
    "has_atlas_3d",
    "is_atlas_sf",
    "is_atlas_polygon",
    "legacy_region_map"
  )

  # Deliberately left behind: a name here is a decision on record.
  not_reexported <- c(
    brain_labels = "deprecated in ggseg.formats",
    brain_regions = "deprecated in ggseg.formats",
    brain_views = "deprecated in ggseg.formats"
  )

  # ggseg.formats groups read-only accessors with @family.
  formats_accessors <- function() {
    rd_parts <- function(rd, what) {
      tags <- vapply(
        rd,
        function(x) {
          tag <- attr(x, "Rd_tag")
          if (is.null(tag)) "" else tag
        },
        character(1)
      )
      unlist(lapply(
        rd[tags == what],
        function(x) trimws(paste(unlist(x), collapse = ""))
      ))
    }
    db <- tools::Rd_db("ggseg.formats")
    family <- Filter(
      function(rd) "atlas accessors" %in% rd_parts(rd, "\\concept"),
      db
    )
    aliases <- sort(unique(unlist(lapply(family, rd_parts, "\\alias"))))
    intersect(aliases, getNamespaceExports("ggseg.formats"))
  }

  it("are reachable after library(ggseg3d) alone", {
    expect_in(accessors, getNamespaceExports("ggseg3d"))
  })

  it("are the ggseg.formats functions, not copies", {
    for (name in accessors) {
      expect_identical(
        getExportedValue("ggseg3d", name),
        getExportedValue("ggseg.formats", name),
        label = name
      )
    }
  })

  it("leave the atlas-editing verbs to ggseg.extra", {
    expect_false(any(
      c("atlas_region_remove", "atlas_view_keep", "ggseg_atlas") %in%
        getNamespaceExports("ggseg3d")
    ))
  })

  it("accounts for every accessor ggseg.formats exports", {
    # Re-export it, or record why not. Neither is an oversight.
    expect_identical(
      setdiff(formats_accessors(), c(accessors, names(not_reexported))),
      character()
    )
  })

  it("really withholds the accessors it says it withholds", {
    expect_false(any(names(not_reexported) %in% getNamespaceExports("ggseg3d")))
  })
})

describe("re-exported bundled atlases", {
  # suit() was the one gap in a 41-entry block: ggseg re-exported it, ggseg3d
  # did not, while ggseg3d rendered cerebellar atlases and its own tests
  # reached for ggseg.formats::suit(). The set is derived from the Rd concept
  # rather than listed here, so a fifth bundled atlas cannot go missing
  # without failing.
  bundled_atlases <- function() {
    rd_concepts <- function(rd) {
      tags <- vapply(
        rd,
        function(x) {
          tag <- attr(x, "Rd_tag")
          if (is.null(tag)) "" else tag
        },
        character(1)
      )
      unlist(lapply(
        rd[tags == "\\concept"],
        function(x) trimws(paste(unlist(x), collapse = ""))
      ))
    }
    rd_aliases <- function(rd) {
      tags <- vapply(
        rd,
        function(x) {
          tag <- attr(x, "Rd_tag")
          if (is.null(tag)) "" else tag
        },
        character(1)
      )
      unlist(lapply(
        rd[tags == "\\alias"],
        function(x) trimws(paste(unlist(x), collapse = ""))
      ))
    }
    db <- tools::Rd_db("ggseg.formats")
    family <- Filter(function(rd) "ggseg_atlases" %in% rd_concepts(rd), db)
    aliases <- sort(unique(unlist(lapply(family, rd_aliases))))
    intersect(aliases, getNamespaceExports("ggseg.formats"))
  }

  it("are reachable after library(ggseg3d) alone", {
    atlases <- bundled_atlases()
    expect_gte(length(atlases), 4L)
    expect_in(atlases, getNamespaceExports("ggseg3d"))
  })

  it("are the ggseg.formats functions, not copies", {
    for (name in bundled_atlases()) {
      expect_identical(
        getExportedValue("ggseg3d", name),
        getExportedValue("ggseg.formats", name)
      )
    }
  })
})
