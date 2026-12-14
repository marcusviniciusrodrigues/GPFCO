# Analysis scripts

[Set up R](../environment/README.md), then run the scripts in order from the repository root using the [filtered GlobalFungi 5 data](../data/).

1. [Preprocessing](01_preprocessing.R) matches samples by ID and calculates relative abundances and Hellinger profiles.
2. [Clustering](02_clustering_stability.R) applies Ward clustering and k-means, then assesses stability by resampling taxa.
3. [Diversity](03_alpha_diversity.R) estimates Chao1 richness and maps Shannon diversity.
4. [Ecological annotation](04_ecological_annotation.R) identifies indicator taxa and compares geographic, habitat and lifestyle profiles.
5. [Community composition](05_composition_environment.R) compares clusters and assesses associations with soil properties.
