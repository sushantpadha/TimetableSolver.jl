using TimetableSolver

# Unsolvable: Division D1 requires 4 total slots but only has 3 periods.
D1 = Division(1, 3)

subjectcounts_D1 = SubjectCounts("MATH" => 2, "ENG" => 2)

teacher_a = Teacher("Teacher A", "TA", ["MATH", "ENG"], [1])
teacher_b = Teacher("Teacher B", "TB", ["MATH"], [1])
teacher_c = Teacher("Teacher C", "TC", ["ENG"], [1])

tt_D1 = Timetable([1, 1], subjectcounts_D1, [teacher_a, teacher_b, teacher_c], D1)

schedule = Schedule(tt_D1, tt_D1)  # duplicate because cannot operate on single argument

@time solution, status = solve!(schedule, solver=:GLPK, fairness=true, timeout=60.0)
