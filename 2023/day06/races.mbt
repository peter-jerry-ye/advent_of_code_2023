///|
fn numbers(row : StringView, join : Bool) -> Array[BigInt] raise {
  let values = []
  for c in row; value = 0N, active = false {
    match c {
      '0'..<='9' =>
        continue value * 10 + BigInt::from_int(c.to_int() - 48), true
      ' ' | '\t' =>
        if active && !join {
          values.push(value)
          continue 0N, false
        } else {
          continue value, active
        }
      _ => fail("Invalid race number")
    }
  } nobreak {
    if active {
      values.push(value)
    }
  }
  values
}

///|
// Search only the increasing half; the other endpoint is its reflection.
fn wins(time : BigInt, record : BigInt) -> BigInt {
  let peak = time / 2
  if peak * (time - peak) <= record {
    return 0
  }
  for lo = 0N, hi = peak; lo < hi; {
    let mid = (lo + hi) / 2
    if mid * (time - mid) > record {
      continue lo, mid
    } else {
      continue mid + 1, hi
    }
  } nobreak {
    time - 2 * lo + 1
  }
}

///|
fn solve(input : String, join~ : Bool) -> String raise {
  guard input.trim().split_once("\n")
    is Some(([.. "Time:", .. t], [.. "Distance:", .. d])) else {
    fail("Expected time and distance rows")
  }
  let times = numbers(t, join)
  let records = numbers(d, join)
  guard !times.is_empty() && times.length() == records.length() else {
    fail("Expected a distance for each time")
  }
  for i, time in times; product = 1N {
    continue product * wins(time, records[i])
  } nobreak {
    product.to_string()
  }
}

///|
/// ```mbt check
/// test {
///   assert_eq(@day06.part1("Time: 7\nDistance: 9"), "4")
/// }
/// ```
pub fn part1(input : String) -> String raise {
  solve(input, join=false)
}

///|
/// ```mbt check
/// test {
///   assert_eq(@day06.part2("Time: 1 0\nDistance: 2 4"), "1")
/// }
/// ```
pub fn part2(input : String) -> String raise {
  solve(input, join=true)
}
