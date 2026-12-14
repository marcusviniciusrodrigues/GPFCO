# GPFCO | 03 Within-cluster diversity
# Manuscript: Methods 3.3 and Figures 1 and 2.
# Purpose: Estimate richness in the retained taxa and describe Shannon diversity.
# Authors: Study team listed in CITATION.cff. Adapted workflow for this repository.
# Method: Equations 1 and 2. https://vegandevs.github.io/vegan/reference/diversity.html
# Inputs: 01/inputs.rds and 02/partition.rds, joined by sample_ID.
# Assumptions: Only the spatial display excludes missing or out-of-range coordinates.
# Parameters: Bias-corrected Chao1 even when F2 = 0, natural logarithms for Shannon.
# Randomness: Deterministic.
# Run: Rscript --vanilla scripts/03_alpha_diversity.R
# Outputs: work/<mode>/<run>/03/ Sample and cluster summaries, richness boxplots and a common-scale map.
# Example limits: Richness is conditional on the retained taxon set.
# Provenance: sources.tsv, versions.tsv and run.txt. See environment/renv.lock.
# Reuse: See the repository terms and the original data providers' conditions.

source("environment/runtime.R")
script <- "scripts/03_alpha_diversity.R"
out <- start_stage("03", "maps")
x <- load_inputs()
group <- load_groups(x)
counts <- x$counts
observed <- rowSums(counts > 0)
singletons <- rowSums(counts == 1)
doubletons <- rowSums(counts == 2)
# The manuscript uses this correction for every sample, including F2 > 0.
chao1 <- observed + singletons * (singletons - 1) / (2 * (doubletons + 1))
p <- x$relative
# A zero contributes zero in the limit. No pseudocount is added.
log_p <- matrix(0, nrow(p), ncol(p))
log_p[p > 0] <- log(p[p > 0])
shannon <- -rowSums(p * log_p)
lon <- as.numeric(x$metadata$longitude)
lat <- as.numeric(x$metadata$latitude)
mapped <- is.finite(lon) & is.finite(lat) & abs(lon) <= 180 & abs(lat) <= 90
samples <- data.frame(sample_ID = rownames(counts), cluster = group, observed,
                      singletons, doubletons, chao1, shannon, lon, lat, mapped)
save_table(samples, file.path(out, "alpha.tsv"))
summaries <- do.call(rbind, lapply(split(samples, group), function(s) {
  data.frame(cluster = s$cluster[1], n = nrow(s), median_Chao1 = median(s$chao1),
             median_Shannon = median(s$shannon), unmapped = sum(!s$mapped))
}))
save_table(summaries, file.path(out, "diversity_by_cluster.tsv"))

draw_pdf(file.path(out, "figure1.pdf"), 7, 4.5, {
  boxplot(chao1 ~ group, range = 1.5, col = rep_len(palette6, nlevels(group)),
          xlab = "Cluster", ylab = "Chao1 index", pch = 16, cex = 0.45, las = 1)
})
draw_pdf(file.path(out, "figure2.pdf"), 12, 3 * ceiling(nlevels(group) / 2) + 1, {
  k <- nlevels(group)
  panels <- matrix(seq_len(2 * ceiling(k / 2)), ncol = 2, byrow = TRUE)
  panels[panels > k] <- 0L
  layout(rbind(panels, c(k + 1L, k + 1L)), heights = c(rep(3, nrow(panels)), 1))
  cols <- hcl.colors(128, "Viridis")
  limits <- range(shannon)
  if (diff(limits) == 0) limits <- limits + c(-0.5, 0.5)
  breaks <- seq(limits[1], limits[2], length.out = length(cols) + 1L)
  shade <- cut(shannon, breaks, include.lowest = TRUE, labels = FALSE)
  par(mar = c(0.2, 0.2, 1.8, 0.2))
  for (g in levels(group)) {
    take <- mapped & group == g
    maps::map("world", fill = TRUE, col = "grey93", border = "white",
              xlim = c(-180, 180), ylim = c(-90, 90), mar = par("mar"))
    points(lon[take], lat[take], col = cols[shade[take]], pch = 16, cex = 0.55)
    title(paste0(g, "  (n = ", sum(take), ")"), line = 0.25)
  }
  par(mar = c(2.1, 10, 1.7, 10))
  plot.new()
  plot.window(xlim = limits, ylim = c(0, 1), xaxs = "i", yaxs = "i")
  rect(head(breaks, -1), 0, tail(breaks, -1), 1, col = cols, border = NA)
  axis(1, mgp = c(1, 0.4, 0))
  title("Shannon diversity", line = 0.25)
})
record_run(out, c(script, file.path(run_dir, c("01/inputs.rds", "02/partition.rds"))),
           c("Chao1 equation 1, Shannon in nats", paste("Unmapped", sum(!mapped))))
