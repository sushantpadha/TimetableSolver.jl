# TimetableSolver.jl

[![Stable](https://img.shields.io/badge/docs-stable-blue.svg)](https://Sushant-Padha.github.io/TimetableSolver.jl/stable)
[![Dev](https://img.shields.io/badge/docs-dev-blue.svg)](https://Sushant-Padha.github.io/TimetableSolver.jl/dev)
[![Build Status](https://github.com/Sushant-Padha/TimetableSolver.jl/actions/workflows/CI.yml/badge.svg?branch=master)](https://github.com/Sushant-Padha/TimetableSolver.jl/actions/workflows/CI.yml?query=branch%3Amaster)
[![Code Style: Blue](https://img.shields.io/badge/code%20style-blue-4495d1.svg)](https://github.com/invenia/BlueStyle)


Julia package to create a timetable schedule, using [ConstraintSolver.jl](https://github.com/Wikunia/ConstraintSolver.jl) and [JuMP](https://github.com/jump-dev/JuMP.jl).

## Installation

Run the Julia REPL and run

```
] add TimetableSolver
```

## Usage

Use the package with:
```
using TimetableSolver
```
Now, everything defined in the package will available to use which can be used to model the data.

Read the [docs](https://sushant-padha.github.io/TimetableSolver.jl/stable).

## Development

For formatting, run the following in a Julia REPL after moving into project directory
```julia
using Pkg
Pkg.add("JuliaFormatter")
using JuliaFormatter
format(".")
```

## Changes

1. Added "fairness constraint" - to minimize maximum deviation in the teacher workload - a form of *minimax optimization* 
2. Replaced `ConstraintSolver.jl` :( with `GLPK` solver to allow for minimizing over more complex (mixed) linear constraints
3. Refactored code to create separate submodules for solving and encoding
4. Added more examples

## TODO

1. Shift to a more capable solver to implement more complex constraints - adding soft penalties to undesirable situations (back to back classes for a teacher, etc), adding convex constraints such as minimizing teacher workload variance (currently CPLEX and Gurobi are options but harder to integrate in code)
