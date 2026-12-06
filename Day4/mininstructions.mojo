from std.sys import argv, exit

def read_lines(path: String) raises -> List[String]:
    var lines: List[String] = []
    var contents = open(path, "r").read()
    for line in contents.splitlines():
        if line == "":
            continue
        lines.append(String(line))
    return lines^

def min_instructions(instructions: String) -> Int:
    # Day 4 per-line scoring goes here; one line is one problem.
    return 0

def main() raises:
    var path = "Day4/sample1"
    var args = argv()
    if len(args) > 1:
        path = String(args[1])
    var lines = read_lines(path)
    var total: Int = 0
    for line in lines:
        var score = min_instructions(line)
        print(line, "->", score)
        total += score
    print(total)
