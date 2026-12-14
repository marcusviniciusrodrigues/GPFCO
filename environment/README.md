# Computing environment

The manuscript reports **R 4.6.1** and **Python 3.14.5**. These versions describe the study environment. No dependencies have yet been reconstructed or installed from this repository.

When adding the original scripts, record only dependencies actually used. Include the exact versions, installation sources and a tested installation command. Keep the environment itself outside Git.

| Planned record | What to provide |
|---|---|
| `environment/renv.lock` | R dependency snapshot if using renv. Document how to restore this path from the project root. |
| `environment/requirements.txt` | Pinned Python packages for the workflow, or document the actual lock format used. |
| `environment/runtime.md` | Operating system, system libraries, setup commands and tested invocation for each stage. |

For a reference run, record the Git revision, input checksums, configuration, seed settings, package versions, date and any skipped steps. Remove local usernames, credentials and absolute paths before sharing logs.
