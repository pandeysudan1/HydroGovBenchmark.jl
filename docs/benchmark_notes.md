# Benchmark Notes

## Objective

Create a controlled benchmark for five hydro governor model families under a
common speed-error step experiment.

## Status

The first benchmark pass is partially implemented:

- common parameters and result types exist
- all five governor families can be simulated on the same step experiment
- scalar metrics can be computed and exported as tables

The main remaining work is:

- complete runtime verification of plotting and figure export
- strengthen tests beyond smoke coverage
- connect generated tables and figures to the LaTeX manuscript
- add the advanced analyses described in the paper
