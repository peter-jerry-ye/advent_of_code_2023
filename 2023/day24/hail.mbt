///|
priv struct Stone {
  p : ReadOnlyArray[BigInt]
  v : ReadOnlyArray[BigInt]
}

///|
fn vector(text : StringView) -> ReadOnlyArray[BigInt] raise {
  // BigInt parsing accepts a minus sign but not an explicit plus.
  fn decimal(value : StringView) -> BigInt raise {
    @string.parse_bigint(if value is ['+', .. rest] { rest } else { value })
  }
  lexmatch text.trim() {
    (re"^[+\-]?[0-9]+" as x) +
    re"[[:space:]]*,[[:space:]]*" +
    (re"[+\-]?[0-9]+" as y) +
    re"[[:space:]]*,[[:space:]]*" +
    (re"[+\-]?[0-9]+$" as z) => [decimal(x), decimal(y), decimal(z)]
    _ => fail("expected a triple")
  }
}

///|
fn parse(input : String) -> Array[Stone] raise {
  let stones = []
  for line in input.trim().split("\n") {
    guard line.split_once("@") is Some((p, v)) else {
      fail("expected position @ velocity")
    }
    stones.push(Stone::{ p: vector(p), v: vector(v), })
  }
  guard stones.length() >= 2 else { fail("expected multiple hailstones") }
  stones
}

///|
// Solve the 2D system for both times with a shared positive denominator.
// Parallel or coincident tracks have no unique crossing.
fn crosses(a : Stone, b : Stone, lo : BigInt, hi : BigInt) -> Bool {
  let det = a.v[0] * b.v[1] - a.v[1] * b.v[0]
  if det == 0 {
    return false
  }
  let dx = b.p[0] - a.p[0]
  let dy = b.p[1] - a.p[1]
  let ta = dx * b.v[1] - dy * b.v[0]
  let tb = dx * a.v[1] - dy * a.v[0]
  if det > 0 {
    if ta < 0 || tb < 0 {
      return false
    }
  } else if ta > 0 || tb > 0 {
    return false
  }
  let denom = det.abs()
  let lower = lo * denom
  let upper = hi * denom
  for axis in 0..<2 {
    let coord = a.p[axis] * denom + a.v[axis] * ta.abs()
    if coord < lower || coord > upper {
      return false
    }
  }
  true
}

///|
fn count(input : String, lo : BigInt, hi : BigInt) -> String raise {
  let stones = parse(input)
  for i, a in stones; total = 0 {
    continue total + stones[:i].count_if(b => crosses(a, b, lo, hi))
  } nobreak {
    total.to_string()
  }
}

///|
/// Count future XY crossings inside the inclusive puzzle bounds.
/// ```mbt check
/// test {
///   let input = "200000000000000,0,0 @ 0,1,0\n0,200000000000000,0 @ 1,0,0"
///   inspect(@day24.part1(input), content="1")
/// }
/// ```
pub fn part1(input : String) -> String raise {
  count(input, 200000000000000, 400000000000000)
}
