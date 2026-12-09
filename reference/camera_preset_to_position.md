# The camera positions the viewers use

The named viewpoints a 3D brain is rendered from, as camera positions in
the atlas's own coordinates. Each vector is where the camera sits; it
looks at the origin. The same vocabulary drives the rgl and rayshader
renderers and the Three.js viewer, so a figure made one way frames the
brain like a figure made another.

## Usage

``` r
camera_preset_to_position(preset)
```

## Arguments

- preset:

  Character naming the viewpoint, such as `"left lateral"` or
  `"right_superior"`. Unknown names abort with the available list.

## Value

Numeric vector of length 3, the camera's `x`, `y`, `z`.

## Details

Exported because the snapshot pipelines outside this package need the
same viewpoints: a second copy of the table drifts silently, and the
symptom is a figure framed differently from every other figure in the
ecosystem rather than an error.

Superior and inferior both lean outward by the same offset, away from
the midline. Superior looked straight down until 2026-12-09, on the
measured ground that it loses regions: counting regions with a quarter
of their vertices visible on `dk`'s left hemisphere, 19 are visible
straight down and 15 at this lean.

Those four are the medial bank – cingulate, precuneus, retrosplenial –
and the medial view is where they are read. What the straight-down view
gave instead was a sliver of the medial wall along the top edge, enough
to be seen but not enough to interpret, which made the panel read as a
view from somewhere other than above. Seven medial-bank regions intrude
at straight down, three at half this lean, none here. The lean costs
regions that are covered elsewhere and buys a panel that reads as
superior.

Hemispheres are named `left` and `right`, the ecosystem's words, and
either a space or an underscore separates the two parts. A caller
holding FreeSurfer's `lh`/`rh` spelling translates on the way in.

## Examples

``` r
camera_preset_to_position("left lateral")
#> [1] -350    0    0

# A space and an underscore name the same viewpoint.
identical(
  camera_preset_to_position("right superior"),
  camera_preset_to_position("right_superior")
)
#> [1] TRUE
```
