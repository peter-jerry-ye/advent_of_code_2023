///|
test "signed endpoints and whitespace" {
  let input = "-2 ,\t+1, 1 ~ -1,1,+1\n-2,1,3~-2,1,3"
  assert_eq(@day22.part1(input), "1")
  assert_eq(@day22.part2(input), "1")
}

///|
test "coordinates must match the entire endpoint" {
  try @day22.part1("0,0,1~0,0,1x") catch {
    _ => ()
  } noraise {
    _ => fail("expected invalid endpoint")
  }
}

///|
test "sample" {
  let sample =
    #|1,0,1~1,2,1
    #|0,0,2~2,0,2
    #|0,2,3~2,2,3
    #|0,0,4~0,2,4
    #|2,0,5~2,2,5
    #|0,1,6~2,1,6
    #|1,1,8~1,1,9
  assert_eq(@day22.part1(sample), "5")
  assert_eq(@day22.part2(sample), "7")
}

///|
test "reversed bridge supported by independent pillars" {
  let s = "2,0,8~0,0,8\n0,0,4~0,0,2\n2,0,1~2,0,3\n"
  assert_eq(@day22.part1(s), "3")
  assert_eq(@day22.part2(s), "0")
}

///|
test "stack and duplicate support across footprint" {
  let s = "0,0,1~2,0,1\n0,0,4~2,0,4\n1,0,8~1,0,8"
  assert_eq(@day22.part1(s), "1")
  assert_eq(@day22.part2(s), "3")
}
