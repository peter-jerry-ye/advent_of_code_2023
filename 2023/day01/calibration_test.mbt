///|
test "calibration samples" {
  inspect(
    @day01.part1("1abc2\npqr3stu8vwx\na1b2c3d4e5f\ntreb7uchet"),
    content="142",
  )
  let input =
    #|two1nine
    #|eightwothree
    #|abcone2threexyz
    #|xtwone3four
    #|4nineeightseven2
    #|zoneight234
    #|7pqrstsixteen
  inspect(@day01.part2(input), content="281")
}

///|
test "overlap, zero and single digit" {
  inspect(@day01.part2("twone\noneight\n0nine\n"), content="48")
  inspect(@day01.part1("one7two\n0"), content="77")
}
