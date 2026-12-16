///|
// Port indices run clockwise from north. Opposite ports differ by two.
fn ports(tile : UInt16) -> (Int32, Int32)? {
  match tile {
    '|' => Some((0, 2))
    '-' => Some((1, 3))
    'L' => Some((0, 1))
    'J' => Some((0, 3))
    '7' => Some((2, 3))
    'F' => Some((1, 2))
    _ => None
  }
}

///|
priv struct Loop {
  length : Int64
  twice_area : Int64
}

///|
fn trace(input : String) -> Loop raise {
  let grid = ReadOnlyArray::from_iter(input.trim().split("\n"))
  guard grid is [first, ..] && !first.is_empty() else { fail("Empty grid") }
  let width = first.length()
  let start = for y, row in grid; found = None {
    guard row.length() == width else { fail("Uneven grid") }
    if row.find_code_unit('S') is Some(x) {
      guard found is None && row.rev_find_code_unit('S') == Some(x) else {
        fail("Multiple starts")
      }
      continue Some((x, y))
    }
    continue found
  } nobreak {
    found
  }
  guard start is Some((sx, sy)) else { fail("Missing start") }
  let steps : ReadOnlyArray[(Int32, Int32)] = [(0, -1), (1, 0), (0, 1), (-1, 0)]
  fn inside(x : Int32, y : Int32) -> Bool {
    x >= 0 && x < width && y >= 0 && y < grid.length()
  }
  let exits = []
  for dir, delta in steps {
    let x = sx + delta.0
    let y = sy + delta.1
    let back = (dir + 2) % 4
    if inside(x, y) &&
      ports(grid[y][x]) is Some((a, b)) &&
      (a == back || b == back) {
      exits.push(dir)
    }
  }
  guard exits is [initial, _] else { fail("Expected two start connections") }
  // Every pipe has degree two, so a reciprocal walk cannot revisit a
  // non-start vertex. Accumulate shoelace terms without storing the path.
  for x = sx, y = sy, dir = initial, length = 0L, area = 0L {
    let (dx, dy) = steps[dir]
    let nx = x + dx
    let ny = y + dy
    let next_area = area + (x * dy - y * dx).to_int64()
    if nx == sx && ny == sy {
      break {
        length: length + 1,
        twice_area: if next_area < 0 {
          -next_area
        } else {
          next_area
        },
      }
    }
    guard inside(nx, ny) && ports(grid[ny][nx]) is Some((a, b)) else {
      fail("Open pipe")
    }
    let back = (dir + 2) % 4
    guard back == a || back == b else { fail("Disconnected pipe") }
    let next_dir = if back == a { b } else { a }
    continue nx, ny, next_dir, length + 1, next_area
  }
}

///|
/// ```mbt check
/// test {
///   assert_eq(@day10.part1("S7\nLJ"), "2")
/// }
/// ```
pub fn part1(input : String) -> String raise {
  (trace(input).length / 2).to_string()
}

///|
/// Pick's theorem counts interior cell centers regardless of stray pipes.
/// ```mbt check
/// test {
///   assert_eq(@day10.part2("S7\nLJ"), "0")
/// }
/// ```
pub fn part2(input : String) -> String raise {
  let path = trace(input)
  ((path.twice_area - path.length + 2) / 2).to_string()
}
