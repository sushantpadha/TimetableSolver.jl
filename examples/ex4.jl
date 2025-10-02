using TimetableSolver

# Define 10 grades with 2 sections each (20 total divisions)
divisions = [Division(g, s) for g in 9:18 for s in 1:2]

# Define 20 teachers with a mix of subjects and grade availability
subjects = ["MATH", "ENG", "SCIENCE", "SPORTS", "ART", "HISTORY", "GEOGRAPHY", "MUSIC"]
all_teachers = [
    Teacher(
        "Teacher $i",
        "T$i",
        rand(subjects, rand(1:3)), 
        rand(9:18, rand(2:5))       
    ) for i in 1:20
]

# Guarantee a valid assignment during generation
# This ensures that for every required subject, a teacher is available.
timetables = [
    begin
        d = divisions[i]
        num_periods = rand(5:8)
        periods = 1:num_periods

        # Get the pool of teachers who can teach this division's grade
        grade_teachers = filter(t -> d.grade in t.grades, all_teachers)

        # Check for empty teacher pool for this division
        if isempty(grade_teachers)
            teacher_to_add_grade = rand(all_teachers)
            push!(teacher_to_add_grade.grades, d.grade)
            grade_teachers = filter(t -> d.grade in t.grades, all_teachers)
        end
        
        # Determine subjects this division needs
        required_subjects = rand(subjects, 3)
        subject_counts = SubjectCounts(s => rand(1:floor(Int, num_periods/2)) for s in required_subjects)

        # For each required subject, ensure at least one teacher can teach it
        for s in required_subjects
            subject_available = any(t -> s in t.subjects, grade_teachers)
            if !subject_available
                # If no one can teach it, find an available teacher and give them the subject
                teacher_to_add_subject = rand(grade_teachers)
                push!(teacher_to_add_subject.subjects, s)
            end
        end

        # Now, the filtered list of teachers for this division is guaranteed to be valid
        division_teachers = filter(t -> d.grade in t.grades, all_teachers)

        Timetable(
            collect(periods),
            subject_counts,
            division_teachers,
            d
        )
    end
    for i in eachindex(divisions)
]

schedule = Schedule(timetables...)

@time solution, status = solve!(schedule, solver=:GLPK, fairness=false, timeout=120.0)