# Method references

These links help contributors document implementations. The study manuscript defines the analysis choices. Record the exact package version, function and non-default arguments in each script. These documentation links do not establish which implementation the authors used.

| Stage | Documentation |
|---|---|
| 01 · Inputs and transformations | [GlobalFungi](https://globalfungi.com/) · [database paper](https://doi.org/10.1038/s41597-020-0567-7) · [Hellinger transformation](https://vegandevs.github.io/vegan/reference/decostand.html) |
| 02 · Partition and validation | [hclust](https://stat.ethz.ch/R-manual/R-devel/library/stats/html/hclust.html) · [kmeans](https://stat.ethz.ch/R-manual/R-devel/library/stats/html/kmeans.html) · [silhouette](https://stat.ethz.ch/R-manual/R-devel/library/cluster/html/silhouette.html) · [adjusted Rand index](https://mclust-org.github.io/mclust/reference/adjustedRandIndex.html) · [PCA](https://stat.ethz.ch/R-manual/R-devel/library/stats/html/prcomp.html) |
| 03 · Diversity | [Richness estimators](https://vegandevs.github.io/vegan/reference/specpool.html) · [Shannon diversity](https://vegandevs.github.io/vegan/reference/diversity.html) |
| 04 · Ecological interpretation | [FungalTraits](https://doi.org/10.1007/s13225-020-00466-2) · [microeco](https://chiliubio.github.io/microeco/) · [multipatt and IndVal.g](https://emf-creaf.github.io/indicspecies/reference/multipatt.html) |
| 05 · Composition and soil | [Bray–Curtis](https://vegandevs.github.io/vegan/reference/vegdist.html) · [PERMANOVA](https://vegandevs.github.io/vegan/reference/adonis.html) · [dispersion](https://vegandevs.github.io/vegan/reference/betadisper.html) · [RDA](https://vegandevs.github.io/vegan/reference/cca.html) · [db-RDA and capscale](https://vegandevs.github.io/vegan/reference/dbrda.html) |

Check the bias-corrected Chao1 expression against Methods 3.3, especially when doubletons are present. Verify that installed package defaults match the manuscript. Cite the source of any resampling procedure, mapping library or additional method when the original scripts are added.
