# GPFCO | 05 Composition and environmental associations
# Manuscript: Methods 3.5 and Figure 5, with a numerical companion to Table 1.
# Purpose: Describe compositional separation, dispersion and soil associations.
# Authors: Study team listed in CITATION.cff. Adapted workflow for this repository.
# Method: vegan 2.7-6. https://vegandevs.github.io/vegan/reference/ and scripts/README.md.
# Inputs: 01/inputs.rds and 02/partition.rds. Stages 03 and 04 supply comparison summaries.
# Assumptions: PERMANOVA describes groups fitted on the same matrix. Soil models use complete cases.
# Parameters: Median PERMDISP, separate BH families, RDA on Hellinger and capscale on relative abundance.
# Randomness: 9999 unrestricted permutations, seed 123 reset per test. PERMANOVA settings are reconstructed.
# Run: Rscript --vanilla scripts/05_composition_environment.R
# Outputs: work/<mode>/<run>/05/ Global dispersion, pairwise tests, ordinations, marginal F statistics, plots and comparison.
# Example limits: Requires variation, sufficient complete cases and a full-rank predictor matrix.
# Provenance: sources.tsv, versions.tsv and run.txt. See environment/renv.lock.
# Reuse: See the repository terms and the original data providers' conditions.

source("environment/runtime.R")
script <- "scripts/05_composition_environment.R"
out <- start_stage("05", "vegan")
x <- load_inputs()
group <- load_groups(x)
groups <- levels(group)
nperm <- 9999L

# Spatial medians and principal coordinates must be refitted for each subset.
dispersion <- function(distance, membership) {
  model <- vegan::betadisper(distance, membership, type = "median", bias.adjust = FALSE)
  set.seed(123L)
  tab <- vegan::permutest(model, permutations = nperm, parallel = 1L)$tab
  list(distance = model$distances, F = tab[1, "F"], p = tab[1, "Pr(>F)"])
}
global <- dispersion(vegan::vegdist(x$hellinger, method = "bray"), group)
save_table(data.frame(F = global$F, p = global$p, permutations = nperm),
           file.path(out, "global_permdisp.tsv"))
save_table(data.frame(sample_ID = rownames(x$counts), cluster = group, distance = global$distance),
           file.path(out, "distances.tsv"))
mean_distance <- tapply(global$distance, group, mean)

compare_pair <- function(pair) {
  take <- group %in% pair
  design <- data.frame(cluster = droplevels(group[take]))
  d <- vegan::vegdist(x$hellinger[take, , drop = FALSE], method = "bray")
  # PERMANOVA uses the pair-specific distance matrix, with one grouping factor.
  set.seed(123L)
  location <- vegan::adonis2(d ~ cluster, data = design, permutations = nperm,
                             by = NULL, parallel = 1L)
  spread <- dispersion(d, design$cluster)
  data.frame(first = pair[1], second = pair[2], pseudo_F = location$F[1],
             R2 = location$R2[1], p_location = location[1, "Pr(>F)"],
             F_dispersion = spread$F, p_dispersion = spread$p)
}
pairs <- do.call(rbind, lapply(combn(groups, 2, simplify = FALSE), compare_pair))
pairs$location_BH <- p.adjust(pairs$p_location, "BH")
pairs$dispersion_BH <- p.adjust(pairs$p_dispersion, "BH")
save_table(pairs, file.path(out, "pairwise.tsv"))

# Use the same complete records in both models. Censored strings cannot
# supply a quantitative predictor and are never imputed or replaced by zero.
env <- as.data.frame(lapply(x$metadata[soil], function(v) suppressWarnings(as.numeric(v))))
valid <- rowSums(!is.finite(as.matrix(env))) == 0L
save_table(data.frame(sample_ID = rownames(x$counts), included = valid),
           file.path(out, "soil_inclusion.tsv"))
E <- env[valid, , drop = FALSE]
if (nrow(E) <= ncol(E) + 1L || any(vapply(E, sd, numeric(1)) == 0)) {
  stop("Insufficient complete cases or a constant predictor.")
}
E <- as.data.frame(scale(E, center = TRUE, scale = TRUE))
if (qr(as.matrix(E))$rank < ncol(E)) stop("Rank-deficient soil design.")
H <- x$hellinger[valid, , drop = FALSE]
P <- x$relative[valid, , drop = FALSE]
rownames(E) <- rownames(H)
rda_fit <- vegan::rda(H ~ ., data = E, scale = FALSE)
# capscale constrains the real principal-coordinate axes. Do not substitute
# dbrda, a distance correction or distances on H for this model.
cap_fit <- vegan::capscale(P ~ ., data = E, distance = "bray", add = FALSE, sqrt.dist = FALSE)
models <- list(RDA = rda_fit, capscale = cap_fit)
fit_summary <- do.call(rbind, lapply(names(models), function(name) {
  fit <- models[[name]]
  r <- vegan::RsquareAdj(fit)
  data.frame(model = name, n = nrow(E), R2 = r$r.squared, adjusted_R2 = r$adj.r.squared)
}))
save_table(fit_summary, file.path(out, "ordination_summary.tsv"))
saveRDS(models, file.path(out, "ordinations.rds"))

