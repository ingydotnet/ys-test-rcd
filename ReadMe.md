# YAMLScript Rosetta Code Tester

`ys-test-rcd` is a YAMLScript runner for examples from the
[Rosetta Code Data](https://github.com/acmeism/RosettaCodeData) corpus. It can
execute each example directly with YAMLScript or translate it to Clojure and
run it with Babashka, Glojure, or Jolt. It can also use Gloat to compile native
executables backed by Glojure or lower-vm.

## Quick Start

Run a small, bounded YAMLScript sample:

```sh
make run count=5 timeout=5 head=50
```

Compare multiple runtimes:

```sh
make run bb=1 glj=1 jolt=1 count=10
```

Compile and compare Gloat variants for one program:

```sh
make run glo=1 glop=1 lgvm=1 lglvm=1 rcd=yellowstone-sequence.ys
```

The first run calls `make deps`. This downloads a shallow copy of the Rosetta
Code corpus into `rcd/` and installs versioned local copies of YAMLScript,
Babashka, Glojure, Jolt, and Gloat under `.cache/local/`. These files and other
test outputs are ignored by Git. The tracked `skip` file lists corpus programs
that the runner excludes, one exact `.ys` basename per line.

At startup, the runner prints the version and resolved executable path for each
selected runtime. Native modes report Gloat and their compiler engine (`glj`
for `glo`/`glop`, `lg` for `lgvm`/`lglvm`).

## Arguments

- YAMLScript always runs first and provides the baseline output.
- `bb=1`, `glj=1`, and `jolt=1` select comparison dialects.
- `glo=1`, `glop=1`, `lgvm=1`, and `lglvm=1` select native modes.
- `count=N` limits the number of examples (default: `999999`).
- `timeout=N` limits each run to N seconds (default: `5`).
- `head=N` limits captured output to N lines (default: `50`).
- `rcd=NAME` runs only corpus files with that exact filename.
- `file=PATH` runs one YAMLScript file at any local path.
- `show=1` displays captured baseline and relevant dialect output.
- `hide=1` suppresses output, overriding selection or `show=1`.
- `shuffle=1` randomizes examples; otherwise tasks are sorted.

These arguments work with both `make run` and direct execution, for example
`./ys-test-rcd bb=1 count=5`.

Each comparison reports `same`, `different`, `timed out`, or `error`. A
baseline-only report shows elapsed time. When any comparison strategy is
selected, the report separates `runtime` from `compile`; Gloat strategies also
show binary size in decimal `MB`, rounded to two places. Interpreted strategies
leave `MB` blank. If compilation fails, `runtime` is blank because the dialect
never ran, while the failed compilation duration remains visible. Output
equality is based on the lines captured within the `head` limit. Broad runs
hide captured output and error details by default. Use `show=1` to display the
YAMLScript baseline followed by output from dialects that differ or error.
Selecting `rcd=NAME` or `file=PATH` enables this detailed output automatically.
These explicit selectors ignore `count=N` and `shuffle=1`; exact corpus-name
matches remain sorted. Use `hide=1` to suppress their output; it takes
precedence over `show=1`. On a terminal, error times are shown in red and
timeout times in yellow; redirected output contains no ANSI color codes.

The runner implements selection, comparison, timing, and reporting in
YAMLScript. External tools are launched directly as argument vectors through
the YAMLScript process API; it does not use shell command strings for logic.

The `make run` target accepts comparison switches as `bb=1`, `glj=1`,
`jolt=1`, `glo=1`, `glop=1`, `lgvm=1`, and `lglvm=1`. The `glo` name selects
a Gloat `-Eglj` binary, while `glop` adds `-Xprune`; interpreted Glojure remains
`glj=1`. Babashka and Jolt translations are written to `bb/NAME.clj` and
`jolt/NAME.clj`. Native outputs are written to `glo/NAME`, `glop/NAME`,
`lgvm/NAME`, and `lglvm/NAME`. Use `count=N`, `timeout=N`, and `head=N` for
numeric limits, `rcd=NAME` to select an exact corpus filename, and `file=PATH`
to run any local YAMLScript file. Set `show=1` to display captured output and
`shuffle=1` to randomize task order. For example:

```sh
# Report only; hide captured output and errors
make run bb=1 count=10 shuffle=1 timeout=10

# Show baseline output plus differing or failed dialect output
make run bb=1 show=1 count=10

# Selecting one program enables detailed output automatically
make run rcd=levenshtein-distance.ys

# Run a YAMLScript file outside the corpus
make run bb=1 file=examples/demo.ys

# Select one corpus program but print only its report
make run glop=1 rcd=strange-numbers.ys hide=1
```

## Development

Provision the corpus and all supported tools with:

```sh
make deps
```

Use `make rcd` or `make tools` to provision only that dependency group.

Compile the YAMLScript source and run a focused smoke test before submitting:

```sh
.cache/local/bin/ys -c ys-test-rcd >/dev/null
make run count=3 timeout=5 head=20
```

Cleanup is tiered so expensive downloads can be retained:

```sh
make clean      # Remove test outputs; keep binaries, rcd/, and .cache/
make realclean  # Also remove native binaries; keep rcd/ and .cache/
make distclean  # Additionally remove rcd/ and the Makes .cache/
```

Rosetta Code samples are third-party programs. Use a disposable environment
for broad runs: the timeout limits execution time, but does not sandbox file or
network access.

See [AGENTS.md](AGENTS.md) for contributor conventions.
