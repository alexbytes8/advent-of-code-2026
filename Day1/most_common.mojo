from std.builtin.sort import sort

def read_numbers(path: String) raises -> List[Int]:
    var numbers: List[Int] = []
    var contents = open(path, "r").read()
    for line in contents.splitlines():
        numbers.append(Int(line))
    return numbers^

def element_counts(l: List[Int]) -> Dict[Int, Int]:
    var hashmap: Dict[Int, Int] = {}
    for e in l:
        hashmap[e] = hashmap.get(e, 0) + 1
    return hashmap^

def sorted_counts(ec: Dict[Int, Int], ascending: Bool = True) -> List[Tuple[Int, Int]]:
    var pairs: List[Tuple[Int, Int]] = []
    for entry in ec.items():
        pairs.append((entry.value, entry.key))
    if ascending:
        sort(pairs)
    else:
        sort(pairs, lambda (a: Tuple[Int, Int], b: Tuple[Int, Int]) -> Bool: a > b)
    return pairs^

def top_n(sorted_pairs: List[Tuple[Int, Int]], n: Int) -> List[Tuple[Int, Int]]:
    var start = max(0, len(sorted_pairs) - n)
    return List[Tuple[Int, Int]](sorted_pairs[start:])

def multiply_values(pairs: List[Tuple[Int, Int]]) -> Int:
    var res: Int = 1
    for e in pairs:
        res *= e[1]
    return res



def main() raises:
    print("Hello, world!")
    # var l = read_numbers("Day1/sampleinput")
    var l = read_numbers("Day1/actual_test_input")
    var ec: Dict[Int, Int] = element_counts(l)
    print(ec)
    var sorted_tuple = sorted_counts(ec, False)
    # print(sorted_tuple)
    var top_n_tuples = top_n(sorted_tuple, 3)
    print(top_n_tuples)
    var answer = multiply_values(top_n_tuples)
    print(answer)