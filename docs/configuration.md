# Configuration

The cops are configured in `.rubocop.yml`, as any RuboCop cops are. The names, options, and defaults of each cop are in [Cops](cops.md).

## Enabling and Disabling Cops

The cops that prevent a security or correctness problem are enabled by default. The cops for house style, and for project setups that not every repository has, are disabled. Enable them one by one, and disable a default cop the same way:

```yaml
GitHubActions/MatrixEntry:
  Enabled: true

GitHubActions/PinnedActions:
  Enabled: false
```

To disable a cop for one place, add a comment on the line, or on its own line to cover the lines after it until `# rubocop:enable`:

```yaml
jobs:
  test: # rubocop:disable GitHubActions/ExplicitPermissions
```

## Choosing the Files

The plugin inspects `.github/workflows/*.yml` and `.github/workflows/*.yaml` at any depth, and only the files that have a `jobs` mapping. Change the files with `Include` in the `GitHubActions` department:

```yaml
GitHubActions:
  Include:
    - '.github/workflows/*.yml'
    - 'ci/*.yml'
```

Exclude files from RuboCop as a whole with `AllCops/Exclude`, or from one cop with its `Exclude`:

```yaml
GitHubActions/Concurrency:
  Exclude:
    - '.github/workflows/release.yml'
```

## Cop Options

Some cops take options, such as `AllowedActions` for `PinnedActions`, `AllowedKeys` for `UnknownKeys`, and `Labels` and `AdditionalLabels` for `RunnerLabels`. They are described with each cop. Lists replace the default list, so repeat the defaults you want to keep. YAML reads the bare words `on`, `off`, `yes`, and `no` as booleans, so quote them in lists.
