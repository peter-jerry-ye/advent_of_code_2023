///|
fn stride(width : Int32, height : Int32) -> Int32 {
  for a = width, b = height; b != 0; {
    continue b, a % b
  } nobreak {
    width / a * height
  }
}

///|
// Fit three points and require four additional exact predictions. Try
// double spacing too: the tile period need not preserve step parity.
fn extrapolate(samples : Array[Int64], remaining : Int32) -> Int64? {
  let n = samples.length() - 1
  for gap in 1..<=2 {
    if n < 6 * gap || remaining % gap != 0 {
      continue
    }
    let delta = samples[n] - samples[n - gap]
    let second = delta - samples[n - gap] + samples[n - 2 * gap]
    let stable = for k in 1..<=4 {
      let i = n - k * gap
      if samples[i] - 2L * samples[i - gap] + samples[i - 2 * gap] != second {
        break false
      }
    } nobreak {
      true
    }
    if stable {
      let t = (remaining / gap).to_int64()
      return Some(samples[n] + t * delta + t * (t + 1) / 2 * second)
    }
  }
  None
}

///|
fn reachable(input : String, steps : Int32, tiled~ : Bool) -> Int64 raise {
  let grid = ReadOnlyArray::from_iter(input.trim().split("\n"))
  guard grid is [first, ..] && first.length() > 0 else { fail("empty garden") }
  let w = first.length()
  let h = grid.length()
  let mut origin = None
  for y, row in grid {
    guard row.length() == w else { fail("ragged garden") }
    for x in 0..<w {
      match row[x] {
        'S' => {
          guard origin is None else { fail("multiple starts") }
          origin = Some((x, y))
        }
        '.' | '#' => ()
        _ => fail("unexpected garden cell")
      }
    }
  }
  guard origin is Some((sx, sy)) else { fail("missing start") }
  let period = stride(w, h)
  let radius = if tiled { steps.min((period * 30).min(2500)) } else { steps }
  let side = 2 * radius + 1
  let start = radius * side + radius
  let seen : FixedArray[Byte] = FixedArray::make(side * side, 0)
  seen[start] = 1
  let offsets : ReadOnlyArray[Int32] = [-1, 1, -side, side]
  let counts : FixedArray[Int64] = [0L, 0L]
  let samples = []
  // Every non-isolated vertex can spend two steps retracing an edge.
  // Count each shortest-distance layer just once, by parity.
  for d in 0..<=radius; frontier = [start] {
    counts[d % 2] += frontier.length().to_int64()
    if d == steps {
      return counts[d % 2]
    }
    if frontier.is_empty() {
      return if d == 1 { 0L } else { counts[steps % 2] }
    }
    if tiled && d % period == steps % period {
      samples.push(counts[d % 2])
      if extrapolate(samples, (steps - d) / period) is Some(answer) {
        return answer
      }
    }
    if d == radius {
      break
    }
    let next = []
    for pos in frontier {
      for offset in offsets {
        let p = pos + offset
        if seen[p] != 0 {
          continue
        }
        seen[p] = 1
        let x = p % side - radius + sx
        let y = p / side - radius + sy
        if !tiled && (x < 0 || y < 0 || x >= w || y >= h) {
          continue
        }
        if grid[(y % h + h) % h][(x % w + w) % w] != '#' {
          next.push(p)
        }
      }
    }
    continue next
  }
  fail("no verified quadratic growth within sampling budget")
}

///|
/// Count plots after 64 finite steps. `part1("S.")` returns `"1"`.
pub fn part1(input : String) -> String raise {
  reachable(input, 64, tiled=false).to_string()
}

///|
/// Count plots on a repeating map. `part2("S")` returns `"702322399865956"`.
pub fn part2(input : String) -> String raise {
  reachable(input, 26501365, tiled=true).to_string()
}
