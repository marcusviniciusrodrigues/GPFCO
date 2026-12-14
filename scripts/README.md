# Analysis stages

The five scripts below are reserved for the authors. Use exactly one implementation per stage, with an `.R` or `.py` extension. Each stage can contain several small functions. The [configuration](../config/workflow.json) records the filename stems and dependencies. See the [header template](../docs/script_template.md) and [method documentation](../docs/references.md).

The full workflow starts at 01. A processed subset can enter at the **transformation step of 01** if the count matrix has already been filtered. Stage 02 consumes the transformed matrix. Stages 03, 04 and 05 can run independently after 01 and 02. Use the same sample IDs and refined partition in each branch.

## 01 · Data and preprocessing

**Stem** `01_preprocessing` · **Methods** 3.1 and the opening transformation in 3.2

- **Full inputs.** Join the GlobalFungi ITS1/ITS2 abundance table and metadata by sample ID. Exclude the aggregate column. Require at least seven of the six edaphic fields and two coordinates combined. Preserve recorded zeros.
- Keep complete binomial identifications and taxa detected in at least 5% of the metadata-eligible samples. Then discard rows with no positive retained count. Log exclusions at each step.
- **Example inputs.** Read the [filtered subset](../data/example/README.md). Check its declared processing level. Do not silently repeat the study-wide prevalence filter on the smaller sample.
- **Outputs.** Retain counts, sample-wise relative abundances and their element-wise square roots (Hellinger), plus aligned metadata. Reject duplicate keys, negative counts and zero-sum rows. Relative abundances must sum to one per sample.

## 02 · Clustering and stability

**Stem** `02_clustering_stability` · **Methods** 3.2 and **Results** 1.1

- Use Euclidean distances on Hellinger-transformed abundances for Ward.D2 clustering. Compare candidate cuts by silhouette width. Initialise k-means with the Ward group centroids.
- Record the chosen cut, both partitions and their adjusted Rand index (ARI). Use PCA for visualisation and assess agreement with the refined partition after resampling taxa.
- Recover the candidate range, resampling design, number of replicates and random settings from the source script. Six groups were reported for the full study. Reassess feasibility for the example.
- **Outputs.** Sample assignments, selection diagnostics, ordination scores and stability summaries. Neither habitat nor environmental fields define the partition.

## 03 · Diversity within assemblages

**Stem** `03_alpha_diversity` · **Methods** 3.3

- Compute bias-corrected Chao1 on retained counts per sample using `S_obs + F1 * (F1 - 1) / (2 * (F2 + 1))`. F1 and F2 count singletons and doubletons. Check the F2 = 0 case.
- Compute Shannon diversity with natural logarithms on positive relative abundances. Join cluster labels and coordinates by sample ID.
- **Outputs.** Sample estimates, cluster summaries and maps. Estimate richness only for the retained taxon set. Omit unmappable samples from maps and report the count.

## 04 · Ecological annotation

**Stem** `04_ecological_annotation` · **Methods** 3.4

- Summarise sample types. For each country or habitat require at least 25 samples from at least three independent studies. Compute proportions within studies first, then average with equal study weights. Include zero proportions for absent clusters in eligible strata.
- Match genera to FungalTraits 1.2 primary lifestyles through microeco. Retain unmatched taxa as unclassified. Sum pre-Hellinger relative abundances by lifestyle per sample and average samples equally within clusters.
- Document the matrix used for indicator analysis. Use multipatt with IndVal.g and record the permutation design, allowed group combinations and Benjamini–Hochberg correction.
- **Outputs.** Country, habitat, sample-type and lifestyle profiles, annotation coverage and indicators. Flag categories with inadequate support.

## 05 · Community differences and environmental associations

**Stem** `05_composition_environment` · **Methods** 3.5

- Use Bray–Curtis on Hellinger values for pairwise PERMANOVA and PERMDISP. For dispersion, recalculate distances and spatial medians for each pair. The manuscript specifies 9,999 unrestricted permutations and seed 123 for the global and each pairwise **dispersion** test. Recover PERMANOVA settings independently.
- Correct each family of pairwise tests with Benjamini–Hochberg. Interpret differences alongside dispersion. These comparisons describe a partition derived from the same data.
- Fit RDA on Hellinger values and db-RDA via capscale on Bray–Curtis dissimilarities of **relative abundances**. Use identical complete cases for the six scaled, centred soil variables without imputation. Keep real axes in capscale. Check predictor rank and variance.
- **Outputs.** Pairwise effects, dispersion, adjusted R², variance inflation factors and marginal F statistics for the global RDA. Report when the subset cannot support a model.

For output names and figure correspondence, see the [results guide](../results/README.md).
