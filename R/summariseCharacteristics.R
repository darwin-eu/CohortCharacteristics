# Copyright 2024 DARWIN EU (C)
#
# This file is part of CohortCharacteristics
#
# Licensed under the Apache License, Version 2.0 (the "License");
# you may not use this file except in compliance with the License.
# You may obtain a copy of the License at
#
#     http://www.apache.org/licenses/LICENSE-2.0
#
# Unless required by applicable law or agreed to in writing, software
# distributed under the License is distributed on an "AS IS" BASIS,
# WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
# See the License for the specific language governing permissions and
# limitations under the License.

demographicsOptions <- c(
  "age", "sex", "prior_observation", "future_observation", "days_in_cohort",
  "days_to_next_record", "cohort_start_date", "cohort_end_date",
  "age_in_months", "cohort_start_year", "cohort_start_month",
  "cohort_end_year", "cohort_end_month"
)

#' Summarise characteristics of cohorts in a cohort table
#'
#' @inheritParams cohortDoc
#' @inheritParams cohortIdDoc
#' @inheritParams strataDoc
#' @param counts TRUE or FALSE. If TRUE, record and person counts will
#' be produced.
#' @param demographics A character vector indicating which demographic variables
#' to include in the characterisation, in the order supplied. The following
#' options are allowed:
#' - **age** Age in years measured at cohort_start_date.
#' - **age_in_months** Age in months measured at cohort_start_date.
#' - **sex** Male and Female percentages.
#' - **prior_observation** Prior number of days in observation at
#' cohort_start_date.
#' - **future_observation** Future number of days in observation since
#' cohort_start_date.
#' - **days_in_cohort** Number of days in the cohort, calculated as:
#' cohort_end_date - cohort_start_date + 1.
#' - **days_to_next_record** Number of days from one record the the following
#' record entry, calculated as: next_cohort_start_date - cohort_end_date.
#' - **cohort_start_date**
#' - **cohort_start_year** year of the cohort_start_date.
#' - **cohort_start_month** year and month of the cohort_start_date.
#' Min/max, mean, median and quantiles are rounded to the nearest month and
#' formatted as YYYY-MM.
#' Standard deviation is returned as a numeric value measured in months.
#' - **cohort_end_date**
#' - **cohort_end_year** year of the cohort_end_date.
#' - **cohort_end_month** year and month of the cohort_end_date, summarised as
#' for cohort_start_month.
#'
#' Legacy: for backwards compatibility if `demographics = TRUE` the following
#' values will be included: c("age", "sex", "prior_observation",
#' "future_observation", "days_in_cohort", "days_to_next_record",
#' "cohort_start_date", "cohort_end_date"), if `demographics = FALSE` then
#' character() will be used.
#' @param ageGroup A list of age groups. Age groups appear
#' after `age`, or after `age_in_months` if `age` is not included, or at the end
#' of the demographics if neither is included.
#' @param tableIntersectFlag A list of arguments that uses
#' PatientProfiles::addTableIntersectFlag() to add variables to summarise.
#' @param tableIntersectCount A list of arguments that uses
#' PatientProfiles::addTableIntersectCount() to add variables to summarise.
#' @param tableIntersectDate A list of arguments that uses
#' PatientProfiles::addTableIntersectDate() to add variables to summarise.
#' @param tableIntersectDays A list of arguments that uses
#' PatientProfiles::addTableIntersectDays() to add variables to summarise.
#' @param cohortIntersectFlag A list of arguments that uses
#' PatientProfiles::addCohortIntersectFlag() to add variables to summarise.
#' @param cohortIntersectCount A list of arguments that uses
#' PatientProfiles::addCohortIntersectCount() to add variables to summarise.
#' @param cohortIntersectDate A list of arguments that uses
#' PatientProfiles::addCohortIntersectDate() to add variables to summarise.
#' @param cohortIntersectDays A list of arguments that uses
#' PatientProfiles::addCohortIntersectDays() to add variables to summarise.
#' @param conceptIntersectFlag A list of arguments that uses
#' PatientProfiles::addConceptIntersectFlag() to add variables to summarise.
#' @param conceptIntersectCount A list of arguments that uses
#' PatientProfiles::addConceptIntersectCount() to add variables to summarise.
#' @param conceptIntersectDate A list of arguments that uses
#' PatientProfiles::addConceptIntersectDate() to add variables to summarise.
#' @param conceptIntersectDays A list of arguments that uses
#' PatientProfiles::addConceptIntersectDays() to add variables to summarise.
#' @param otherVariables Other variables contained in cohort that you want to be
#' summarised.
#' @param estimates To modify the default estimates for a variable.
#' By default: 'min', 'q25', 'median', 'q75', 'max' for "date", for "numeric" and
#' "integer" variables ("numeric" and "integer" also use 'mean' and 'sd'
#' estimates). 'count' and 'percentage' for "categorical" and "binary".
#' You have to provide them as a list: `list(age = c("median", "density"))`. You
#' can also use 'date', 'numeric', 'integer', 'binary', 'categorical',
#' 'demographics', 'intersect', 'other', 'table_intersect_count', ... as valid labels,
#' see available estimates using `PatientProfiles::availableEstimates()`
#' @param weights Column in cohort that points to weights of each individual.
#'
#' @return A summary of the characteristics of the cohorts in the cohort table.
#'
#' @export
#'
#' @examples
#' \donttest{
#' library(dplyr, warn.conflicts = FALSE)
#' library(CohortCharacteristics)
#' library(PatientProfiles)
#'
#' cdm <- mockCohortCharacteristics()
#'
#' cdm$cohort1 |>
#'   addSex() |>
#'   addAge(
#'     ageGroup = list(c(0, 40), c(41, 150))
#'   ) |>
#'   summariseCharacteristics(
#'     strata = list("sex", "age_group"),
#'     cohortIntersectFlag = list(
#'       "Cohort 2 Flag" = list(
#'         targetCohortTable = "cohort2", window = c(-365, 0)
#'       )
#'     ),
#'     cohortIntersectCount = list(
#'       "Cohort 2 Count" = list(
#'         targetCohortTable = "cohort2", window = c(-365, 0)
#'       )
#'     )
#'   ) |>
#'   glimpse()
#'
#' }
summariseCharacteristics <- function(cohort,
                                     cohortId = NULL,
                                     strata = list(),
                                     counts = TRUE,
                                     demographics = c(
                                       "age", "sex", "prior_observation",
                                       "future_observation", "days_in_cohort",
                                       "days_to_next_record",
                                       "cohort_start_date", "cohort_end_date"
                                     ),
                                     ageGroup = NULL,
                                     tableIntersectFlag = list(),
                                     tableIntersectCount = list(),
                                     tableIntersectDate = list(),
                                     tableIntersectDays = list(),
                                     cohortIntersectFlag = list(),
                                     cohortIntersectCount = list(),
                                     cohortIntersectDate = list(),
                                     cohortIntersectDays = list(),
                                     conceptIntersectFlag = list(),
                                     conceptIntersectCount = list(),
                                     conceptIntersectDate = list(),
                                     conceptIntersectDays = list(),
                                     otherVariables = character(),
                                     estimates = list(),
                                     weights = NULL) {
  # check initial tables
  cdm <- omopgenerics::cdmReference(cohort)
  cohort <- omopgenerics::validateCohortArgument(cohort)
  cohortId <- omopgenerics::validateCohortIdArgument({{cohortId}}, cohort)

  # legacy support
  if (isTRUE(demographics)) {
    demographics <- c(
      "age", "sex", "prior_observation", "future_observation", "days_in_cohort",
      "days_to_next_record", "cohort_start_date", "cohort_end_date"
    )
  } else if (isFALSE(demographics)) {
    demographics <- character()
  }
  omopgenerics::assertChoice(demographics, demographicsOptions, unique = TRUE)

  cdm <- omopgenerics::validateCdmArgument(cdm)
  strata <- omopgenerics::validateStrataArgument(strata = strata, table = cohort)
  ageGroup <- omopgenerics::validateAgeGroupArgument(ageGroup)
  omopgenerics::assertLogical(counts)
  tableIntersectFlag <- assertIntersect(tableIntersectFlag)
  tableIntersectCount <- assertIntersect(tableIntersectCount)
  tableIntersectDate <- assertIntersect(tableIntersectDate)
  tableIntersectDays <- assertIntersect(tableIntersectDays)
  cohortIntersectFlag <- assertIntersect(cohortIntersectFlag)
  cohortIntersectCount <- assertIntersect(cohortIntersectCount)
  cohortIntersectDate <- assertIntersect(cohortIntersectDate)
  cohortIntersectDays <- assertIntersect(cohortIntersectDays)
  conceptIntersectFlag <- assertIntersect(conceptIntersectFlag)
  conceptIntersectCount <- assertIntersect(conceptIntersectCount)
  conceptIntersectDate <- assertIntersect(conceptIntersectDate)
  conceptIntersectDays <- assertIntersect(conceptIntersectDays)
  otherVariables <- checkOtherVariables(otherVariables, cohort)
  omopgenerics::assertList(estimates, named = TRUE, class = "character")
  if (!is.null(weights)) {
    weights <- omopgenerics::validateColumn(weights, x = cohort, type = "numeric")
  }

  srSet <- dplyr::tibble(
    result_id = 1L,
    package_name = "CohortCharacteristics",
    package_version = pkgVersion(),
    result_type = "summarise_characteristics",
    table_name = dplyr::coalesce(omopgenerics::tableName(cohort), "temp")
  )

  # return empty result if no analyses chosen
  if (length(strata) == 0 &&
    isFALSE(counts) &&
    length(demographics) == 0 &&
    is.null(ageGroup) &&
    length(tableIntersectFlag) == 0 &&
    length(tableIntersectCount) == 0 &&
    length(tableIntersectDate) == 0 &&
    length(tableIntersectDays) == 0 &&
    length(cohortIntersectFlag) == 0 &&
    length(cohortIntersectCount) == 0 &&
    length(cohortIntersectDate) == 0 &&
    length(cohortIntersectDays) == 0 &&
    length(conceptIntersectFlag) == 0 &&
    length(conceptIntersectCount) == 0 &&
    length(conceptIntersectDate) == 0 &&
    length(conceptIntersectDays) == 0 &&
    all(lengths(otherVariables) == 0)) {
    return(omopgenerics::emptySummarisedResult(settings = srSet))
  }

  # select necessary variables
  cohort <- cohort |>
    PatientProfiles::filterCohortId(cohortId = cohortId) |>
    dplyr::select(
      "cohort_definition_id", "subject_id", "cohort_start_date",
      "cohort_end_date", dplyr::all_of(unique(unlist(strata))),
      dplyr::all_of(otherVariables), dplyr::all_of(weights)
    )

  if (omopgenerics::isTableEmpty(cohort)) {
    cohortNames <- omopgenerics::settings(cohort)$cohort_name
    if (any(c("subject_id", "person_id") %in% colnames(cohort))) {
      variables <- c("Number subjects", "Number records")
    } else {
      variables <- "Number records"
    }
    result <- tidyr::expand_grid(
      "group_level" = cohortNames, "variable_name" = variables
    ) |>
      dplyr::mutate(
        "result_id" = as.integer(1),
        "cdm_name" = omopgenerics::cdmName(cdm),
        "group_name" = "cohort_name",
        "strata_name" = "overall",
        "strata_level" = "overall",
        "variable_level" = as.character(NA),
        "estimate_name" = "count",
        "estimate_type" = "integer",
        "estimate_value" = "0",
        "additional_name" = "overall",
        "additional_level" = "overall"
      ) |>
      omopgenerics::newSummarisedResult(settings = srSet)
    return(result)
  }

  dic <- dplyr::tibble(
    short_name = character(), new_variable_name = character(),
    new_variable_level = character(), table = character(), window = character(),
    value = character()
  )
  variables <- list()

  pref <- omopgenerics::tmpPrefix()

  # demographics
  if (length(demographics) > 0 || length(ageGroup) > 0) {
    cli::cli_inform(c(i = "adding demographics columns"))

    # prepare the parameters
    parameters <- demographicParameters(ageGroup, demographics)
    ageGroup <- parameters$ageGroup

    # update the internal dictionary of names
    dic <- dplyr::union_all(dic, parameters$dic)

    # update the variables labels
    variables <- updateVariables(variables, parameters$variables)

    # add demographic variables
    nm <- omopgenerics::uniqueTableName(prefix = pref)
    cohort <- addDemographicVariables(cohort, parameters, nm)
  }

  # intersects
  intersects <- c(
    "tableIntersectFlag", "tableIntersectCount", "tableIntersectDate",
    "tableIntersectDays", "cohortIntersectFlag", "cohortIntersectCount",
    "cohortIntersectDate", "cohortIntersectDays", "conceptIntersectFlag",
    "conceptIntersectCount", "conceptIntersectDate", "conceptIntersectDays"
  )
  for (intersect in intersects) {
    values <- eval(parse(text = intersect))
    funName <- paste0(
      "PatientProfiles::add", toupper(substr(intersect, 1, 1)),
      substr(intersect, 2, nchar(intersect))
    )
    value <- getValue(intersect)
    type <- getType(intersect)

    for (k in seq_along(values)) {
      cli::cli_inform(c("i" = "adding {intersect} {k}/{length(values)}"))

      val <- values[[k]]

      if (type == "cohort") {
        # cohort variables
        cohortInterest <- val$targetCohortTable
        if ("targetCohortId" %in% names(val)) {
          val$targetCohortId <- omopgenerics::validateCohortIdArgument(
            val$targetCohortId, cohort = cdm[[cohortInterest]],
          )
        }
        set <- settings(cdm[[cohortInterest]])
        shortNames <- uniqueVariableName(nrow(set))
        attr(cdm[[cohortInterest]], "cohort_set") <- set |>
          dplyr::select("cohort_definition_id") |>
          dplyr::mutate("cohort_name" = shortNames)
        val$nameStyle <- "{cohort_name}"
        attr(cohort, "cdm_reference") <- cdm
        # update dic
        addDic <- dplyr::tibble(
          "new_variable_level" = set$cohort_name,
          "table" = cohortInterest
        )
      } else if (type == "concept") {
        # concept variables
        shortNames <- uniqueVariableName(length(val$conceptSet))
        val$nameStyle <- "{concept_name}"
        # update dic
        addDic <- dplyr::tibble(
          "new_variable_level" = names(val$conceptSet),
          "table" = NA
        )
        names(val$conceptSet) <- shortNames
      } else if (type == "table") {
        # table variables
        shortNames <- uniqueVariableName()
        val$nameStyle <- shortNames
        # update dic
        addDic <- dplyr::tibble(
          "new_variable_level" = NA,
          "table" = val$tableName
        )
      }
      dic <- dic |>
        dplyr::union_all(
          addDic |>
            dplyr::mutate(
              "short_name" = shortNames,
              "new_variable_name" = names(values)[k],
              "window" = names(val$window),
              "value" = value
            )
        )

      vars <- list()
      vars$intersect <- shortNames
      vars[[omopgenerics::toSnakeCase(intersect)]] <- shortNames
      nm <- switch (value,
        "date" = "date",
        "days" = "numeric",
        "count" = "numeric",
        "flag" = "binary"
      )
      vars[[nm]] <- shortNames
      variables <- updateVariables(variables, vars)

      val$x <- cohort
      val$name <- omopgenerics::uniqueTableName(prefix = pref)

      cohort <- do.call(eval(parse(text = funName)), val)

      if (type == "cohort") {
        attr(cdm[[cohortInterest]], "cohort_set") <- set
      }
    }
  }

  # other variables
  typesOtherVariables <- cohort |>
    dplyr::select(dplyr::all_of(otherVariables)) |>
    PatientProfiles::variableTypes()
  vars <- list()
  vars$date <- typesOtherVariables$variable_name[typesOtherVariables$variable_type == "date"]
  vars$numeric <- typesOtherVariables$variable_name[typesOtherVariables$variable_type == "numeric"]
  vars$integer <- typesOtherVariables$variable_name[typesOtherVariables$variable_type == "integer"]
  vars$categorical <- typesOtherVariables$variable_name[typesOtherVariables$variable_type == "categorical"]
  vars$binary <- typesOtherVariables$variable_name[typesOtherVariables$variable_type == "binary"]
  vars$other <- typesOtherVariables$variable_name
  variables <- updateVariables(variables, vars)

  # assign each variable each estimate
  varest <- variablesEstimates(variables, estimates, dic)

  cli::cli_alert_info("summarising data")
  #summarise results
  results <- purrr::map(cohortId, \(x) {

    # summariseResult uses the column order to order variables.
    cohortX <- cohort |>
      dplyr::filter(.data$cohort_definition_id == .env$x) |>
      dplyr::select(dplyr::all_of(variables$demographics), dplyr::everything()) |>
      dplyr::collect()

    cohortName <- omopgenerics::settings(cohort) |>
      dplyr::filter(.data$cohort_definition_id == .env$x) |>
      dplyr::pull("cohort_name")

    cli::cli_alert_info("summarising cohort {.pkg {cohortName}}")
    suppressMessages(
      cohortX |>
        PatientProfiles::summariseResult(
          group = list(),
          strata = strata,
          variables = varest$variables,
          estimates = varest$estimates,
          counts = counts,
          weights = weights
        ) |>
        dplyr::mutate(group_level = .env$cohortName, group_name = "cohort_name")
    )

  }) |>
    omopgenerics::bind() |>
    dplyr::mutate(cdm_name = omopgenerics::cdmName(cdm))

  # format calendar-month estimates after calculating them numerically
  monthVariables <- dic$short_name[dic$new_variable_name %in% c(
    "cohort_start_month", "cohort_end_month"
  )]
  isMonth <- results$variable_name %in% monthVariables & (
    results$estimate_name %in% c("min", "max", "mean", "median") |
      grepl("^q[0-9]+$", results$estimate_name)
  )
  results$estimate_value[isMonth] <- formatCohortMonth(results$estimate_value[isMonth])
  results$estimate_type[isMonth] <- "character"

  # order result
  combinations <- getCombinations(
    dplyr::tibble(group_level = settings(cohort)$cohort_name),
    getStratas(cohort, strata),
    results |>
      dplyr::select("variable_name", "variable_level") |>
      dplyr::distinct() |>
      dplyr::arrange(
        match(.data$variable_name, unique(.data$variable_name)),
        .data$variable_level
      ) |>
      arrangeAgeGroup(ageGroup),
    results |>
      dplyr::select("estimate_name") |>
      dplyr::distinct()
  ) |>
    dplyr::mutate(order_id = dplyr::row_number())

  # all age groups
  if (length(ageGroup) > 0) {
    cols <- colnames(results)
    cols <- cols[cols != "estimate_value"]
    ageGroupsCounts <- results |>
      dplyr::select(!c(
        "variable_name", "variable_level", "estimate_name", "estimate_type",
        "estimate_value"
      )) |>
      dplyr::distinct() |>
      dplyr::cross_join(
        ageGroup |>
          purrr::map(\(x) dplyr::tibble(variable_level = names(x))) |>
          dplyr::bind_rows(.id = "variable_name") |>
          dplyr::cross_join(dplyr::tibble(
            estimate_name = c("count", "percentage"),
            estimate_type = c("integer", "percentage"),
            estimate_value = "0"
          ))
      ) |>
      dplyr::anti_join(
        results |>
          dplyr::select(!"estimate_value"),
        by = cols
      )
    results <- results |>
      dplyr::union_all(ageGroupsCounts)
  }

  results <- results |>
    dplyr::left_join(
      combinations,
      by = c(
        "group_level", "strata_name", "strata_level", "variable_name",
        "variable_level", "estimate_name"
      )
    ) |>
    dplyr::arrange(.data$order_id) |>
    dplyr::select(-"order_id")


  #concat for density estimate
  results <- results |>
    dplyr::mutate(estimate_name = dplyr::if_else(
      .data$estimate_name %in% c("density_y", "density_x"),
      paste0(.data$estimate_name, "_", stringr::str_extract(.data$variable_level, "\\d+$")),  # extract trailing digits
      .data$estimate_name
    ))

  # rename variables
  results <- results |>
    dplyr::left_join(
      dic |>
        dplyr::rename("variable_name" = "short_name"),
      by = "variable_name"
    ) |>
    dplyr::mutate(
      "variable_name" = dplyr::if_else(
        is.na(.data$new_variable_name),
        .data$variable_name,
        .data$new_variable_name
      ),
      "variable_level" = dplyr::if_else(
        is.na(.data$new_variable_level),
        .data$variable_level,
        .data$new_variable_level
      )
    ) |>
    dplyr::select(-c(
      "new_variable_name", "new_variable_level", "additional_name",
      "additional_level"
    )) |>
    dplyr::mutate(dplyr::across(
      c("variable_name", "variable_level"),
      ~ stringr::str_to_sentence(gsub("_", " ", .x))
    )) |>
    omopgenerics::uniteAdditional() |>
    dplyr::select(!c("table", "window", "value")) |>
    dplyr::mutate("result_id" = 1L) |>
    omopgenerics::newSummarisedResult(settings = srSet)

  # drop intermediate tables
  omopgenerics::dropSourceTable(cdm = cdm, name = dplyr::starts_with(pref))

  cli::cli_alert_success("summariseCharacteristics finished!")

  return(results)
}

