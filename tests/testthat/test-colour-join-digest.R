describe("colour_join_digest()", {
  it("changes when regions keep their colours but swap which region has which", {
    # The guard for the snapshots has to be guarded itself. A mis-join
    # permutes the colour vector without changing its contents, which is
    # exactly what `n_colors` cannot see -- so rotate the palette within a
    # hemisphere and require the digest to move.
    atlas <- ggseg.formats::dk()
    palette <- ggseg.formats::atlas_palette(atlas)

    lh <- grep("^lh_", names(palette))
    rotated <- palette
    rotated[lh] <- palette[lh][c(seq_along(lh)[-1], 1L)]
    mis_joined <- ggseg.formats::set_atlas_palette(atlas, rotated)

    digest_of <- function(a) {
      meshes <- prepare_brain_meshes(a, hemisphere = "left")$meshes
      vapply(meshes, colour_join_digest, character(1))
    }

    before <- digest_of(atlas)
    after <- digest_of(mis_joined)

    expect_false(identical(before, after))
  })

  it("is unchanged by a palette that only reorders its own entries", {
    # Order of the palette vector is not a mis-join: the same region keeps
    # the same colour. The digest sorts pairs, so this must not move it.
    atlas <- ggseg.formats::dk()
    palette <- ggseg.formats::atlas_palette(atlas)
    shuffled <- ggseg.formats::set_atlas_palette(atlas, rev(palette))

    digest_of <- function(a) {
      meshes <- prepare_brain_meshes(a, hemisphere = "left")$meshes
      vapply(meshes, colour_join_digest, character(1))
    }

    expect_identical(digest_of(atlas), digest_of(shuffled))
  })
})
