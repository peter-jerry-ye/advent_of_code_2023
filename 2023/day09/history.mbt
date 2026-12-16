///|
// Reversing a history turns backward extrapolation into forward extrapolation.
// Only the right edge of each difference row contributes to the answer.
fn extrapolate(row : Array[BigInt]) -> BigInt {
  for last in row.length()>..0; sum = 0N {
    let next = sum + row[last]
    let zero = for i in 0..<last; all_zero = true {
      row[i] = row[i + 1] - row[i]
      continue all_zero && row[i] == 0
    } nobreak {
      all_zero
    }
    if zero {
      break next
    }
    continue next
  } nobreak {
    sum
  }
}

///|
fn solve(input : String, backward~ : Bool) -> String raise {
  for line in input.trim().split("\n"); total = 0N {
    let row = []
    for word in line.split(" ") {
      if !word.is_empty() {
        row.push(BigInt::from_int64(@string.parse_int64(word)))
      }
    }
    guard !row.is_empty() else { fail("Empty history") }
    if backward {
      row.rev_in_place()
    }
    continue total + extrapolate(row)
  } nobreak {
    total.to_string()
  }
}

///|
/// ```mbt check
/// test {
///   assert_eq(@day09.part1("1 4 9"), "16")
/// }
/// ```
pub fn part1(input : String) -> String raise {
  solve(input, backward=false)
}

///|
/// ```mbt check
/// test {
///   assert_eq(@day09.part2("1 4 9"), "0")
/// }
/// ```
pub fn part2(input : String) -> String raise {
  solve(input, backward=true)
}
