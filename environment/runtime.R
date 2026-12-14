# Shared execution settings. Source this file from a numbered script.
# Each run is isolated from the six manuscript PDFs in results/.
if (!file.exists("environment/renv.lock")) stop("Run from the GPFCO repository root.")
lib <- file.path("work", "library", R.version$platform, as.character(getRversion()))
if (!dir.exists(lib)) stop("Run Rscript --vanilla environment/setup.R first.")
.libPaths(c(lib, .Library), include.site = FALSE)
options(stringsAsFactors = FALSE, digits = 15, OutDec = ".")
RNGkind("Mersenne-Twister", "Inversion", "Rejection")
mode <- match.arg(Sys.getenv("GPFCO_INPUT", "filtered"), c("filtered", "raw"))
run_id <- Sys.getenv("GPFCO_RUN", "reference")
if (!grepl("^[A-Za-z0-9][A-Za-z0-9_-]*$", run_id)) stop("Invalid GPFCO_RUN.")
run_dir <- file.path("work", mode, run_id)
soil <- c("pH", "organic_C_content", "total_N_content", "total_Ca", "total_P", "total_K")
fields <- c(soil, "latitude", "longitude")
palette6 <- c("#C64732", "#196FA6", "#008274", "#9758A0", "#D49119", "#46536D")

start_stage <- function(id, packages = character()) {
  for (pkg in c("digest", packages)) {
    if (!requireNamespace(pkg, quietly = TRUE)) {
      stop("Cannot load ", pkg, ". Check environment/README.md.")
    }
  }
  path <- file.path(run_dir, id)
  dir.create(path, recursive = TRUE, showWarnings = FALSE)
  if (!dir.exists(path)) stop("Cannot create ", path)
  message("Stage ", id, " in ", path)
  path
}

save_table <- function(x, file) {
  write.table(x, file, sep = "\t", quote = FALSE, row.names = FALSE,
              fileEncoding = "UTF-8", na = "NA")
}

record_run <- function(path, sources, parameters) {
  # Only relative paths and package versions are published in the local record.
  sources <- unique(c(sources, "environment/renv.lock", "environment/runtime.R"))
  sums <- vapply(sources, function(f) digest::digest(file = f, algo = "sha256"),
                 character(1))
  save_table(data.frame(file = sources, sha256 = unname(sums)), file.path(path, "sources.tsv"))
  pkgs <- sort(loadedNamespaces())
  versions <- vapply(pkgs, function(x) as.character(packageVersion(x)), character(1))
  save_table(data.frame(package = pkgs, version = versions), file.path(path, "versions.tsv"))
  revision <- "unavailable"
  if (nzchar(Sys.which("git")) && file.exists(".git")) {
    id <- suppressWarnings(system2("git", c("rev-parse", "HEAD"), stdout = TRUE, stderr = FALSE))
    if (length(id) && grepl("^[0-9a-f]{40,64}$", id[1])) revision <- id[1]
  }
  writeLines(c(format(Sys.time(), tz = "UTC", usetz = TRUE), R.version.string,
               R.version$platform, paste("Revision", revision), paste("Input", mode),
               paste("RNG", paste(RNGkind(), collapse = ", ")), parameters),
             file.path(path, "run.txt"))
}

load_inputs <- function() {
  path <- file.path(run_dir, "01", "inputs.rds")
  if (!file.exists(path)) stop("Run stage 01 with the same mode and run ID.")
  readRDS(path)
}

load_groups <- function(x) {
  path <- file.path(run_dir, "02", "partition.rds")
  if (!file.exists(path)) stop("Run stage 02 with the same mode and run ID.")
  part <- readRDS(path)
  if (!identical(names(part$group), rownames(x$counts)) ||
      !identical(x$key, part$key)) stop("The partition is stale. Rerun stage 02.")
  part$group
}

# One PDF device per file. Always close it, including after a plotting error.
draw_pdf <- function(file, width, height, code) {
  pdf(file, width = width, height = height, useDingbats = FALSE, family = "Helvetica")
  on.exit(dev.off())
  force(code)
}

positive_setting <- function(key, default) {
  value <- Sys.getenv(key, as.character(default))
  if (!grepl("^[1-9][0-9]*$", value) || is.na(as.integer(value))) stop("Invalid ", key)
  as.integer(value)
}
