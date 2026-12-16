///|
fn digit(text : StringView, words~ : Bool) -> Int32? {
  if text[0] is ('0'..<='9') {
    return Some(text[0].to_int() - 48)
  }
  if !words {
    return None
  }
  match text {
    [.. "one", ..] => Some(1)
    [.. "two", ..] => Some(2)
    [.. "three", ..] => Some(3)
    [.. "four", ..] => Some(4)
    [.. "five", ..] => Some(5)
    [.. "six", ..] => Some(6)
    [.. "seven", ..] => Some(7)
    [.. "eight", ..] => Some(8)
    [.. "nine", ..] => Some(9)
    _ => None
  }
}

///|
fn calibrate(input : String, words~ : Bool) -> String raise {
  for line in input.split("\n"); sum = 0L {
    if line.is_empty() {
      continue sum
    }
    // Advance just one position even after a match: "twone" contains both digits.
    let value = for i in 0..<line.length(); first = None, last = 0 {
      match digit(line[i:], words~) {
        None => continue first, last
        Some(n) => continue Some(first.unwrap_or(n)), n
      }
    } nobreak {
      guard first is Some(n) else { fail("Missing calibration digit") }
      10 * n + last
    }
    continue sum + value.to_int64()
  } nobreak {
    sum.to_string()
  }
}

///|
/// Sum the first and last numeric digits, e.g. `a7b` contributes 77.
pub fn part1(input : String) -> String raise {
  calibrate(input, words=false)
}

///|
/// Include spelled digits, e.g. `oneight` contributes 18.
pub fn part2(input : String) -> String raise {
  calibrate(input, words=true)
}
