# Cops

All cops are in the `GitHubActions` department. They inspect workflows only, which are YAML files with a `jobs` mapping.

## GitHubActions/ExplicitPermissions

Enabled by default. Requires `permissions` on the workflow, or on every job, so that the token is never implicitly broad. An offense is reported at the key of each job without permissions.

```yaml
# bad
jobs:
  test:
    runs-on: ubuntu-latest

# good
permissions:
  contents: read
jobs:
  test:
    runs-on: ubuntu-latest
```

## GitHubActions/JobTimeout

Enabled by default. Requires `timeout-minutes` on every job, so that a hung job does not run for six hours. Jobs that call a reusable workflow with `uses` are skipped, because GitHub does not allow a timeout on them.

```yaml
# bad
jobs:
  test:
    runs-on: ubuntu-latest

# good
jobs:
  test:
    runs-on: ubuntu-latest
    timeout-minutes: 15
```

## GitHubActions/Concurrency

Enabled by default. Requires a workflow-level `concurrency` group, so that superseded runs do not pile up. The offense is reported at the `jobs` key.

```yaml
# bad
jobs:
  test:
    runs-on: ubuntu-latest

# good
concurrency:
  group: ${{ github.workflow }}-${{ github.ref }}
jobs:
  test:
    runs-on: ubuntu-latest
```
