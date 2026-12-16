///|
test "sample" {
  let input = "32T3K 765\nT55J5 684\nKK677 28\nKTJJT 220\nQQQJA 483"
  assert_eq(@day07.part1(input), "6440")
  assert_eq(@day07.part2(input), "5905")
}

///|
test "whitespace between fields and full-record matching" {
  assert_eq(@day07.part1(" 22222\t10  \n 33333   2 "), "14")
  try @day07.part1("22222 10 extra") catch {
    _ => ()
  } noraise {
    _ => fail("Expected trailing data error")
  }
}

///|
test "joker forms a full house but remains low in a tie" {
  assert_eq(@day07.part2("J2233 10\n22234 1\n22233 100"), "321")
  assert_eq(@day07.part2("JJJJJ 10\nJAAAA 1\nAAAAA 100"), "312")
}
