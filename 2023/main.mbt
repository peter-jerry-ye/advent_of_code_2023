///|
fn solve(day : Int32, part : Int32, raw : String) -> String raise {
  let input = raw.replace_all(old="\r\n", new="\n")
  guard part == 1 || part == 2 else { fail("Expected part 1 or 2") }
  if day == 25 {
    guard part == 1 else { fail("Day 25 has only one computational puzzle") }
    return @day25.part1(input)
  }
  let solvers : ReadOnlyArray[
    ((String) -> String raise, (String) -> String raise),
  ] = [
    (@day01.part1, @day01.part2),
    (@day02.part1, @day02.part2),
    (@day03.part1, @day03.part2),
    (@day04.part1, @day04.part2),
    (@day05.part1, @day05.part2),
    (@day06.part1, @day06.part2),
    (@day07.part1, @day07.part2),
    (@day08.part1, @day08.part2),
    (@day09.part1, @day09.part2),
    (@day10.part1, @day10.part2),
    (@day11.part1, @day11.part2),
    (@day12.part1, @day12.part2),
    (@day13.part1, @day13.part2),
    (@day14.part1, @day14.part2),
    (@day15.part1, @day15.part2),
    (@day16.part1, @day16.part2),
    (@day17.part1, @day17.part2),
    (@day18.part1, @day18.part2),
    (@day19.part1, @day19.part2),
    (@day20.part1, @day20.part2),
    (@day21.part1, @day21.part2),
    (@day22.part1, @day22.part2),
    (@day23.part1, @day23.part2),
    (@day24.part1, @day24.part2),
  ]
  guard day >= 1 && day <= solvers.length() else { fail("Expected day 1–25") }
  let (first, second) = solvers[day - 1]
  if part == 1 {
    first(input)
  } else {
    second(input)
  }
}

///|
async fn main {
  let (day, part, path) = match @env.args() {
    [_, d, p] => (d, p, "-")
    [_, d, p, file] => (d, p, file)
    _ => fail("Usage: moon run 2023 -- DAY PART [INPUT_FILE|-]")
  }
  let d = @string.parse_int(day)
  let p = @string.parse_int(part)
  let text = if path == "-" {
    @utf8.decode(@stdio.stdin.read_all())
  } else {
    @fs.read_text(path)
  }
  let answer = solve(d, p, text)
  @stdio.stdout.write(@utf8.encode("\{answer}\n"))
}

///|
test "dispatch with CRLF input and a trailing newline" {
  assert_eq(solve(1, 1, "a1b2\r\n3\r\n"), "45")
  assert_eq(solve(1, 2, "twone\r\n"), "21")
  assert_eq(solve(15, 1, "HASH\n"), "52")
}
