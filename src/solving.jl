module Solving

using JuMP
using DataStructures: OrderedDict
using ..Encoding: VariableData
using ..TimetableSolver: Schedule, modify!
using GLPK
# using CPLEX

export get_model, get_solution, convertsolution, applysolution!, solve!

# -------------------
# Constraint Registry
# -------------------
const CONSTRAINT_BUILDERS = Vector{Function}()

function register_constraint!(f::Function)
    return push!(CONSTRAINT_BUILDERS, f)
end

function define_constraints!(m, modelvars, vardata; fairness::Bool=false)
    for f in CONSTRAINT_BUILDERS
        f(m, modelvars, vardata)
    end
    if fairness
        fairness_objective!(m, modelvars, vardata)
    end
end

# -------------------
# Variables
# -------------------
function define_variables!(m::Model, vardata::VariableData)
    modelvars = OrderedDict{Int,VariableRef}()
    for (symbol, symbolmap) in vardata.divvarval_maps
        for (div, (vars, vals)) in symbolmap
            # The range of values is now specified directly on the variable
            varrefs = @variable(
                m,
                [vars],
                integer=true,
                lower_bound=minimum(vals),
                upper_bound=maximum(vals)
            )
            for v in vars
                ref = varrefs[v]
                set_name(ref, vardata.varmap[v])
                modelvars[v] = ref
            end
        end
    end
    return modelvars
end

# -------------------
# Constraint Families
# -------------------
function subject_constraints!(m, modelvars, vardata)
    for (div_str, tt) in vardata.schedule.data
        div = vardata.inversedivmap[div_str]
        counts = OrderedDict(vardata.inversevalmap[s] => c for (s, c) in tt.subjectcounts)
        vars, vals = vardata.divvarval_maps[:subject][div]

        binvars = @variable(m, [vars, vals], Bin)

        @constraint(m, [i in vars], sum(binvars[i, :]) == 1)
        @constraint(m, [j in keys(counts)], sum(binvars[:, j]) == counts[j])

        for v in vars
            @constraint(m, modelvars[v] == sum(j * binvars[v, j] for j in vals))
        end
    end
end
register_constraint!(subject_constraints!)

function subjectteacher_constraints!(m, modelvars, vardata)
    for (div, (subjectvars, _)) in vardata.divvarval_maps[:subject]
        teachervars = vardata.divvarval_maps[:teacher][div][1]
        subteacher = vardata.schedule.data[vardata.divmap[div]].subjectteachers
        pairs = [
            (vardata.inversevalmap[s], vardata.inversevalmap[t]) for (s, ts) in subteacher
            for t in ts
        ]

        if isempty(pairs)
            continue
        end

        # For each combination of subject and teacher variable pairs
        for (sv, tv) in zip(subjectvars, teachervars)
            # Create a binary variable for each valid (subject, teacher) pair
            pair_vars = @variable(
                m, [p in pairs], Bin, base_name="is_valid_pair_for_$(sv)_$(tv)"
            )

            # Ensure only one valid pair is chosen
            @constraint(m, sum(pair_vars) == 1)

            # Link subject and teacher variables to the chosen valid pair
            @constraint(m, modelvars[sv] == sum(p[1] * pair_vars[p] for p in pairs))
            @constraint(m, modelvars[tv] == sum(p[2] * pair_vars[p] for p in pairs))
        end
    end
end
register_constraint!(subjectteacher_constraints!)

