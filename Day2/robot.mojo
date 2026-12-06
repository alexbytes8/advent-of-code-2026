from std.sys import exit

def read_letters(path: String) raises -> List[String]:
    var letters: List[String] = []
    var contents = open(path, "r").read()
    for cp in contents.codepoint_slices():
        if cp == " " or cp == "\n" or cp == "\r" or cp == "\t":
            continue
        letters.append(String(cp))
    return letters^


def next_waypoint_pos(waypoints: List[String], current_pos: Int, next_letter: String) -> Int:
    for i, e in enumerate(waypoints[current_pos + 1:]):
        if e == next_letter:
            return current_pos + i + 1
    return -1
    
def make_waypoints() -> List[String]:
    var waypoints_template: String = "roygbv"
    var waypoints: List[String] = []
    for n in range(40000):
        for cp in waypoints_template.codepoint_slices():
            waypoints.append(String(cp))
    return waypoints^


def element_counts(l: List[String]) -> Dict[String, Int]:
    var hashmap: Dict[String, Int] = {}
    for e in l:
        hashmap[e] = hashmap.get(e, 0) + 1
    return hashmap^


def maximize_dist_program(programinput: List[String]) raises -> List[String]:
    # Use up all the r first, then v, then b, then g, then y, then o(this is tied to the roygbv map structure)
    var counts = element_counts(programinput)
    var best_order = ["r", "v", "b", "g", "y", "o"]
    for e in best_order:
        if e not in counts:
            counts[e] = 0
    var best_dist_program: List[String] = []
    for e in best_order:
        for n in range(counts[e]):
            best_dist_program.append(e)
    return best_dist_program^

def main() raises:
    print("Hello, world!")

    # var waytpoints = read_letters("Day2/waypoints")
    var waypoints = make_waypoints()
    var programinput = read_letters("Day2/programinput")
    # print(waypoints)
    # print(programinput)
    var revised_program_input = maximize_dist_program(programinput)
    # print(revised_program_input)
    # exit(1)

    var current_pos: Int = 0
    var dist: Int = 0
    for e in revised_program_input:
        var next_pos = next_waypoint_pos(waypoints, current_pos, e)
        if next_pos < 0:
            raise Error("next_pos not found")
        else:
            dist += next_pos - current_pos
            print("current_pos", current_pos, "next_pos", next_pos, "dist", dist)
            current_pos = next_pos
    print(dist)