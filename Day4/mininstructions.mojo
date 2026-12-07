from std.sys import argv

def read_lines(path: String) raises -> List[String]:
    var lines: List[String] = []
    var contents = open(path, "r").read()
    for line in contents.splitlines():
        if line == "":
            continue
        lines.append(String(line))
    return lines^

def to_chars(instructions: String) -> List[String]:
    var chars: List[String] = []
    for c in instructions:
        chars.append(String(c))
    return chars^

def has_conflict(chars: List[String], length: Int) -> Bool:
    # Every slot (position mod length) must hold a single known letter.
    var reps: List[String] = []
    for _ in range(length):
        reps.append("?")
    for i in range(len(chars)):
        var c = chars[i]
        if c == "?":
            continue
        var r = reps[i % length]
        if r == "?":
            reps[i % length] = c
        elif r != c:
            return True
    return False

def min_instructions(instructions: String) -> Int:
    # Shortest prefix-period; a length works iff no slot conflicts.
    var chars: List[String] = to_chars(instructions)
    for try_instruction_length in range(1, len(chars)):
        if not has_conflict(chars, try_instruction_length):
            return try_instruction_length
    return len(chars)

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
    # Part 2: removing the newlines leaves one long barcode.
    var barcode = "".join(lines)
    print("part2:", min_instructions(barcode))
