# Changelog

## ggseg3d 2.1.2.9033

- [`atlas_template()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_template.html)
  is re-exported. ggseg3d imports ggseg.formats rather than attaching
  it, so only the deprecated
  [`atlas_surface()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_template.html)
  was reachable and following its advice gave
  `could not find function "atlas_template"`.

## ggseg3d (development version)

- `Language` is en-GB, matching the prose and the rest of the ecosystem.
  Eight documentation lines used the American spelling of colour while
  describing a parameter named `colour`; they now agree.

- The Shiny vignette passes `session` to
  [`updateGgseg3dCamera()`](https://ggsegverse.github.io/ggseg3d/reference/updateGgseg3dCamera.md)
  and
  [`updateGgseg3dBackground()`](https://ggsegverse.github.io/ggseg3d/reference/updateGgseg3dBackground.md).
  Both take `(session, outputId, ...)`, and the worked example supplied
  two arguments, binding the output id to `session`.

- Its worked app renders both hemispheres for the “both” choice instead
  of passing `hemisphere = NULL`, which overrode the default and drew an
  empty brain with no warning.

- Spelling failures fail `R CMD check`. `tests/spelling.R` ran with
  `error = FALSE`, where the gate was the `spelling.Rout.save` output
  comparison instead; that file is gone, so the test now errors
  directly.

- [`suit()`](https://ggsegverse.github.io/ggseg.formats/reference/suit.html)
  is reachable after
  [`library(ggseg3d)`](https://github.com/ggsegverse/ggseg3d). It was
  the one atlas the re-export block omitted, while this package rendered
  cerebellar atlases and its own tests reached into ggseg.formats for
  it.

- The tarball can rebuild its own intro vignette. `.Rbuildignore`
  carried a bare `img`, which as a regex with no anchors also stripped
  `vignettes/img/`, so rebuilding from the tarball lost all four
  figures. The shipped HTML was unaffected – vignettes are rendered
  before those patterns are applied – but `R CMD check` rebuilds them.

- An argument the atlas type does not take is now an error instead of
  being silently dropped. `hemisphere` is a formal of the cortical
  method only, so `ggseg3d(atlas = aseg(), hemisphere = "left")`
  returned *both* hemispheres and warned nothing, while the same request
  in 2D was honoured; a misspelled argument vanished the same way. The
  error names the offending argument.

- [`add_atlas()`](https://ggsegverse.github.io/ggseg3d/reference/add_atlas.md)
  no longer forwards the host’s `surface` to an atlas whose method has
  no `surface` argument. It passed it to every type, which was invisible
  only because the argument was being swallowed.

- [`add_atlas()`](https://ggsegverse.github.io/ggseg3d/reference/add_atlas.md)
  combines
  [`aseg()`](https://ggsegverse.github.io/ggseg.formats/reference/aseg.html)
  with
  [`tracula()`](https://ggsegverse.github.io/ggseg.formats/reference/tracula.html)
  instead of refusing them. Both record `mni305` since ggseg.formats
  0.0.4.9053, so there is no longer an unknown space to refuse on; the
  test that pinned the refusal asserted a fact that stopped being true,
  and main was red against a current ggseg.formats. The refusal itself
  is still covered, against an atlas built without a space.

- A cerebellar atlas carrying deep nuclei no longer reports its own
  drawn regions as unmatched. Its surface and its nuclei are joined
  separately, so each join saw only half the labels and warned about the
  other half while both were in fact drawn: plotting
  [`suit()`](https://ggsegverse.github.io/ggseg.formats/reference/suit.html)
  with data for all 34 of its regions produced two warnings naming 6 and
  28 of them. Unmatched rows are now resolved against the union of the
  two slots, so only a label neither draws is reported.

- Two test fixtures caught up with ggseg.formats 0.0.4.9051, where
  [`tracula()`](https://ggsegverse.github.io/ggseg.formats/reference/tracula.html)
  began recording its space. `as_legacy_list_atlas()` now carries
  `space` across when it degrades an atlas to the legacy tagged list –
  as an attribute, which is where `as_ggseg_atlas()` reads it, so a
  round trip no longer silently drops it. And the
  [`add_atlas()`](https://ggsegverse.github.io/ggseg3d/reference/add_atlas.md)
  space warning is matched without its verb, because the message counts
  how many atlases lack a space and that count is now one, which changes
  its wording.

- The superior viewpoint leans outward by the same offset as the
  inferior one, instead of looking straight down. A straight-down view
  showed a sliver of the medial wall along the top edge: visible but not
  interpretable, which made the panel read as a view from somewhere
  other than above. Measured on `dk`’s left hemisphere, counting regions
  with a quarter of their vertices visible, the lean costs four – all
  medial bank, which the medial view is there to show.

- A 3D plot refuses an atlas whose vertex indices do not fit the mesh
  being drawn, instead of warning and drawing whichever indices happened
  to land. What came out was not a partial version of the atlas but the
  wrong anatomy. The error says how to fix it: rebuild against that
  surface, or pass the matching mesh as `brain_meshes`. 2D plotting is
  unaffected, so an atlas may still ship geometry only.

- Region boundaries are no longer lost on meshes above about 46,000
  vertices. The edge key was built in integer arithmetic and overflowed
  to `NA`, and [`duplicated()`](https://rdrr.io/r/base/duplicated.html)
  treats every `NA` after the first as a duplicate, so the edges were
  dropped rather than merged: 7 of 2,000 survived on a 169,628-vertex
  mesh.

- [`atlas_surface()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_template.html)
  is re-exported.

- [`ggseg3d()`](https://ggsegverse.github.io/ggseg3d/reference/ggseg3d.md)
  gains `fun`, and combines repeated `.data` rows for a region with it
  (`mean` by default) instead of drawing the region once per row, as
  `ggseg::geom_brain()` does.
  [`ggsegray()`](https://ggsegverse.github.io/ggseg3d/reference/ggsegray.md)
  and
  [`add_atlas()`](https://ggsegverse.github.io/ggseg3d/reference/add_atlas.md)
  take it through `...`.

- A `.data` column that shadows one of the atlas’s own is dropped and
  the atlas’s kept, as `ggseg::geom_brain()` does, instead of renaming
  the atlas’s to `atlas_<name>`. Passing `hemi` alongside `label` drew
  nothing at all for the hemisphere the data did not name.

- [`add_atlas()`](https://ggsegverse.github.io/ggseg3d/reference/add_atlas.md)
  refuses two atlases whose coordinates cannot be known to line up,
  instead of drawing one of them in the wrong place. A host drawn on a
  surface this package supplies is unaffected, since the surface
  positions it.

- [`add_glassbrain()`](https://ggsegverse.github.io/ggseg3d/reference/add_glassbrain.md)
  scales an inflated shell onto the extent a real cortex occupies when
  the plot it joins carries coordinates of its own. Raw, an inflated
  surface is 47 mm too long front to back and sits off-centre around a
  mesh atlas. `fit = FALSE` restores it; anatomical surfaces never move.

- [`camera_preset_to_position()`](https://ggsegverse.github.io/ggseg3d/reference/camera_preset_to_position.md)
  is exported. The named viewpoints were an internal of this package and
  a second copy of the table in ggseg.extra’s snapshot pipeline; when a
  copy drifts the brain is framed differently and nothing reports it.

- The `superior` viewpoints now look straight down, `c(0, 0, 350)`,
  instead of leaning 20 degrees toward the hemisphere being shown. The
  lean cost regions rather than revealing them: it hid the medial bank,
  where cingulate, precuneus and retrosplenial areas sit, to show
  lateral areas the `lateral` view already draws. Measured on Glasser
  and `dk` across both hemispheres, counting regions with a quarter of
  their vertices visible, the lean loses

  17. `inferior` keeps its lean, which on the same measure gains 33,
      because the underside of the temporal lobe curves away from a
      straight-down view. A figure using `superior` will be framed
      differently, and an atlas rebuilt with a superior view will carry
      different 2D geometry.

- Tract tubes no longer render as `NaN` vertices when a centerline
  repeats its first point, and a `radius` of the wrong length now errors
  instead of being recycled silently.

- Both atlas paths join a caller’s data with
  [`ggseg.formats::join_atlas_data()`](https://ggsegverse.github.io/ggseg.formats/reference/join_atlas_data.html),
  so the 2D and 3D packages answer the same question the same way. The
  vertices and mesh paths had a helper each, disagreeing on which
  columns to join by, what to do when there were none, and whether to
  mention rows that matched nothing. Now `label` is taken alone when
  present, unmatched rows are found by an anti-join over every key – so
  a row whose `region` exists but whose `hemi` is wrong is reported
  rather than dropped – and data with no join key aborts instead of
  being silently ignored, which is what the mesh path used to do.

- A column the atlas also defines, such as
  [`dk()`](https://ggsegverse.github.io/ggseg.formats/reference/dk.html)’s
  `lobe`, now keeps the **caller’s** values under the plain name, with
  the atlas’s available as `atlas_lobe`. `edge_by = "lobe"` therefore
  groups by what the caller supplied.

- `webshot2` moves from Imports to Suggests. It is used by
  [`snapshot_brain()`](https://ggsegverse.github.io/ggseg3d/reference/snapshot_brain.md)
  alone, which also needs a Chrome-based browser, so every install paid
  for chromote whether or not it ever saved a PNG.
  [`snapshot_brain()`](https://ggsegverse.github.io/ggseg3d/reference/snapshot_brain.md)
  now asks for it by name before rendering.

- Follows ggseg.formats in renaming the atlas type `wm` to
  `white_matter`. No production code referenced the old spelling; only
  the test fixtures did.

### New features

- Requires R \>= 4.2, which is the floor of `S7`, and so of
  `ggseg.formats`. The package advertised an older R than its own
  dependency could install on.

- [`atlas_name()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_name.html),
  [`atlas_core()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_core.html)
  and
  [`atlas_data()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_data.html)
  are re-exported from `ggseg.formats`. An atlas is an S7 object there
  now, so `$` no longer reaches its slots and these are the only way to
  read them.

### Internal

- [`ggseg3d()`](https://ggsegverse.github.io/ggseg3d/reference/ggseg3d.md),
  [`ggsegray()`](https://ggsegverse.github.io/ggseg3d/reference/ggsegray.md)
  and
  [`add_atlas()`](https://ggsegverse.github.io/ggseg3d/reference/add_atlas.md)
  upgrade the atlas they are given through
  [`ggseg.formats::as_ggseg_atlas()`](https://ggsegverse.github.io/ggseg.formats/reference/as_ggseg_atlas.html),
  so a tagged list built before 3.0.0, or an older-schema atlas, renders
  as its current form does.
  [`ggsegray()`](https://ggsegverse.github.io/ggseg3d/reference/ggsegray.md)
  now reports a structurally broken atlas as such rather than as missing
  3D data.

- Atlas structure is read through
  [`ggseg.formats::atlas_data()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_data.html)
  rather than `atlas$data`.

- The legacy axis rotation is gone. `ggseg.meshes` surfaces record their
  own frame from 0.0.1.9002, which is now the floor, so nothing reaches
  the fallback that kept the earlier meshes rendering correctly
  (ggsegverse/ggseg3d#83).

### Bug fixes

- A cerebellar atlas with deep nuclei is coloured once, over surface and
  nuclei rows together. Each pass scaled against its own values, so
  different values came out the same colour – and the two legends
  cancelled out.

- Subcortical and legacy tract meshes with 0-based faces are normalised
  like every other mesh. They left one index short, so a third-party
  atlas sent `-1` into a `Uint32` index buffer.

- `na_colour` is converted to hex on every path, not just the
  subcortical one. `na_colour = "grey90"` – any R colour name that is
  not a CSS keyword – rendered white.

- A named palette narrower than the data warns, naming how many values
  fell outside it. They are drawn in `na_colour`, like a region with no
  data.

- `ggseg.meshes (>= 0.0.1.9002)` is checked, not just its presence: the
  floor sits in `Suggests`, which
  [`install.packages()`](https://rdrr.io/r/utils/install.packages.html)
  never resolves, so the CRAN 0.0.1 rendered the cortex rotated 90
  degrees. Reading the orientation from a `mesh_space()` the mesh
  records, claimed in an earlier note, never existed.

- Orthographic widgets no longer stretch on resize. Both handlers set
  `camera.aspect`, which `THREE.OrthographicCamera` does not have.

- The test suite no longer opens an rgl window.
  `options(rgl.useNULL = TRUE)` sat on line 1 of `test-rayshader.R`, but
  `testthat` runs `test-add-points.R` first and that opens a device, so
  the window appeared before the option was set. It is now in `setup.R`,
  which also lets the suite run headless.

- Region boundary edges are drawn again, on both cortical and cerebellar
  atlases. Splitting faces at parcel borders (2.1.2.9009) left every
  face with a single region, which is what makes the borders exact – and
  left `find_boundary_edges()` with no face whose vertices differ, so
  [`set_edges()`](https://ggsegverse.github.io/ggseg3d/reference/set_edges.md),
  `edge_by` and the default edges all silently produced nothing. Edges
  are now computed before the split.

- `label_by` works on cortical and cerebellar atlases. It was validated
  against the data and then ignored, so `label_by = "label"` hovered
  region names. Subcortical and tract atlases always honoured it.

### Bug fixes

- Requires `ggseg.formats (>= 0.0.4.9025)`, the first version carrying
  the rebuilt `tracula`. The previous floor was satisfied by versions
  whose tracula was mirrored left-to-right, so an installed 0.0.4.9022
  upgraded nothing and `ggseg3d(atlas = tracula(), hemisphere = "left")`
  drew the anatomical right hemisphere under the left label – while
  ggseg, floored higher, drew it correctly in the same session.

### New features

- [`mesh_to_mni()`](https://ggsegverse.github.io/ggseg3d/reference/mesh_to_mni.md)
  and
  [`mni_to_mesh()`](https://ggsegverse.github.io/ggseg3d/reference/mesh_to_mni.md)
  convert between the coordinates a plot draws in and MNI305 or MNI152,
  so a position can be looked up rather than guessed at. The surfaces
  are fsaverage5, and so already MNI305 apart from the shift that moves
  each hemisphere to the midline; the shift is read from the mesh rather
  than assumed. Inflated and spherical surfaces are refused, since a
  position on them corresponds to nowhere in the brain.

- [`add_points()`](https://ggsegverse.github.io/ggseg3d/reference/add_points.md)
  draws markers at coordinates of your own – electrode and sensor
  positions, stimulation sites. This was done with plotly’s
  `add_trace()` up to ggseg3d 1.6.5 and had no replacement after the
  move off plotly (ggsegverse/ggseg3d#23).

- [`add_atlas()`](https://ggsegverse.github.io/ggseg3d/reference/add_atlas.md)
  draws a second atlas into an existing plot, so a subcortical atlas can
  sit inside a cortical one (ggsegverse/ggseg3d#25).

- Parcel borders follow the parcellation rather than the mesh
  triangulation. Faces straddling a border are cut at the crossed edges’
  midpoints, removing the ~3 mm fringe along every border on an
  fsaverage5 surface. Turn it off with `split_boundaries = FALSE` for a
  smaller widget (ggsegverse/ggseg3d#9).

- The read-only atlas accessors from `ggseg.formats` are re-exported, so
  [`atlas_palette()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_palette.html),
  [`atlas_regions()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_regions.html),
  [`atlas_meshes()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_meshes.html)
  and their siblings work after
  [`library(ggseg3d)`](https://github.com/ggsegverse/ggseg3d) and an
  atlas package, without attaching `ggseg.formats`. Requires
  `ggseg.formats (>= 0.0.4.9015)` (ggsegverse/ggseg#183).

### Bug fixes

- An atlas whose vertex indices do not fit the mesh it is drawn on warns
  instead of rendering silently wrong. The warning names how many fall
  outside and says the 2D geometry is unaffected.

- Atlases whose colour table gives every region the same colour no
  longer render as a single indistinguishable brain. Region colours come
  from
  [`ggseg.formats::atlas_plot_palette()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_plot_palette.html),
  which substitutes distinguishable colours and warns that the atlas
  colour table is what needs fixing.

- `na_alpha` does what it documents: regions with no value fade per
  vertex on surfaces and per mesh on structures and tracts. It was
  accepted and ignored in every previous release. Values outside 0-1 are
  an error.

- Transparent meshes are drawn front-faces-only and without depth
  writes, so a requested opacity renders as asked rather than blending
  against its own back faces.

- Data with a single distinct value no longer colours every region as if
  it had data: regions with no value keep `na_colour`, and the legend
  shows a single swatch.

- A duplicated `label` draws its region once, with a warning naming the
  duplicates, instead of once per duplicate row at double darkness.

- A `colour_by`, `label_by` or `text_by` column not in the atlas raises
  one error naming the typo and the columns available.

- Mesh face indices follow the `face_index_base` attribute
  `ggseg.meshes` publishes, falling back to the smallest index used. The
  previous heuristic inspected only the `i` column.

- [`add_glassbrain()`](https://ggsegverse.github.io/ggseg3d/reference/add_glassbrain.md)
  accepts the `"lh"`/`"rh"` spellings the rest of the package takes, and
  errors on an unrecognised one.

- `surface = "midthickness"` reaches `ggseg.meshes`; the surface shipped
  but no function would accept the name.

- A numeric `colour_by` column matching no atlas region no longer fails
  with `'from' must be a finite number`.

- [`ggseg3d()`](https://ggsegverse.github.io/ggseg3d/reference/ggseg3d.md)
  says why an atlas it rejects is invalid, reporting the structural
  complaint rather than “must be a `<ggseg_atlas>` object with 3D data”.

- [`print()`](https://rdrr.io/r/base/print.html) on a `ggsegray` object
  returns the object invisibly. It still renders the scene.

### Documentation

- `surface` is documented once, in
  [`resolve_brain_mesh()`](https://ggsegverse.github.io/ggseg3d/reference/resolve_brain_mesh.md),
  instead of four inconsistent lists; `sphere`, `smoothwm` and `orig`
  are documented where a
  [`ggseg3d()`](https://ggsegverse.github.io/ggseg3d/reference/ggseg3d.md)
  user looks.

- The documented `tube_radius` and `tube_segments` defaults were wrong
  in both places they appeared; they are 2 and 10.

- `surface_opacity` appears in the “Type-specific arguments” section,
  and the nine widget modifiers cross-reference each other.

- Vignette examples passed a `display` name where a `region` was
  expected, and full tract names for tracula; neither joined. Figures
  regenerated.

- Roxygen markdown is enabled, so cross-references and the lifecycle
  badges render as intended.

- The error raised for a non-atlas input points at
  `ggseg.extra::create_cortical_from_labels()`; the function it named
  before does not exist.

### Internal

- All atlas reads go through the `ggseg.formats` accessors rather than
  reaching into `atlas$core`, `atlas$palette` and `atlas$data`. This
  requires a newer `ggseg.formats`; `DESCRIPTION` carries the floor.

- Atlas objects predating the unified `ggseg_atlas` layout are rejected
  up front rather than failing deeper in rendering. No released atlas
  package ships that layout.

- `png` and `rayshader` moved from `Suggests` to `Config/Needs/website`.

- Test fixtures resolve region names via
  [`ggseg.formats::atlas_regions()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_regions.html)
  rather than hard-coding schema-specific strings. Geometry snapshots
  skip on CRAN.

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
