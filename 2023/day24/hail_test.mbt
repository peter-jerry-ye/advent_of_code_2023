///|
test "signed decimal vectors with mixed whitespace" {
  let input = "-1,\t200000000000000 ,+0@+1,0,0\n200000000000000,200000000000001,0 @ 0, -1, 0"
  inspect(@day24.part1(input), content="1")
}

///|
test "reject short and oversized triples before solving" {
  let invalid : ReadOnlyArray[String] = ["1,2", "1,2,3,4"]
  for position in invalid {
    try @day24.part1("\{position} @ 1,1,1\n1,2,3 @ 1,1,0") catch {
      _ => ()
    } noraise {
      _ => fail("expected an invalid coordinate count")
    }
  }
}

///|
test "fraction just outside upper edge, past, and parallel" {
  inspect(
    @day24.part1(
      "400000000000000,200000000000000,0 @ 1,1000,0\n400000000000000,200000000000001,0 @ 1,0,0",
    ),
    content="0",
  )
  inspect(
    @day24.part1("200000000000000,0,0 @ 0,-1,0\n0,200000000000000,0 @ 1,0,0"),
    content="0",
  )
  inspect(@day24.part1("0,0,0 @ 1,1,0\n1,1,1 @ 1,1,0"), content="0")
}

///|
test "dependent rows, large translation, and inconsistent final stone" {
  let input =
    #|1000000000000000019,13,30 @ -2,1,-2
    #|1000000000000000019,13,30 @ -2,1,-2
    #|1000000000000000018,19,22 @ -1,-1,-2
    #|1000000000000000020,25,34 @ -2,-2,-4
  inspect(@day24.part2(input), content="1000000000000000047")
  try @day24.part2(input + "\n1,1,1 @ 0,0,0") catch {
    _ => ()
  } noraise {
    _ => fail("must verify all stones")
  }
}
