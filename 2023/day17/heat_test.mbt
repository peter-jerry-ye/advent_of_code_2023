///|
test "sample" {
  let input =
    #|2413432311323
    #|3215453535623
    #|3255245654254
    #|3446585845452
    #|4546657867536
    #|1438598798454
    #|4457876987766
    #|3637877979653
    #|4654967986887
    #|4564679986453
    #|1224686865563
    #|2546548887735
    #|4322674655533
  assert_eq(@day17.part1(input), "102")
  assert_eq(@day17.part2(input), "94")
}

///|
test "last segment must also be legal" {
  let input =
    #|111111111111
    #|999999999991
    #|999999999991
    #|999999999991
    #|999999999991
  assert_eq(@day17.part2(input), "71")
  try @day17.part2("1234") catch {
    _ => ()
  } noraise {
    _ => fail("expected unreachable goal")
  }
  assert_eq(@day17.part1("9"), "0")
}
