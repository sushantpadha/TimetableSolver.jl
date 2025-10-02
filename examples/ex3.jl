using TimetableSolver

D1_S1 = Division(9, 1)
D2_S1 = Division(10, 1)
D3_S1 = Division(11, 1)

periods_D1 = [1, 2, 3, 4]
periods_D2 = [1, 2, 3, 4, 5]
periods_D3 = [1, 2, 3, 4]

# Reduced subject counts to ensure feasibility
subjectcounts_D1 = SubjectCounts("MATH" => 1, "ENG" => 1)
subjectcounts_D2 = SubjectCounts("MATH" => 1, "ENG" => 1, "SCIENCE" => 1)
subjectcounts_D3 = SubjectCounts("ENG" => 1, "SCIENCE" => 1, "SPORTS" => 1)

teacher_mark = Teacher("Mark Andrews", "MARK", ["MATH", "SCIENCE"], [9, 10, 11])
teacher_john = Teacher("John Curry", "JOHN", ["MATH"], [9, 10])
teacher_geeta = Teacher("Geeta Gupta", "GGA", ["ENG"], [9, 10, 11])
teacher_paul = Teacher("Paul Reid", "PAUL", ["SPORTS"], [9, 10, 11])
teacher_jane = Teacher("Jane Murphy", "JANE", ["SCIENCE"], [9, 10])
teacher_sarah = Teacher("Sarah Jones", "SARAH", ["MATH", "ENG"], [9, 10, 11])

tt_D1 = Timetable(
    periods_D1, subjectcounts_D1, [teacher_mark, teacher_john, teacher_geeta], D1_S1
)
tt_D2 = Timetable(
    periods_D2, subjectcounts_D2, [teacher_mark, teacher_geeta, teacher_jane], D2_S1
)
tt_D3 = Timetable(
    periods_D3, subjectcounts_D3, [teacher_geeta, teacher_jane, teacher_paul], D3_S1
)

schedule = Schedule(tt_D1, tt_D2, tt_D3)

@time solution, status = solve!(schedule, solver=:GLPK, fairness=true, timeout=60.0)
