from std.sys import argv, exit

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
    for i, row in enumerate(grid):
        for j, col in enumerate(row):
            if col == "#":
                tree_locs.append((i, j))
    return tree_locs^

def count_squares_from_top_left(tree_locs: List[Tuple[Int, Int]]) -> Int:
    # since the trees are order from left to right and from top to bottom. 
    # we can only look right and down. 
    var count: Int = 0
    for tree_loc in tree_locs:
        for right_tree_loc in tree_locs:
            if right_tree_loc[0] == tree_loc[0] and right_tree_loc[1] > tree_loc[1]:
                for down_tree_loc in tree_locs:
                    if down_tree_loc[1] == tree_loc[1] and down_tree_loc[0] > tree_loc[0] and (down_tree_loc[0] - tree_loc[0] == right_tree_loc[1] - tree_loc[1]):
                        for corner_tree_loc in tree_locs:
                            if corner_tree_loc[0] == down_tree_loc[0] and corner_tree_loc[1] == right_tree_loc[1]:
                                count += 1
    return count

def main() raises:
    var path = "Day3/onesquare/sampleinput1"
    var args = argv()
    if len(args) > 1:
        path = String(args[1])
    var grid = read_grid(path)
    for row in grid:
        print(row)
    var tree_locs = tree_locs_from_grid(grid)
    print(tree_locs)
    var count = count_squares_from_top_left(tree_locs)
    print(count)