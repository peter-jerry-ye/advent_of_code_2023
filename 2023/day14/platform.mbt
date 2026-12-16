///|
priv struct Platform {
  cells : FixedArray[Char]
  width : Int32
  height : Int32
}

///|
fn parse(input : String) -> Platform raise {
  let rows = ReadOnlyArray::from_iter(input.trim().split("\n"))
  guard rows is [first, ..] && !first.is_empty() else { fail("empty platform") }
  let width = first.length()
  for row in rows {
    guard row.length() == width else { fail("ragged platform") }
  }
  let cells = FixedArray::make(width * rows.length(), '.')
  for y, row in rows {
    for x, c in row {
      guard c is ('.' | 'O' | '#') else { fail("invalid platform cell") }
      cells[y * width + x] = c
    }
  }
  { cells, width, height: rows.length(), }
}

///|
// Compact each obstacle-delimited segment toward the start of the scan.
fn Platform::compact(
  self : Platform,
  start : Int32,
  stride : Int32,
  length : Int32,
) -> Unit {
  for i in 0..<length; dest = start {
    let pos = start + i * stride
    match self.cells[pos] {
      '#' => continue pos + stride
      'O' => {
        self.cells[pos] = '.'
        self.cells[dest] = 'O'
        continue dest + stride
      }
      _ => continue dest
    }
  }
}

///|
fn Platform::north(self : Platform) -> Unit {
  for x in 0..<self.width {
    self.compact(x, self.width, self.height)
  }
}

///|
fn Platform::spin(self : Platform) -> Unit {
  self.north()
  for y in 0..<self.height {
    self.compact(y * self.width, 1, self.width)
  }
  for x in 0..<self.width {
    self.compact((self.height - 1) * self.width + x, -self.width, self.height)
  }
  for y in 0..<self.height {
    self.compact((y + 1) * self.width - 1, -1, self.width)
  }
}

///|
fn Platform::load(self : Platform) -> String {
  for pos, c in self.cells; total = 0L {
    if c == 'O' {
      continue total + (self.height - pos / self.width).to_int64()
    }
    continue total
  } nobreak {
    total.to_string()
  }
}

///|
/// ```mbt check
/// test {
///   inspect(@day14.part1(".\nO"), content="2")
/// }
/// ```
pub fn part1(input : String) -> String raise {
  let platform = parse(input)
  platform.north()
  platform.load()
}

///|
/// ```mbt check
/// test {
///   inspect(@day14.part2(".\nO"), content="1")
/// }
/// ```
pub fn part2(input : String) -> String raise {
  let platform = parse(input)
  let seen : Map[String, Int32] = Map([])
  let target = 1_000_000_000
  for tick in 0..<target {
    // Match full configurations at spin boundaries, never just loads.
    let key = String::from_array(platform.cells)
    if seen.get(key) is Some(first) {
      let remaining = (target - tick) % (tick - first)
      for _ in 0..<remaining {
        platform.spin()
      }
      break
    }
    seen[key] = tick
    platform.spin()
  }
  platform.load()
}
