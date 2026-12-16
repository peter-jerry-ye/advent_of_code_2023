///|
test "sample crossings within the smaller square" {
  let sample =
    #|19, 13, 30 @ -2,  1, -2
    #|18, 19, 22 @ -1, -1, -2
    #|20, 25, 34 @ -2, -2, -4
    #|12, 31, 28 @ -1, -2, -1
    #|20, 19, 15 @  1, -5, -3
  inspect(count(sample, 7, 27), content="2")
  inspect(part2(sample), content="47")
}
