///|
priv enum Kind {
  Broadcast
  Flip
  Conjunction
  Sink
}

///|
priv struct Node {
  mut kind : Kind
  mut outputs : ReadOnlyArray[String]
  inputs : Map[String, Bool]
  mut on : Bool
}

///|
type Network = Map[String, Node]

///|
fn parse(input : String) -> Network raise {
  let net : Network = Map([])
  fn node(name : String) -> Node {
    if !net.contains(name) {
      net[name] = { kind: Sink, outputs: [], inputs: Map([]), on: false, }
    }
    net[name]
  }
  for line in input.trim().split("\n") {
    let (kind, name, targets) = lexmatch line {
      (re"^broadcaster +-> +", after=targets) =>
        (Broadcast, "broadcaster", targets)
      (
        re"^" +
        (re"[%&]" as sigil) +
        (re"[a-zA-Z0-9_]+" as name) +
        re" +-> +",
        after=targets,
      ) =>
        (
          if sigil == '%' {
            Flip
          } else {
            Conjunction
          },
          name.to_owned(),
          targets,
        )
      _ => fail("invalid module")
    }
    let current = node(name)
    guard current.kind is Sink else { fail("invalid or duplicate module") }
    current.kind = kind
    current.outputs = ReadOnlyArray::from_iter(
      targets.split(",").map(s => s.trim().to_owned()),
    )
    for target in current.outputs {
      guard target != "" else { fail("empty destination") }
      node(target).inputs[name] = false
    }
  }
  guard net.get("broadcaster") is Some({ kind: Broadcast, .. }) else {
    fail("missing broadcaster")
  }
  net
}

///|
// Record deliveries, including sinks and pulses ignored by flip-flops.
fn press(net : Network, watch : (String, String, Bool) -> Unit) -> Bool {
  let queue = [("button", "broadcaster", false)]
  // hit describes the already delivered prefix queue[0:i].
  for i = 0, hit = false; i < queue.length(); {
    let (source, dest, high) = queue[i]
    watch(source, dest, high)
    let delivered = hit || (dest == "rx" && !high)
    let node = net[dest]
    let output = match node.kind {
      Sink => continue i + 1, delivered
      Broadcast => high
      Flip => {
        if high {
          continue i + 1, delivered
        }
        node.on = !node.on
        node.on
      }
      Conjunction => {
        node.inputs[source] = high
        !node.inputs.values().all(x => x)
      }
    }
    for next in node.outputs {
      queue.push((dest, next, output))
    }
    continue i + 1, delivered
  } nobreak {
    hit
  }
}

///|
/// Count pulse products. `part1("broadcaster -> rx")` returns `"0"`.
pub fn part1(input : String) -> String raise {
  let net = parse(input)
  let mut high = 0L
  let mut low = 0L
  for _ in 0..<1000 {
    ignore(
      press(net, (_, _, pulse) => if pulse { high += 1 } else { low += 1 }),
    )
  }
  (low * high).to_string()
}
