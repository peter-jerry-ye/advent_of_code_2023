///|
test "sample" {
  let input =
    #|px{a<2006:qkq,m>2090:A,rfg}
    #|pv{a>1716:R,A}
    #|lnx{m>1548:A,A}
    #|rfg{s<537:gd,x>2440:R,A}
    #|qs{s>3448:A,lnx}
    #|qkq{x<1416:A,crn}
    #|crn{x>2662:A,R}
    #|in{s<1351:px,qqz}
    #|qqz{s>2770:qs,m<1801:hdj,R}
    #|gd{a>3333:R,R}
    #|hdj{m>838:A,pv}
    #|
    #|{x=787,m=2655,a=1222,s=2876}
    #|{x=1679,m=44,a=2067,s=496}
    #|{x=2036,m=264,a=79,s=2244}
    #|{x=2461,m=1339,a=466,s=291}
    #|{x=2127,m=1623,a=2188,s=1013}
  assert_eq(@day19.part1(input), "19114")
  assert_eq(@day19.part2(input), "167409079868000")
}

///|
test "strict bounds and disjoint branches" {
  assert_eq(@day19.part2("in{x<1:A,x>4000:A,R}"), "0")
  assert_eq(@day19.part2("in{x<2:A,x>3999:A,R}"), "128000000000")
  assert_eq(@day19.part2("in{x<2:R,x<3:A,x<2:A,R}"), "64000000000")
  assert_eq(@day19.part1("in{x>1:A,R}\n\n{s=1,x=2,m=3,a=4}"), "10")
}

///|
test "carry the count through an empty match and a final full match" {
  assert_eq(@day19.part2("in{x<2:A,x<2:R,x>1:A}"), "256000000000000")
  assert_eq(@day19.part2("in{x<2:A,x>1:R}"), "64000000000")
}

///|
test "reject partial rule matches even on unreachable branches" {
  for input in ["in{A,!x<2:R}", "in{A,x<2:R!}", "in{A}extra"] {
    try @day19.part2(input) catch {
      _ => ()
    } noraise {
      _ => fail("unexpected workflow: \{input}")
    }
  }
}

///|
test "reachable cycle" {
  try @day19.part2("in{x<2:in,A}") catch {
    _ => ()
  } noraise {
    _ => fail("expected cycle error")
  }
}
