## rasterToMatch is trimmed to where the national template has data; the ELF map is not (ELF 5.2.1: 9 columns),
## so their cell numbers meant different cells.

test_that("a wider ELF map is put on the burn grid, cell for cell", {
  elf <- terra::rast(nrows = 10, ncols = 12, xmin = 0, xmax = 12, ymin = 0, ymax = 10, vals = 1:120, crs = "EPSG:3347")
  grid <- terra::rast(nrows = 10, ncols = 9, xmin = 3, xmax = 12, ymin = 0, ymax = 10, vals = 1, crs = "EPSG:3347")
  out <- alignToGrid(elf, grid)
  expect_true(terra::compareGeom(out, grid, stopOnError = FALSE))
  expect_identical(out[][, 1], terra::extract(elf, terra::xyFromCell(grid, seq_len(terra::ncell(grid))))[, 1])
})

test_that("a narrower ELF map is extended with NA", {
  elf <- terra::rast(nrows = 10, ncols = 9, xmin = 3, xmax = 12, ymin = 0, ymax = 10, vals = 1, crs = "EPSG:3347")
  grid <- terra::rast(nrows = 10, ncols = 12, xmin = 0, xmax = 12, ymin = 0, ymax = 10, vals = 1, crs = "EPSG:3347")
  out <- alignToGrid(elf, grid)
  expect_true(terra::compareGeom(out, grid, stopOnError = FALSE))
  expect_equal(sum(is.na(out[])), 30)
})

test_that("the same grid is returned as is; another resolution or origin stops", {
  a <- terra::rast(nrows = 4, ncols = 4, vals = 1, crs = "EPSG:3347")
  expect_identical(alignToGrid(a, a), a)
  expect_error(alignToGrid(a, terra::rast(nrows = 8, ncols = 8, vals = 1, crs = "EPSG:3347")), "CRS, resolution or origin")
  shifted <- terra::shift(a, dx = 0.3 * terra::res(a)[1])
  expect_error(alignToGrid(a, shifted), "CRS, resolution or origin")
})

test_that("init puts rasterToMatchLargeELF on rasterToMatch", {
  body <- paste(deparse(initBody()), collapse = "\n")
  expect_match(body, "alignToGrid(rasterToMatchLargeELF", fixed = TRUE)
})
