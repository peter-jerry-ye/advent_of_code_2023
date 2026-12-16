///|
priv struct Network {
  directions : StringView
  edges : Map[StringView, (StringView, StringView)]
}

///|
fn parse(input : String) -> Network raise {
  let rows = input.trim().split("\n")
  guard rows.next() is Some(directions) && !directions.is_empty() else {
    fail("Missing directions")
  }
  for c in directions {
    guard c is ('L' | 'R') else { fail("Invalid direction") }
  }
  let edges = Map([])
  for row in rows {
    lexmatch row.trim() {
      re"^$" => continue
      (re"^[A-Za-z0-9_]+" as name) +
      re"[ \t]*=[ \t]*\([ \t]*" +
      (re"[A-Za-z0-9_]+" as left) +
      re"[ \t]*,[ \t]*" +
      (re"[A-Za-z0-9_]+" as right) +
      re"[ \t]*\)$" => {
        guard !edges.contains(name) else { fail("Duplicate node") }
        edges[name] = (left, right)
      }
      _ => fail("Invalid node: \{row}")
    }
  }
  { directions, edges, }
}

///|
priv struct Orbit {
  hits : Array[Bool]
  prefix : Int32
  period : Int32
}

///|
fn Network::trace(
  self : Network,
  start : StringView,
  target : (StringView) -> Bool,
) -> Orbit raise {
  let seen = Map([])
  let hits = []
  for node = start {
    let step = hits.length()
    let phase = step % self.directions.length()
    let state = (node, phase)
    if seen.get(state) is Some(prefix) {
      break { hits, prefix, period: step - prefix, }
    }
    seen[state] = step
    hits.push(target(node))
    guard self.edges.get(node) is Some((left, right)) else {
      fail("Missing node: \{node}")
    }
    continue if self.directions[phase] == 'L' { left } else { right }
  }
}

///|
/// ```mbt check
/// test {
///   assert_eq(@day08.part1("L\nAAA=(ZZZ,AAA)\nZZZ=(ZZZ,ZZZ)"), "1")
/// }
/// ```
pub fn part1(input : String) -> String raise {
  let orbit = parse(input).trace("AAA", name => name == "ZZZ")
  for i, hit in orbit.hits {
    if hit {
      return i.to_string()
    }
  }
  fail("ZZZ is unreachable")
}

///|
/// ```mbt check
/// test {
///   assert_eq(@day08.part2("R\n11A=(11A,11Z)\n11Z=(11A,11A)"), "1")
/// }
/// ```
pub fn part2(input : String) -> String raise {
  let network = parse(input)
  let orbits = []
  for name, _ in network.edges {
    if name.has_suffix("A") {
      orbits.push(network.trace(name, node => node.has_suffix("Z")))
    }
  }
  guard !orbits.is_empty() else { fail("No starts") }
  let cutoff = orbits.fold(init=0, (limit, orbit) => {
    if orbit.prefix > limit {
      orbit.prefix
    } else {
      limit
    }
  })
  // Before all paths are periodic, even an isolated hit can be the answer.
  for t in 0..<cutoff {
    if orbits.all(o => {
        let index = if t < o.prefix {
          t
        } else {
          o.prefix + (t - o.prefix) % o.period
        }
        o.hits[index]
      }) {
      return t.to_string()
    }
  }
  synchronize(orbits, BigInt::from_int(cutoff)).to_string()
}
