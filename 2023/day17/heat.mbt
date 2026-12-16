///|
// Dijkstra on turning points. Each edge is a complete legal run, so only
// the next axis (0 horizontal, 1 vertical) matters at a given cell.
fn solve(input : String, shortest : Int32, longest : Int32) -> String raise {
  let rows = ReadOnlyArray::from_iter(input.trim().split("\n"))
  guard rows.length() > 0 && rows[0].length() > 0 else { fail("empty grid") }
  let w = rows[0].length()
  let h = rows.length()
  for row in rows {
    guard row.length() == w else { fail("ragged grid") }
    for c in row {
      guard c is ('0'..<='9') else { fail("invalid heat loss") }
    }
  }
  // The queue pops the greatest tuple, hence negative costs.
  let queue = @priority_queue.from_array([(0, 0), (0, 1)])
  let signs : ReadOnlyArray[Int32] = [-1, 1]
  let costs = FixedArray::make(2 * w * h, 0x7fff_ffff)
  costs[0] = 0
  costs[1] = 0
  while queue.pop() is Some((neg, state)) {
    if costs[state] != -neg {
      continue
    }
    let cell = state / 2
    if cell == w * h - 1 {
      return costs[state].to_string()
    }
    let axis = state % 2
    for sign in signs {
      for length in 1..<=longest; previous = costs[state] {
        let delta = sign * length
        let x = cell % w + (if axis == 0 { delta } else { 0 })
        let y = cell / w + (if axis == 1 { delta } else { 0 })
        if x < 0 || x >= w || y < 0 || y >= h {
          break
        }
        let cost = previous + rows[y][x].to_int() - 48
        let next = 2 * (y * w + x) + 1 - axis
        if length >= shortest && cost < costs[next] {
          costs[next] = cost
          queue.push((-cost, next))
        }
        continue cost
      }
    }
  }
  fail("no legal route")
}

///|
/// ```mbt check
/// test {
///   assert_eq(@day17.part1("1234"), "9")
/// }
/// ```
pub fn part1(input : String) -> String raise {
  solve(input, 1, 3)
}

///|
/// ```mbt check
/// test {
///   assert_eq(@day17.part2("12345"), "14")
/// }
/// ```
pub fn part2(input : String) -> String raise {
  solve(input, 4, 10)
}
