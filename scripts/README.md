# Analysis scripts

Each script corresponds to one Methods subsection in *Global patterns of fungal community organization along a compositional continuum*. Run the commands from the **repository root** with [the project environment](../environment/README.md). The five scripts are R implementations reconstructed from the manuscript and the available analysis records.

```sh
Rscript --vanilla environment/setup.R
Rscript --vanilla scripts/01_preprocessing.R
Rscript --vanilla scripts/02_clustering_stability.R
Rscript --vanilla scripts/03_alpha_diversity.R
Rscript --vanilla scripts/04_ecological_annotation.R
Rscript --vanilla scripts/05_composition_environment.R
```

The default run reads the two [filtered GlobalFungi 5 tables](../data/README.md) and writes to `work/filtered/reference/`. The scripts use the actual filenames in `data/` directly. The older GlobalFungi 6 entries in `config/workflow.json` do not control these scripts. The [manuscript PDFs](../results/README.md) remain unchanged.

| Methods | Script | Main outputs in the run directory |
|---|---|---|
| 3.1 | [01 · Preprocessing](01_preprocessing.R) | `01/inputs.rds`, aligned counts, metadata and filtering summary |
| 3.2 | [02 · Clustering and stability](02_clustering_stability.R) | `02/assignments.tsv`, silhouettes, PCA, partition and resampling statistics |
| 3.3 | [03 · Diversity](03_alpha_diversity.R) | `03/alpha.tsv`, cluster medians and plots for Figures 1–2 |
| 3.4 | [04 · Ecological annotation](04_ecological_annotation.R) | `04/indicators.tsv`, sample types, geography, habitats, lifestyles and plots for Figures 3–4 |
| 3.5 | [05 · Composition and environment](05_composition_environment.R) | `05/pairwise.tsv`, dispersion, ordinations, soil statistics, Figure 5 and comparison summaries |

## 01 · Data and preprocessing

Both input files use `sample_ID`. Each row represents one sample. The deposited pair contains 4,676 samples and 474 taxon columns after selection. The script aligns the rows by identifier, retains integer counts, divides each row by its sum and takes the square root of the resulting proportions for the [Hellinger transformation](https://vegandevs.github.io/vegan/reference/decostand.html).

To reconstruct selection from the [GlobalFungi](https://doi.org/10.1038/s41597-020-0567-7) release 5 source tables, place the following files in `local/full/` and set `GPFCO_INPUT=raw` for all stages.

- `GlobalFungi_5_sample_metadata.txt.gz`
- `GlobalFungi_5_species_abundance_ITS1_ITS2.txt.gz`

Raw mode excludes the aggregate sequence column. It requires seven of eight populated fields across six soil variables and the two coordinates. Recorded zeros count as populated. The taxon filter keeps complete binomial labels with positive counts in at least 5% of eligible samples. In the study, the denominator was 4,951 samples before 275 empty rows were excluded. Filtered mode skips this selection. Reapplying it to the deposited rows would change the denominator.

## 02 · Hierarchical clustering and sequential k-means

The script applies [Ward.D2](https://stat.ethz.ch/R-manual/R-devel/library/stats/html/hclust.html) to Euclidean distances between Hellinger profiles. It compares mean [silhouette widths](https://stat.ethz.ch/R-manual/R-devel/library/cluster/html/silhouette.html) for Ward cuts from 2 through 12, using the diagnostic range in the reconstruction records. It selects the first maximum. The Ward centroids initialise [Lloyd refinement](https://stat.ethz.ch/R-manual/R-devel/library/stats/html/kmeans.html). The refined labels are ordered by decreasing group size. The study reported six groups.

The [adjusted Rand index](https://doi.org/10.1007/BF01908075) measures agreement between partitions. [PCA](https://stat.ethz.ch/R-manual/R-devel/library/stats/html/prcomp.html) uses centred, unscaled Hellinger profiles. Stages 03–05 use the same refined partition.

**Stability reconstruction.** The original resampling settings were unavailable. The later analysis record specifies 1,000 draws of all taxon columns with replacement, with seed 20261028 plus the replicate number. Each draw uses the selected number of groups, recomputes relative abundances and Hellinger profiles, omits temporarily empty samples and reruns Ward and Lloyd. Each replicate is compared with the reference partition on common sample IDs. The later record reports a mean refined ARI of 0.502, whereas the manuscript reports 0.40. The two estimates should be distinguished. The script saves both Ward-only and refined statistics and resumes completed draws with matching input and script fingerprints.

## 03 · Diversity within clusters

For each sample, the bias-corrected Chao1 estimate is `S_obs + F1 × (F1 − 1) / (2 × (F2 + 1))`. The singleton and doubleton frequencies come from counts. This equation also covers zero doubletons. [Shannon diversity](https://vegandevs.github.io/vegan/reference/diversity.html) uses natural logarithms and positive proportions. All maps use a common colour scale. Samples without usable coordinates remain in the diversity summaries.

## 04 · Ecological annotation

For each country and habitat (`environment_type`), at least 25 samples from at least three studies are required. The script calculates proportions within each study, includes absent clusters as zeros and gives each study equal weight. Lifestyle profiles use genus matches to the [FungalTraits](https://doi.org/10.1007/s13225-020-00466-2) primary lifestyle field distributed with [microeco](https://rdrr.io/cran/microeco/man/fungi_func_FungalTraits.html). Unassigned taxa remain in the denominator. The script sums proportions within each sample before averaging across samples.

The manuscript specifies [multipatt](https://emf-creaf.github.io/indicspecies/reference/multipatt.html), IndVal.g and Benjamini–Hochberg correction. The script uses pre-Hellinger relative abundances, single-cluster associations, 9,999 unrestricted permutations and seed 123 as explicit reconstruction choices. The original indicator settings could not be fully recovered.

## 05 · Community composition and the environment

Pairwise [PERMANOVA](https://vegandevs.github.io/vegan/reference/adonis.html) and global and pairwise [PERMDISP](https://vegandevs.github.io/vegan/reference/betadisper.html) use Bray–Curtis distances on Hellinger profiles. Each pair gets a new distance matrix and spatial medians. PERMDISP uses the documented seed 123 and 9,999 unrestricted permutations per test. PERMANOVA uses the same settings as a reconstruction choice. The two families of pairwise tests receive separate Benjamini–Hochberg corrections.

The six soil predictors are pH, organic C, total N, total Ca, total P and total K. Both models use the same complete numerical records, centred and scaled without imputation. The study reported 2,107 records. [RDA](https://vegandevs.github.io/vegan/reference/cca.html) uses Hellinger profiles. [capscale](https://vegandevs.github.io/vegan/reference/dbrda.html) retains the real principal-coordinate axes from Bray–Curtis distances on relative abundances. Outputs include adjusted R², variance inflation factors and the marginal F statistic for each predictor.

Run 03 and 04 before 05 to generate `05/cluster_comparison.tsv` and `05/significant_indicators.tsv`. The first file summarises the computed contrasts. The second includes every indicator passing the adjusted 0.05 threshold. [Table 1](../results/table1.pdf) contains the authors’ selected examples. Generated graphics use the analytical quantities described in the article. The exact publication layouts are in [results](../results/).