formatCohortMonth <- function(x) {
  month <- round(as.numeric(x)) - 1L
  value <- sprintf("%04d-%02d", as.integer(month %/% 12), as.integer(month %% 12 + 1L))
  value[is.na(month)] <- NA_character_
  return(value)
}

updateVariables <- function(variables,
                            args) {
  for (nm in names(args)) {
    variables[[nm]] <- unique(c(variables[[nm]], args[[nm]]))
  }
  return(variables)
}
binaryVariable <- function(x) {
  u <- unique(x)
  if (length(u) <= 3) {
    u <- as.character(u)
    return(all(u %in% c("0", "1", NA_character_)))
  }
  return(FALSE)
}
uniqueVariableName <- function(n = 1) {
  if (n != 0) {
    i <- getOption("unique_variable_name", 0) + 1:n
    options(unique_variable_name = i[length(i)])
    x <- sprintf("variable_%05i", i)
  } else {
    x <- NULL
  }
  return(x)
}
getValue <- function(name) {
  strsplit(name, "Intersect") |>
    unlist() |>
    dplyr::nth(2) |>
    tolower()
}
getType <- function(name) {
  strsplit(name, "Intersect") |>
    unlist() |>
    dplyr::first()
}
getSummaryName <- function(intersect) {
  paste0(
    c(
      "summarised",
      intersect |> snakecase::to_snake_case() |> strsplit("_") |> unlist()
    ),
    collapse = "_"
  )
}
arrangeAgeGroup <- function(x, ageGroup) {
  if (length(ageGroup) == 0) return(x)
  tib <- ageGroup |>
    purrr::imap(\(x, nm) {
      dplyr::tibble(variable_name = nm, variable_level = names(x))
    }) |>
    dplyr::bind_rows() |>
    dplyr::mutate(id = dplyr::row_number())
  variableId <- x |>
    dplyr::select("variable_name") |>
    dplyr::distinct() |>
    dplyr::mutate(variable_id = dplyr::row_number())
  x |>
    dplyr::inner_join(variableId, by = "variable_name") |>
    dplyr::full_join(tib, by = c("variable_name", "variable_level")) |>
    dplyr::mutate(id = dplyr::coalesce(.data$id, 0L)) |>
    # sort by variable, age group or alphabetical order of variable_level
    dplyr::arrange(.data$variable_id, .data$id, .data$variable_level) |>
    dplyr::select("variable_name", "variable_level")
}
variablesEstimates <- function(variables, estimates, dic) {
  # warn ignored
  ignored <- names(estimates) |>
    purrr::keep(\(x) !x %in% c(names(variables), unlist(variables), dic$new_variable_name))
  if (length(ignored) > 0) {
    "{.var {ignored}} names in estimates ignored as not present in data." |>
      cli::cli_warn()
  }

  if (length(variables) == 0) {
    return(list(variables = list(), estimates = list()))
  }

  # get new variables
  newVariables <- variables |>
    unlist(use.names = FALSE) |>
    unique() |>
    rlang::set_names() |>
    as.list() |>
    purrr::map(\(x) {
      nms <- variables |>
        purrr::keep(\(xx) x %in% xx) |>
        purrr::compact() |>
        names()
      unique(c(x, nms, dic$new_variable_name[dic$short_name == x]))
    })

  # get new estimates
  newEstimates <- newVariables |>
    purrr::map(\(x) unique(unlist(purrr::map(x, \(xx) estimates[[xx]]))))

  # add default estimates if empty
  defaults <- list(
    date = c("min", "q25", "median", "q75", "max"),
    numeric = c("min", "q25", "median", "q75", "max", "mean", "sd"),
    integer = c("min", "q25", "median", "q75", "max", "mean", "sd"),
    categorical = c("count", "percentage"),
    binary = c("count", "percentage")
  )
  newEstimates <- newEstimates |>
    purrr::imap(\(x, nm) {

        type <- names(defaults)[names(defaults) %in% newVariables[[nm]]]
        base <- unique(unlist(defaults[type]))

        # if user provided something (e.g., "density"), add it; otherwise keep defaults
        if (!is.null(x)) {
          base <- unique(c(base, x))
        }

        base
    }) |>
    purrr::compact()

  newVariables <- names(newEstimates) |>
    rlang::set_names() |>
    as.list()

  nms <- names(newVariables)

  # return both lists
  list(variables = newVariables[nms], estimates = newEstimates[nms])
}
demographicParameters <- function(ageGroup, demographics) {
  dic <- list(dplyr::tibble(short = character(), new = character()))
  variables <- list()
  parameters <- list(ageUnit = "years")

  if (!is.null(ageGroup)) {
    # update names
    ageGroupNames <- uniqueVariableName(length(ageGroup))
    dic$ageGroup <- dplyr::tibble(short = ageGroupNames, new = names(ageGroup))
    names(ageGroup) <- ageGroupNames
    variables <- updateVariables(variables, list(categorical = ageGroupNames))
    parameters$ageGroup <- ageGroup
  }

  if ("age" %in% demographics) {
    parameters$age <- TRUE
    nm <- uniqueVariableName()
    parameters$ageName <- nm
    parameters$ageUnit <- "years"
    dic$age <- dplyr::tibble(short = nm, new = "age")
    variables <- updateVariables(variables, list(numeric = nm))
    if ("age_in_months" %in% demographics) {
      nm2 <- uniqueVariableName()
      parameters$age2 <- TRUE
      parameters$age2Name <- nm2
      parameters$age2Unit <- "months"
      dic$age2 <- dplyr::tibble(short = nm2, new = "age_in_months")
      variables <- updateVariables(variables, list(numeric = nm2))
    } else {
      parameters$age2 <- FALSE
    }
  } else if ("age_in_months" %in% demographics) {
    nm <- uniqueVariableName()
    parameters$age <- TRUE
    parameters$ageName <- nm
    parameters$ageUnit <- "months"
    dic$age <- dplyr::tibble(short = nm, new = "age_in_months")
    variables <- updateVariables(variables, list(numeric = nm))
    parameters$age2 <- FALSE
  } else {
    parameters$age <- FALSE
    parameters$age2 <- FALSE
  }

  if ("sex" %in% demographics) {
    parameters$sex <- TRUE
    nm <- uniqueVariableName()
    parameters$sexName <- nm
    dic$sex <- dplyr::tibble(short = nm, new = "sex")
    variables <- updateVariables(variables, list(categorical = nm))
  } else {
    parameters$sex <- FALSE
  }

  if ("prior_observation" %in% demographics) {
    parameters$priorObservation <- TRUE
    nm <- uniqueVariableName()
    parameters$priorObservationName <- nm
    dic$priorObservation <- dplyr::tibble(short = nm, new = "prior_observation")
    variables <- updateVariables(variables, list(numeric = nm))
  } else {
    parameters$priorObservation <- FALSE
  }

  if ("future_observation" %in% demographics) {
    parameters$futureObservation <- TRUE
    nm <- uniqueVariableName()
    parameters$futureObservationName <- nm
    dic$futureObservation <- dplyr::tibble(short = nm, new = "future_observation")
    variables <- updateVariables(variables, list(numeric = nm))
  } else {
    parameters$futureObservation <- FALSE
  }

  if ("days_in_cohort" %in% demographics) {
    parameters$daysInCohort <- TRUE
    nm <- uniqueVariableName()
    parameters$daysInCohortName <- nm
    dic$daysInCohort <- dplyr::tibble(short = nm, new = "days_in_cohort")
    variables <- updateVariables(variables, list(numeric = nm))
  } else {
    parameters$daysInCohort <- FALSE
  }

  if ("days_to_next_record" %in% demographics) {
    parameters$daysToNextRecord <- TRUE
    nm <- uniqueVariableName()
    parameters$daysToNextRecordName <- nm
    dic$daysToNextRecord <- dplyr::tibble(short = nm, new = "days_to_next_record")
    variables <- updateVariables(variables, list(numeric = nm))
  } else {
    parameters$daysToNextRecord <- FALSE
  }

  if ("cohort_start_date" %in% demographics) {
    variables <- updateVariables(variables, list(date = "cohort_start_date"))
  }

  if ("cohort_end_date" %in% demographics) {
    variables <- updateVariables(variables, list(date = "cohort_end_date"))
  }

  if ("cohort_start_year" %in% demographics) {
    parameters$cohortStartYear <- TRUE
    nm <- uniqueVariableName()
    parameters$cohortStartYearName <- nm
    dic$cohortStartYear <- dplyr::tibble(short = nm, new = "cohort_start_year")
    variables <- updateVariables(variables, list(numeric = nm))
  } else {
    parameters$cohortStartYear <- FALSE
  }

  if ("cohort_end_year" %in% demographics) {
    parameters$cohortEndYear <- TRUE
    nm <- uniqueVariableName()
    parameters$cohortEndYearName <- nm
    dic$cohortEndYear <- dplyr::tibble(short = nm, new = "cohort_end_year")
    variables <- updateVariables(variables, list(numeric = nm))
  } else {
    parameters$cohortEndYear <- FALSE
  }

  if ("cohort_start_month" %in% demographics) {
    parameters$cohortStartMonth <- TRUE
    nm <- uniqueVariableName()
    parameters$cohortStartMonthName <- nm
    dic$cohortStartMonth <- dplyr::tibble(short = nm, new = "cohort_start_month")
    variables <- updateVariables(variables, list(numeric = nm))
  } else {
    parameters$cohortStartMonth <- FALSE
  }

  if ("cohort_end_month" %in% demographics) {
    parameters$cohortEndMonth <- TRUE
    nm <- uniqueVariableName()
    parameters$cohortEndMonthName <- nm
    dic$cohortEndMonth <- dplyr::tibble(short = nm, new = "cohort_end_month")
    variables <- updateVariables(variables, list(numeric = nm))
  } else {
    parameters$cohortEndMonth <- FALSE
  }

  parameters$dic <- dic |>
    dplyr::bind_rows() |>
    dplyr::rename("short_name" = "short", "new_variable_name" = "new") |>
    dplyr::mutate(
      new_variable_level = NA_character_,
      table = NA_character_,
      window = NA_character_,
      value = NA_character_
    )

  # Keep demographics in the requested order, including columns not in dic.
  demographicNames <- parameters$dic$short_name[
    match(demographics, parameters$dic$new_variable_name)
  ]
  demographicNames <- dplyr::coalesce(demographicNames, demographics)
  if (length(ageGroup) > 0) {
    after <- if ("age" %in% demographics) {
      match("age", demographics)
    } else if ("age_in_months" %in% demographics) {
      match("age_in_months", demographics)
    } else {
      length(demographics)
    }
    demographicNames <- append(demographicNames, names(ageGroup), after = after)
  }
  variables$demographics <- demographicNames
  parameters$variables <- variables
  parameters$addDemographics <- any(c(
    "age", "age_in_months", "sex", "prior_observation", "future_observation"
  ) %in% demographics) || length(ageGroup) > 0

  return(parameters)
}
addDemographicVariables <- function(cohort, parameters, name) {
  # add demographics with patient profiles
  if (parameters$addDemographics) {
    cohort <- cohort |>
      PatientProfiles::addDemographics(
        ageGroup = parameters$ageGroup,
        missingAgeGroupValue = "Unknown",
        sex = parameters$sex,
        sexName = parameters$sexName,
        missingSexValue = "Unknown",
        age = parameters$age,
        ageName = parameters$ageName,
        ageUnit = parameters$ageUnit,
        priorObservation = parameters$priorObservation,
        priorObservationName = parameters$priorObservationName,
        futureObservation = parameters$futureObservation,
        futureObservationName = parameters$futureObservationName,
        name = name,
        type = "integer"
      )
  }

  # add age a second time only when both years and months are requested
  if (parameters$age2) {
    cohort <- cohort |>
      PatientProfiles::addAge(
        ageName = parameters$age2Name,
        ageUnit = parameters$age2Unit,
        name = name,
        type = "integer"
      )
  }

  # add other variables
  expressions <- list()
  temporaryColumns <- character()

  if (parameters$daysInCohort) {
    expressions[[parameters$daysInCohortName]] <- rlang::expr(
      as.integer(clock::date_count_between(
        start = .data$cohort_start_date,
        end = .data$cohort_end_date,
        precision = "day"
      )) + 1L
    )
  }

  if (parameters$daysToNextRecord) {
    id <- omopgenerics::uniqueId()
    cohort <- cohort |>
      dplyr::group_by(.data$cohort_definition_id, .data$subject_id) |>
      dplyr::mutate(!!id := dplyr::lead(
        .data$cohort_start_date, order_by = .data$cohort_start_date
      )) |>
      dplyr::ungroup()
    expressions[[parameters$daysToNextRecordName]] <- rlang::expr(
      as.integer(clock::date_count_between(
        start = .data$cohort_end_date,
        end = .data[[!!id]],
        precision = "day"
      ))
    )
    temporaryColumns <- c(temporaryColumns, id)
  }

  if (parameters$cohortStartYear) {
    expressions[[parameters$cohortStartYearName]] <- rlang::expr(
      as.integer(clock::get_year(.data$cohort_start_date))
    )
  }

  if (parameters$cohortStartMonth) {
    expressions[[parameters$cohortStartMonthName]] <- rlang::expr(
      as.integer(12 * clock::get_year(.data$cohort_start_date)) +
        as.integer(clock::get_month(.data$cohort_start_date))
    )
  }

  if (parameters$cohortEndYear) {
    expressions[[parameters$cohortEndYearName]] <- rlang::expr(
      as.integer(clock::get_year(.data$cohort_end_date))
    )
  }

  if (parameters$cohortEndMonth) {
    expressions[[parameters$cohortEndMonthName]] <- rlang::expr(
      as.integer(12 * clock::get_year(.data$cohort_end_date)) +
        as.integer(clock::get_month(.data$cohort_end_date))
    )
  }

  if (length(expressions) > 0) {
    cohort <- cohort |>
      dplyr::mutate(!!!expressions) |>
      dplyr::select(!dplyr::any_of(temporaryColumns)) |>
      dplyr::compute(name = name)
  }

  return(cohort)
}
