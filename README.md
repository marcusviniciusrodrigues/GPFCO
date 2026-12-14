# GPFCO

**Global Patterns of Fungal Community Organization**

Research materials for *Global patterns of fungal community organization along a compositional continuum*.

How do fungal communities vary across terrestrial habitats? This study uses GlobalFungi data to examine whether recurrent assemblages form discrete groups or overlap along a compositional continuum. It compares diversity, geographic and habitat distributions, assigned lifestyles and indicator taxa, then assesses how much variation in composition is associated with soil properties.

> **In preparation.** This repository currently contains documentation and templates. The authors will add the analysis scripts and a matching subset of the two GlobalFungi 6 tables. The complete study dataset is excluded. The example will illustrate selected procedures and cannot reproduce the full study estimates.

## Explore the workflow

| Methods | Planned script in [scripts/](scripts/) | Main products |
|---|---|---|
| 3.1 | `01_preprocessing` | Aligned counts, relative abundances, Hellinger matrix and metadata |
| 3.2 | `02_clustering_stability` | Ward and refined assignments, silhouette, ARI, PCA and taxon resampling |
| 3.3 | `03_alpha_diversity` | Chao1 richness and Shannon diversity · Figures 1–2 |
| 3.4 | `04_ecological_annotation` | Geographic and habitat profiles, lifestyles and indicators · Figures 3–4 |
| 3.5 | `05_composition_environment` | PERMANOVA, PERMDISP, RDA and db-RDA · Figure 5A–B |

Use one script per row. The filenames above omit the extension until the authors add the original R or Python implementation. Table 1 combines results from stages 02–05.

## GlobalFungi 6 inputs

The `data/` directory is reserved for two gzip-compressed text files from [GlobalFungi](https://globalfungi.com/).

| Input | Path |
|---|---|
| Sample metadata | `data/GlobalFungi_6_sample_metadata.txt.gz` |
| Species abundances from ITS1 and ITS2 | `data/GlobalFungi_6_species_abundance_ITS1_ITS2.txt.gz` |

Keep the same sample identifiers in both files. Stage 01 links records by sample ID. Write intermediate files to `work/` and generated outputs to `results/`.

## Where to start

- **Trace a result** — see the [analysis sequence](scripts/README.md) and [output map](results/README.md). The [configuration](config/workflow.json) records paths and study settings.
- **Adapt a method** — consult the [method references](docs/references.md) and [environment notes](environment/README.md).
- **Prepare a release** — follow the [contribution and release checklist](CONTRIBUTING.md).

## Citation and reuse

See [CITATION.cff](CITATION.cff) for the study authors and repository citation. Cite the source data and software used in your analysis separately. When reporting a run, include the commit identifier and state whether it used the example or the full study inputs.

The authors have yet to select redistribution terms for their code and example files. Third-party resources retain their own terms.
