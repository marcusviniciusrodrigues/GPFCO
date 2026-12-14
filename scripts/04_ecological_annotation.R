# GPFCO | 04 Ecological annotation
# Manuscript: Methods 3.4 and Figures 3 and 4.
# Purpose: Describe geographic coverage, habitats, primary lifestyles and indicator taxa.
# Authors: Study team listed in CITATION.cff. Adapted workflow for this repository.
# Method: microeco 2.3.0, FungalTraits 1.2 and https://emf-creaf.github.io/indicspecies/reference/multipatt.html
# Inputs: 01/inputs.rds and 02/partition.rds, sample metadata and relative abundances.
# Assumptions: The independent study key is paper_ID. Missing lifestyle assignments remain unclassified.
# Parameters: At least 25 samples and 3 studies. Reconstructed single-group IndVal.g on relative abundances.
# Randomness: Seed 123 and 9999 unrestricted permutations are explicit reconstruction choices.
# Run: Rscript --vanilla scripts/04_ecological_annotation.R
# Outputs: work/<mode>/<run>/04/ Study-balanced profiles, trait matches, indicator statistics and PDF plots.
# Example limits: The original indicator permutation settings were not fully documented.
# Provenance: sources.tsv, versions.tsv and run.txt. See environment/renv.lock.
# Reuse: See the repository terms and the original data providers' conditions.

source("environment/runtime.R")
script <- "scripts/04_ecological_annotation.R"
out <- start_stage("04", c("microeco", "indicspecies", "permute"))
x <- load_inputs()
group <- load_groups(x)
m <- x$metadata
k <- nlevels(group)
colours <- rep_len(palette6, k)
save_table(as.data.frame(table(sample_type = m$sample_type, cluster = group, useNA = "ifany")),
           file.path(out, "sample_types.tsv"))

# Compute a complete vector of cluster proportions per paper in each stratum.
# Retain absent clusters as zeros so that all papers receive equal weight.
balanced <- function(category, prefix) {
  ok <- !is.na(category) & !tolower(category) %in% c("", "na", "unknown") &
    !is.na(m$paper_ID)
  rows <- split(which(ok), category[ok])
  stats <- do.call(rbind, lapply(names(rows), function(name) {
    ix <- rows[[name]]
    tab <- table(m$paper_ID[ix], group[ix])
    data.frame(category = name, n = length(ix), studies = nrow(tab),
               as.list(colMeans(prop.table(tab, 1))), check.names = FALSE)
  }))
  if (!length(rows)) stop("No eligible metadata for ", prefix)
  stats <- stats[order(-stats$n, stats$category), ]
  stats$included <- stats$n >= 25L & stats$studies >= 3L
  save_table(stats, file.path(out, paste0(prefix, ".tsv")))
  if (!any(stats$included)) stop("No supported strata for ", prefix)
  stats[stats$included, , drop = FALSE]
}

countries <- balanced(trimws(m$country), "countries")
habitats <- balanced(tolower(trimws(m$environment_type)), "habitats")
draw_pdf(file.path(out, "figure3.pdf"), 13, 3 * ceiling(nrow(countries) / 4) + 6, {
  n <- nrow(countries)
  panels <- matrix(seq_len(4 * ceiling(n / 4)), ncol = 4, byrow = TRUE)
  panels[panels > n] <- 0L
  layout(rbind(panels, rep(n + 1L, 4), rep(n + 2L, 4)),
         heights = c(rep(3, nrow(panels)), 0.6, 5))
  par(mar = c(0, 0, 2, 0))
  for (i in seq_len(n)) {
    row <- countries[i, ]
    pie(as.numeric(unlist(row[levels(group)])), labels = rep("", k),
        col = colours, border = "white", clockwise = TRUE)
    title(paste0(if (i == 1) "A   " else "", row$category, "\n",
                 "n = ", row$n, ", studies = ", row$studies), cex.main = 0.86, line = 0.2)
  }
  par(mar = rep(0, 4))
  plot.new()
  legend("center", fill = colours, legend = levels(group), horiz = TRUE, bty = "n")
  par(mar = c(2.5, 12, 3, 1))
  z <- 100 * as.matrix(habitats[levels(group)])
  plot.new()
  plot.window(xlim = c(0.5, k + 0.5), ylim = c(0.5, nrow(z) + 0.5), xaxs = "i", yaxs = "i")
  shades <- hcl.colors(101, "Blues 3", rev = TRUE)
  for (i in seq_len(nrow(z))) {
    y <- nrow(z) + 1 - i
    j <- seq_len(k)
    rect(j - 0.5, y - 0.5, j + 0.5, y + 0.5, col = shades[round(z[i, ]) + 1], border = "white")
    text(j, y, sprintf("%.1f%%", z[i, ]), col = ifelse(z[i, ] > 55, "white", "black"))
  }
  axis(1, seq_len(k), levels(group), tick = FALSE)
  axis(2, seq_len(nrow(z)), rev(habitats$category), las = 1, tick = FALSE)
  title("B   Mean cluster proportions by habitat", adj = 0)
})

