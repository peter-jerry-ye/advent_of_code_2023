///|
test "sample" {
  let input = "Time:      7  15   30\nDistance:  9  40  200\n"
  assert_eq(@day06.part1(input), "288")
  assert_eq(@day06.part2(input), "71503")
}

///|
test "strict records and exact arithmetic" {
  assert_eq(@day06.part1("Time: 6\nDistance: 9"), "0")
  assert_eq(@day06.part1("Time: 7\nDistance: 10"), "2")
  assert_eq(
    @day06.part2("Time: 10000000000000000000\nDistance: 0"),
    "9999999999999999999",
  )
}
