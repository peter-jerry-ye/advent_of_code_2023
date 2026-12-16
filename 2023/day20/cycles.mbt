///|
// An input's upstream closure evolves deterministically. Also include
// that input's remembered bit, which may stay high across silent presses.
priv struct Branch {
  source : String
  nodes : ReadOnlyArray[Node]
  gate : Node
  seen : Map[String, Int32]
  phases : Array[(Int32, String)]
  mut period : Int32
}

///|
fn branch(net : Network, gate : Node, source : String) -> Branch {
  let closure : Map[String, Node] = Map([])
  fn visit(name : String) -> Unit {
    if closure.contains(name) {
      return
    }
    closure[name] = net[name]
    for prev in net[name].inputs.keys() {
      visit(prev)
    }
  }
  visit(source)
  {
    source,
    gate,
    nodes: ReadOnlyArray::from_iter(closure.values()),
    seen: Map([]),
    phases: [],
    period: 0,
  }
}

///|
fn Branch::state(self : Branch) -> String {
  let s = StringBuilder()
  fn bit(x : Bool) -> Unit {
    s.write_char(if x { '1' } else { '0' })
  }
  bit(self.gate.inputs[self.source])
  for node in self.nodes {
    match node.kind {
      Flip => bit(node.on)
      Conjunction =>
        for x in node.inputs.values() {
          bit(x)
        }
      _ => ()
    }
  }
  s.to_string()
}

///|
fn Branch::restore(self : Branch, state : String) -> Unit {
  self.gate.inputs[self.source] = state[0] == '1'
  let mut i = 1
  for node in self.nodes {
    match node.kind {
      Flip => {
        node.on = state[i] == '1'
        i += 1
      }
      Conjunction =>
        for name in node.inputs.keys() {
          node.inputs[name] = state[i] == '1'
          i += 1
        }
      _ => ()
    }
  }
}

///|
// Add a possibly non-coprime constraint x = b (mod n) to x = a (mod m).
fn merge(a : Int64, m : Int64, b : Int64, n : Int64) -> (Int64, Int64)? raise {
  for u = m % n, v = n, s = 1L, t = 0L; v != 0; {
    continue v, u % v, t, s - u / v * t
  } nobreak {
    let diff = b - a % n
    if diff % u != 0 {
      return None
    }
    let factor = n / u
    guard m <= 9223372036854775807L / factor else {
      fail("cycle exceeds Int64")
    }
    let k = (diff / u * s % factor + factor) % factor
    Some((a + m * k, m * factor))
  }
}

///|
// A phase where a bit was high at any point is necessary, not sufficient.
// Verify each compatible combination by restoring its state and running
// the actual FIFO press. Shared ancestors agree by construction (CRT).
fn solve_cycles(
  net : Network,
  branches : ReadOnlyArray[Branch],
  floor : Int64,
) -> Int64 raise {
  let mut best : Int64? = None
  fn search(index : Int32, a : Int64, m : Int64) -> Unit raise {
    let next = if a >= floor { a } else { floor + (m - (floor - a) % m) % m }
    if best is Some(limit) && next >= limit {
      return
    }
    if index == branches.length() {
      // Restore every branch again: previous verification presses mutated them.
      for br in branches {
        for (phase, state) in br.phases {
          if next % br.period.to_int64() ==
            phase.to_int64() % br.period.to_int64() {
            br.restore(state)
            break
          }
        }
      }
      if press(net, (_, _, _) => ()) {
        best = Some(next)
      }
      return
    }
    let br = branches[index]
    let n = br.period.to_int64()
    for (phase, _) in br.phases {
      if merge(a, m, phase.to_int64() % n, n) is Some((residue, period)) {
        search(index + 1, residue, period)
      }
    }
  }
  search(0, 0, 1)
  guard best is Some(answer) else { fail("rx never receives low") }
  answer
}

///|
/// Find the first low delivery to rx. `part2("broadcaster -> rx")` returns `"1"`.
pub fn part2(input : String) -> String raise {
  let net = parse(input)
  guard net.get("rx") is Some(rx) && !rx.inputs.is_empty() else {
    fail("missing rx input")
  }
  // Other topologies use an exact cycle over the complete rx ancestry.
  let gate_name = match ReadOnlyArray::from_iter(rx.inputs.keys()) {
    [name] if net[name].kind is Conjunction => name
    _ => "rx"
  }
  let gate = net[gate_name]
  let branches = ReadOnlyArray::from_iter(
    gate.inputs.keys().map(name => branch(net, gate, name)),
  )
  for step = 1; ; step = step + 1 {
    let active : Map[String, String] = Map([])
    for br in branches {
      if br.period != 0 {
        continue
      }
      let state = br.state()
      if br.seen.get(state) is Some(start) {
        br.period = step - start
        br.phases.retain(pair => pair.0 >= start)
      } else {
        br.seen[state] = step
        active[br.source] = state
      }
    }
    if active.is_empty() {
      guard gate_name != "rx" else { fail("rx never receives low") }
      return solve_cycles(net, branches, step.to_int64()).to_string()
    }
    let highs : Map[String, Bool] = Map([])
    if press(net, (source, dest, high) => {
        if dest == gate_name && high {
          highs[source] = true
        }
      }) {
      return step.to_string()
    }
    for br in branches {
      if active.get(br.source) is Some(state) &&
        (state[0] == '1' || highs.contains(br.source)) {
        br.phases.push((step, state))
      }
    }
  }
}
