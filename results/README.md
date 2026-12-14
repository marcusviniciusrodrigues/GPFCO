# Output map

Each run writes to `results/<mode>/<run_id>/`, where mode is `example` or `full`. Use a unique run ID. Keep intermediate matrices in `work/<mode>/`. Only this guide is tracked under results.

| Manuscript item | Source stages | Suggested run-relative output |
|---|---|---|
| Figure 1 · Chao1 richness | 02, 03 | `figures/figure1.pdf` |
| Figure 2 · Shannon diversity maps | 01, 02, 03 | `figures/figure2.pdf` |
| Figure 3 · Countries and habitats | 02, 04 | `figures/figure3.pdf` |
| Figure 4 · Assigned lifestyles | 02, 04 | `figures/figure4.pdf` |
| Figure 5 · PERMANOVA (A) and PERMDISP (B) | 02, 05 | `figures/figure5.pdf` |
| Table 1 · Comparison of assemblages | 02–05 | `tables/table1.tsv` |
| Model summaries and diagnostics | 05 | `tables/ordination.tsv` |
| Run metadata, exclusions and warnings | All | `logs/run.json` |

Export a machine-readable table behind each plot. Preserve sample and cluster identifiers where authorised. Document how estimates and adjusted probabilities were derived. For an example run, label every output as a subset result and record omissions. Avoid comparing numerical cluster labels across independently fitted partitions without checking correspondence.
