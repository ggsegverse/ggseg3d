# Changelog

## ggseg3d 2.1.2.9040

- The vertex-mismatch error no longer tells a hippocampal atlas to pass
  `brain_meshes`, which that method does not take.

## ggseg3d 2.1.2.9039

- [`ggseg3d()`](https://ggsegverse.github.io/ggseg3d/reference/ggseg3d.md)
  draws `hippocampal` atlases on the per-hemisphere HippUnfold
  midthickness meshes from ggseg.formats 0.0.4.9076, at their MNI
  positions.

## ggseg3d 2.1.2.9038

- [`generate_tube_mesh()`](https://ggsegverse.github.io/ggseg3d/reference/generate_tube_mesh.md)
  is exported for atlas-building packages, which previously carried
  their own copy of the tube geometry.

## ggseg3d 2.1.2.9037

- [`ggseg3d()`](https://ggsegverse.github.io/ggseg3d/reference/ggseg3d.md)
  and
  [`ggsegray()`](https://ggsegverse.github.io/ggseg3d/reference/ggsegray.md)
  take the user data as `data`, matching `ggseg::geom_brain()`. `.data`
  still works but is deprecated.

## ggseg3d 2.1.2.9036

- [`ggseg3d()`](https://ggsegverse.github.io/ggseg3d/reference/ggseg3d.md)
  draws the left hemisphere first by default, matching
  [`add_glassbrain()`](https://ggsegverse.github.io/ggseg3d/reference/add_glassbrain.md)
  and the order the hemispheres are listed in.

## ggseg3d 2.1.2.9035

- A cerebellar atlas can be drawn on the SUIT flatmap:
  `ggseg3d(atlas = suit(), surface = "suit_flat")`. The flatmap shipped
  in ggseg.meshes but no rendering path could select it, because the
  cerebellar method took no `surface` argument.

## ggseg3d 2.1.2.9034

### Breaking changes

- Requires R \>= 4.2, the floor of `S7` and so of `ggseg.formats`.
- An argument the atlas type does not take is an error instead of being
  silently dropped: `ggseg3d(atlas = aseg(), hemisphere = "left")` now
  fails rather than returning both hemispheres.
- An atlas whose vertex indices do not fit the mesh being drawn is an
  error, not a warning over the wrong anatomy. The message says to
  rebuild against that surface or pass the matching mesh as
  `brain_meshes`; 2D is unaffected.
- A `.data` column that shadows one of the atlas’s own is dropped and
  the atlas’s kept, as `ggseg::geom_brain()` does.
- Both atlas paths join caller data with
  [`ggseg.formats::join_atlas_data()`](https://ggsegverse.github.io/ggseg.formats/reference/join_atlas_data.html):
  `label` alone when present, unmatched rows reported rather than
  dropped, and data carrying no join key an error.
- The `superior` viewpoints lean outward by the same offset as
  `inferior`, instead of leaning toward the hemisphere shown. Figures
  and atlases built from a superior view are framed differently.
- The atlas type `wm` is renamed `white_matter`, following
  `ggseg.formats`.
- `webshot2` moves from Imports to Suggests;
  [`snapshot_brain()`](https://ggsegverse.github.io/ggseg3d/reference/snapshot_brain.md)
  asks for it by name.
- Requires `ggseg.meshes (>= 0.0.1.9002)`, and checks it. Earlier
  meshes, including CRAN 0.0.1, rendered the cortex rotated 90 degrees.

### New features

- [`add_atlas()`](https://ggsegverse.github.io/ggseg3d/reference/add_atlas.md)
  draws a second atlas into an existing plot, so a subcortical atlas can
  sit inside a cortical one. Atlases whose coordinates cannot be known
  to line up are refused rather than drawn in the wrong place
  (ggsegverse/ggseg3d#25).
- [`add_points()`](https://ggsegverse.github.io/ggseg3d/reference/add_points.md)
  draws markers at coordinates of your own – electrode and sensor
  positions, stimulation sites (ggsegverse/ggseg3d#23).
- [`mesh_to_mni()`](https://ggsegverse.github.io/ggseg3d/reference/mesh_to_mni.md)
  and
  [`mni_to_mesh()`](https://ggsegverse.github.io/ggseg3d/reference/mesh_to_mni.md)
  convert between the coordinates a plot draws in and MNI305 or MNI152.
  Inflated and spherical surfaces are refused.
- [`ggseg3d()`](https://ggsegverse.github.io/ggseg3d/reference/ggseg3d.md)
  gains `fun`, combining repeated `.data` rows for a region (`mean` by
  default) and warning when it does, instead of drawing the region once
  per row.
  [`ggsegray()`](https://ggsegverse.github.io/ggseg3d/reference/ggsegray.md)
  and
  [`add_atlas()`](https://ggsegverse.github.io/ggseg3d/reference/add_atlas.md)
  take it through `...`.
- Parcel borders follow the parcellation rather than the mesh
  triangulation, removing the ~3 mm fringe along every border.
  `split_boundaries = FALSE` turns it off for a smaller widget
  (ggsegverse/ggseg3d#9).
- [`add_glassbrain()`](https://ggsegverse.github.io/ggseg3d/reference/add_glassbrain.md)
  gains `fit`, scaling an inflated shell onto the extent a real cortex
  occupies when the plot it joins carries its own coordinates.
  Anatomical surfaces never move.
- [`camera_preset_to_position()`](https://ggsegverse.github.io/ggseg3d/reference/camera_preset_to_position.md)
  is exported, so the named viewpoints are one table rather than a copy
  per package.
- The read-only atlas accessors are re-exported from `ggseg.formats`, so
  they work after
  [`library(ggseg3d)`](https://github.com/ggsegverse/ggseg3d) alone:
  [`atlas_centerlines()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_centerlines.html),
  [`atlas_context()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_context.html),
  [`atlas_core()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_core.html),
  [`atlas_data()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_data.html),
  [`atlas_display()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_display.html),
  [`atlas_geom()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_geom.html),
  [`atlas_geometry_type()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_geometry_type.html),
  [`atlas_hemi()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_hemi.html),
  [`atlas_labels()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_labels.html),
  [`atlas_meshes()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_meshes.html),
  [`atlas_name()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_name.html),
  [`atlas_palette()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_palette.html),
  [`atlas_plot_palette()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_plot_palette.html),
  [`atlas_polygons()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_polygons.html),
  [`atlas_provenance()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_provenance.html),
  [`atlas_region_semantics()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_region_semantics.html),
  [`atlas_regions()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_regions.html),
  [`atlas_schema()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_schema_version.html),
  [`atlas_schema_is_current()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_schema_version.html),
  [`atlas_schema_version()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_schema_version.html),
  [`atlas_sf()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_sf.html),
  [`atlas_space()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_space.html),
  [`atlas_template()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_template.html),
  [`atlas_type()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_type.html),
  [`atlas_undrawn()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_undrawn.html),
  [`atlas_vertices()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_vertices.html),
  [`atlas_views()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_views.html),
  [`atlas_views_empty()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_views_empty.html)
  and the deprecated
  [`atlas_surface()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_template.html).
  An atlas is an S7 object, so `$` no longer reaches its slots
  (ggsegverse/ggseg#183).
- The geometry predicates
  [`has_atlas_3d()`](https://ggsegverse.github.io/ggseg.formats/reference/has_atlas_geometry.html),
  [`has_atlas_centerlines()`](https://ggsegverse.github.io/ggseg.formats/reference/has_atlas_geometry.html),
  [`has_atlas_geom()`](https://ggsegverse.github.io/ggseg.formats/reference/has_atlas_geometry.html),
  [`has_atlas_meshes()`](https://ggsegverse.github.io/ggseg.formats/reference/has_atlas_geometry.html),
  [`has_atlas_vertices()`](https://ggsegverse.github.io/ggseg.formats/reference/has_atlas_geometry.html),
  [`is_atlas_polygon()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_geometry_type.html)
  and
  [`is_atlas_sf()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_geometry_type.html)
  are re-exported, with
  [`legacy_region_map()`](https://ggsegverse.github.io/ggseg.formats/reference/legacy_region_map.html)
  for translating 0.0.4 region names.
- The bundled cerebellar atlas
  [`suit()`](https://ggsegverse.github.io/ggseg.formats/reference/suit.html)
  is re-exported alongside the other bundled atlases.
- [`ggseg3d()`](https://ggsegverse.github.io/ggseg3d/reference/ggseg3d.md),
  [`ggsegray()`](https://ggsegverse.github.io/ggseg3d/reference/ggsegray.md)
  and
  [`add_atlas()`](https://ggsegverse.github.io/ggseg3d/reference/add_atlas.md)
  upgrade the atlas they are given through
  [`ggseg.formats::as_ggseg_atlas()`](https://ggsegverse.github.io/ggseg.formats/reference/as_ggseg_atlas.html),
  so a tagged list or an older-schema atlas renders as its current form
  does.

### Bug fixes

- Requires `ggseg.formats (>= 0.0.4.9025)`, the first version whose
  `tracula` is not mirrored left to right. Below it,
  `ggseg3d(atlas = tracula(), hemisphere = "left")` drew the anatomical
  right.

- A cerebellar atlas with deep nuclei is coloured once, over surface and
  nuclei together, instead of scaling each pass separately and
  cancelling the two legends.

- A cerebellar atlas with deep nuclei no longer reports its own drawn
  regions as unmatched; the two slots are resolved as a union.

- Region boundaries are no longer lost on meshes above about 46,000
  vertices, where the edge key overflowed to `NA` and the edges were
  dropped.

- `label_by` works on cortical and cerebellar atlases. It was validated
  and then ignored, so `label_by = "label"` hovered region names.

- `na_alpha` fades regions with no value, per vertex on surfaces and per
  mesh on structures and tracts. It was accepted and ignored in every
  previous release; values outside 0-1 are now an error.

- `na_colour` is converted to hex on every path, so an R colour name
  that is not a CSS keyword, such as `"grey90"`, no longer renders
  white.

- An atlas whose colour table gives every region the same colour draws
  in distinguishable colours from
  [`ggseg.formats::atlas_plot_palette()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_plot_palette.html),
  with a warning, instead of one indistinguishable brain.

- Data with a single distinct value keeps `na_colour` for regions with
  no value and shows a single legend swatch.

- A named palette narrower than the data warns, naming how many values
  fell outside it; those regions draw in `na_colour`.

- Transparent meshes are drawn front-faces-only and without depth
  writes, so a requested opacity renders as asked.

- Orthographic widgets no longer stretch on resize; both handlers set a
  `camera.aspect` that `THREE.OrthographicCamera` does not have.

- Mesh face indices follow the `face_index_base` attribute
  `ggseg.meshes` publishes, falling back to the smallest index used, and
  0-based subcortical and legacy tract meshes are normalised like every
  other mesh.

- `tube_radius` and `tube_segments` document their real defaults; the
  values shown before were wrong.

- Tract tubes no longer render as `NaN` vertices when a centerline
  repeats its first point, and a `radius` of the wrong length errors
  instead of being recycled.

- [`add_glassbrain()`](https://ggsegverse.github.io/ggseg3d/reference/add_glassbrain.md)
  accepts the `"lh"` and `"rh"` spellings the rest of the package takes,
  and errors on an unrecognised one.

- `surface = "midthickness"` reaches `ggseg.meshes`; the surface shipped
  but no function accepted the name.

- A numeric `colour_by` column matching no atlas region no longer fails
  with `'from' must be a finite number`.

- A `colour_by`, `label_by` or `text_by` column not in the atlas raises
  one error naming the typo and the columns available.

- [`ggseg3d()`](https://ggsegverse.github.io/ggseg3d/reference/ggseg3d.md)
  says why an atlas it rejects is invalid, reporting the structural
  complaint rather than a bare class message.

- [`print()`](https://rdrr.io/r/base/print.html) on a `ggsegray` object
  returns the object invisibly, and still renders the scene.

## ggseg3d 2.1.2

CRAN release: 2026-07-02

- decouples tests from ggseg.formats internal workings.
- No user changes.

## ggseg3d 2.1.1

CRAN release: 2026-04-22

### Bug fixes

- Cortical hemispheres are now rendered anatomically side-by-side (LH at
  negative x, RH at positive x, medial edges at the midline) regardless
  of the mesh source. Previously, both hemispheres overlapped at the
  origin because `ggseg.formats` inflated meshes and `ggseg.meshes`
  pial/white/etc. surfaces arrived in different axis conventions.
  [`resolve_brain_mesh()`](https://ggsegverse.github.io/ggseg3d/reference/resolve_brain_mesh.md)
  now normalises to the shared `x = LR`, `y = AP`, `z = SI` frame and
  separates hemispheres at `x = 0`.
- [`set_positioning()`](https://ggsegverse.github.io/ggseg3d/reference/set_positioning.md)
  no longer wrongly shifts subcortical meshes whose region names happen
  to contain “Left”/“Right” (e.g. `Left-Thalamus`); it only repositions
  cortical meshes named `"<hemi> <surface>"`.
- [`add_glassbrain()`](https://ggsegverse.github.io/ggseg3d/reference/add_glassbrain.md)
  warns and skips when the widget already contains a flat (2D) mesh such
  as a cerebellar flatmap, since flatmaps share no coordinate frame with
  anatomical 3D meshes.
- [`add_glassbrain()`](https://ggsegverse.github.io/ggseg3d/reference/add_glassbrain.md)
  now defaults to `surface = "inflated"` so it works without
  `ggseg.meshes` installed (inflated ships with `ggseg.formats`).

### Documentation

- Replaced `\dontrun{}` wrappers in widget-construction examples with
  executable code so examples run under `R CMD check` and render inline
  in pkgdown. Examples that require `rgl` (Suggests) are now gated with
  `@examplesIf rlang::is_installed("rgl")`.
- Added `LICENSE.note` documenting the bundled Three.js and
  OrbitControls libraries and credited their authors in `Authors@R`.

### Internal

- Removed the `native_offset()` / `to_native_coords()` /
  `position_hemisphere()` helpers. They were workarounds for the
  previous axis-convention mismatch and are no longer needed now that
  all meshes share a single frame.

## ggseg3d 2.1.0

CRAN release: 2026-04-09

### Cerebellar atlas support

- New `cerebellar_atlas` class with
  [`prepare_brain_meshes.cerebellar_atlas()`](https://ggsegverse.github.io/ggseg3d/reference/prepare_brain_meshes.md)
  method for rendering SUIT cerebellar surfaces with vertex-based
  colouring.
- Mixed vertex+mesh rendering for deep cerebellar nuclei: the SUIT
  surface renders at 30% opacity with opaque per-region meshes for deep
  structures.
- `surface_opacity` parameter controls cerebellar surface transparency
  when deep nuclei are present.
- Cortical mesh data moved to the ‘ggseg.meshes’ package, removing
  bundled `sysdata.rda`.

## ggseg3d 2.0.0

CRAN release: 2026-02-20

### Major changes

- Complete rewrite using htmlwidgets with Three.js instead of plotly
- New pipe-friendly API with chainable addition functions
- Support for unified brain_atlas format from ggseg.formats package

### New features

- [`set_background()`](https://ggsegverse.github.io/ggseg3d/reference/set_background.md) -
  set background colour
- [`set_legend()`](https://ggsegverse.github.io/ggseg3d/reference/set_legend.md) -
  control legend visibility
- [`set_dimensions()`](https://ggsegverse.github.io/ggseg3d/reference/set_dimensions.md) -
  set widget width and height
- [`set_edges()`](https://ggsegverse.github.io/ggseg3d/reference/set_edges.md) -
  add region boundary edges
- [`set_flat_shading()`](https://ggsegverse.github.io/ggseg3d/reference/set_flat_shading.md) -
  disable lighting for exact colours
- [`set_orthographic()`](https://ggsegverse.github.io/ggseg3d/reference/set_orthographic.md) -
  use orthographic projection
- [`pan_camera()`](https://ggsegverse.github.io/ggseg3d/reference/pan_camera.md) -
  position camera at standard anatomical views
- [`add_glassbrain()`](https://ggsegverse.github.io/ggseg3d/reference/add_glassbrain.md) -
  add translucent brain surface overlay
- [`snapshot_brain()`](https://ggsegverse.github.io/ggseg3d/reference/snapshot_brain.md) -
  save widget as PNG image
- `edge.by` parameter for edge grouping by data columns

### Breaking changes

- Removed plotly dependency
- ggseg3d_atlas objects are deprecated (still supported with warning)

## ggseg3d 1.6.3

CRAN release: 2021-06-01

- Prepare for CRAN
- Remove white surface from `dk_3d` to reduce size and pass CRAN checks
- Update github urls to new org

## ggseg3d 1.6.02

- Fix bug where installing with vignettes fails

## ggseg3d 1.6.01

- Added ellipsis `...` to plotly::add_trace for people to add more
  arguments

## ggseg3d 1.5.2

- Adapted to work with dplyr 0.8.1

## ggseg3d 1.5.1

- Changed ggseg_atlas-class to have nested columns for easier viewing
  and wrangling

## ggseg3d 1.5

- Changed atlas.info to function `atlas_info()`
- Changed brain.pal to function `brain_pal()`
- Reduced code necessary for `brain_pals_info`
- Simplified `display_brain_pal()`
- Moved palettes of ggseg.extra atlases to ggseg.extra package
- Added a `NEWS.md` file to track changes to the package
- Changes all `data` options to `.data` to decrease possibility of
  column naming overlap
- Added compatibility with `grouped` data.frames
- Reduced internal atlases, to improve CRAN compatibility
- Added function to install extra atlases from github easily
- Changes vignettes to comply with new functionality
