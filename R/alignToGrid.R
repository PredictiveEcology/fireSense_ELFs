#' Put a raster on another raster's grid
#'
#' `rasterToMatchLargeELF` (the ELF map) and `rasterToMatch` (the burn grid) are made by different calls, and
#' `rasterToMatch` is trimmed to where the national template has data, so the ELF map can reach further
#' (ELF 5.2.1: 9 columns). Cell numbers must mean the same cell in both: `x` is cropped to `grid`, then extended
#' to it. Cells dropped are `NA` in `grid`, so nothing burns there.
#'
#' @param x a `SpatRaster`.
#' @param grid a `SpatRaster`, the grid to put `x` on.
#' @return `x` on the grid of `grid`. Stops if `x` has another CRS, resolution or origin.
alignToGrid <- function(x, grid) {
  if (terra::compareGeom(x, grid, stopOnError = FALSE)) return(x)
  sameLattice <- terra::compareGeom(x, grid, ext = FALSE, rowcol = FALSE, crs = TRUE, res = TRUE,
                                    stopOnError = FALSE) &&
    all(abs(terra::origin(x) - terra::origin(grid)) < 1e-6 * terra::res(grid))
  if (!sameLattice)
    stop("fireSense_ELFs: `rasterToMatchLargeELF` and `rasterToMatch` differ in CRS, resolution or origin, ",
         "so one cannot be put on the grid of the other. Supply a `rasterToMatch` on the grid of the ELF map ",
         "(`fireSenseUtils::ELFtemplateRaster()`).", call. = FALSE)
  terra::extend(terra::crop(x, grid), grid)
}
