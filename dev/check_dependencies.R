# Package versions documented in the WhaleMap README
library(here)


whalemap_packages <- data.frame(
  Package = c(
    "rgeos", "RColorBrewer", "forcats",
    "stringr", "dplyr", "purrr",
    "readr", "tidyr", "tibble",
    "tidyverse", "sf", "shinybusy",
    "leaflet.extras", "plotly", "ggplot2",
    "shinydashboard", "oce", "gsw",
    "testthat", "lubridate", "maptools",
    "htmlwidgets", "htmltools", "rgdal",
    "sp", "leaflet", "shiny"
  ),
  WhaleMap_version = c(
    "0.3-26", "1.1-2", "0.4.0",
    "1.3.1", "0.8.0.1", "0.3.0",
    "1.1.1", "0.8.2", "2.0.1",
    "1.2.1", "0.7-3", "0.1.2",
    "1.0.0", "4.8.0", "3.1.0",
    "0.7.0", "0.9-23", "1.0-5",
    "2.0.0", "1.7.4", "0.9-2",
    "1.3", "0.3.6", "1.2-18",
    "1.3-1", "2.0.1", "1.2.0"
  ),
  stringsAsFactors = FALSE
)

# ============================================================
# 1. Helper functions
# ============================================================

get_version <- function(pkg) {
  tryCatch(
    as.character(packageVersion(pkg)),
    error = function(e) NA_character_
  )
}

check_load <- function(pkg) {
  tryCatch(
    {
      loadNamespace(pkg)
      "OK"
    },
    error = function(e) conditionMessage(e)
  )
}

compare_versions <- function(required, installed) {
  if (is.na(installed)) {
    return("Missing")
  }
  
  if (is.na(required)) {
    return("Not documented in README")
  }
  
  comparison <- compareVersion(installed, required)
  
  if (comparison == 0) {
    return("Same version")
  } else if (comparison > 0) {
    return("Newer version installed")
  } else {
    return("Older version installed")
  }
}

legacy_packages <- c("rgdal", "rgeos", "maptools")


# ============================================================
# 2. Assess historical README dependencies
# ============================================================

whalemap_packages$Installed_version <- vapply(
  whalemap_packages$Package,
  get_version,
  character(1)
)

whalemap_packages$Status <- mapply(
  compare_versions,
  whalemap_packages$WhaleMap_version,
  whalemap_packages$Installed_version
)

whalemap_packages$Load_status <- vapply(
  whalemap_packages$Package,
  check_load,
  character(1)
)

whalemap_packages$Retired <-
  whalemap_packages$Package %in% legacy_packages

View(whalemap_packages)

table(whalemap_packages$Status)

historical_missing <- subset(
  whalemap_packages,
  Status == "Missing"
)


# ============================================================
# 3. Scan current WhaleMap source code
# ============================================================

if (!requireNamespace("renv", quietly = TRUE)) {
  install.packages("renv")
}

dependencies <- renv::dependencies(
  path = here(),
  progress = TRUE
)

# Exclude this diagnostic script
dependencies <- subset(
  dependencies,
  basename(Source) != "check_dependencies.R"
)

# Convert absolute paths to repository-relative paths
repo_root <- normalizePath(
  here(),
  winslash = "/"
)

dependencies$Source <- gsub(
  "\\\\", "/", dependencies$Source
)

dependencies$Source <- sub(
  paste0(repo_root, "/"),
  "",
  dependencies$Source,
  fixed = TRUE
)

View(dependencies)

current_packages <- sort(unique(dependencies$Package))
readme_packages <- whalemap_packages$Package


# ============================================================
# 4. Compare historical and current dependencies
# ============================================================

# Newly detected dependencies
new_packages <- setdiff(
  current_packages,
  readme_packages
)

# Historical packages no longer directly detected
historical_only <- setdiff(
  readme_packages,
  current_packages
)

# Packages in both lists
shared_packages <- intersect(
  current_packages,
  readme_packages
)

new_packages
historical_only
shared_packages


