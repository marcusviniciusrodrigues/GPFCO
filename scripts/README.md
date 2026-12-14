# Analysis scripts

[Set up R](../environment/README.md), then run the scripts in order from the repository root using the [filtered GlobalFungi 5 data](../data/). Outputs go to `work/filtered/reference/`.

1. [Preprocessing](01_preprocessing.R) matches samples by ID and calculates relative abundances and Hellinger profiles.
2. [Clustering](02_clustering_stability.R) applies Ward clustering and k-means, then assesses stability by resampling taxa.
3. [Diversity](03_alpha_diversity.R) estimates Chao1 richness and maps Shannon diversity.
4. [Ecological annotation](04_ecological_annotation.R) identifies indicator taxa and compares geographic, habitat and lifestyle profiles.
5. [Community composition](05_composition_environment.R) compares clusters and assesses associations with soil properties.

We reconstructed the resampling procedure and some settings for indicator analysis and PERMANOVA. The earlier reconstruction yielded a mean ARI of 0.502 across 1,000 resamples, compared with 0.40 in the manuscript.
