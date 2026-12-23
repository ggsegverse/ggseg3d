describe("tube_ring_vertices", {
  it("keeps radius second and frames third in its signature", {
    expect_identical(
      names(formals(tube_ring_vertices)),
      c("centerline", "radius", "frames", "segments")
    )
  })

  it("scales the ring by radius, not by the frames", {
    centerline <- cbind(0:3, 0, 0)
    frames <- compute_parallel_transp_fr(centerline)

    named <- tube_ring_vertices(
      centerline = centerline,
      radius = rep(2, 4),
      frames = frames,
      segments = 4
    )
    positional <- tube_ring_vertices(centerline, rep(2, 4), frames, 4)

    expect_identical(named, positional)
    expect_equal(
      max(abs(named[, 2])),
      2,
      tolerance = 1e-10
    )
  })
})
