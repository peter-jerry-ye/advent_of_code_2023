///|
// ways[i] counts assignments of the first i cells with all groups so far.
// A suffix of non-dots can hold the new group if its separator is not '#'.
fn arrangements(row : String, groups : ReadOnlyArray[Int32]) -> Int64 {
  let n = row.length()
  let initial = FixedArray::make(n + 1, 0L)
  initial[0] = 1
  for i in 0..<n {
    if row[i] == '#' {
      break
    }
    initial[i + 1] = 1
  }
  for size in groups; ways = initial {
    let next = FixedArray::make(n + 1, 0L)
    for i in 0..<n; previous = 0 {
      let run = if row[i] == '.' { 0 } else { previous + 1 }
      if row[i] != '#' {
        next[i + 1] = next[i]
      }
      if run >= size {
        let start = i + 1 - size
        if start == 0 {
          next[i + 1] += ways[0]
        } else if row[start - 1] != '#' {
          next[i + 1] += ways[start - 1]
        }
      }
      continue run
    }
    continue next
  } nobreak {
    ways[n]
  }
}

///|
fn solve(input : String, copies : Int32) -> String raise {
  for line in input.trim().split("\n"); sum = 0L {
    let (pattern, sizes) = lexmatch line.trim() {
      (re"^[.#?]+" as pattern) + re"[ \t]+" + (re"[0-9,]+$" as sizes) =>
        (pattern, sizes)
      _ => fail("invalid spring record")
    }
    let groups = []
    for token in sizes.split(",") {
      let size = @string.parse_int(token)
      guard size > 0 else { fail("invalid group size") }
      groups.push(size)
    }
    let row = ReadOnlyArray::makei(copies, _ => pattern).join("?")
    let unfolded = ReadOnlyArray::makei(groups.length() * copies, i => {
      groups[i % groups.length()]
    })
    continue sum + arrangements(row, unfolded)
  } nobreak {
    sum.to_string()
  }
}

///|
/// ```mbt check
/// test {
///   inspect(@day12.part1("?? 1"), content="2")
/// }
/// ```
pub fn part1(input : String) -> String raise {
  solve(input, 1)
}

///|
/// ```mbt check
/// test {
///   inspect(@day12.part2("? 1"), content="1")
/// }
/// ```
pub fn part2(input : String) -> String raise {
  solve(input, 5)
}
