# West Coast WhaleMap --- Technical Issue Log

**Project:** Cetacean Monitoring in California Dungeness Crab Fishing Zone 3 (D Crab Collab)\
**Last updated:** 2026-12-04\
**Phase:** Local feasibility and compatibility assessment\
**Development environment:** Windows, R 4.6.1 (ucrt), RStudio, GitHub Desktop\
**Repository:** https://github.com/hansenjohnson/WhaleMap\
**Branch:** Local experimental branch (name and commit SHA to be verified)

## 1. Objective and baseline

Establish a reproducible local installation of the original WhaleMap application before implementing West Coast adaptations. Preserve the upstream codebase and avoid changing the primary R package library. Coordinate substantive changes with the East Coast developers.

The README documents R 3.4.4 on Ubuntu 16.04.6 LTS. The local assessment found 17 of 27 historical packages missing and 10 newer installed versions, all of which loaded successfully. The subsequent source-code dependency assessment identified 16 missing packages, 15 of which were reported available as Windows binaries. No installed packages in that assessment failed to load. The only detected retired dependency was `rgdal`, referenced in `R/map_tss.R`. These results are diagnostic, not evidence of successful application execution.

## 2. Issue register

Priority: High = potential blocker or scientific correctness risk; Medium = important for reproducibility or maintenance; Low = documentation or housekeeping. Status describes investigation progress, not confirmed runtime failure.

  ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
  ID             Issue                                                            Priority       Status                             Next action
  -------------- ---------------------------------------------------------------- -------------- ---------------------------------- --------------------------------------------------------------------------------------------------------------
  WM-001         Historical README environment differs from local R environment   Medium         Confirmed                          Ask developers for supported R version, branch and dependency specification.

  WM-002         Missing packages in current source scan                          High           Confirmed; installation pending    Install non-retired dependencies in isolated project library after reviewing startup requirements.

  WM-003         Retired `rgdal` dependency                                       High           Confirmed; investigation pending   Inspect `R/map_tss.R` and its callers; determine whether migration to `sf` is necessary.

  WM-004         Compatibility with modern R and package APIs                     High           Untested                           Test startup, processing, mapping and interactive controls; record errors and warnings.

  WM-005         Windows versus Linux portability                                 Medium         Untested                           Review `Makefile`, paths, shell commands and system dependencies.

  WM-006         External data and configuration requirements                     High           Not assessed                       Review `global.R`, ingestion scripts and sample data availability.

  WM-007         Reproducible project-specific R environment                      High           Planned                            Check for existing environment specifications; initialize `renv` if appropriate and record working versions.

  WM-008         Local Shiny application launch                                   High           Pending                            Launch original app with approved example data after resolving startup dependencies.

  WM-009         Spatial and temporal correctness                                 High           Untested                           Validate coordinate systems, geometries, boundaries, timestamps and filters against known examples.

  WM-010         Upstream collaboration and development strategy                  Medium         Awaiting developer input           Confirm recommended branch, architecture, data interfaces and contribution/fork strategy.
  ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------

## 3. Detailed issue notes

### WM-001 --- Historical environment

-   **Evidence:** README lists R 3.4.4 (2018) and older package versions; local R is 4.6.1 (2026-06-24 ucrt).
-   **Risk:** Historical versions may not reflect the current application requirements.
-   **Resolution criterion:** Supported baseline documented, with historical README distinguished from actual runtime requirements.

### WM-002 --- Missing packages

-   **Evidence:** Local scan reported the following 15 missing packages available as both CRAN source and Windows binaries: `htmlwidgets`, `leaflegend`, `leaflet`, `leaflet.extras`, `oce`, `ocedata`, `plotly`, `raster`, `readxl`, `reshape2`, `rnaturalearth`, `shiny`, `shinydashboard`, `sp`, `tidyverse`. The sixteenth, `rgdal`, is addressed separately.
-   **Risk:** Package availability does not establish API compatibility or successful installation of transitive dependencies.
-   **Resolution criterion:** Required non-retired packages installed and load successfully in the project environment; runtime versus development-only dependencies distinguished where practical.

### WM-003 --- Retired spatial dependency

-   **Evidence:** `renv::dependencies()` identified `rgdal` in `R/map_tss.R` only. It was not available as CRAN source or Windows binary in the local check. `rgeos` and `maptools` were not directly detected in the current scan.
-   **Hypothesis:** `map_tss.R` may handle Traffic Separation Schemes; purpose and actual function usage have not been verified.
-   **Next steps:** Inspect file and callers; identify package loading and function calls; evaluate removal of an unused import or migration to `sf` as appropriate; test equivalent spatial output.
-   **Resolution criterion:** No unresolved runtime dependency on `rgdal`, with affected mapping behavior validated.

### WM-004--WM-010 --- Remaining validation

-   **WM-004:** Capture startup and feature-level errors; distinguish warnings from failures and verify behavior rather than relying on successful package loading.
-   **WM-005:** Inspect automation and filesystem assumptions before executing scripts; document any required Linux tooling.
-   **WM-006:** Identify data files, configuration, endpoints, permissions and update processes. Do not commit credentials or restricted data.
-   **WM-007:** Preserve existing research libraries; record R version, OS, commit SHA and package lockfile once a working baseline exists. `renv` does not reproduce OS dependencies or install R itself.
-   **WM-008:** Verify app startup, map rendering, controls and sample observations without unintended production updates.
-   **WM-009:** Check spatial and temporal results before using outputs for fisheries management applications; repeat checks when California-specific layers are introduced.
-   **WM-010:** Keep experimental changes local pending discussion with developers; document decisions about shared code versus regional configuration or a fork.

## 4. Diagnostic records

Expected outputs from `check_dependencies.R` (file existence not independently verified):

-   `dev/WhaleMap_package_comparison.csv`
-   `dev/WhaleMap_current_dependencies.csv`
-   `dev/WhaleMap_dependency_locations.csv`
-   `dev/WhaleMap_missing_packages.csv`
-   `dev/WhaleMap_legacy_dependencies.csv`
-   `dev/WhaleMap_sessionInfo.txt`

Review diagnostic files for absolute local paths or sensitive information before publishing them. Static dependency scans can include development and publication scripts and miss dynamically loaded dependencies.

## 5. Immediate next steps

-   [x] Clone repository and open in RStudio; establish local exploration workflow.
-   [x] Compare historical package versions with local installation.
-   [x] Scan source dependencies and identify retired package references.
-   [x] Check missing package availability and installed package loading.
-   [ ] Review `R/map_tss.R` and its callers (WM-003).
-   [ ] Review `global.R` and `Makefile` (WM-005, WM-006).
-   [ ] Establish isolated package environment and install required packages (WM-002, WM-007).
-   [ ] Test original application with example data (WM-004, WM-008, WM-009).
-   [ ] Discuss baseline and development strategy with East Coast developers (WM-010).

## 6. Change history

  ---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
  Date                                Change
  ----------------------------------- ---------------------------------------------------------------------------------------------------------------------------------------------------------------------------
  2026-12-04                          Initial issue log created from local package comparison, dependency scan, CRAN availability and loading results. No source-code migration or application launch verified.

  ---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------

## 7. Template for new issues

Copy this entry when documenting a new issue; assign the next unused WM identifier and add a row to the register.

### WM-XXX --- Short issue title

-   **Date identified:**
-   **Priority / status:**
-   **Owner:** Unassigned
-   **Environment / commit:**
-   **Affected file or feature:**
-   **Evidence / exact error:**
-   **Steps to reproduce:**
-   **Expected behavior:**
-   **Observed behavior:**
-   **Proposed next action:**
-   **Resolution and validation:**
