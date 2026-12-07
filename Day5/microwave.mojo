from std.sys import argv
from std.builtin.sort import sort


@fieldwise_init
struct Microwave(ImplicitlyCopyable, Movable):
    """Wraps one Int; methods mutate it via `mut self`."""

    var value: Int

    def append_or_replace(mut self, n: Int):
        # [A]
        var result = n if self.value == 0 else self.value * 10 + n
        if result > 9999:
            return
        self.value = result

    def multiply(mut self, n: Int):
        # A button that would push the display past four digits does nothing.
        var result = self.value * n
        if result > 9999:
            return
        self.value = result

    def divide(mut self, n: Int):
        # `//` floors toward negative infinity; `/` would truncate toward zero.
        self.value //= n

    def backspace(mut self):
        # Drop the rightmost digit; 0 stays 0. `/` truncates toward zero, so
        # -123 -> -12 (unlike `//`, which would give -13).
        self.value /= 10

    def octal(mut self):
        # Re-render the value using octal digits, read as a decimal number:
        # 123 -> 173, then 173 -> 255.
        var remaining = self.value
        var result = 0
        var place = 1
        while remaining > 0:
            result += (remaining % 8) * place
            place *= 10
            remaining //= 8
        if result > 9999:
            return
        self.value = result

    def substitute(mut self, a: Int, b: Int) raises:
        # Replace every decimal digit `a` with `b`, e.g. 1213 [1->9] -> 9293.
        var text = String(self.value)
        var result = String("")
        for cp in text.codepoints():
            if Int(cp) == ord("0") + a:
                result += chr(ord("0") + b)
            else:
                result += String(cp)
        self.value = atol(result)

    def doubled(self) -> Int:
        return self.value * 2

def parse_button(button: String) raises -> Tuple[String, Int, Int]:
    """Parse "[*A]", "[/A]", "[A]" and "[A->B]" -> (operator, a, b).

    A and B may have multiple digits except in a substitution, where both must
    be a single digit (0-9). `b` is 0 unless the operator is "->".
    """
    var inner = button.removeprefix("[").removesuffix("]")

    if inner == "bksp":
        return ("bksp", 0, 0)
    if inner == "oct":
        return ("oct", 0, 0)
    if inner.startswith("*"):
        return ("*", atol(inner.removeprefix("*")), 0)
    if inner.startswith("/"):
        return ("/", atol(inner.removeprefix("/")), 0)

    if "->" in inner:
        var parts = inner.split("->")
        if len(parts) != 2:
            raise Error("bad substitution: " + button)
        var a = atol(parts[0])
        var b = atol(parts[1])
        if a > 9 or b > 9:
            raise Error("substitution operands must be single digits: " + button)
        return ("->", a, b)

    return ("", atol(inner), 0)


def apply_button(mut m: Microwave, button: Tuple[String, Int, Int]) raises:
    var op = button[0]
    if op == "":
        m.append_or_replace(button[1])
    elif op == "*":
        m.multiply(button[1])
    elif op == "/":
        m.divide(button[1])
    elif op == "->":
        m.substitute(button[1], button[2])
    elif op == "bksp":
        m.backspace()
    elif op == "oct":
        m.octal()
    else:
        raise Error("unknown button operator: " + op)


def button_text(button: Tuple[String, Int, Int]) -> String:
    var op = button[0]
    if op == "":
        return "[" + String(button[1]) + "]"
    if op == "*" or op == "/":
        return "[" + op + String(button[1]) + "]"
    if op == "->":
        return "[" + String(button[1]) + "->" + String(button[2]) + "]"
    return "[" + op + "]"


