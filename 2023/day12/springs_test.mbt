///|
test "sample" {
  let records =
    #|???.### 1,1,3
    #|.??..??...?##. 1,1,3
    #|?#?#?#?#?#?#?#? 1,3,1,6
    #|????.#...#... 4,1,1
    #|????.######..#####. 1,6,5
    #|?###???????? 3,2,1
  inspect(@day12.part1(records), content="21")
  inspect(@day12.part2(records), content="525152")
}

///|
test "group boundaries and unknown separators" {
  inspect(@day12.part1("## 1,1"), content="0")
  inspect(@day12.part1("##?## 2,2"), content="1")
  inspect(@day12.part1("# 2"), content="0")
  inspect(@day12.part2("?? 1"), content="252")
}

///|
test "spring record whitespace and invalid symbols" {
  assert_eq(@day12.part1("##.##   2,2  \n??????????\t10"), "2")
  try @day12.part1("x# 1") catch {
    _ => ()
  } noraise {
    _ => fail("invalid spring pattern accepted")
  }
}
