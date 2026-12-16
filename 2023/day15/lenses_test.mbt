///|
test "sample" {
  let steps = "rn=1,cm-,qp=3,cm=2,qp-,pc=4,ot=9,ab=5,pc-,pc=6,ot=7\n"
  inspect(@day15.part1(steps), content="1320")
  inspect(@day15.part2(steps), content="145")
}

///|
test "colliding labels: update retains slot, reinsertion appends" {
  inspect(@day15.part2("rn=1,cm=2,rn=3"), content="7")
  inspect(@day15.part2("rn=1,cm=2,rn-,rn-,rn=3"), content="8")
}

///|
test "whole steps and multi-digit focal lengths" {
  assert_eq(@day15.part2("rn=12,cm=0"), "12")
  for bad in ["rn=2x", "a1-", "rn--", "=1", "rn=-2"] {
    try @day15.part2(bad) catch {
      _ => ()
    } noraise {
      _ => fail("invalid step accepted: \{bad}")
    }
  }
}
