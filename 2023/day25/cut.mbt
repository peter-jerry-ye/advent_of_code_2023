///|
priv struct Graph {
  outgoing : Array[Array[Int32]]
  destination : Array[Int32]
}

///|
fn parse(input : String) -> Graph raise {
  let ids : Map[String, Int32] = Map([])
  let graph : Graph = { outgoing: [], destination: [], }
  fn id(name : String) -> Int32 {
    if ids.get(name) is Some(i) {
      return i
    }
    let i = ids.length()
    ids[name] = i
    graph.outgoing.push([])
    i
  }
  let wires : Map[(Int32, Int32), Unit] = Map([])
  for line in input.trim().split("\n") {
    guard line.split_once(":") is Some((name, rest)) && !name.trim().is_empty() else {
      fail("expected a component name and colon")
    }
    let u = id(name.trim().to_owned())
    for word in rest.trim().split(" ") {
      if word.is_empty() {
        continue
      }
      let v = id(word.to_owned())
      guard u != v else { fail("unexpected self-loop") }
      let key = if u < v { (u, v) } else { (v, u) }
      if wires.contains(key) {
        continue
      }
      wires[key] = ()
      // Each wire owns consecutive, oppositely directed arcs.
      let edge = graph.destination.length()
      graph.outgoing[u].push(edge)
      graph.outgoing[v].push(edge + 1)
      graph.destination.push(v)
      graph.destination.push(u)
    }
  }
  guard ids.length() >= 2 else { fail("expected multiple components") }
  graph
}

///|
// Every cut separates vertex zero from some sink. Four augmentations
// suffice to rule out a three-wire cut for that sink, giving O(V*(V+E)).
// A failed BFS leaves exactly the source side of a minimum cut in queue.
fn Graph::partition(self : Graph) -> Int32 raise {
  let n = self.outgoing.length()
  let capacity = FixedArray::make(self.destination.length(), 1)
  let incoming = FixedArray::make(n, -1)
  let queue = FixedArray::make(n, 0)
  for sink in 1..<n; size = 0 {
    capacity.fill(1)
    let next_size = for flow in 0..<=3 {
      incoming.fill(-1)
      incoming[0] = -2
      let mut tail = 1
      for head = 0; head < tail && incoming[sink] == -1; head = head + 1 {
        let u = queue[head]
        for edge in self.outgoing[u] {
          let v = self.destination[edge]
          if capacity[edge] > 0 && incoming[v] == -1 {
            incoming[v] = edge
            queue[tail] = v
            tail += 1
          }
        }
      }
      if incoming[sink] == -1 {
        guard flow == 3 else { fail("minimum cut is below three") }
        break tail
      }
      for v = sink; v != 0; {
        let edge = incoming[v]
        let reverse = edge ^ 1
        capacity[edge] -= 1
        capacity[reverse] += 1
        continue self.destination[reverse]
      }
    } nobreak {
      size
    }
    continue next_size
  } nobreak {
    guard size > 0 else { fail("no three-wire cut") }
    size
  }
}

///|
/// Multiply the group sizes for the puzzle's unique three-wire minimum cut.
/// ```mbt check
/// test {
///   inspect(@day25.part1("a: b c d\nb: c d\nc: d"), content="3")
/// }
/// ```
pub fn part1(input : String) -> String raise {
  let graph = parse(input)
  let size = graph.partition()
  (size.to_int64() * (graph.outgoing.length() - size).to_int64()).to_string()
}
