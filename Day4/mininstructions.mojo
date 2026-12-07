from std.sys import argv, exit

def read_lines(path: String) raises -> List[String]:
    var lines: List[String] = []
    var contents = open(path, "r").read()
    for line in contents.splitlines():
        if line == "":
            continue
        lines.append(String(line))
    return lines^

def fit_short_instructions(short: List[String], full_instructions: List[String]) -> Bool:
    var i = 0
    for l in full_instructions:
        if l == short[i] or l == "?":
            i += 1
            if i == len(short):
                i = 0
        else:
            return False 
    return True


def combination(possible_letters: List[String], length: Int) -> List[List[String]]:
    var res: List[List[String]] = []
    if length == 0:
        res.append(List[String]())
        return res^
    for prefix in combination(possible_letters, length - 1):
        for c in possible_letters:
            var candidate = prefix.copy()
            candidate.append(c)
            res.append(candidate^)
    return res^


def min_instructions(instructions: String) -> Int:
    # Day 4 per-line scoring goes here; one line is one problem.
    var split_instructions: List[String] = []
    for c in instructions:
        split_instructions.append(String(c))
    var possible_letters: List[String] = ["r", "o", "y", "g", "b", "v"]
    for i in range(1, len(split_instructions)):
        # try all possible combination to see if works
        for one_try in combination(possible_letters, i):
            if fit_short_instructions(one_try, split_instructions):
                return i
            # if it works, we return. 
            else:
                pass
            # if it does not we allow higher number of instructions
    # No shorter period: the whole line is its own instruction sequence.
    return len(split_instructions)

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
