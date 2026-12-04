using TimetableSolver
using Documenter

DocMeta.setdocmeta!(
    TimetableSolver, :DocTestSetup, :(using TimetableSolver); recursive=true
)

makedocs(;
    modules=[TimetableSolver],
    authors="sushantpadha <24b1057@iitb.ac.in>",
    repo="https://github.com/sushantpadha/TimetableSolver.jl/blob/{commit}{path}#{line}",
    sitename="TimetableSolver.jl",
    format=Documenter.HTML(;
        prettyurls=get(ENV, "CI", "false") == "true",
        canonical="https://sushantpadha.github.io/TimetableSolver.jl",
        assets=String[],
    ),
    pages=[
        "Home" => "index.md",
        "Tutorial" => "tutorial.md",
        "How-To" => "how_to.md",
        "Explanation" => "explanation.md",
        "Reference" => [
            "reference/index.md",
            "reference/types.md",
            "reference/solving.md",
            "reference/encoding.md",
        ],
    ],
)

deploydocs(; repo="github.com/sushantpadha/TimetableSolver.jl", devbranch="master")
