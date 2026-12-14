# Preparing GPFCO for reuse

## Add a stage

1. Place one implementation per Methods subsection in [scripts/](scripts/README.md). Use the numbered stem and the original language extension.
2. Describe the purpose, inputs, outputs, parameters and assumptions at the top of each script. Write all comments, docstrings, messages and user documentation in English. Explain scientific choices and cite the versioned documentation for the functions actually used.
3. Use repository-relative paths from [workflow.json](config/workflow.json). Keep data loading, validation, analysis and export in small functions. Avoid interactive prompts, global working-directory changes and silent package installation.
4. Save generated files by dataset mode and run. Report skipped analyses and their reasons. Keep the example isolated from full runs.
5. Record the actual runtime, dependencies and invocation. Update the execution guide once a clean run succeeds.

## FAIR release review

| Principle | Evidence to provide before release |
|---|---|
| Findable | Confirm author credits and keywords in CITATION.cff. Tag a version and add persistent identifiers when assigned. |
| Accessible | Link the original sources and explain access conditions, omissions and how to obtain each permitted input. Verify the intended audience can open the release. |
| Interoperable | Keep the two GlobalFungi input tables compressed. Document field names, units, missing values and how the sample identifiers match. Use UTF-8 TSV for derived tables. |
| Reusable | Describe subset selection and provenance, record SHA-256 checksums, preserve dependency versions and document tested commands, expected outputs and limitations. |

## Before changing visibility

- [ ] Verify rights and attribution for each source and choose separate reuse terms for original code and shared data where appropriate.
- [ ] Check the files **and Git history** for full inputs, restricted coordinates, credentials, private paths and unreviewed output. Browser uploads bypass local ignore rules.
- [ ] Record the source release, subset selection and SHA-256 checksums in the release notes. Confirm matching sample keys and report omitted rows, taxa and fields.
- [ ] Test the documented example from a fresh clone. Record which stages run and which require fuller inputs. Check the figure and table mapping.
- [ ] Verify that citations, dependency records and documentation match the release. Update the preparation notice in README.md.

The [FAIR principles](https://www.go-fair.org/fair-principles/) guide this checklist. Documentation alone does not establish that a release is reproducible.
