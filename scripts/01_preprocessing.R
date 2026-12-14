# GPFCO | 01 Data and preprocessing
# Manuscript: Methods 3.1 and the transformation in 3.2.
# Purpose: Align count and metadata tables and prepare both abundance scales.
# Authors: Study team listed in CITATION.cff. Adapted workflow for this repository.
# Method: GlobalFungi 5 (10.1038/s41597-020-0567-7). https://vegandevs.github.io/vegan/reference/decostand.html
# Inputs: Two compressed TSVs, one row per sample_ID, integer ITS1 + ITS2 counts.
# Assumptions: Recorded zeros are observations. Censored metadata are preserved as text.
# Parameters: GPFCO_INPUT selects filtered data/ or raw local/full/. See scripts/README.md.
# Randomness: Deterministic.
# Run: Rscript --vanilla scripts/01_preprocessing.R
# Outputs: work/<mode>/<run>/01/ Aligned matrices, selected metadata and counts of retained rows and columns.
# Example limits: Prevalence requires the original eligible cohort. Skip filtering for the deposited pair.
# Provenance: sources.tsv, versions.tsv and run.txt. See environment/renv.lock.
# Reuse: See the repository terms and the original data providers' conditions.

source("environment/runtime.R")
script <- "scripts/01_preprocessing.R"
out <- start_stage("01")
base <- if (mode == "filtered") "data" else "local/full"
suffix <- if (mode == "filtered") "_filtered.txt.gz" else ".txt.gz"
files <- file.path(base, paste0("GlobalFungi_5_",
                                c("sample_metadata", "species_abundance_ITS1_ITS2"), suffix))
if (!all(file.exists(files))) stop("Missing input: ", paste(files[!file.exists(files)], collapse = ", "))

read_metadata <- function(path) {
  con <- gzfile(path, "rt", encoding = "UTF-8")
  on.exit(close(con))
  m <- read.delim(con, check.names = FALSE, quote = "", comment.char = "",
                  colClasses = "character", na.strings = c("", "NA"))
  columns <- c("sample_ID", "paper_ID", "paper_doi", "continent", "country",
               "sample_type", "environment_type", "ecosystem_classification", fields)
  if (anyDuplicated(names(m)) || !all(columns %in% names(m))) stop("Unexpected metadata schema.")
  m <- m[columns]
  for (key in columns) {
    value <- trimws(m[[key]])
    value[value %in% c("", "NA")] <- NA_character_
    m[[key]] <- value
  }
  if (anyNA(m$sample_ID) || anyDuplicated(m$sample_ID)) stop("Missing or repeated sample_ID.")
  m
}

# Stream the large source matrix. Parse counts only for metadata-eligible rows.
read_counts <- function(path, eligible, raw) {
  con <- gzfile(path, "rt", encoding = "UTF-8")
  on.exit(close(con))
  header <- strsplit(readLines(con, n = 1L), "\t", fixed = TRUE)[[1]]
  if (header[1] != "sample_ID" || anyDuplicated(header)) stop("Unexpected count header.")
  tax <- which(!header %in% c("sample_ID", "all_other_fungal_sequences"))
  labels <- trimws(gsub("\\s+", " ", header[tax]))
  if (anyDuplicated(labels)) stop("Ambiguous taxon names.")
  selected <- rep(TRUE, length(tax))
  if (raw) {
    selected <- grepl("^[A-Z][a-z]+(-[a-z]+)? [a-z]+(-[a-z]+)*$", labels) &
      !grepl("\\b(sp|spp|cf|aff|uncultured|unidentified|unknown|unclassified)\\b",
             labels, ignore.case = TRUE)
  }
  cols <- tax[selected]
  x <- matrix(0L, length(eligible), length(cols), dimnames = list(NULL, labels[selected]))
  ids <- character(length(eligible))
  total <- used <- 0L
  repeat {
    lines <- readLines(con, n = 256L, warn = FALSE)
    if (!length(lines)) break
    total <- total + length(lines)
    keys <- sub("\t.*", "", lines)
    if (!raw && any(!keys %in% eligible)) stop("Unmatched count identifiers.")
    for (i in which(keys %in% eligible)) {
      row <- strsplit(lines[i], "\t", fixed = TRUE)[[1]]
      if (length(row) != length(header)) stop("Malformed row: ", keys[i])
      value <- as.numeric(row[cols])
      if (any(!is.finite(value)) || any(value < 0 | value != floor(value)) ||
          any(value > .Machine$integer.max)) stop("Invalid count: ", keys[i])
      used <- used + 1L
      if (used > length(eligible)) stop("Repeated eligible identifiers.")
      ids[used] <- keys[i]
      x[used, ] <- as.integer(value)
    }
  }
  if (anyDuplicated(ids) || !setequal(ids, eligible)) stop("Incomplete or duplicated count keys.")
  rownames(x) <- ids
  list(x = x, samples = total, taxa = length(tax))
}

metadata <- read_metadata(files[1])
eligible <- metadata$sample_ID[rowSums(!is.na(metadata[fields])) >= 7L]
if (mode == "filtered" && length(eligible) != nrow(metadata)) stop("Incomplete filtered metadata.")
input <- read_counts(files[2], eligible, mode == "raw")
counts <- input$x
if (mode == "raw") {
  # Use all eligible samples as the denominator before dropping zero-sum rows.
  positive <- colSums(counts > 0)
  keep <- positive >= ceiling(0.05 * nrow(counts))
  save_table(data.frame(taxon = colnames(counts), positive, eligible = nrow(counts), keep),
             file.path(out, "prevalence.tsv"))
  counts <- counts[, keep, drop = FALSE]
  counts <- counts[rowSums(counts) > 0, , drop = FALSE]
}
if (!ncol(counts) || !nrow(counts) || any(rowSums(counts) <= 0)) stop("Empty community.")
metadata <- metadata[match(rownames(counts), metadata$sample_ID), , drop = FALSE]
rownames(metadata) <- metadata$sample_ID
relative <- counts / rowSums(counts)
hellinger <- sqrt(relative)
key <- digest::digest(list(counts, metadata), algo = "sha256")
saveRDS(list(counts = counts, metadata = metadata, relative = relative,
             hellinger = hellinger, key = key), file.path(out, "inputs.rds"))
save_table(metadata, file.path(out, "metadata.tsv"))
save_table(data.frame(sample_ID = rownames(counts), counts, check.names = FALSE),
           file.path(out, "counts.tsv"))
save_table(data.frame(mode, input_rows = input$samples, input_taxa = input$taxa,
                      eligible = length(eligible), retained = nrow(counts), taxa = ncol(counts)),
           file.path(out, "flow.tsv"))
record_run(out, c(script, files), if (mode == "raw") "At least 7/8 fields, binomial, prevalence >= 5%, positive row sum" else "Already filtered. No second prevalence filter.")
