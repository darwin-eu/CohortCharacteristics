
# CohortCharacteristics 1.2.0

* Explicitly provide which demographics to be calculated by @catalamarti in #426
* Add new options in demographics: "age_in_month"", "cohort_start_year", "cohort_start_month", "cohort_end_year", "cohort_end_month" by @catalamarti in #426
* Add safe parser for integer64 by @catalamarti in #427
* Arrange variable levels alphabetically by @catalamarti in #430
* Allow visOmopResults to rename cdm_name by @catalamarti in #428
* Add minimum frequency in settings of LSC by @catalamarti in #429

# CohortCharacteristics 1.1.4

* Fix edge case with large scale characteristics in Databricks by @cecicampanile in #423

# CohortCharacteristics 1.1.3

* optimise lsc by @edward-burn in #406
* Update citation by @catalamarti in #408
* Move CDMConnector to suggests by @catalamarti in #409

# CohortCharacteristics 1.1.2

* Fix tests for duckdb 1.5.0 by @catalamarti in #404
* Allow targetCohortId as cohort name in summariseCharacteristics by @catalamarti in #402

# CohortCharacteristics 1.1.1

* Update default of style and type to NULL by @catalamarti in #381 #394
* Issue with TRUE and FALSE in LSC by @catalamarti in #391
* Add support for 'visit_detail' in summariseLargeScaleCharacteristics by @ilovemane in #392
* Refine handling of density estimates in characteristics by @ilovemane in #387
* Handle empty cohort tables in summarise functions by @ilovemane in #383

# CohortCharacteristics 1.1.0

* Add style argument to account for `visOmopResults` release by @ilovemane @catalamarti in #360
* Add 'Days to next record' as part of the demographics in `summariseCharacteristics()` by @catalamarti in #378
* Add all age group (even if zero counts) in `summariseCharacteristics()` by @catalamarti in #378
* Use `clock` functions for date difference by @catalamarti #367
* Use `omock` for clean examples of mock data by catalamarti #367
* Remove otherVariablesEstimates by @ilovemane in #362
* Allow to use includeSource = c(T,F) by @ilovemane in #359
* add progress message by @ilovemane in #372
* improve estimate documentation by @ilovemane in #371
* fix order in tableCharacteristics by @ilovemane in #378
* fix png by @ilovemane in #377
* emptySummarise results by @ilovemane in #370

# CohortCharacteristics 1.0.2

* Update documentation by @catalamarti

# CohortCharacteristics 1.0.1

* Update tests with copyCdm() (compatibility with PatientProfiles) by @catalamarti in #357

# CohortCharacteristics 1.0.0

* Stable release of the package

## New features
* includeSource -> pair standard and source concepts in LSC by @catalamarti in #329
* new function tableTopLargeScaleCharacteristics by @catalamarti in #335
* refactor function tableLargeScaleCharacteristics by @catalamarti in #335
* summariseCohortCodelist by @catalamarti in #333

## Minor fixes
* fixes filter group by @ilovemane in #313
* fixes tableintersect suppression problem by @ilovemane in #311
* add .options for table functions by @ilovemane in #319
* density plot for plotCharacteristics by @ilovemane in #320
* use og functions instead of vor by @catalamarti in #332
* improvement on vignettes. by @ilovemane in #327
* Require-minimum-count-for-plot-timing by @ilovemane in #318
* Fix suppressed count print by @catalamarti in #334

# CohortCharacteristics 0.5.1

* Fix bug in plotCohortAttrition to not display NAs by @martaalcalde
* Throw error if cohort table is the input of plotCohortAttrition() by @catalamarti

# CohortCharacteristics 0.5.0

* Update benchmarkCohortCharacteristics.R by @cecicampanile
* fix typo in tableLargeScaleCharacteristics by @catalamarti
* fix typo in source_type by @catalamarti
* `summariseCharacteristics` cohort by cohort by @cecicampanile
* Allow multiple cdm and cohorts in plotCohortAttrition + png format by @catalamarti
* Stack bar in plotCohortOverlap by @ilovemane
* variable_name as factor in plotCohortOverlap by @catalamarti
* none -> unknown in summariseCharacteristics by @catalamarti
* Add weights argument to `summariseCharacteristics` by @catalamarti
* Use filterCohortId when needed by @catalamarti
* Fix ' character in plotCohortAttrition by @catalamarti
* filter excludeCodes at the end by @catalamarti
* use <minCellCount in tables by @catalamarti

# CohortCharacteristics 0.4.0

* Update links darwin-eu-dev -> darwin-eu @catalamarti
* Typo in plotCohortAttrition by @martaalcalde
* uniqueCombination parameter to work in a general way @catalamarti
* minimum 5 days in x axis for density plots @catalamarti
* improve documentation of minimumFrequency by @catalamarti
* add show argument to plotCohortAttrition by @catalamarti
* simplify code for overlap and fix edge case with 0 overlap by @catalamarti
* arrange ageGroups by order that they are provided in summariseCharacteristics by @catalamarti
* otherVariablesEstimates -> estimates in summariseCharacteristics by @catalamarti
* add overlapBy argument to summariseCohortOverlap by @catalamarti
* Compatibility with visOmopResults 0.5.0 and omopgenerics 0.4.0 by @catalamarti
* add message if different pkg versions by @catalamarti
* make sure settings are characters by @catalamarti
* use requireEunomia and CDMConnector 1.6.0 by @catalamarti
* add benchmark function by @catalamarti
* Consistent documentation by @catalamarti
* Use subjects only when overlapBy = "subject_id" by @catalamarti
* add cohortId to LSC by @catalamarti

# CohortCharacteristics 0.3.0

* **breaking change** Complete refactor of `table*` and `plot*` functions 
  following visOmopResults 0.4.0 release.
* `summarise*` functions output is always ordered in the same way.
* Added a `NEWS.md` file to track changes to the package.
