from std.collections import Set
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

def tree_set(tree_locs: List[Tuple[Int, Int]]) -> Set[Tuple[Int, Int]]:
    var trees = Set[Tuple[Int, Int]]()
    for loc in tree_locs:
        trees.add(loc)
    return trees^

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

def is_out_of_bound(loc: Tuple[Int, Int], max_loc: Tuple[Int, Int]) -> Bool:
    if loc[0] > max_loc[0] or loc[1] > max_loc[1] or loc[0] < 0 or loc[1] < 0:
        return True
    return False

def possible_rotate_squares_coords(tree_loc: Tuple[Int, Int], max_loc: Tuple[Int, Int]) ->  List[Tuple[Tuple[Int, Int], Tuple[Int, Int], Tuple[Int, Int]]]:
    var possible_coords: List[Tuple[Tuple[Int, Int], Tuple[Int, Int], Tuple[Int, Int]]] = []
    for j in range(1, max_loc[1] - tree_loc[1] + 1):
        for i in range(0, max_loc[0] - tree_loc[0] + 1):
            var right = (tree_loc[0] + i, tree_loc[1] + j)
            var down = (tree_loc[0] + j, tree_loc[1] - i)
            var corner = (tree_loc[0] + i + j, tree_loc[1] + j - i)
            if (not is_out_of_bound(right, max_loc) and not is_out_of_bound(down, max_loc) and not is_out_of_bound(corner, max_loc)):
                possible_coords.append((right, down, corner))
    return possible_coords^


def count_rotated_squares_from_top_left(tree_locs: List[Tuple[Int, Int]], max_loc: Tuple[Int, Int], trees: Set[Tuple[Int, Int]]) -> Int:
    # since the trees are order from left to right and from top to bottom. 
    # we can only look right and down. 
    var count: Int = 0
    for tree_loc in tree_locs:
        var possible_coords = possible_rotate_squares_coords(tree_loc, max_loc)
        for one_set_of_possible_coords in possible_coords:
            var (a, b, c) = one_set_of_possible_coords
            if a in trees and b in trees and c in trees:
                print("rotated tl", tree_loc, "right", a, "down", b, "corner", c)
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
    var trees = tree_set(tree_locs)
    var max_loc = (len(grid) - 1, len(grid[0]) - 1)
    # print(count_squares_from_top_left(tree_locs))
    print(count_rotated_squares_from_top_left(tree_locs, max_loc, trees))