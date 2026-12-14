# R environment

Install [R 4.6.1](https://cran.r-project.org/) with the recommended packages. From the repository root, run once with internet access.

```sh
Rscript --vanilla environment/setup.R
```

[setup.R](setup.R) restores the package versions in [renv.lock](renv.lock) under `work/library/`. Run the [five analysis scripts](../scripts/) in order. Each loads [runtime.R](runtime.R) automatically.

| Setting | Default | Use |
|---|---|---|
| `GPFCO_INPUT` | `filtered` | Use the tables in `data/` or set `raw` for full tables in `local/full/`. |
| `GPFCO_RUN` | `reference` | Choose a new name to preserve previous results. |
| `GPFCO_BOOT` | `1000` | Number of taxon resamples in stage 02. |

We reconstructed the package versions from local records. A clean installation and a full run remain untested.
