///|
test "scratchcard sample" {
  let input =
    #|Card 1: 41 48 83 86 17 | 83 86  6 31 17  9 48 53
    #|Card 2: 13 32 20 16 61 | 61 30 68 82 17 32 24 19
    #|Card 3:  1 21 53 59 44 | 69 82 63 72 16 21 14  1
    #|Card 4: 41 92 73 84 69 | 59 84 76 51 58  5 54 83
    #|Card 5: 87 83 26 28 32 | 88 30 70 12 93 22 82 36
    #|Card 6: 31 18 13 56 72 | 74 77 10 23 35 67 36 11
  inspect(@day04.part1(input), content="13")
  inspect(@day04.part2(input), content="30")
}

///|
test "copies expire, cascade and stop at the last card" {
  let input = "Card 1: 1 | 1\nCard 2: 2 | 2\nCard 3: 3 4 | 3 4\n"
  inspect(@day04.part1(input), content="4")
  inspect(@day04.part2(input), content="6")
  inspect(@day04.part1("Card 1: 1 | 11"), content="0")
}

///|
test "aligned cards, compact delimiter and duplicate matches" {
  let input = "Card   10 : 12\t2|2 2\t12\n Card\t11: 20|3\n"
  inspect(@day04.part1(input), content="2")
  inspect(@day04.part2(input), content="3")
  try @day04.part1("Card 1: 1 | 1 | 2") catch {
    _ => ()
  } noraise {
    _ => fail("Duplicate separator accepted")
  }
}
