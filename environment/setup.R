# Restore the project library only when explicitly invoked from the project root.
# https://rstudio.github.io/renv/reference/restore.html
lock <- "environment/renv.lock"
if (!file.exists(lock)) stop("Run from the GPFCO repository root.")
if (getRversion() != "4.6.1") warning("The reference R version is 4.6.1.")
options(repos = c(CRAN = "https://cloud.r-project.org"))
target <- file.path("work", "library", R.version$platform, as.character(getRversion()))
dir.create(target, recursive = TRUE, showWarnings = FALSE)
target <- normalizePath(target, winslash = "/", mustWork = TRUE)
.libPaths(c(target, .Library), include.site = FALSE)
if (!requireNamespace("renv", quietly = TRUE)) install.packages("renv", lib = target)
renv::restore(project = getwd(), library = target, lockfile = normalizePath(lock),
              prompt = FALSE, clean = FALSE)
message("Restore complete. Run the five R scripts from this same directory.")
