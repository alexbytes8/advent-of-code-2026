from std.sys import exit

def read_grid(path: String) raises -> List[List[String]]:
    var grid: List[List[String]] = []
    var contents = open(path, "r").read()
    for line in contents.splitlines():
        if line == "":
            continue
        var row: List[String] = []
        for cp in line.codepoint_slices():
            row.append(String(cp))
        grid.append(row^)
    return grid^

def tree_locs_from_grid(grid: List[List[String]]) -> List[Tuple[Int, Int]]:
    var tree_locs: List[Tuple[Int, Int]] = []

    return tree_locs^

 
def main() raises:
    var grid = read_grid("Day3/onesquare/sampleinput1")
    for row in grid:
        print(row)
    var tree_loc = tree_locs_from_grid(grid)