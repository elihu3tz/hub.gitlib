# ACKU: local illustrative report model; no Git or network operations.
function acku(closed::Vector{Bool}, seen::Vector{Bool})
        @assert length(closed) == length(seen) == 5
        @assert all(!seen[i] || closed[i] for i in 1:5)
        required = UInt8(0x1f)
        reported = foldl(|, (UInt8(closed[i]) << (i-1) for i in 1:5); init=UInt8(0))
        rem = required & ~reported
        complete = rem == 0
        return (; required, reported, rem, complete, ack=complete && any(seen) ? "T" : "U")
end

function graph(closed, seen)
        r = acku(closed, seen)
        lines = String["digraph ACKU {", "        rankdir=TB;", "        node [shape=box];"]
        for i in 1:5
                push!(lines, "        r$i [label=\"Report $i | " * (closed[i] ? "CLOSED" : "U") * "\"];")
                push!(lines, "        r$i -> receipt;")
        end
        push!(lines, "        receipt [label=\"Reports complete: $(r.complete)\"];")
        push!(lines, "        sighting [label=\"Observed object: " * (any(seen) ? "T" : "U") * "\"];")
        push!(lines, "        receipt -> ack;", "        sighting -> ack;")
        push!(lines, "        ack [label=\"ACK: $(r.ack)\"];", "}")
        join(lines, "\n") * "\n"
end

@assert acku(fill(true,5), fill(false,5)).ack == "U"
@assert acku(fill(true,5), [true,false,false,false,false]).ack == "T"
@assert acku([true,true,true,true,false], fill(false,5)).rem == 0x10
print(graph(fill(true,5), fill(false,5)))
