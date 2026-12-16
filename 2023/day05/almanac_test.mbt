///|
test "almanac sample" {
  let input =
    #|seeds: 79 14 55 13
    #|
    #|seed-to-soil map:
    #|50 98 2
    #|52 50 48
    #|
    #|soil-to-fertilizer map:
    #|0 15 37
    #|37 52 2
    #|39 0 15
    #|
    #|fertilizer-to-water map:
    #|49 53 8
    #|0 11 42
    #|42 0 7
    #|57 7 4
    #|
    #|water-to-light map:
    #|88 18 7
    #|18 25 70
    #|
    #|light-to-temperature map:
    #|45 77 23
    #|81 45 19
    #|68 64 13
    #|
    #|temperature-to-humidity map:
    #|0 69 1
    #|1 0 69
    #|
    #|humidity-to-location map:
    #|60 56 37
    #|56 93 4
  inspect(@day05.part1(input), content="35")
  inspect(@day05.part2(input), content="46")
}

///|
test "large range, unmapped gaps and exclusive endpoints" {
  inspect(
    @day05.part2("seeds: 20 5000000000\n\nx map:\n1 4000000000 1"),
    content="1",
  )
  inspect(@day05.part2("seeds: 20 10\nx map:\n90 25 5\n80 20 4"), content="24")
  inspect(@day05.part1("seeds: 30\nx map:\n0 20 10"), content="30")
}

///|
test "only translate once per stage" {
  inspect(
    @day05.part2("seeds: 50 2\nx map:\n20 50 2\n0 20 2\ny map:\n7 21 1"),
    content="7",
  )
}

///|
test "a rule can span multiple disjoint seed ranges" {
  let input = "seeds: 10 2 20 2\nx map:\n30 10 12\ny map:\n1 40 2"
  inspect(@day05.part2(input), content="1")
}

///|
test "rule columns accept mixed spacing but not extra fields" {
  let input = "seeds:  123\t5\nx map:\n2\t  123   5\n"
  inspect(@day05.part2(input), content="2")
  try @day05.part1("seeds: 1\nx map:\n2 1 1 5") catch {
    _ => ()
  } noraise {
    _ => fail("Unexpected fourth column accepted")
  }
}
