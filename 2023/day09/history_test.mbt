///|
test "sample" {
  let input = "0 3 6 9 12 15\n1 3 6 10 15 21\n10 13 16 21 30 45"
  assert_eq(@day09.part1(input), "114")
  assert_eq(@day09.part2(input), "2")
}

///|
test "singleton, constant and descending histories" {
  let input = "-8\n5 5 5\n0  -2 -4\n"
  assert_eq(@day09.part1(input), "-9")
  assert_eq(@day09.part2(input), "-1")
}
