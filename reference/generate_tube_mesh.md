# Generate a tube mesh from a centerline

Creates a 3D tube mesh around a centerline path using parallel transport
frames, which give smooth geometry without twisting artefacts. Exported
for atlas-building packages such as ggseg.extra; it is not part of the
plotting interface.

## Usage

``` r
generate_tube_mesh(centerline, radius = 0.5, segments = 8)
```

## Arguments

- centerline:

  Matrix with N rows and 3 columns (x, y, z coordinates).

- radius:

  Tube radius, either a single value or a vector of length N to vary the
  radius along the path.

- segments:

  Number of segments around the tube circumference. Higher values make
  smoother tubes but larger meshes.

## Value

A list with:

- `vertices`: data.frame with x, y, z columns

- `faces`: data.frame with i, j, k columns (1-indexed triangle vertices)

- `metadata`: list with n_centerline_points, centerline, tangents

## Examples

``` r
centerline <- cbind(0:9, 0, 0)
mesh <- generate_tube_mesh(centerline, radius = 0.5, segments = 8)
str(mesh, max.level = 1)
#> List of 3
#>  $ vertices:'data.frame':    80 obs. of  3 variables:
#>  $ faces   :'data.frame':    144 obs. of  3 variables:
#>  $ metadata:List of 3
```
