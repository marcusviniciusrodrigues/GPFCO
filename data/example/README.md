# Partial processed dataset

**Awaiting author-supplied files.** Only a subset of the processed GlobalFungi records is planned. It illustrates the data layout and selected analyses. It cannot establish the prevalence, cluster frequencies, statistical significance or environmental effects reported for the full study.

## Expected files

| Relative path here | Grain | Contents |
|---|---|---|
| `counts.tsv` | One row per sample | First column `sample_id`, then one column per retained binomial taxon with absolute sequence counts |
| `environment.tsv` | One row per sample | Sample ID and the six soil variables |
| `coordinates.tsv` | One row per sample | Sample ID, latitude and longitude where redistribution permits |
| `context.tsv` | One row per sample | Sample ID, study ID, country, habitat and sample type |

These are proposed exchange names. Map original columns explicitly in the [dictionary](../dictionary.tsv). Use tab-delimited UTF-8 text with a header, a decimal point and `NA` for missing metadata. Preserve zero measurements. Keep identifiers as strings. Each included table must have unique, non-empty sample IDs and the same set of keys. Align by ID before computing statistics.

## Document the selection

Before release, describe the source snapshot, eligible population, sampling rule, strata and seed where applicable. Record the retained numbers of samples, studies and taxa, selection biases, redactions and the processing stage. Explain whether taxa were also subsampled. A subset chosen for illustration may not be statistically representative.

Add one row per released file to the [manifest](../manifest.tsv), including the exact checksum of its committed bytes, provenance, source version and reuse conditions. Confirm the original units of soil measurements. Withhold restricted fields and describe any precision changes. If coordinates cannot be shared, document the omission and skip mapping.

## Entry point

The intended subset contains filtered counts, so the first operation is validation and transformation in stage 01. The subset cannot recreate the original filtering decisions. A relative-abundance table alone is insufficient for Chao1. If a method lacks enough samples, studies, taxa or complete records, report it as skipped. Keep the published thresholds unchanged for study comparisons.

The full inputs belong outside version control. The original source is [GlobalFungi](https://globalfungi.com/). Record the specific release used rather than assuming a current download is equivalent.
