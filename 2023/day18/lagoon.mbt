///|
fn instruction(line : StringView, encoded : Bool) -> (UInt16, Int64) raise {
  let (dir, distance, color) = lexmatch line.trim() {
    (re"^[^ \t]+" as dir) +
    re"[ \t]+" +
    (re"[^ \t]+" as distance) +
    re"[ \t]+" +
    (re"[^ \t]+$" as color) => (dir, distance, color)
    _ => fail("malformed dig instruction")
  }
  if encoded {
    lexmatch color {
      re"^\(#" + (re"[0-9a-fA-F]{5}" as hex) + (re"[0-3]" as code) + re"\)$" =>
        ("RDLU"[code.to_int() - '0'], @string.parse_int64(hex, radix=16))
      _ => fail("malformed color")
    }
  } else {
    guard dir.length() == 1 else { fail("invalid direction") }
    (dir[0], @string.parse_int64(distance))
  }
}

///|
// For an axis-aligned loop, integrating x dy gives signed area.
// Pick's theorem then adds half the boundary and one for inclusive fill.
fn lagoon(input : String, encoded : Bool) -> String raise {
  for
    line in input.trim().split("\n")
    x = 0L, y = 0L, area = 0L, perimeter = 0L {
    let (dir, n) = instruction(line, encoded)
    guard n >= 0 else { fail("negative distance") }
    let (dx, dy) = match dir {
      'R' => (n, 0L)
      'L' => (-n, 0L)
      'U' => (0L, -n)
      'D' => (0L, n)
      _ => fail("unknown direction")
    }
    continue x + dx, y + dy, area + x * dy, perimeter + n
  } nobreak {
    guard x == 0 && y == 0 && perimeter > 0 else {
      fail("expected closed trench")
    }
    (area.abs() + perimeter / 2 + 1).to_string()
  }
}

///|
/// ```mbt check
/// test {
///   assert_eq(@day18.part1("R 1 x\nD 1 x\nL 1 x\nU 1 x"), "4")
/// }
/// ```
pub fn part1(input : String) -> String raise {
  lagoon(input, false)
}

///|
/// ```mbt check
/// test {
///   let plan = "R 1 (#000010)\nD 1 (#000011)\nL 1 (#000012)\nU 1 (#000013)"
///   assert_eq(@day18.part2(plan), "4")
/// }
/// ```
pub fn part2(input : String) -> String raise {
  lagoon(input, true)
}
