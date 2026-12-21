describe("the cerebellar flatmap is reachable", {
  it("draws a flat mesh when asked and a 3D one by default", {
    skip_if_not_installed("ggseg.meshes")

    atlas <- ggseg.formats::suit()
    z_of <- function(surface) {
      vertices <- prepare_brain_meshes(
        atlas,
        surface = surface
      )$meshes[[1]]$vertices
      unlist(vertices[[3]], use.names = FALSE)
    }

    # Asserting flatness rather than that the argument was accepted: the
    # point is that a different mesh is used, and the flatmap's defining
    # property is that every z is zero.
    expect_false(all(z_of("suit") == 0))
    expect_true(all(z_of("suit_flat") == 0))

    # `build_cerebellar_meshes()` already flagged a flat mesh and the
    # renderer already acted on it; only the seam to select one was
    # missing. This asserts the selection reaches that handling.
    flag <- function(surface) {
      isTRUE(
        prepare_brain_meshes(atlas, surface = surface)$meshes[[1]]$isFlatmap
      )
    }
    expect_false(flag("suit"))
    expect_true(flag("suit_flat"))
  })

  it("rejects a surface the cerebellar path does not have", {
    expect_error(
      prepare_brain_meshes(ggseg.formats::suit(), surface = "nope"),
      "should be one of"
    )
  })
})
