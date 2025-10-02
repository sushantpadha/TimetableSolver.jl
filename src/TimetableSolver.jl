module TimetableSolver

# include files
include("types.jl")
include("encoding.jl")
include("solving.jl")

# import
using .Encoding
using .Solving

# module name
export TimetableSolver
export SubjectCounts, Division, Teacher, Period, Timetable, Schedule
export VariableData, get_model, get_solution, convertsolution, applysolution!, solve!

end
