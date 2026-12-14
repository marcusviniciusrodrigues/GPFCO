# Script documentation template

Use the following comment block at the start of each R or Python script. Replace every bracketed field. All documentation and comments should be in English.

```text
# GPFCO | [stage number and human-readable title]
# Manuscript: [Methods subsection and figure or table]
# Purpose: [scientific question and scope]
# Authors: [actual contributors to this script]
# Method: [reference DOI, function, package version and documentation URL]
# Inputs: [relative paths, ID fields, row grain, units and transformation]
# Assumptions: [missing values, exclusions and minimum sample size]
# Parameters: [configuration keys, deviations from defaults and rationale]
# Randomness: [seed, generator, permutations or deterministic procedure]
# Run: [tested command from the repository root]
# Outputs: [paths, column meanings, units and expected checks]
# Example limits: [conditions that prevent a valid subset run]
# Provenance: [manifest entry and environment record]
# Reuse: [applicable licence or terms once confirmed]
```

## Comments that explain decisions

```text
# Recorded zeros are measurements. Count only missing metadata fields.
# Use counts for Chao1 because singletons and doubletons depend on counts.
# Average study proportions so a large study cannot dominate the summary.
# Use the same complete cases for both ordinations to make their fits comparable.
```

Use descriptive function names and explicit arguments. Keep validation separate from plotting. Document returned objects, expected shapes and error conditions. Explain departures from the source method next to the relevant operation. Never silently change a threshold to obtain a result.
