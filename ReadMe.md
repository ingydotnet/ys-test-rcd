# YAMLScript Rosetta Code Tester

`ys-test-rcd` runs YAMLScript examples from the
[Rosetta Code Data](https://github.com/acmeism/RosettaCodeData) corpus. It can
execute each example directly with YAMLScript or translate it to Clojure and
run it with Babashka, Glojure, or Jolt.

## Quick Start

Run a small, bounded YAMLScript sample:

```sh
make run count=5 timeout=5 head=50
```

Compare multiple runtimes:

```sh
make run bb=1 glj=1 jolt=1 count=10
```

The first run calls `make deps`. This downloads a shallow copy of the Rosetta
Code corpus into `rcd/` and installs versioned local copies of YAMLScript,
Babashka, Glojure, and Jolt under `.cache/local/`. These files and other test
outputs are ignored by Git. The tracked `skip` file lists corpus programs that
the runner excludes.

## Options

- YAMLScript always runs first and provides the baseline output.
- `--bb`, `--glj`, and `--jolt` select comparison dialects.
- `--count=N` limits the number of examples (default: `999999`).
- `--timeout=N` limits each run to N seconds (default: `5`).
- `--head=N` limits captured output to N lines (default: `50`).
- `--prog=NAME` runs only YAMLScript files with that exact filename.
- `--shuffle` randomizes example order; otherwise tasks are sorted.

Each comparison reports `same`, `different`, `timed out`, or `error`, followed
by the dialect's elapsed execution time. Output equality is based on the lines
captured within the `head` limit. For each task, the complete report appears
first, followed by the YAMLScript baseline output. Dialect output is shown only
when it differs from the baseline or the dialect errors.

The `make run` target accepts comparison switches as `bb=1`, `glj=1`, and
`jolt=1`. Use `count=N`, `timeout=N`, and `head=N` for numeric limits, and
`prog=NAME` to select an exact filename. Set `shuffle=1` to randomize task
order. For example:

```sh
make run bb=1 count=10 shuffle=1 timeout=10
make run prog=levenshtein-distance.ys
```

## Development

Provision the corpus and all supported tools with:

```sh
make deps
```

Use `make rcd` or `make tools` to provision only that dependency group.

Check shell syntax and run a focused smoke test before submitting changes:

```sh
bash -n ys-test-rcd
make run count=3 timeout=5 head=20
```

Cleanup is tiered so expensive downloads can be retained:

```sh
make clean      # Remove generated test outputs; keep rcd/ and .cache/
make realclean  # Also remove rcd/
make distclean  # Also remove the Makes .cache/
```

Rosetta Code samples are third-party programs. Use a disposable environment
for broad runs: the timeout limits execution time, but does not sandbox file or
network access.

See [AGENTS.md](AGENTS.md) for contributor conventions.
