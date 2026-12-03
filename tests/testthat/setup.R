# rgl opens a real OpenGL window as soon as a device is needed.
Sys.setenv(RGL_USE_NULL = "TRUE")
options(rgl.useNULL = TRUE)

library(tidyr, quietly = TRUE, warn.conflicts = FALSE)
library(ggseg.formats, quietly = TRUE, warn.conflicts = FALSE)
library(ggseg3d, quietly = TRUE, warn.conflicts = FALSE)
