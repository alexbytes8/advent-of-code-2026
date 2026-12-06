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

def main() raises:
    print("Hello, world!")

    # var waytpoints = read_letters("Day2/waypoints")
    var waypoints = make_waypoints()
    var programinput = read_letters("Day2/programinput")
    print(waypoints)
    print(programinput)

    var current_pos: Int = 0
    var dist: Int = 0
    for e in programinput:
        var next_pos = next_waypoint_pos(waypoints, current_pos, e)
        if next_pos < 0:
            raise Error("next_pos not found")
        else:
            dist += next_pos - current_pos
            print("current_pos", current_pos, "next_pos", next_pos, "dist", dist)
            current_pos = next_pos
    print(dist)