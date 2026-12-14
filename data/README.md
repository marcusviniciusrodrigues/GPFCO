# GlobalFungi 5 data

Both tables contain the same 4,676 samples retained in the study. Use `sample_ID` to match rows across the two files.

- [**Sample metadata**](GlobalFungi_5_sample_metadata_filtered.txt.gz) records the source study, sampling location, sample type, habitat and soil properties for each sample. `NA` indicates a missing value.
- [**Species abundance**](GlobalFungi_5_species_abundance_ITS1_ITS2_filtered.txt.gz) gives the combined ITS1 and ITS2 sequence counts for 474 fungal taxa, with one row per sample and one column per taxon. These counts precede conversion to relative abundance and the Hellinger transformation.
