///|
test "samples" {
  let network =
    #|LLR
    #|
    #|AAA = (BBB, BBB)
    #|BBB = (AAA, ZZZ)
    #|ZZZ = (ZZZ, ZZZ)
  assert_eq(@day08.part1(network), "6")
  let ghosts =
    #|LR
    #|
    #|11A = (11B, XXX)
    #|11B = (XXX, 11Z)
    #|11Z = (11B, XXX)
    #|22A = (22B, XXX)
    #|22B = (22C, 22C)
    #|22C = (22Z, 22Z)
    #|22Z = (22B, 22B)
    #|XXX = (XXX, XXX)
  assert_eq(@day08.part2(ghosts), "6")
}

///|
test "flexible node spacing and full-record matching" {
  let input = "R\n \t\n AAA\t= ( AAA ,\tZZZ ) \nZZZ=(ZZZ,ZZZ)"
  assert_eq(@day08.part1(input), "1")
  try @day08.part1(input + " extra") catch {
    _ => ()
  } noraise {
    _ => fail("Expected trailing data error")
  }
}

///|
test "offsets with non-coprime periods and multiple residues" {
  // 1 or 2 mod 4 vs 4 mod 6: first overlap at 10.
  let input =
    #|L
    #|1A=(1Z,1Z)
    #|1Z=(2Z,2Z)
    #|2Z=(1B,1B)
    #|1B=(1A,1A)
    #|2A=(2B,2B)
    #|2B=(2C,2C)
    #|2C=(2D,2D)
    #|2D=(3Z,3Z)
    #|3Z=(2E,2E)
    #|2E=(2A,2A)
  assert_eq(@day08.part2(input), "10")
}

///|
test "transient-only synchronization" {
  assert_eq(
    @day08.part2("L\n1A=(1Z,1Z)\n2A=(1Z,1Z)\n1Z=(BB,BB)\nBB=(BB,BB)"),
    "1",
  )
}

///|
test "incompatible offsets" {
  let input = "L\n1A=(1Z,1Z)\n1Z=(1A,1A)\n2A=(1A,1A)"
  try @day08.part2(input) catch {
    _ => ()
  } noraise {
    _ => fail("Expected no simultaneous finish")
  }
}
