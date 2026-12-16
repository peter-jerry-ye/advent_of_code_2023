///|
test "game samples" {
  let input =
    #|Game 1: 3 blue, 4 red; 1 red, 2 green, 6 blue; 2 green
    #|Game 2: 1 blue, 2 green; 3 green, 4 blue, 1 red; 1 green, 1 blue
    #|Game 3: 8 green, 6 blue, 20 red; 5 blue, 4 red, 13 green; 5 green, 1 red
    #|Game 4: 1 green, 3 red, 6 blue; 3 green, 6 red; 3 green, 15 blue, 14 red
    #|Game 5: 6 red, 1 blue, 3 green; 2 blue, 1 red, 2 green
  inspect(@day02.part1(input), content="8")
  inspect(@day02.part2(input), content="2286")
}

///|
test "game IDs, exact limits and repeated color" {
  let input = "Game 42: 12 red; 13 green, 14 blue\nGame 9: 7 red, 6 red\n"
  inspect(@day02.part1(input), content="42")
  inspect(@day02.part2(input), content="2184")
}

///|
test "game header and draws tolerate mixed spacing" {
  let input = "  Game\t27 :2\tred,1 red ;  5 green,4  blue  \n"
  inspect(@day02.part1(input), content="27")
  inspect(@day02.part2(input), content="60")
  try @day02.part1("Game 1: 2 red!") catch {
    _ => ()
  } noraise {
    _ => fail("Unexpected trailing text accepted")
  }
}