# Match the first record for each genus, as in the study's trait lookup.
traits <- new.env(parent = baseenv())
utils::data("fungi_func_FungalTraits", package = "microeco", envir = traits)
lookup <- traits$fungi_func_FungalTraits
taxon <- colnames(x$relative)
genus <- sub(" .*", "", taxon)
matched <- match(genus, trimws(as.character(lookup$GENUS)))
lifestyle <- trimws(as.character(lookup$primary_lifestyle[matched]))
lifestyle[is.na(lifestyle) | lifestyle == ""] <- "Unclassified"
save_table(data.frame(taxon, genus, genus_match = !is.na(matched), lifestyle),
           file.path(out, "traits.tsv"))

# Sum within each sample before averaging. Sequencing depth gives no extra weight.
by_sample <- 100 * t(rowsum(t(x$relative), lifestyle))
profile <- rowsum(by_sample, group) / as.numeric(table(group))
save_table(data.frame(sample_ID = rownames(by_sample), by_sample, check.names = FALSE),
           file.path(out, "sample_lifestyles.tsv"))
save_table(data.frame(cluster = rownames(profile), profile, check.names = FALSE),
           file.path(out, "lifestyles.tsv"))
draw_pdf(file.path(out, "figure4.pdf"), 12, 7, {
  fill <- hcl.colors(ncol(profile), "Dynamic")
  fill[colnames(profile) == "Unclassified"] <- "grey75"
  par(mar = c(4, 5, 1, 21))
  barplot(t(profile), col = fill, border = NA, ylim = c(0, 100),
          ylab = "Mean relative abundance per sample (%)", xlab = "Cluster", las = 1)
  legend("topright", inset = c(-0.49, 0), xpd = NA, bty = "n", cex = 0.78,
         fill = fill, legend = gsub("_", " ", colnames(profile)))
})

# The article specifies IndVal.g and BH. Single-group associations and the
# permutation design below are reconstruction choices, not recovered settings.
permutations <- 9999L
set.seed(123L)
iv <- indicspecies::multipatt(x$relative, group, func = "IndVal.g", duleg = TRUE,
                            control = permute::how(nperm = permutations))
s <- iv$sign
ind <- data.frame(taxon = rownames(s), cluster = levels(group)[s$index],
                  IndVal_g = s$stat, p = s$p.value, p_BH = p.adjust(s$p.value, "BH"))
ind <- ind[order(ind$cluster, -ind$IndVal_g, ind$taxon), ]
save_table(ind, file.path(out, "indicators.tsv"))
saveRDS(list(key = x$key, group = group, lifestyles = profile, indicators = ind),
        file.path(out, "ecology.rds"))
record_run(out, c(script, file.path(run_dir, c("01/inputs.rds", "02/partition.rds"))),
           c("25 samples, 3 studies, study-balanced proportions", "FungalTraits primary lifestyle",
             "IndVal.g, relative abundance, single groups, 9999 free permutations, seed 123, BH"))
