///|
// Each gap contributes its width once per pair straddling it.
fn distances(counts : ArrayView[Int64], factor : Int64) -> Int64 {
  let total = counts.fold(init=0L, (sum, n) => sum + n)
  for count in counts; left = 0L, sum = 0L {
    let width = if count == 0 { factor } else { 1L }
    let next = left + count
    continue next, sum + next * (total - next) * width
  } nobreak {
    sum
  }
}

///|
fn solve(input : String, factor : Int64) -> String raise {
  let lines = ReadOnlyArray::from_iter(input.trim().split("\n"))
  guard lines is [first, ..] && !first.is_empty() else { fail("empty sky") }
  let rows = FixedArray::make(lines.length(), 0L)
  let cols = FixedArray::make(first.length(), 0L)
  for y, line in lines {
    guard line.length() == cols.length() else { fail("ragged sky") }
    for x in 0..<line.length() {
      match line[x] {
        '#' => {
          rows[y] += 1
          cols[x] += 1
        }
        '.' => ()
        _ => fail("invalid sky cell")
      }
    }
  }
  (distances(rows, factor) + distances(cols, factor)).to_string()
}

///|
/// ```mbt check
/// test {
///   inspect(@day11.part1("#.#"), content="3")
/// }
/// ```
pub fn part1(input : String) -> String raise {
  solve(input, 2)
}

///|
/// ```mbt check
/// test {
///   inspect(@day11.part2("#.#"), content="1000001")
/// }
/// ```
pub fn part2(input : String) -> String raise {
  solve(input, 1_000_000)
}
