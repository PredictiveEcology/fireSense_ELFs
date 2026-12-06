# fireSense_ELFs (development version)

* `rasterToMatchLargeELF` is on the exact grid of `rasterToMatch` (cropped and extended to it; `alignToGrid()`), so cell numbers of one are cell numbers of the other. Only ELF 5.2.1 differed: its core map had 9 westernmost columns, where the national template is `NA`, that `rasterToMatch` lacks. A supplied `rasterToMatch` on another CRS, resolution or origin stops with a message.

* The SpreadFit and the ignition/escape ledgers are read with `fireSenseUtils::readFitLedger()`, given the `doFit` of the module that fits each model (`fireSense_spreadFit`, `fireSense_ignitionFit`; `FALSE` if that module is not in the run). With `doFit = FALSE` and a named ledger that is missing or has no rows, the latest production fits are read instead, so a run that only predicts needs no ledger of its own. Needs fireSenseUtils >= 0.2.3.9202.

* `ELFmaps`: the spread fuel coefficients in `ELFfeatures.csv` are one feature per species (dominant and secondary), with a per-ELF `note` naming the species that share a grouped fuel term. Needs fireSenseUtils >= 0.2.3.9189.

* New parameter `ELFmaps` (default `FALSE`): `TRUE` schedules an `ELFmaps` event after `init` that writes the files for a map of the ELFs to `outputPath`: `ELFfeatures.csv` (one long table, `ELF`, `group`, `feature`, `label`, `units`, `type`, `value`, of each ELF's fire rates, fit dates and spread coefficients, `fireSenseUtils::elfFeatures()`), `ELFs.geojson` (the ELF cores, dissolved per ELF, simplified to 1 km, in EPSG:4326, with `ELF` and `name`; `fireSenseUtils::elfOutlines()`), `ELFfitDates.csv` (per ELF: `spreadFitDate`, `spreadLedger`, `ignitionFitDate`, `ignitionLedger`) and the figure `ELFfitDates` through `Plots()`: two maps of the ELFs, coloured by the date of each one's latest production spread fit and ignition fit, oldest red to newest green, grey with none. It reads every ledger file of the production folders (`fireSenseUtils::spreadFitLedgerFolder()`, `ignitionFitLedgerFolder()`, never `testing` or `archived`), whatever `spreadFitGoogleDriveFolder` is. `ELFmaps` replaces `fitDatesMap` (in development only, since 1.2.0.9013). It is not in any cache key and `ELFmaps` is in the new `.neverCache`. The national ELF list is read through the new `nationalELFs()` (the `Cache()` call `init` made, unchanged: key `ELFversion` alone), so the event gets the ELFs before the merges from the cache. Needs fireSenseUtils >= 0.2.3.9188 (`elfFeatures()`, `elfOutlines()`, `pixelAreaHa()`, `noELFPlan()`; `elfFitDates()` and the date metric of `plotELFs()` since 9187).
* New parameter `ELFsGoogleDriveFolder` (default `fireSenseUtils::elfCacheFolder()`, `FireSenseData/ELFs`): the Google Drive folder where, with `.useCloud`, the national ELF list is shared. It was shared in the spread-fit ledger folder (`spreadFitGoogleDriveFolder`), mixing cache files with the ledgers. Needs fireSenseUtils >= 0.2.3.9182.
* `rasterToMatch_<hash>.tif` in `inputPath` is no longer rewritten by every job, and is never half-written. `init` writes it (and the `rasterToMatch` masked to the ELFs with fits) inside `Cache()`, to a temporary file in the same folder that is then renamed over the target (new `writeRasterAtomic()`, also used by `studyAreaGrid(filename =)`). Parallel workers on one ELF no longer meet "cannot open this file as a SpatRaster".
* New figure over a study area: the study area on the map of the ELFs around it, on the map of Canada as in `studyAreas<ELF>.png`, the legend naming the ELFs (`ELFs_studyArea<ELF>.png`, `SpaDES.project::plotSAs()`; new `ELFsMap()`). Needs SpaDES.project >= 1.2.0.9041 (crops the ELF map to the window).
* `fitFileSuffix` is removed: name an experiment's ledger files in full (`spreadFitFilename`, `ignitionFitFilename`). New parameter `fireCauses` (default `fireSenseUtils::fireSenseFireCauses`): with `escapeSizeHa`, the escape definition passed to `fireSenseUtils::latestSpreadFits()` and `latestIgnitionFits()`, which skip stored fits made under another (or, for spread, with another fuel scale). `fireSense_IgnitionFittedList` and `fireSense_EscapeFittedList` also carry `ignitionFitWrittenAt`, when each ELF's fit was written, for fireSense_summary's metrics. Needs fireSenseUtils >= 0.2.3.9179.
* Over a study area (`studyArea_fireSense`), `init` says which ELFs it overlaps, and which of them have no stored SpreadFit, e.g. "fireSense_ELFs: the study area (studyArea_fireSense) overlaps 2 ELFs: 12.3, 14.1". The run's ELFs were otherwise only seen in other messages (the ledger readers' lists of every ELF in a file).
* `.ELFind` is declared an output. Over a study area `init` sets it (the ELFs the area covers), but it was only an input, so when `init` came from the cache SpaDES did not restore it: the next modules saw `.ELFind` `NA` and fireSense_dataPrepFit stopped with "no usable stored fit for polygon NA".
* `fireSense_IgnitionFittedList` and `fireSense_EscapeFittedList` keep, with `ignitionFitFilename = "latest"`, the ledger file of each ELF's fit as attribute `ignitionFitFiles` (from `fireSenseUtils::latestIgnitionFits()`; `ignitionFitLists()` dropped it), so fireSense_summary can record the files a run's fits came from.
* `ignitionFitFilename = "latest"` without `ignitionFitGoogleDriveFolder` now stops with `fireSenseUtils::latestIgnitionFits()`' own message; this module's copy of that check is gone. Needs fireSenseUtils with PredictiveEcology/fireSenseUtils#246.
* `init` takes the species list (`sppEquiv`) from `studyAreaLargeELF` (core plus buffer), the area the vegetation is built over, not from the core polygon `studyAreaELF`. A species that grows only in the buffer is now in every ELF's species list. It was dropped before: a small shift of ELF 11.3's core removed Pinu_con (up to 6,134 cohort rows a year in the buffer). The species Cache call also keys on a digest of the area, which it lacked over several ELFs.
* `rasterToMatchLargeELF` (one ELF) is cached with a digest of the ELF raster it is built from in its key, not tags alone. When the national ELF list was rebuilt under the same tags, one key held two different rasters, and cached events built on the old one stayed valid.
* New input `studyArea_fireSense`: the area of interest plus its buffer. It picks the run's ELFs and is checked; every module still works over `studyArea`, which must cover it (`init` stops otherwise). It replaces `studyAreaLarge`, which still works with a deprecation warning. With neither it nor `.ELFind`, `simInit` stops; the default ELF 4.3 is gone.
* Over `studyArea_fireSense`, an ELF without a stored SpreadFit stops `init` when no module can fit it (`doFit` FALSE), naming it. New parameter `maskToELFsWithFits = TRUE` runs over the ELFs that have fits instead, cropping and masking `studyArea` and `rasterToMatch` to them.

