///|
test "sample" {
  let patterns =
    #|#.##..##.
    #|..#.##.#.
    #|##......#
    #|##......#
    #|..#.##.#.
    #|..##..##.
    #|#.#.##.#.
    #|
    #|#...##..#
    #|#....#..#
    #|..##..###
    #|#####.##.
    #|#####.##.
    #|..##..###
    #|#....#..#
  inspect(@day13.part1(patterns), content="405")
  inspect(@day13.part2(patterns), content="400")
}

///|
test "unpaired edge ignored; perfect axis excluded for part two" {
  inspect(@day13.part1("##."), content="1")
  inspect(@day13.part2("##."), content="2")
}
