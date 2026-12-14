# Computing environment

The manuscript reports R 4.6.1 and Python 3.14.5. The five scripts in this repository implement the analysis in **R 4.6.1**. They have no Python dependency. This directory describes the reconstructed R environment.

## Setup

Install [R](https://cran.r-project.org/) with the recommended packages and make `Rscript` available on your command line. From the repository root, run the following command once with internet access.

```sh
Rscript --vanilla environment/setup.R
```

[setup.R](setup.R) bootstraps [renv](https://rstudio.github.io/renv/reference/restore.html) from CRAN and restores [renv.lock](renv.lock) into `work/library/<platform>/<R version>/`. The lock records versions reconstructed from local package metadata, including required dependencies. The bootstrap tool itself is installed separately. No global installation of the analysis packages is required.

Archived package versions may require source compilation. Windows users may need the matching [Rtools](https://cran.r-project.org/bin/windows/Rtools/) release. macOS and Linux users may need a compiler toolchain and the system libraries required by CRAN packages. Run the scripts on a system where the relevant native libraries are permitted to load.

## Direct dependencies

| Package | Version | Role |
|---|---|---|
| digest | 0.6.39 | SHA-256 file records and input fingerprints |
| cluster | 2.1.8.2 | Mean silhouette widths |
| Matrix | 1.7-5 | Sparse cross-products during taxon resampling |
| maps | 3.4.3 | World outlines for sample maps |
| microeco | 2.3.0 | FungalTraits 1.2 genus and primary lifestyle lookup |
| indicspecies | 1.8.0 | IndVal.g associations via multipatt |
| permute | 0.9-10 | Permutation design for indicators |
| vegan | 2.7-6 | Bray–Curtis, PERMANOVA, PERMDISP, RDA and capscale |

## Running the workflow

Follow the [five numbered commands](../scripts/README.md) from the repository root. [runtime.R](runtime.R) supplies shared paths, random-number settings, provenance and output functions. The analysis scripts never install packages.

| Environment variable | Default | Meaning |
|---|---|---|
| `GPFCO_INPUT` | `filtered` | Use the deposited tables. Set to `raw` for the two complete GlobalFungi 5 files in `local/full/`. |
| `GPFCO_RUN` | `reference` | Name of the run. Use letters, digits, underscores or hyphens, beginning with a letter or digit. |
| `GPFCO_BOOT` | `1000` | Number of taxon draws in the later stability reconstruction. A smaller run estimates a different Monte Carlo sample. |

Set variables in the same shell for every stage. For example, to keep a second filtered run separate, use `$env:GPFCO_RUN = "second"` in PowerShell or `export GPFCO_RUN=second` in a POSIX shell. Choose a new run name whenever inputs or analysis settings change. Running a stage again under the same name replaces its summaries.

Each stage writes to `work/<input>/<run>/<stage>/`. The default path begins at `work/filtered/reference/`. Each completed stage records relative paths and SHA-256 hashes in `sources.tsv`, loaded package versions in `versions.tsv`, and execution details in `run.txt`. A Git revision is recorded when available. Tables use UTF-8, tab delimiters and `NA` for missing values. RDS files preserve matrices and fitted objects between stages.

## Reproducibility status

These scripts and the dependency lock were prepared from the manuscript, analysis files and package metadata. A clean restore and an end-to-end execution have not been performed. The [analysis notes](../scripts/README.md) distinguish documented settings from reconstruction choices.
