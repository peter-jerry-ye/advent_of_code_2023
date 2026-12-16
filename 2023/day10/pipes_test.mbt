///|
test "sample distances" {
  assert_eq(@day10.part1(".....\n.S-7.\n.|.|.\n.L-J.\n....."), "4")
  assert_eq(@day10.part1("..F7.\n.FJ|.\nSJ.L7\n|F--J\nLJ..."), "8")
}

///|
test "sample with narrow channels" {
  let input =
    #|...........
    #|.S-------7.
    #|.|F-----7|.
    #|.||.....||.
    #|.||.....||.
    #|.|L-7.F-J|.
    #|.|..|.|..|.
    #|.L--J.L--J.
    #|...........
  assert_eq(@day10.part2(input), "4")
}

///|
test "reverse orientation and stray pipes" {
  assert_eq(@day10.part2("F--7\n|F7|\nL--S"), "2")
}

///|
test "reject duplicate starts within a row or across rows" {
  let cases : ReadOnlyArray[String] = ["S7S\nLJ.", "S7.\nLJS"]
  for input in cases {
    try @day10.part1(input) catch {
      _ => ()
    } noraise {
      _ => fail("Expected multiple starts error")
    }
  }
}

///|
test "open loop" {
  try @day10.part1("S-7\n|..\nL-J") catch {
    _ => ()
  } noraise {
    _ => fail("Expected open pipe error")
  }
}