function teacher_constraints!(m, modelvars, vardata)
    # Big M
    M = length(vardata.allvals) + 1

    i = 1
    while true
        rowperiod = [get(vars, i, 0) for (_, (vars, _)) in vardata.divvarval_maps[:teacher]]
        filter!(!iszero, rowperiod)
        if isempty(rowperiod)
            break
        end

        teacher_vars = [modelvars[v] for v in rowperiod]

        for (idx_i, v1) in enumerate(teacher_vars)
            for idx_j in (idx_i + 1):length(teacher_vars)
                v2 = teacher_vars[idx_j]

                # Create a binary variable to handle the "or" logic
                y = @variable(m, binary=true)

                # Enforce either v1 - v2 >= 1 or v2 - v1 >= 1 using Big-M
                # Constraint 1: v1 - v2 >= 1 - M * (1-y)
                @constraint(m, v1 - v2 >= 1 - M * (1 - y))

                # Constraint 2: v2 - v1 >= 1 - M * y
                @constraint(m, v2 - v1 >= 1 - M * y)
            end
        end
        i += 1
    end
end
register_constraint!(teacher_constraints!)

# -------------------
# Fairness Objective
# -------------------
function fairness_objective!(m, modelvars, vardata)
    teachers = unique(values(vardata.valmap))
    # indicator z[v,t] = 1 if var v == teacher t
    z = Dict{Tuple{Int,String},VariableRef}()
    M = length(vardata.allvals) + 1  # safe big-M

    for v in vardata.allvars
        for teacher in teachers
            tid = vardata.inversevalmap[teacher]
            z[(v, teacher)] = @variable(m, binary=true, base_name="z[$(v),$teacher]")
            @constraint(m, modelvars[v] - tid + (1 - z[(v, teacher)]) * M >= 0)
            @constraint(m, modelvars[v] - tid - (1 - z[(v, teacher)]) * M <= 0)
        end
    end

    loads = Dict{String,AffExpr}()
    for teacher in teachers
        loads[teacher] = @expression(m, sum(z[(v, teacher)] for v in vardata.allvars))
    end
    mean_expr = (1 / length(teachers)) * sum(loads[t] for t in teachers)

    # New code for linearizing the objective
    max_diff = @variable(m)
    for t in teachers
        @constraint(m, max_diff >= loads[t] - mean_expr)
        @constraint(m, max_diff >= mean_expr - loads[t])
    end

    @objective(m, Min, max_diff)
end

# -------------------
# Model API
# -------------------
function get_model(
    vardata; solver::Symbol=:CPLEX, timeout::Float64=Inf, fairness::Bool=false
)
    optimizer = if solver === :GLPK
        GLPK.Optimizer
    elseif solver === :CPLEX
        CPLEX.Optimizer
    else
        error("Unknown solver: $solver")
    end

    m = Model(optimizer)
    if timeout < Inf
        set_time_limit_sec(m, timeout)
    end

    modelvars = define_variables!(m, vardata)
    define_constraints!(m, modelvars, vardata; fairness=fairness)
    return m, modelvars
end

function get_solution(m::Model, modelvars, vardata)
    optimize!(m)
    status = JuMP.termination_status(m)
    if status != MOI.OPTIMAL && status != MOI.FEASIBLE_POINT
        error("Model unsolved! status=$status")
    end
    sol = OrderedDict{Int,Int}()
    for (var, ref) in modelvars
        sol[var] = Int(round(JuMP.value(ref)))
    end
    return sol, status
end

function convertsolution(rawsolution, vardata)
    return OrderedDict(
        vardata.varmap[var] => vardata.valmap[val] for (var, val) in rawsolution
    )
end

function applysolution!(schedule::Schedule, solution::OrderedDict{String,String})
    for (var, val) in solution
        modify!(schedule, var, val)
    end
end

"""
solve!(schedule; solver=:CPLEX, fairness=false, timeout=Inf)
Main entry point.
"""
function solve!(
    schedule::Schedule; solver::Symbol=:CPLEX, fairness::Bool=false, timeout::Float64=Inf
)
    vardata = VariableData(schedule)
    m, modelvars = get_model(vardata; solver=solver, timeout=timeout, fairness=fairness)
    rawsolution, status = get_solution(m, modelvars, vardata)
    solution = convertsolution(rawsolution, vardata)
    applysolution!(schedule, solution)
    return solution, status
end

end # module
