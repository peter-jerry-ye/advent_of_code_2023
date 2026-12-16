///|
test "sample" {
  let input =
    #|jqt: rhn xhk nvd
    #|rsh: frs pzl lsr
    #|xhk: hfx
    #|cmg: qnr nvd lhk bvb
    #|rhn: xhk bvb hfx
    #|bvb: xhk hfx
    #|pzl: lsr hfx nvd
    #|qnr: nvd
    #|ntq: jqt hfx bvb xhk
    #|nvd: lhk
    #|lsr: lhk
    #|rzs: qnr cmg lsr rsh
    #|frs: qnr lhk lsr
  inspect(@day25.part1(input), content="54")
}

///|
test "reciprocal listings are single wires" {
  let input =
    #|a: b c d e f
    #|b: c d e g
    #|c: d e h
    #|d: e
    #|f: g h i j a
    #|g: h i j b
    #|h: i j c
    #|i: j
  inspect(@day25.part1(input), content="25")
}

///|
test "reject cuts smaller and larger than three" {
  let invalid : ReadOnlyArray[String] = [
    "a: b c\nb: c", "a: b c d e\nb: c d e\nc: d e\nd: e",
  ]
  for input in invalid {
    try @day25.part1(input) catch {
      _ => ()
    } noraise {
      _ => fail("expected invalid minimum cut")
    }
  }
}