# ============================================================
# 5. Assess current dependencies
# ============================================================

current_dependencies <- data.frame(
  Package = current_packages,
  stringsAsFactors = FALSE
)

current_dependencies$README_version <-
  whalemap_packages$WhaleMap_version[
    match(
      current_dependencies$Package,
      whalemap_packages$Package
    )
  ]

current_dependencies$Installed_version <- vapply(
  current_dependencies$Package,
  get_version,
  character(1)
)

current_dependencies$Status <- ifelse(
  is.na(current_dependencies$Installed_version),
  "Missing",
  "Installed"
)

current_dependencies$Version_comparison <- mapply(
  compare_versions,
  current_dependencies$README_version,
  current_dependencies$Installed_version
)

current_dependencies$Load_status <- vapply(
  current_dependencies$Package,
  check_load,
  character(1)
)

current_dependencies$Retired <-
  current_dependencies$Package %in% legacy_packages

# Identify files referencing each package
current_dependencies$Source_files <- vapply(
  current_dependencies$Package,
  function(pkg) {
    paste(
      unique(dependencies$Source[
        dependencies$Package == pkg
      ]),
      collapse = "; "
    )
  },
  character(1)
)

View(current_dependencies)

table(current_dependencies$Status)


# ============================================================
# 6. Check CRAN availability
# ============================================================

cran_packages <- available.packages(
  repos = "https://cloud.r-project.org",
  type = "source"
)

current_dependencies$Available_on_CRAN <-
  current_dependencies$Package %in%
  rownames(cran_packages)

# Check Windows binary availability
if (.Platform$OS.type == "windows") {
  
  windows_packages <- available.packages(
    repos = "https://cloud.r-project.org",
    type = "win.binary"
  )
  
  current_dependencies$Windows_binary_available <-
    current_dependencies$Package %in%
    rownames(windows_packages)
}


# ============================================================
# 7. Identify problematic dependencies
# ============================================================

# Missing packages detected in current code
missing_packages <- subset(
  current_dependencies,
  Status == "Missing"
)

# Installed packages that fail to load
load_failures <- subset(
  current_dependencies,
  Status == "Installed" & Load_status != "OK"
)

# Retired packages detected in current code
legacy_dependencies <- subset(
  dependencies,
  Package %in% legacy_packages
)

View(missing_packages)
View(load_failures)
View(legacy_dependencies)

print(missing_packages, row.names = FALSE)

print(legacy_dependencies, row.names = FALSE)


# ============================================================
# 8. Save diagnostic reports
# ============================================================

dir.create(
  here("dev"),
  showWarnings = FALSE,
  recursive = TRUE
)

write.csv(
  whalemap_packages,
  here("dev", "WhaleMap_package_comparison.csv"),
  row.names = FALSE
)

write.csv(
  current_dependencies,
  here("dev", "WhaleMap_current_dependencies.csv"),
  row.names = FALSE
)

write.csv(
  dependencies,
  here("dev", "WhaleMap_dependency_locations.csv"),
  row.names = FALSE
)

write.csv(
  missing_packages,
  here("dev", "WhaleMap_missing_packages.csv"),
  row.names = FALSE
)

write.csv(
  legacy_dependencies,
  here("dev", "WhaleMap_legacy_dependencies.csv"),
  row.names = FALSE
)

capture.output(
  sessionInfo(),
  file = here("dev", "WhaleMap_sessionInfo.txt")
)


# ============================================================
# 9. Summarize findings
# ============================================================

cat("\nWhaleMap dependency assessment\n")
cat("--------------------------------\n")
cat("R version:", R.version.string, "\n")
cat("Historical packages:", nrow(whalemap_packages), "\n")
cat("Current packages:", nrow(current_dependencies), "\n")
cat("Historical missing:", nrow(historical_missing), "\n")
cat("Current missing:", nrow(missing_packages), "\n")
cat("Installed but failed to load:", nrow(load_failures), "\n")
cat("Retired packages detected:",
    sum(current_dependencies$Retired), "\n")


