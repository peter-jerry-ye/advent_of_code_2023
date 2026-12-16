///|
test "sample" {
  let plan =
    #|R 6 (#70c710)
    #|D 5 (#0dc571)
    #|L 2 (#5713f0)
    #|D 2 (#d2c081)
    #|R 2 (#59c680)
    #|D 2 (#411b91)
    #|L 5 (#8ceee2)
    #|U 2 (#caa173)
    #|L 1 (#1b58a2)
    #|U 2 (#caa171)
    #|R 2 (#7807d2)
    #|U 3 (#a77fa3)
    #|L 2 (#015232)
    #|U 2 (#7a21e3)
  assert_eq(@day18.part1(plan), "62")
  assert_eq(@day18.part2(plan), "952408144115")
}

///|
test "counterclockwise rectangle and open trench" {
  assert_eq(@day18.part1("D 2 x\nR 3 x\nU 2 x\nL 3 x"), "12")
  try @day18.part1("R 3 x") catch {
    _ => ()
  } noraise {
    _ => fail("open trench should be rejected")
  }
}

///|
test "mixed spacing, independent fields and hexadecimal case" {
  let plan = "R  10 (#0000A0)\nD\t1 (#000011)\nL 10 (#0000a2)\nU 1 (#000013)"
  assert_eq(@day18.part1(plan), "22")
  assert_eq(@day18.part2(plan), "22")
  assert_eq(
    @day18.part2("x x (#000010)\nx x (#000011)\nx x (#000012)\nx x (#000013)"),
    "4",
  )
  try @day18.part2(plan + "\nR 0 (#000004)") catch {
    _ => ()
  } noraise {
    _ => fail("invalid direction code accepted")
  }
}
