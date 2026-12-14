# GPFCO | 02 Clustering and stability
# Manuscript: Methods 3.2 and Results 1.1.
# Purpose: Select the Ward cut, refine with Lloyd, then quantify agreement and stability.
# Authors: Study team listed in CITATION.cff. Adapted workflow for this repository.
# Method: stats 4.6.1 and cluster 2.1.8.2. https://stat.ethz.ch/R-manual/R-devel/library/stats/html/hclust.html
# Inputs: 01/inputs.rds, sample-by-taxon Hellinger matrix and counts.
# Assumptions: Taxa define the groups. No geographic or environmental predictors enter the fit.
# Parameters: Ward.D2 over k = 2 to 12, Lloyd from Ward centroids, up to 1000 iterations.
# Randomness: Reconstructed bootstrap, seed 20261028 + replicate. GPFCO_BOOT defaults to 1000.
# Run: Rscript --vanilla scripts/02_clustering_stability.R
# Outputs: work/<mode>/<run>/02/ Ward and refined labels, silhouette scan, PCA, ARI and bootstrap records.
# Example limits: Empty communities are omitted only within the draw that produced them.
# Provenance: sources.tsv, versions.tsv and run.txt. See environment/renv.lock.
# Reuse: See the repository terms and the original data providers' conditions.

source("environment/runtime.R")
script <- "scripts/02_clustering_stability.R"
out <- start_stage("02", c("cluster", "Matrix"))
x <- load_inputs()
H <- x$hellinger
B <- positive_setting("GPFCO_BOOT", 1000L)
if (nrow(H) < 4L || ncol(H) < 2L) stop("Insufficient samples or taxa.")

# Hubert and Arabie (1985), doi:10.1007/BF01908075. Cluster labels are arbitrary.
ari <- function(a, b) {
  pairs <- function(z) sum(z * (z - 1) / 2)
  n <- table(a, b)
  u <- pairs(rowSums(n))
  v <- pairs(colSums(n))
  expected <- u * v / pairs(sum(n))
  denominator <- (u + v) / 2 - expected
  if (denominator == 0) return(NA_real_)
  (pairs(n) - expected) / denominator
}

refine <- function(h, ward) {
  centers <- rowsum(h, ward) / as.numeric(table(ward))
  fit <- kmeans(h, centers = centers, algorithm = "Lloyd", iter.max = 1000L)
  if (fit$iter > 1000L || any(fit$size == 0)) stop("Lloyd refinement did not converge.")
  fit$cluster
}

# Choose the first maximum of the hierarchical silhouette, before refinement.
d <- dist(H, method = "euclidean")
tree <- hclust(d, method = "ward.D2")
candidates <- 2:min(12L, nrow(H) - 1L)
width <- function(z) mean(cluster::silhouette(as.integer(z), d)[, "sil_width"])
scan <- data.frame(k = candidates, silhouette = vapply(candidates, function(j) {
  width(cutree(tree, k = j))
}, numeric(1)))
k <- scan$k[which.max(scan$silhouette)]
ward <- cutree(tree, k = k)
fit <- refine(H, ward)
# Order by decreasing size for display. Reference labels never enter the fit.
order_ids <- order(-tabulate(fit, nbins = k), seq_len(k))
labels <- paste0("C", seq_len(k))
group <- factor(labels[match(fit, order_ids)], levels = labels)
names(group) <- rownames(H)
pc <- prcomp(H, center = TRUE, scale. = FALSE, rank. = 2L)
pct <- 100 * pc$sdev^2 / sum(pc$sdev^2)
save_table(scan, file.path(out, "silhouettes.tsv"))
save_table(data.frame(k, ward_width = width(ward), refined_width = width(fit),
                      adjusted_rand = ari(ward, fit), PC1_pct = pct[1], PC2_pct = pct[2]),
           file.path(out, "diagnostics.tsv"))
save_table(data.frame(sample_ID = rownames(H), ward, cluster = group, pc$x),
           file.path(out, "assignments.tsv"))
save_table(data.frame(taxon = rownames(pc$rotation), pc$rotation), file.path(out, "loadings.tsv"))
saveRDS(list(key = x$key, group = group, ward = ward, tree = tree, pca = pc),
        file.path(out, "partition.rds"))
draw_pdf(file.path(out, "ordination.pdf"), 9, 6, {
  plot(tree, labels = FALSE, hang = -1, main = "Ward clustering", xlab = "Samples", sub = "")
  plot(pc$x[, 1:2], col = adjustcolor(rep_len(palette6, k)[group], 0.6), pch = 16,
       cex = 0.55, xlab = sprintf("PC1 (%.1f%%)", pct[1]), ylab = sprintf("PC2 (%.1f%%)", pct[2]))
  legend("topright", legend = labels, col = rep_len(palette6, k), pch = 16, bty = "n")
})
rm(d)

# The later reconstruction samples taxa with replacement at fixed k.
# Sparse cross-products give Euclidean distances without scanning all zeros.
bootstrap_one <- function(b) {
  set.seed(20261028L + b)
  columns <- sample.int(ncol(H), ncol(H), replace = TRUE)
  counts <- x$counts[, columns, drop = FALSE]
  valid <- rowSums(counts) > 0
  counts <- counts[valid, , drop = FALSE]
  if (nrow(counts) <= k) stop("Too few nonempty samples in replicate ", b)
  h <- sqrt(counts / rowSums(counts))
  gram <- as.matrix(Matrix::tcrossprod(Matrix::Matrix(h, sparse = TRUE)))
  sq <- outer(diag(gram), diag(gram), "+") - 2 * gram
  sq[sq < 0] <- 0
  diag(sq) <- 0
  w <- cutree(hclust(as.dist(sqrt(sq)), method = "ward.D2"), k = k)
  data.frame(replicate = b, seed = 20261028L + b, used = sum(valid), omitted = sum(!valid),
             distinct_taxa = length(unique(columns)), ward_ARI = ari(group[valid], w),
             refined_ARI = ari(group[valid], refine(h, w)))
}

# Separate checkpoints allow an interrupted run to resume without mixing inputs.
checkpoint <- file.path(out, "replicates", digest::digest(list(x$key, group, k,
  digest::digest(file = script), R.version.string)))
dir.create(checkpoint, recursive = TRUE, showWarnings = FALSE)
boot <- do.call(rbind, lapply(seq_len(B), function(b) {
  path <- file.path(checkpoint, paste0(b, ".rds"))
  if (file.exists(path)) return(readRDS(path))
  row <- bootstrap_one(b)
  saveRDS(row, path)
  if (b %% 10L == 0L) message("Bootstrap ", b, "/", B)
  row
}))
save_table(boot, file.path(out, "resampling.tsv"))
save_table(data.frame(replicates = B, mean_ARI = mean(boot$refined_ARI),
                      median_ARI = median(boot$refined_ARI), sd_ARI = sd(boot$refined_ARI),
                      q025 = quantile(boot$refined_ARI, 0.025), q975 = quantile(boot$refined_ARI, 0.975)),
           file.path(out, "stability.tsv"))
record_run(out, c(script, file.path(run_dir, "01", "inputs.rds")),
           c(paste("Selected Ward cut", k), paste("Reconstructed taxon draws", B),
             "Seed 20261028 + replicate, replacement, fixed k, Lloyd max 1000"))
