# submodule.NOT.jq — git submodule status → K3
# prefix: " "=T (at gitlink) "-"=U (not init)
#         "+"=F (other commit) "U"=F (conflict)
# a line that does not parse counts as U, never
# dropped (fix: capture alone would drop it).
def k3not:
        if . == "T" then "F"
        elif . == "F" then "T"
        else "U" end;
def k3and($a; $b):
        if $a == "F" or $b == "F" then "F"
        elif $a == "T" and $b == "T" then "T"
        else "U" end;
def decode:
        if . == "-" then "U"
        elif . == "+" then "F"
        elif . == "U" then "F"
        elif . == " " then "T"
        else "U" end;
def route:
        if . == "T" then "src"
        else ".gitignore" end;
def re:
        "^(?<prefix>[-+U ])(?<oid>[0-9a-f]{40,64})"
        + " (?<path>[^ ]+)";
split("\n")
| map(select(length > 0))
| map(
        . as $l
        | ((capture(re)) // {prefix: "?",
                oid: null, path: $l})
        | .state = (.prefix | decode)
        | .NOT = (.state | k3not)
        | .route = (.state | route)
        | .access = "U"
)
| . as $m
| {
        frame: "SUBMODULE.NOT",
        encoding: "u8[]",
        ident: 8,
        modules: $m,
        ACK: (if ($m | length) == 0
                then "U"
                else (reduce $m[] as $x
                        ("T"; k3and(.; $x.state)))
                end),
        CLOSED: "U",
        auto_push: false
}
