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

Superior looks straight down; inferior does not. That asymmetry is
measured, not an oversight. The superior surface is flat enough that a
straight-down view captures it, and tilting only trades the medial bank
– cingulate, precuneus, retrosplenial – for lateral regions the lateral
view already shows. The inferior surface curves up under the temporal
lobe, so a tilt there reveals geometry no other view reaches. Measured
on Glasser and `dk`, both hemispheres, counting regions with a quarter
of their vertices visible: a tilted superior loses 17, a tilted inferior
gains 33.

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
