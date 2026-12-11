# Package index

## Plotting

Core 3D visualization function

- [`ggseg3d()`](https://ggsegverse.github.io/ggseg3d/reference/ggseg3d.md)
  : Plot 3D brain parcellations
- [`ggsegray()`](https://ggsegverse.github.io/ggseg3d/reference/ggsegray.md)
  : Render brain atlas with rgl

## Widget Customization

Pipe-friendly functions to modify the 3D widget

- [`add_atlas()`](https://ggsegverse.github.io/ggseg3d/reference/add_atlas.md)
  : Add another atlas to a ggseg3d plot
- [`add_glassbrain()`](https://ggsegverse.github.io/ggseg3d/reference/add_glassbrain.md)
  : Add glass brain to ggseg3d plot
- [`add_points()`](https://ggsegverse.github.io/ggseg3d/reference/add_points.md)
  : Add points to a ggseg3d plot
- [`pan_camera()`](https://ggsegverse.github.io/ggseg3d/reference/pan_camera.md)
  : Pan camera position of ggseg3d plot
- [`set_background()`](https://ggsegverse.github.io/ggseg3d/reference/set_background.md)
  : Set background colour of ggseg3d plot
- [`set_dimensions()`](https://ggsegverse.github.io/ggseg3d/reference/set_dimensions.md)
  : Set widget dimensions
- [`set_edges()`](https://ggsegverse.github.io/ggseg3d/reference/set_edges.md)
  : Set region boundary edges
- [`set_flat_shading()`](https://ggsegverse.github.io/ggseg3d/reference/set_flat_shading.md)
  : Enable flat shading for ggseg3d plot
- [`set_legend()`](https://ggsegverse.github.io/ggseg3d/reference/set_legend.md)
  : Set legend visibility
- [`set_orthographic()`](https://ggsegverse.github.io/ggseg3d/reference/set_orthographic.md)
  : Enable orthographic camera for ggseg3d plot
- [`set_positioning()`](https://ggsegverse.github.io/ggseg3d/reference/set_positioning.md)
  : Set hemisphere positioning mode
- [`snapshot_brain()`](https://ggsegverse.github.io/ggseg3d/reference/snapshot_brain.md)
  : Save ggseg3d widget as image
- [`camera_preset_to_position()`](https://ggsegverse.github.io/ggseg3d/reference/camera_preset_to_position.md)
  : The camera positions the viewers use

## Mesh Utilities

Work with brain surface meshes

- [`resolve_brain_mesh()`](https://ggsegverse.github.io/ggseg3d/reference/resolve_brain_mesh.md)
  : Resolve brain surface mesh

## Coordinate Spaces

Convert between plot coordinates and a standard space

- [`mesh_to_mni()`](https://ggsegverse.github.io/ggseg3d/reference/mesh_to_mni.md)
  [`mni_to_mesh()`](https://ggsegverse.github.io/ggseg3d/reference/mesh_to_mni.md)
  : Convert between plot coordinates and a standard space

## Shiny

Shiny integration

- [`ggseg3dOutput()`](https://ggsegverse.github.io/ggseg3d/reference/ggseg3d-shiny.md)
  [`renderGgseg3d()`](https://ggsegverse.github.io/ggseg3d/reference/ggseg3d-shiny.md)
  : Shiny bindings for ggseg3d
- [`updateGgseg3dCamera()`](https://ggsegverse.github.io/ggseg3d/reference/updateGgseg3dCamera.md)
  : Update camera in Shiny
- [`updateGgseg3dBackground()`](https://ggsegverse.github.io/ggseg3d/reference/updateGgseg3dBackground.md)
  : Update background in Shiny
