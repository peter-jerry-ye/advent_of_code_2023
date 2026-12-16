///|
// Sorted multiplicities determine the category. Their sum of squares
// orders the seven partitions of five: 5, 7, 9, 11, 13, 17, 25.
fn strength(cards : StringView, wild : Bool) -> Int32 raise {
  let ranks = if wild { "J23456789TQKA" } else { "23456789TJQKA" }
  let counts = FixedArray::make(13, 0)
  let tie = for i in 0..<5; score = 0 {
    guard ranks.find_code_unit(cards[i]) is Some(rank) else {
      fail("Invalid card")
    }
    counts[rank] += 1
    continue score * 13 + rank
  } nobreak {
    score
  }
  if wild {
    let jokers = counts[0]
    counts[0] = 0
    let best = for i in 2..<13; index = 1 {
      continue if counts[i] > counts[index] { i } else { index }
    } nobreak {
      index
    }
    counts[best] += jokers
  }
  let category = counts.fold(init=0, (sum, n) => sum + n * n)
  category * 371293 + tie // 13^5 possible tie breakers
}

///|
fn solve(input : String, wild~ : Bool) -> String raise {
  let entries = []
  for line in input.trim().split("\n") {
    lexmatch line.trim() {
      (re"^[2-9TJQKA]{5}" as cards) + re"[ \t]+" + (re"[0-9]+$" as bid) =>
        entries.push(
          (strength(cards, wild), entries.length(), @string.parse_int64(bid)),
        )
      _ => fail("Expected hand and bid")
    }
  }
  // The input position resolves identical hands independently of the sort.
  entries.sort()
  for i, entry in entries; total = 0L {
    continue total + (i + 1).to_int64() * entry.2
  } nobreak {
    total.to_string()
  }
}

///|
/// ```mbt check
/// test {
///   assert_eq(@day07.part1("JJJJJ 2\n22222 1"), "5")
/// }
/// ```
pub fn part1(input : String) -> String raise {
  solve(input, wild=false)
}

///|
/// ```mbt check
/// test {
///   assert_eq(@day07.part2("JJJJJ 2\n22222 1"), "4")
/// }
/// ```
pub fn part2(input : String) -> String raise {
  solve(input, wild=true)
}
