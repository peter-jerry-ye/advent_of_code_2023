///|
fn opening(row : StringView) -> Int32 raise {
  guard row.find(".") is Some(x) && row[x + 1:].find(".") is None else {
    fail("expected one trail opening")
  }
  x
}

///|
fn solve(input : String, slippery~ : Bool) -> String raise {
  let rows = ReadOnlyArray::from_iter(input.trim(chars="\n").split("\n"))
  guard rows.length() >= 2 else { fail("expected a trail map") }
  let width = rows[0].length()
  let height = rows.length()
  let start = opening(rows[0])
  let finish = (height - 1) * width + opening(rows[height - 1])
  let size = width * height
  let neighbors : ReadOnlyArray[Array[Int32]] = ReadOnlyArray::makei(size, _ => {
    []
  })
  let forced = FixedArray::make(size, -1)
  for row in rows {
    guard row.length() == width else { fail("ragged trail map") }
  }
  let junctions = []
  let index = FixedArray::make(size, -1)
  let directions : ReadOnlyArray[(Int32, Int32, UInt16)] = [
    (1, 0, '>'),
    (-1, 0, '<'),
    (0, 1, 'v'),
    (0, -1, '^'),
  ]
  for cell in 0..<size {
    let x = cell % width
    let y = cell / width
    let tile = rows[y][x]
    if tile == '#' {
      continue
    }
    guard tile is ('.' | '>' | '<' | '^' | 'v') else { fail("unknown tile") }
    // Topological degree ignores slope directions. A slope only constrains
    // the outgoing step, even if entered from the side.
    for (dx, dy, arrow) in directions {
      let nx = x + dx
      let ny = y + dy
      if nx >= 0 && nx < width && ny >= 0 && ny < height && rows[ny][nx] != '#' {
        let next = ny * width + nx
        neighbors[cell].push(next)
        if tile == arrow {
          forced[cell] = next
        }
      }
    }
    if slippery && tile != '.' && forced[cell] == -1 {
      forced[cell] = -2
    }
    if cell == start || cell == finish || neighbors[cell].length() != 2 {
      index[cell] = junctions.length()
      junctions.push(cell)
    }
  }
  // Degree-two interiors are disjoint. Each directed corridor becomes a
  // weighted edge; a forced reversal invalidates just that traversal.
  let graph : ReadOnlyArray[Array[(Int32, Int32)]] = ReadOnlyArray::makei(
    junctions.length(),
    _ => [],
  )
  for i, source in junctions {
    for first in neighbors[source] {
      for prev = source, cur = first, steps = 1 {
        if slippery && forced[prev] != -1 && forced[prev] != cur {
          break
        }
        if index[cur] >= 0 {
          graph[i].push((index[cur], steps))
          break
        }
        let pair = neighbors[cur]
        let next = if pair[0] == prev { pair[1] } else { pair[0] }
        continue cur, next, steps + 1
      }
    }
  }
  let visited = FixedArray::make(graph.length(), false)
  let target = index[finish]
  fn longest(v : Int32) -> Int32 {
    if v == target {
      return 0
    }
    visited[v] = true
    let best = for (next, distance) in graph[v]; best = -1 {
      if visited[next] {
        continue best
      }
      let tail = longest(next)
      continue if tail < 0 { best } else { best.max(distance + tail) }
    } nobreak {
      best
    }
    visited[v] = false
    best
  }
  let answer = longest(index[start])
  guard answer >= 0 else { fail("no route to exit") }
  answer.to_string()
}

///|
/// Longest simple hike respecting downhill steps.
/// ```mbt check
/// test {
///   inspect(@day23.part1("#.#\n#v#\n#.#"), content="2")
/// }
/// ```
pub fn part1(input : String) -> String raise {
  solve(input, slippery=true)
}

///|
/// Longest simple hike with slopes treated as ordinary paths.
/// ```mbt check
/// test {
///   inspect(@day23.part2("#.#\n#^#\n#.#"), content="2")
/// }
/// ```
pub fn part2(input : String) -> String raise {
  solve(input, slippery=false)
}
