///|
test "schematic sample" {
  let input =
    #|467..114..
    #|...*......
    #|..35..633.
    #|......#...
    #|617*......
    #|.....+.58.
    #|..592.....
    #|......755.
    #|...$.*....
    #|.664.598..
  inspect(@day03.part1(input), content="4361")
  inspect(@day03.part2(input), content="467835")
}

///|
test "one number can touch several stars with multiple digits" {
  inspect(@day03.part1("12.\n**.\n12."), content="24")
  inspect(@day03.part2("12.\n**.\n12."), content="288")
  inspect(@day03.part2("1*2\n.3."), content="0")
  inspect(@day03.part1("1.\n.#"), content="1")
}
