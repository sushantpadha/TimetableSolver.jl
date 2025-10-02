module Encoding

using DataStructures: OrderedDict
using ..TimetableSolver: Schedule

export VariableData

"""
VariableData: integer encodings of timetable variables, values, and divisions.
"""
struct VariableData
    divvarval_maps::OrderedDict{Symbol,OrderedDict}
    divvarval_mapstrs::OrderedDict{Symbol,OrderedDict}

    alldivs::Vector{Int}
    allvars::Vector{Int}
    allvals::Vector{Int}

    divmap::OrderedDict{Int,String}
    varmap::OrderedDict{Int,String}
    valmap::OrderedDict{Int,String}
    inversedivmap::OrderedDict{String,Int}
    inversevarmap::OrderedDict{String,Int}
    inversevalmap::OrderedDict{String,Int}

    schedule::Schedule
end

"""
Builds VariableData from a Schedule.
"""
function VariableData(schedule::Schedule)::VariableData
    divvarval_mapstrs = get_divvarval_mapstrs(schedule)

    alldiv_strs = unique([
        div for (_, symbolmap) in divvarval_mapstrs for div in keys(symbolmap)
    ])
    alldivs = collect(1:length(alldiv_strs))
    divmap = OrderedDict(enumerate(alldiv_strs))
    inversedivmap = OrderedDict(v => k for (k, v) in divmap)

    allvar_strs = [
        v for (_, symbolmap) in divvarval_mapstrs for (_, (vars, _)) in symbolmap for
        v in vars
    ]
    allval_strs = [
        v for (_, symbolmap) in divvarval_mapstrs for (_, (_, vals)) in symbolmap for
        v in vals
    ]

    allvar_strs = unique(allvar_strs)
    allval_strs = unique(allval_strs)

    allvars = collect(1:length(allvar_strs))
    allvals = collect(1:length(allval_strs))

    varmap = OrderedDict(enumerate(allvar_strs))
    inversevarmap = OrderedDict(v => k for (k, v) in varmap)

    valmap = OrderedDict(enumerate(allval_strs))
    inversevalmap = OrderedDict(v => k for (k, v) in valmap)

    divvarval_maps = OrderedDict(:subject => OrderedDict(), :teacher => OrderedDict())
    for (symbol, symbolmap) in divvarval_mapstrs
        for (div_str, (vars_str, vals_str)) in symbolmap
            div = inversedivmap[div_str]
            vars = [inversevarmap[v] for v in vars_str]
            vals = [inversevalmap[v] for v in vals_str]
            divvarval_maps[symbol][div] = (vars, vals)
        end
    end

    return VariableData(
        divvarval_maps,
        divvarval_mapstrs,
        alldivs,
        allvars,
        allvals,
        divmap,
        varmap,
        valmap,
        inversedivmap,
        inversevarmap,
        inversevalmap,
        schedule,
    )
end

"""
Return mapping div->(vars,vals) with string keys, before integer encoding.
"""
function get_divvarval_mapstrs(schedule::Schedule)
    maps = OrderedDict(:subject => OrderedDict(), :teacher => OrderedDict())
    for (div, tt) in schedule.data
        subjects = unique([s for (s, _) in tt.subjectteachers])
        teachers = unique([t for (_, ts) in tt.subjectteachers for t in ts])

        subjectvars = [
            "$(div)_$(i)_$(j)_subject" for (i, row) in enumerate(tt.data) for
            j in 1:length(row)
        ]
        teachervars = [
            "$(div)_$(i)_$(j)_teacher" for (i, row) in enumerate(tt.data) for
            j in 1:length(row)
        ]

        maps[:subject][div] = (subjectvars, subjects)
        maps[:teacher][div] = (teachervars, teachers)
    end
    return maps
end

end # module
