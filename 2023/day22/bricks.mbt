///|
priv struct Brick {
  x : Int32
  y : Int32
  z : Int32
  end_x : Int32
  end_y : Int32
  height : Int32
}

///|
fn point(s : StringView) -> (Int32, Int32, Int32) raise {
  lexmatch s.trim() {
    (re"^[+\-]?[0-9]+" as x) +
    re"[[:space:]]*,[[:space:]]*" +
    (re"[+\-]?[0-9]+" as y) +
    re"[[:space:]]*,[[:space:]]*" +
    (re"[+\-]?[0-9]+$" as z) =>
      (@string.parse_int(x), @string.parse_int(y), @string.parse_int(z))
    _ => fail("invalid coordinate")
  }
}

///|
fn parse(input : String) -> Array[Brick] raise {
  let bricks = []
  for line in input.trim().split("\n") {
    guard line.split_once("~") is Some((a, b)) else { fail("invalid brick") }
    let (x, y, z) = point(a)
    let (u, v, w) = point(b)
    guard z > 0 &&
      w > 0 &&
      ((x == u && y == v) || (z == w && (x == u || y == v))) else {
      fail("expected axis-aligned brick above ground")
    }
    bricks.push(Brick::{
      x: x.min(u),
      y: y.min(v),
      z: z.min(w),
      end_x: x.max(u),
      end_y: y.max(v),
      height: (z - w).abs() + 1,
    })
  }
  bricks.sort_by((a, b) => a.z.compare(b.z))
  bricks
}

///|
// The ground (0) roots a dominator tree. A brick falls iff the removed
// brick lies on every path to ground. Its immediate dominator is therefore
// the deepest common ancestor of all the columns supporting it.
fn settle(input : String) -> (Int32, Int64) raise {
  let bricks = parse(input)
  let tops : Map[(Int32, Int32), (Int32, Int32)] = Map([])
  let parent = FixedArray::make(bricks.length() + 1, 0)
  let depth = FixedArray::make(bricks.length() + 1, 0)
  let safe = FixedArray::make(bricks.length() + 1, true)
  fn common_ancestor(a : Int32, b : Int32) -> Int32 {
    // Each step reduces the sum of depths without changing the LCA.
    for u = a, v = b; u != v; {
      if depth[u] > depth[v] {
        continue parent[u], v
      }
      continue u, parent[v]
    } nobreak {
      u
    }
  }
  for i, brick in bricks; total = 0L {
    let mut floor = 0
    let mut root = 0
    for x in brick.x..<=brick.end_x {
      for y in brick.y..<=brick.end_y {
        guard tops.get((x, y)) is Some((z, id)) else { continue }
        if z > floor {
          floor = z
          root = id
        } else if z == floor {
          root = common_ancestor(root, id)
        }
      }
    }
    guard floor < brick.z else { fail("brick intersects settled structure") }
    parent[i + 1] = root
    depth[i + 1] = depth[root] + 1
    safe[root] = false
    for x in brick.x..<=brick.end_x {
      for y in brick.y..<=brick.end_y {
        tops[(x, y)] = (floor + brick.height, i + 1)
      }
    }
    // Each strict ancestor except the ground causes this brick to fall.
    continue total + depth[root].to_int64()
  } nobreak {
    (safe[1:].iter().filter(x => x).count(), total)
  }
}

///|
/// Count safe removals. For example, `part1("0,0,1~0,0,1")` returns `"1"`.
pub fn part1(input : String) -> String raise {
  settle(input).0.to_string()
}

///|
/// Sum cascade sizes. For example, `part2("0,0,1~0,0,1")` returns `"0"`.
pub fn part2(input : String) -> String raise {
  settle(input).1.to_string()
}
