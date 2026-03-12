# PLANS

## Build Status

The package is no longer at pure scaffold stage. The following work is already
present in the repository:

- package structure and entrypoint
- shared benchmark parameter types and result containers
- common step-input definition
- five governor model implementations (`M1` to `M5`)
- single-model and all-model simulation runners
- step-response metrics and benchmark summary table generation
- benchmark table export to CSV and Markdown
- smoke tests for models, metrics, and artifact export
- a runnable benchmark script (`scripts/run_benchmark.jl`)

## Milestones

1. scaffold package
   Status: completed
2. implement models
   Status: completed
3. implement benchmark runner
   Status: completed
4. implement metrics
   Status: completed
5. implement plotting
   Status: completed
6. export tables and figures
   Status: in_progress
7. add tests
   Status: in_progress
8. finalize docs and paper integration
   Status: in_progress

## Remaining Gaps

### Plotting and figure export

- `src/plotting.jl` now provides a lightweight SVG plotting path without adding
  an external plotting dependency
- `scripts/make_figures.jl` and `scripts/export_results.jl` have been wired to
  the implemented plotting functions
- end-to-end runtime verification is still pending because Julia commands are
  timing out in this environment
- table export now runs far enough to create `results/tables/benchmark_metrics.csv`
- SVG figure generation has not yet been confirmed by a completed benchmark run

### Results workflow

- `scripts/export_results.jl` now targets both table and figure export
- artifact export should now cover CSV, Markdown, and SVG outputs, but the full
  workflow still needs a completed runtime verification pass
- the LaTeX paper has not yet been wired to generated package outputs

### Verification

- tests exist, but a full `Pkg.test()` confirmation was not completed in this
  environment
- current tests are smoke-level; they do not yet validate numerical behavior,
  plotting outputs, or regression baselines

### Paper integration

- the manuscript still contains expected-result prose rather than computed
  figures and tables
- some manuscript language still describes the implementation as planned rather
  than partially completed

## Completion Plan

### Phase 1: stabilize the current Julia package

1. Confirm the new SVG plotting path completes successfully in a full Julia
   run.
2. Verify stable figure filenames under `results/figures/`.
3. Inspect the generated SVGs for labeling and paper quality.

### Phase 2: strengthen verification

1. Run `julia --project=. -e "using Pkg; Pkg.test()"` successfully.
2. Add tests that verify:
   - all plotting functions return/save outputs without error
   - exported files are created at stable paths
   - metric values remain within expected ranges for the default benchmark
3. Add one regression-oriented fixture or checksum strategy for benchmark
   tables.

### Phase 3: connect the package to the manuscript

1. Replace planning-only wording in the paper with implementation-status
   wording where applicable.
2. Run the benchmark and generate the first paper-facing tables and figures.
3. Insert those outputs into the LaTeX manuscript with stable filenames.
4. Replace expected-result sections with measured observations from Julia runs.

### Phase 4: extend beyond the first benchmark pass

1. Add the advanced analysis workflows described in the paper:
   - eigenvalue analysis
   - bifurcation analysis
   - sensitivity studies
   - Trollheim / ModelingToolkit integration
2. Expand documentation so the package supports both benchmark reproduction and
   paper maintenance.

## Immediate Next Actions

- finish runtime verification for the new plotting/export path
- confirm SVG figure generation under `results/figures/`
- get `Pkg.test()` to pass end-to-end
- generate the first real benchmark artifacts for the paper
