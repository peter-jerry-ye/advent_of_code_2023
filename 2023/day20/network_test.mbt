///|
test "samples" {
  let a =
    #|broadcaster -> a, b, c
    #|%a -> b
    #|%b -> c
    #|%c -> inv
    #|&inv -> a
  let b =
    #|broadcaster -> a
    #|%a -> inv, con
    #|&inv -> b
    #|%b -> con
    #|&con -> output
  assert_eq(@day20.part1(a), "32000000")
  assert_eq(@day20.part1(b), "11687500")
}

///|
test "module names with digits and padded arrows" {
  assert_eq(@day20.part2("broadcaster  ->  f1\n%f1  ->  rx"), "2")
}

///|
test "direct and multiple rx predecessors" {
  assert_eq(@day20.part2("broadcaster -> rx"), "1")
  assert_eq(@day20.part2("broadcaster -> a, b\n%a -> rx\n%b -> rx"), "2")
}

///|
test "periods 3 and 4: FIFO ordering prevents a hit at 4; remembered high at 7" {
  let network =
    #|broadcaster -> a, c
    #|%a -> b
    #|%b -> a, inv
    #|&inv -> gate
    #|%c -> d
    #|%d -> gate
    #|&gate -> rx
  assert_eq(@day20.part2(network), "7")
}

///|
test "high then low in one press is not simultaneous" {
  let s = "broadcaster -> a, a, b, b\n%a -> gate\n%b -> gate\n&gate -> rx"
  try @day20.part2(s) catch {
    _ => ()
  } noraise {
    _ => fail("rx cannot receive low")
  }
}