# Use the observed marginal F only. No permutation p-values are inferred
# for these predictor rankings. Compare each nested fit against full residual MS.
vif <- vegan::vif.cca(rda_fit)
design <- model.matrix(~ ., data = E)
full <- lm.fit(design, H)
rss <- sum(full$residuals^2)
marginal <- vapply(soil, function(term) {
  reduced <- lm.fit(design[, colnames(design) != term, drop = FALSE], H)
  extra <- sum(reduced$residuals^2) - rss
  (extra / (full$rank - reduced$rank)) / (rss / full$df.residual)
}, numeric(1))
save_table(data.frame(predictor = soil, VIF = unname(vif[soil]), marginal_F = unname(marginal)),
           file.path(out, "soil_predictors.tsv"))
for (name in names(models)) {
  scores <- vegan::scores(models[[name]], display = "sites", choices = 1:2, scaling = 2)
  save_table(data.frame(sample_ID = rownames(scores), scores),
             file.path(out, paste0(name, "_scores.tsv")))
}

# Show the measured contrasts directly. No significance letters are hard-coded.
draw_pdf(file.path(out, "figure5.pdf"), 9, 11, {
  par(mfrow = c(2, 1), mar = c(5, 5, 3, 1))
  plot_pairs <- pairs[order(pairs$R2), ]
  pos <- barplot(plot_pairs$R2, names.arg = paste(plot_pairs$first, plot_pairs$second, sep = "-"),
                 horiz = TRUE, las = 1, col = "#216887", border = NA, cex.names = 0.8,
                 xlim = c(0, max(plot_pairs$R2) * 1.18), xlab = expression(R^2))
  text(plot_pairs$R2, pos, labels = ifelse(plot_pairs$location_BH < 0.001, "***", ""), pos = 4)
  title("A   Pairwise PERMANOVA", adj = 0)
  by_group <- split(global$distance, group)
  plot(NA, xlim = c(0.5, length(groups) + 0.5), ylim = range(global$distance),
       xlab = "Cluster", ylab = "Bray-Curtis distance to spatial median", xaxt = "n", las = 1)
  axis(1, seq_along(groups), groups)
  for (j in seq_along(groups)) {
    v <- by_group[[j]]
    den <- density(v, from = min(v), to = max(v))
    w <- 0.4 * den$y / max(den$y)
    polygon(c(j - w, rev(j + w)), c(den$x, rev(den$x)),
            col = rep_len(palette6, length(groups))[j], border = NA)
    boxplot(v, at = j, boxwex = 0.15, add = TRUE, axes = FALSE, outline = FALSE, col = "grey90")
    points(j, mean(v), pch = 23, bg = "white")
  }
  title("B   Within-cluster dispersion", adj = 0)
})

# Combine numerical summaries only after both upstream analyses are available.
# Table 1 uses author-selected examples. Report all significant indicators
# separately instead of choosing examples by hand or sorting them to match.
sources <- c(script, file.path(run_dir, c("01/inputs.rds", "02/partition.rds")))
alpha_file <- file.path(run_dir, "03/alpha.tsv")
eco_file <- file.path(run_dir, "04/ecology.rds")
if (all(file.exists(c(alpha_file, eco_file)))) {
  a <- read.delim(alpha_file, check.names = FALSE, quote = "")
  eco <- readRDS(eco_file)
  if (!identical(a$sample_ID, rownames(x$counts)) || !identical(a$cluster, as.character(group)) ||
      !identical(eco$key, x$key) || !identical(eco$group, group)) stop("Rerun stages 03 and 04.")
  comparison <- do.call(rbind, lapply(groups, function(g) {
    ix <- group == g
    q <- pairs[pairs$first == g | pairs$second == g, ]
    top <- q[which.max(q$R2), ]
    profile <- eco$lifestyles[g, ]
    ranked <- sort(profile[names(profile) != "Unclassified"], decreasing = TRUE)
    leading <- head(ranked, 3L)
    unassigned <- if ("Unclassified" %in% names(profile)) profile[["Unclassified"]] else 0
    data.frame(cluster = g, n = sum(ix), Chao1 = median(a$chao1[ix]), Shannon = median(a$shannon[ix]),
               primary_lifestyles = paste(sprintf("%s %.1f%%", names(leading), leading), collapse = " | "),
               unclassified_pct = unassigned, min_R2 = min(q$R2), max_R2 = max(q$R2),
               largest_vs = if (top$first == g) top$second else top$first,
               mean_dispersion = unname(mean_distance[g]))
  }))
  save_table(comparison, file.path(out, "cluster_comparison.tsv"))
  ind <- eco$indicators
  save_table(ind[!is.na(ind$p_BH) & ind$p_BH < 0.05, ], file.path(out, "significant_indicators.tsv"))
  sources <- c(sources, alpha_file, eco_file)
} else {
  message("No combined comparison. Run 03 and 04 before 05 to include it.")
}
record_run(out, sources, c("9999 free permutations, seed 123 per test, separate BH corrections",
                           "Hellinger: pairwise tests and RDA. Relative abundance: capscale.",
                           paste("Complete cases", nrow(E))))