* `init` writes `rasterToMatch` to `inputPath/rasterToMatch_<study area>.tif`. With terra's `todisk = TRUE` it was a temporary file in terra's folder in the scratch path, which a cache hit then restored into the cache folder; a saved simList kept only that path, so the raster was lost when the run was loaded elsewhere.

* With a `studyAreaLarge`, `init` finds the ELFs the study area covers before reading the SpreadFit ledger and passes them as `polygonIDs` to `fireSenseUtils::latestSpreadFits()`, which then stops reading ledger files once it has them all, instead of reading every file in the Drive folder. `sim$spreadFitPreRun` (and the ELF map's "already fitted" layer) then holds only those ELFs.
* `init` no longer stops with "value for 'rasterToMatch' not found" when `rasterToMatch` or `studyArea` is supplied: only the outputs `init` made are put in the simList, so the supplied objects stay as they are.

* Over several ELFs (`studyAreaLarge`), `rasterToMatchLargeELF` is made on the grid of `rasterToMatch` (the template's), not on the 5 km grid of the ELF maps: `fireSense_spreadPredict` blends neighbour ELFs on that grid and stopped with "rasterToMatchLargeELF is not on the grid of sim$flammableRTM". New internal `studyAreaGrid()` makes both.

* A `studyAreaLarge` without `.ELFind` (a run that predicts over several ELFs) makes `.ELFind` the fitted ELFs it covers, set by `init`, instead of the default `"4.3"`: the fit modules, which now never fit by default, stopped finding no stored fit for that "ELF". It reaches the other modules when `init` runs during `simInit()` with SpaDES.core's fix for objects whose name starts with `.` (they were dropped, and `fireSense_spreadFit` then set `.ELFind` to `.runName`, `NA`).
* With both `studyAreaLarge` and `.ELFind` supplied, `init` checks that they agree (`.assertOneStudyArea()`) again: SpaDES skips `.inputObjects` when every input is supplied, so `init` took `.ELFind` as not supplied and never checked it.

* `ELFversion` is now `"2026-10-26"` (was `"2026-10-14"`), so the national ELF list is rebuilt once with fireSenseUtils 0.2.3.9120: merged ELFs no longer overlap, cores form a clean partition without stray pixels, and a cache-restored province raster no longer crashes `makeELFs()` (fireSenseUtils#179). `fireSenseUtils` floor raised to 0.2.3.9120.

* Removed the `queue_path` parameter. The ELF map now colours this run's ELF (`.ELFind`) instead of reading the tmux queue's running-job files. As a parameter it was part of `init`'s cache key, so every new queue name redid `init`.

- A named `spreadFitFilename` ledger is read with `reproducible::CacheGeoLedger()` and `CacheGeoRead()`, as `fireSense_spreadFit` writes it, instead of listing the Drive folder with `googledrive::drive_ls()` on every job. The module no longer needs internet to find out which ELFs are fitted when the ledger is already in `inputPath()` (offline fallback comes with reproducible's own change). `sim$spreadFitPreRun` is now an `sf` object. `googledrive` leaves `reqdPkgs`; `reproducible` floor raised to 3.2.1.9073, the first version with the CacheGeo ledger API.
- New parameter `fitFileSuffix` (default `""`), the same in `fireSense_spreadFit`, `fireSense_ignitionFit` and `fireSense_dataPrepFit` (checked with `paramCheckOtherMods()`): with `"latest"` file names, the SpreadFit and IgnitionFit ledgers are read from the files with that suffix only (`fireSenseUtils::latestSpreadFits(suffix =)`, `latestIgnitionFits(suffix =)`), so a test run never reads the production fits and production never reads a test run's. `""` is unchanged. Needs fireSenseUtils (>= 0.2.3.9104).
- `spreadFitGoogleDriveFolder` and `ignitionFitGoogleDriveFolder` default to `fireSenseUtils::spreadFitLedgerFolder()` and `fireSenseUtils::ignitionFitLedgerFolder()` (set `options(fireSenseUtils.spreadFitLedgerFolder = )` to use another ledger folder). `ELFversion` is now `"2026-10-14"` (was `"2026-10-11"`): `fireSenseUtils::ELFtemplateRaster()` now builds its template from the SCANFI v2 Douglas-fir file as a 1/NA mask, so every ELF map and `rasterToMatch` changes by about 0.3% of cells and the national ELF list is rebuilt once. `fireSenseUtils` floor raised to 0.2.3.9097, the first version with `ELFtemplateRaster(url = )`, `spreadFitLedgerFolder()` and `ignitionFitLedgerFolder()`.
- When neither `.ELFind` nor `studyAreaLarge` is supplied, the module still falls back to ELF "4.3", but now says so in a message that tells the user how to choose another ELF.
- `fireSenseUtils` floor raised to 0.2.3.9091, the first version with `ELFsizePlan()` and `escapedFires()` that the `minRegionAreaKm2` and `minEscapes` parameters need.
* The national ELF list is now built once and rebuilt only when the new parameter `ELFversion` changes (change it by hand). Its cache key is that version alone, so no other parameter (`fireYears`, `minNaturalIgnitions`, ...) and no code change rebuilds it, and with `.useCloud` it is shared through the `spreadFitGoogleDriveFolder` Drive folder. One function, `buildELFs()`, now makes the template, maps, merges and brings every raster into memory, in place of the separately cached `makeELFs()` and `fewFireELFs()` calls. `.useCache` now defaults to `FALSE` and `.useCacheArgs` to `list()`: an event cache keyed on parameters and module version would have been a second layer that misses. Figures are redrawn, not cached. The `sppEquivalencies_CA` digest moved to the cache of the species table, the only place it was needed.

* The plan code (`fewFireELFs()` and its helpers) now lives in fireSenseUtils; the module calls `fireSenseUtils::fewFireELFs()`, so a change to the merge rules no longer re-reads and re-clips the national fire polygons. `init` draws the ELFs after the merges, with the too-few-fire ELFs shaded, through `Plots()` (`.plots` decides the file type). Depends-on: PredictiveEcology/fireSenseUtils#144.
* ELFs whose core is smaller than `minRegionAreaKm2` (35000) are merged with a similar neighbour that shares their base, after the fire-count merging, on the regions that remain. Similar means a land-cover (SCANFI v2 2020) Bray-Curtis distance of at most `maxLandCoverDist` (0.35) and a burn-rate ratio of at most `maxBurnRatio` (6); of the candidates the merge that leaves the fewest small ELFs without a partner is taken, repeatedly, so groups can grow beyond two. `minRegionAreaKm2 = NA` (or `NULL`) turns it off. The merges are in `ELFmerges`. Depends-on: PredictiveEcology/fireSenseUtils#142.
* ELFs are also required to have enough escaped fires. New parameters `escapeSizeHa` (50, as in `fireSense_dataPrepFit`; `init` warns if another module differs) and `minEscapes` (5, the minimum the escape fit's 5-fold cross-validation needs): an ELF with fewer escaped natural fires over `fireYears` has too few fires and is merged with a neighbour or left out. The escape and spread fits use only escaped fires, so ELF 7.3 passed the old check (enough ignitions and polygons) and then failed its escape fit with "Too few escapes to fit 5 cross-validation folds: 1 positive observation(s)". `ELFfireStatus` gains an `escapes` column. Depends-on: PredictiveEcology/fireSenseUtils#142.

* `fireYears` now defaults to `fireSenseUtils::defaultFireYears()`, the same years `fireSense_dataPrepFit` fits to, instead of `NULL`. ELFs with too few fires are therefore merged with a neighbour (or left out) by default, which changes which ELFs exist in a run whose script did not set `fireYears`. `fireYears = NULL` still turns merging off. `init` warns if another module has different `fireYears`. Needs fireSenseUtils with `defaultFireYears()`.

# fireSense_ELFs 1.2.0

This release changes how fireSense divides a study area into fire regions (ELFs). Regions with too few recorded fires to fit a model can now be merged with their best-matching neighbour, or left out, instead of producing an unreliable fit. Areas just across the Canada-United States border can be trimmed away, because the climate data used by fireSense is not valid there. The module also finds the most recent fitted models for each region on its own, and hands the other fireSense modules a separate fitted model for every region the study area touches.

Downloads of fitted models are now safe when several runs share a machine, and the module uses the same species table as the LandR Biomass modules. Settings and outputs that nothing used were removed, the module has automated tests, and it refers to the other fireSense modules by their new lower-case names, which projects also need to use.

# fireSense_ELFs 1.1.12

- New parameter `borderBuffer` (metres, default 5000; `0` or `NA` disables). Cells within it of the Canada-United States land border (Natural Earth 10 m `admin_0_boundary_lines_land`, fetched with `prepInputs()`) are removed from `rasterToMatchLargeELF`, `rasterToMatchELF` and the study areas, for a single ELF and for `studyAreaLarge`. ClimateNA's DEM is invalid in the United States, so interpolated climate in Canadian cells up to ~2 km from the border is contaminated; the fire data are Canada-only. The coast is not removed.

# fireSense_ELFs 1.1.11

- New outputs `fireSense_IgnitionFittedList` and `fireSense_EscapeFittedList`, which `fireSense_ignitionPredict` takes for a prediction over several ELFs: one fitted model per ELF the study area touches, named by `ELFind`, read from the ledger of `fireSense_ignitionFit` (new parameters `ignitionFitGoogleDriveFolder` and `ignitionFitFilename`, as for the SpreadFit ledger). With `studyAreaLarge`, an ELF without a fit stops `init` with a message naming it. A single ELF without a fit gets `NULL`, because the run is about to fit it. With `heldOutFold` the ledger is not read. Needs `fireSenseUtils` >= 0.2.3.9078.

# fireSense_ELFs 1.1.10

- reqdPkgs now lists `googledrive` and `sf`, which the module calls with `::` but did not list.

# fireSense_ELFs 1.1.9

- A named `spreadFitFilename` is downloaded from Google Drive with `reproducible::preProcess()` instead of `googledrive::drive_download()`. The direct download wrote the file in place in `inputPath`, so a second job on the same ELF could find it missing or half-written; `preProcess()` downloads into a temporary folder first. A local copy whose md5 differs from Drive's is fetched again (`purge = 7`), and the `Cache()` wrapper, which only avoided repeat downloads, is gone. Needs `fireSenseUtils` >= 0.2.3.9069, whose `latestSpreadFits()` does the same.

# fireSense_ELFs 1.1.8

- New parameter `heldOutFold` (`NA`, `1` or `2`; the same parameter as in `fireSense_spreadFit`). With `1` or `2`, `init` does not read the SpreadFit ledger (no `drive_ls`, `drive_download` or `latestSpreadFits`): `spreadFitPreRun` is NULL, and `studyAreaLarge` is not masked to the ELFs that have a fit. `paramCheckOtherMods()` stops if `fireSense_spreadFit` has a different value; set all three modules with `.globals = list(heldOutFold = ...)`.

# fireSense_ELFs 1.1.7

- Scheduled before `fireSense_burn` (renamed from `fireSense`) and the renamed `fireSense_ignitionFit`, `fireSense_spreadFit`,
  `fireSense_ignitionPredict` and `fireSense_spreadPredict` (formerly `fireSense_IgnitionFit`, `fireSense_SpreadFit`,
  `fireSense_IgnitionPredict`, `fireSense_SpreadPredict`); the module names in `loadOrder` were updated. Projects must use the new names. `fireSense_EscapeFit` and `fireSense_EscapePredict`, modules that no longer exist (fireSense_ignitionFit and fireSense_ignitionPredict handle escapes), were removed from `loadOrder`, and a test now checks that they are absent.

# fireSense_ELFs 1.1.6

- `spreadFitFilename` now defaults to `"latest"`: each ELF's fit comes from the most recent
  `fireSenseParams_*_linearFuel.rds` file in `spreadFitGoogleDriveFolder` that has it
  (`fireSenseUtils::latestSpreadFits()`), so `spreadFitPreRun` lists every ELF fitted with the current
  model. A named file is read as before.

# fireSense_ELFs 1.1.5

- **needs `fireregimetools >= 0.1.0.9008`.** `fewFireELFs()` reads NFDB and NBAC through
  `load_nfdb_points()` and `load_nbac_polys()` with a study area. From 0.1.0.9007 these read only the
  study area's extent instead of the whole national file (FOR-CAST/fireregimetools#2), and 0.1.0.9008
  builds that extent from the study area's outline so records just inside a curved or reprojected edge
  are kept. 0.1.0.9007 is also the version of a superseded fork, so 0.1.0.9008 is the first version
  that is unambiguously the merged code.

# fireSense_ELFs 1.1.4

- `Init` takes its species table from `LandR::speciesInStudyArea()$sppEquiv` instead of building
  one here. LandR applies the same rules this module did by hand -- no `_Spp` genus entries, only
  species with `LANDIS_traits`, and the white x Engelmann spruce hybrid merged into Engelmann
  spruce -- so the fireSense modules and the Biomass modules now read one table built in one
  place, and its logic is tested in LandR rather than here. `sppEquivCol` is passed through, so
  the table comes back keyed on the naming convention this run uses.
- **needs `LandR >= 1.2.0.9021`.** `sppEquiv` was added to the return value at 1.2.0.9020, the
  version LandR `development` already carried, so a floor of `>= 1.2.0.9020` would also be met by
  an earlier 1.2.0.9020 whose `speciesInStudyArea()` returns no `sppEquiv` -- failing at run time
  with an empty species table instead of at install time.
- The no-tree-species announcement (1.1.2) is unchanged and still made here: LandR returns the
  0-row table, this module says which ELF it belongs to.

# fireSense_ELFs 1.1.3

- ELFs with too few fires can now be fitted by merging them with a neighbour. With `fireYears` set, `init`
  counts each ELF's natural-cause ignitions (NFDB points) and fire polygons (NBAC) over those years, reading
  the fire records as fireSense_dataPrepFit does. An ELF below `minNaturalIgnitions` or `minFirePolygons`
  (50 each) merges with the neighbouring ELF of the same base and depth that shares the longest border, and
  the merged ELF is named by the shared base and the members' last parts (3.2.1 with 3.2.4 is `3.2.1_4`).
  If the pair is still too thin, neither is fitted. The results are the outputs `ELFfireStatus`, `ELFmerges`
  and `ELFsExcluded`, which `fireSenseUtils::runELFs()` leaves out of the queue. The merge happens before this
  run's ELF is picked, and an `.ELFind` naming a merged member runs as its merged ELF. ELFs of ecozones 1
  and 2 are out permanently: they are neither counted nor merged. `fireYears = NULL` (the default) keeps the
  previous behaviour.
- The national ELF map and the fire counts are cached with `useCache = TRUE`: they do not depend on the ELF,
  and under `spades.useCache = "eventsOnly"` a plain `Cache()` there is skipped, so every job would rebuild
  them.

# fireSense_ELFs 1.1.2

- an ELF with no tree species now says so, once: `Init`'s `sppEquiv` block emits a single
  message naming the ELF and stating that the run proceeds with nonForest fuel classes only.
  It used to be silent, and the run died several modules later in "No trait values were
  found for .". The block still returns a valid 0-row `sppEquiv` in that case, not NULL.

# fireSense_ELFs 1.1.1

- the module now stops when it is given both a `studyAreaLarge` and a `.ELFind`
  that describe different study areas. It used to take `studyAreaLarge` and
  ignore `.ELFind`, while `.studyAreaName` still named every input and output
  folder from `.ELFind` -- so runs were labelled with an ELF they had not used.
- a missing fit ledger on Google Drive is now treated as "nothing has been fitted"
  rather than erroring. That is the normal state at the start of a new experiment,
  when `spreadFitFilename` names a file the first completed fit will create; before
  this, pointing it at a new filename failed in every job, and in
  `fireSenseUtils::runELFs()` before the queue was even built.
- the module now declares `loadOrder = list(before = <the fireSense modules>)`, so
  it is scheduled before them without the caller having to know to ask. Callers
  were passing a `studyAreaLarge` during fitting purely to force that order, which
  is what caused the mislabelled runs above. Naming modules that are absent from a
  given run is harmless; they are ignored.

# fireSense_ELFs 0.0.1 (26 January 2026)

- initial module version
