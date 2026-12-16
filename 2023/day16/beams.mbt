///|
fn parse(input : String) -> ReadOnlyArray[StringView] raise {
  let rows = ReadOnlyArray::from_iter(input.trim().split("\n"))
  guard rows.length() > 0 && rows[0].length() > 0 else { fail("empty grid") }
  for row in rows {
    guard row.length() == rows[0].length() else { fail("ragged grid") }
    for tile in row {
      guard tile is ('.' | '-' | '|' | '/' | '\\') else { fail("invalid tile") }
    }
  }
  rows
}

///|
// Directions are east, south, west, north. Each cell can be entered once
// per direction; a repeated entry has exactly the same future.
fn energized(
  rows : ReadOnlyArray[StringView],
  x : Int32,
  y : Int32,
  direction : Int32,
) -> Int32 {
  let w = rows[0].length()
  let h = rows.length()
  let seen = FixedArray::make(w * h, 0)
  let pending = [(x, y, direction)]
  let dx : ReadOnlyArray[Int32] = [1, 0, -1, 0]
  let dy : ReadOnlyArray[Int32] = [0, 1, 0, -1]
  for count = 0 {
    guard pending.pop() is Some((col, row, d)) else { break count }
    if col < 0 || col >= w || row < 0 || row >= h {
      continue count
    }
    let i = row * w + col
    let mask = 1 << d
    if (seen[i] & mask) != 0 {
      continue count
    }
    let first_visit = seen[i] == 0
    seen[i] = seen[i] | mask
    let next = match rows[row][col] {
      '/' => 3 - d
      '\\' => d ^ 1
      '|' if d % 2 == 0 => {
        pending.push((col, row - 1, 3))
        1
      }
      '-' if d % 2 == 1 => {
        pending.push((col - 1, row, 2))
        0
      }
      _ => d
    }
    pending.push((col + dx[next], row + dy[next], next))
    continue if first_visit { count + 1 } else { count }
  }
}

///|
/// ```mbt check
/// test {
///   assert_eq(@day16.part1("..|."), "3")
/// }
/// ```
pub fn part1(input : String) -> String raise {
  energized(parse(input), 0, 0, 0).to_string()
}

///|
/// ```mbt check
/// test {
///   assert_eq(@day16.part2("...."), "4")
/// }
/// ```
pub fn part2(input : String) -> String raise {
  let rows = parse(input)
  let w = rows[0].length()
  let h = rows.length()
  let vertical = for x in 0..<w; best = 0 {
    continue best
      .max(energized(rows, x, 0, 1))
      .max(energized(rows, x, h - 1, 3))
  } nobreak {
    best
  }
  for y in 0..<h; best = vertical {
    continue best
      .max(energized(rows, 0, y, 0))
      .max(energized(rows, w - 1, y, 2))
  } nobreak {
    best.to_string()
  }
}
