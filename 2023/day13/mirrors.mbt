///|
// Only the overlap on the two sides matters. Stop once the mismatch
// budget has been exceeded; part two requires exactly one, not at most one.
fn axis(lines : ArrayView[StringView], budget : Int32) -> Int32? {
  for split in 1..<lines.length() {
    let mut errors = 0
    for offset in 0..<split.min(lines.length() - split) {
      let a = lines[split - offset - 1]
      let b = lines[split + offset]
      for i in 0..<a.length() {
        if a[i] != b[i] {
          errors += 1
          if errors > budget {
            break
          }
        }
      }
      if errors > budget {
        break
      }
    }
    if errors == budget {
      return Some(split)
    }
  }
  None
}

///|
fn score(pattern : StringView, budget : Int32) -> Int32 raise {
  let rows = ReadOnlyArray::from_iter(pattern.split("\n"))
  guard rows is [first, ..] && !first.is_empty() else { fail("empty pattern") }
  for row in rows {
    guard row.length() == first.length() else { fail("ragged pattern") }
    for c in row {
      guard c is ('#' | '.') else { fail("invalid pattern cell") }
    }
  }
  if axis(rows, budget) is Some(y) {
    return 100 * y
  }
  let columns = ReadOnlyArray::makei(first.length(), x => {
    let col = StringBuilder()
    for row in rows {
      col.write_char(if row[x] == '#' { '#' } else { '.' })
    }
    col.to_string()[:]
  })
  guard axis(columns, budget) is Some(x) else { fail("no reflection") }
  x
}

///|
fn solve(input : String, budget : Int32) -> String raise {
  for pattern in input.trim().split("\n\n"); sum = 0L {
    continue sum + score(pattern, budget).to_int64()
  } nobreak {
    sum.to_string()
  }
}

///|
/// ```mbt check
/// test {
///   inspect(@day13.part1("##"), content="1")
/// }
/// ```
pub fn part1(input : String) -> String raise {
  solve(input, 0)
}

///|
/// ```mbt check
/// test {
///   inspect(@day13.part2("#\n."), content="100")
/// }
/// ```
pub fn part2(input : String) -> String raise {
  solve(input, 1)
}
