///|
// Subtract (r - p) × (u - v) = 0 for two stones to cancel r × u.
// Columns are rock position, velocity, then the right-hand side.
fn equations(a : Stone, b : Stone) -> ReadOnlyArray[FixedArray[BigInt]] {
  let dp = ReadOnlyArray::makei(3, i => a.p[i] - b.p[i])
  let dv = ReadOnlyArray::makei(3, i => a.v[i] - b.v[i])
  ReadOnlyArray::makei(3, i => {
    let j = (i + 1) % 3
    let k = (i + 2) % 3
    let row : FixedArray[BigInt] = FixedArray::make(7, 0)
    row[j] = dv[k]
    row[k] = -dv[j]
    row[j + 3] = -dp[k]
    row[k + 3] = dp[j]
    row[6] = a.p[j] * a.v[k] -
      a.p[k] * a.v[j] -
      b.p[j] * b.v[k] +
      b.p[k] * b.v[j]
    row
  })
}

///|
// Collect independent integer rows, skipping degenerate early pairs. Only
// six pivots are needed, so cross multiplication avoids rational rounding.
fn solve(stones : ArrayView[Stone]) -> FixedArray[BigInt] raise {
  let pivots : FixedArray[FixedArray[BigInt]?] = FixedArray::make(6, None)
  for stone in stones[1:] {
    for row in equations(stone, stones[0]) {
      for i in 0..<6 {
        let factor = row[i]
        if factor == 0 {
          continue
        }
        match pivots[i] {
          None => {
            pivots[i] = Some(row)
            break
          }
          Some(pivot) =>
            for j in i..<=6 {
              row[j] = row[j] * pivot[i] - factor * pivot[j]
            }
        }
      }
    }
    if pivots.all(p => p is Some(_)) {
      break
    }
  }
  let answer : FixedArray[BigInt] = FixedArray::make(6, 0)
  for offset in 0..<6 {
    let i = 5 - offset
    guard pivots[i] is Some(row) else {
      fail("underdetermined rock trajectory")
    }
    let rhs = for j in (i + 1)..<6; rhs = row[6] {
      continue rhs - row[j] * answer[j]
    } nobreak {
      rhs
    }
    let value = rhs / row[i]
    guard value * row[i] == rhs else { fail("non-integral rock trajectory") }
    answer[i] = value
  }
  answer
}

///|
// Every axis must give the same nonnegative time, not necessarily integral.
fn collides(rock : ArrayView[BigInt], stone : Stone) -> Bool {
  for i in 0..<3; time = None {
    let distance = stone.p[i] - rock[i]
    let speed = rock[i + 3] - stone.v[i]
    if speed == 0 {
      if distance != 0 {
        return false
      }
      continue time
    }
    if distance * speed < 0 {
      return false
    }
    if time is Some((n, d)) && n * speed != distance * d {
      return false
    }
    continue Some((distance, speed))
  } nobreak {
    true
  }
}

///|
/// Return the sum of the integral rock's initial coordinates.
/// ```mbt check
/// test {
///   let input = "19,13,30 @ -2,1,-2\n18,19,22 @ -1,-1,-2\n20,25,34 @ -2,-2,-4"
///   inspect(@day24.part2(input), content="47")
/// }
/// ```
pub fn part2(input : String) -> String raise {
  let stones = parse(input)
  let rock = solve(stones)
  for stone in stones {
    guard collides(rock, stone) else { fail("no common future trajectory") }
  }
  (rock[0] + rock[1] + rock[2]).to_string()
}
