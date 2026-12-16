///|
test "sample" {
  let input =
    #|.|...\....
    #||.-.\.....
    #|.....|-...
    #|........|.
    #|..........
    #|.........\
    #|..../.\\..
    #|.-.-/..|..
    #|.|....-|.\
    #|..//.|....
  assert_eq(@day16.part1(input), "46")
  assert_eq(@day16.part2(input), "51")
}

///|
test "cycle and non-square grid" {
  assert_eq(@day16.part1("-\\\n\\/"), "4")
  assert_eq(@day16.part2(".\n.\n."), "3")
}