def search_sequences(
    buttons: List[Tuple[String, Int, Int]],
) raises -> List[Tuple[Int, List[Tuple[String, Int, Int]]]]:
    # Deduplicate by display value: keep the shortest sequence that reaches
    # it, so enumerate all 1-press sequences first, then 2, then 3. 0 is
    # ignored.
    var seen: Dict[Int, List[Tuple[String, Int, Int]]] = {}

    for i in range(len(buttons)):
        var m1 = Microwave(0)
        apply_button(m1, buttons[i])
        if m1.value != 0 and m1.value not in seen:
            var seq: List[Tuple[String, Int, Int]] = [buttons[i]]
            seen[m1.value] = seq^

    for i in range(len(buttons)):
        var m1 = Microwave(0)
        apply_button(m1, buttons[i])
        for j in range(len(buttons)):
            var m2 = m1
            apply_button(m2, buttons[j])
            if m2.value != 0 and m2.value not in seen:
                var seq: List[Tuple[String, Int, Int]] = [
                    buttons[i],
                    buttons[j],
                ]
                seen[m2.value] = seq^

    for i in range(len(buttons)):
        var m1 = Microwave(0)
        apply_button(m1, buttons[i])
        for j in range(len(buttons)):
            var m2 = m1
            apply_button(m2, buttons[j])
            for k in range(len(buttons)):
                var m3 = m2
                apply_button(m3, buttons[k])
                if m3.value != 0 and m3.value not in seen:
                    var seq: List[Tuple[String, Int, Int]] = [
                        buttons[i],
                        buttons[j],
                        buttons[k],
                    ]
                    seen[m3.value] = seq^

    var values: List[Int] = []
    for value in seen:
        values.append(value)
    sort(Span(values))

    var results: List[Tuple[Int, List[Tuple[String, Int, Int]]]] = []
    for value in values:
        results.append((value, seen[value].copy()))
    return results^


def bfs_sequences(
    buttons: List[Tuple[String, Int, Int]],
    max_presses: Int,
) raises -> List[Tuple[Int, List[Tuple[String, Int, Int]]]]:
    """BFS over display values: every reachable nonzero value with a shortest
    button sequence, ordered by value.

    Unlike `search_sequences`, the depth is a runtime parameter, and the work is
    bounded by the number of display states (0..9999), not by `len(buttons) **
    max_presses`.
    """
    # dist = minimum presses; prev_* rebuild one shortest sequence.
    var dist: Dict[Int, Int] = {0: 0}
    var prev_value: Dict[Int, Int] = {}
    var prev_button: Dict[Int, Int] = {}
    var queue: List[Int] = [0]
    var head = 0

    while head < len(queue):
        var value = queue[head]
        head += 1
        var depth = dist[value]
        if depth == max_presses:
            continue
        for b in range(len(buttons)):
            var m = Microwave(value)
            apply_button(m, buttons[b])
            var next_value = m.value
            if next_value in dist:
                # Already reached, including no-op/self-loop buttons.
                continue
            dist[next_value] = depth + 1
            prev_value[next_value] = value
            prev_button[next_value] = b
            queue.append(next_value)

    var values: List[Int] = []
    for value in dist:
        if value != 0:
            values.append(value)
    sort(Span(values))

    var results: List[Tuple[Int, List[Tuple[String, Int, Int]]]] = []
    for value in values:
        # Walk parents back to 0, then flip the chain into press order.
        var reversed: List[Tuple[String, Int, Int]] = []
        var current = value
        while current != 0:
            reversed.append(buttons[prev_button[current]])
            current = prev_value[current]

        var seq: List[Tuple[String, Int, Int]] = []
        var count = len(reversed)
        for i in range(count):
            seq.append(reversed[count - 1 - i])
        results.append((value, seq^))
    return results^


def read_buttons(path: String) raises -> List[String]:
    var buttons: List[String] = []
    var contents = open(path, "r").read()
    for line in contents.splitlines():
        for part in line.split(" "):
            if part.byte_length() > 0:
                buttons.append(String(part))
    return buttons^


def main() raises:
    var path = "Day5/programinput"
    var args = argv()
    if len(args) > 1:
        path = String(args[1])

    var raw = read_buttons(path)
    var buttons: List[Tuple[String, Int, Int]] = []
    for text in raw:
        buttons.append(parse_button(text))

    var results = bfs_sequences(buttons, 10000)
    var total = 0
    for entry in results:
        var line = String(entry[0]) + ": "
        for button in entry[1]:
            line += button_text(button)
        print(line)
        total += entry[0]
    print(total)
