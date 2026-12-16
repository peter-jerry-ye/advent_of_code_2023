///|
test "sample" {
  let platform =
    #|O....#....
    #|O.OO#....#
    #|.....##...
    #|OO.#O....O
    #|.O.....O#.
    #|O.#..O.#.#
    #|..O..#O..O
    #|.......O..
    #|#....###..
    #|#OO..#....
  inspect(@day14.part1(platform), content="136")
  inspect(@day14.part2(platform), content="64")
}

///|
test "rectangular board, barriers and fixed points" {
  inspect(@day14.part1("..\nO#\nOO"), content="6")
  inspect(@day14.part2("O..\n..."), content="1")
  inspect(@day14.part2("O#O"), content="2")
}
