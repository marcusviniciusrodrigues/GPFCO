# GPFCO

*Global patterns of fungal community organization along a compositional continuum*

![Five stages of the GlobalFungi analysis, from filtering 4,676 samples and 474 taxa to comparing six overlapping fungal assemblages and their associations with soil properties.](graphical-abstract.png)

We compared six overlapping fungal assemblages across 4,676 samples, examining diversity, geographic distribution, habitats, indicator taxa, inferred lifestyles and associations with soil properties.

## Repository

- [Data](data/) — Filtered GlobalFungi 5 metadata and sequence counts for 474 fungal taxa.
- [Environment](environment/) — R 4.6.1 setup and package versions.
- [Scripts](scripts/) — Five R scripts, from preprocessing to soil analyses.
- [Results](results/) — Figures 1–5 and the cross-comparison table (Table 1).
- [Documentation](docs/references.md) — Method references for each step.
- [Configuration](config/workflow.json) — Earlier GlobalFungi 6 settings, unused by the current scripts.

## Run the analysis

From the repository root, run `Rscript --vanilla environment/setup.R`, then run scripts 01–05 in order. Outputs go to `work/filtered/reference/`.

[Cite this repository](CITATION.cff) and [GlobalFungi](https://globalfungi.com/) separately.
