```@meta
CurrentModule = TimetableSolver
```

# TimetableSolver

Documentation for [TimetableSolver](https://github.com/Sushant-Padha/TimetableSolver.jl).

- [Tutorial](./tutorial): A simple tutorial to create a full model.
- [How-To](./how_to): A quick and simple way to get started.
- [Explanation](./explanation): Explanation of some of the internal code.
- [Reference](./reference/index): Source code docs.

## Main API

- Use `using TimetableSolver, TimetableSolver.Solving` to access the main solving interface.
- The main entry point is `Solving.solve!(schedule; solver=:GLPK, fairness=false, timeout=Inf)`.
- See the [Solving Reference](./reference/solving) for all available functions.