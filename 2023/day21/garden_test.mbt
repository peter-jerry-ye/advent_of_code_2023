///|
test "open tiles and isolated starts" {
  assert_eq(@day21.part1("S"), "0")
  assert_eq(@day21.part1("S..\n..."), "3")
  assert_eq(@day21.part2("S"), "702322399865956")
  assert_eq(@day21.part2("###\n#S#\n###"), "0")
}
