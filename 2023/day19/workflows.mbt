///|
// Each range is half-open. The matching slice goes to its destination;
// the remaining slice is the only input to subsequent rules.
fn accepted(
  flows : Map[String, Array[Rule]],
  name : String,
  ranges : FixedArray[(Int32, Int32)],
  depth : Int32,
) -> Int64 raise {
  if name == "R" {
    return 0
  }
  if name == "A" {
    return ranges.fold(init=1L, (volume, interval) => {
      volume * (interval.1 - interval.0).to_int64()
    })
  }
  guard depth < flows.length() else { fail("workflow cycle") }
  guard flows.get(name) is Some(rules) else {
    fail("missing workflow: \{name}")
  }
  for rule in rules; total = 0L {
    match rule {
      Default(dest) => break total + accepted(flows, dest, ranges, depth + 1)
      Compare(i, less, threshold, dest) => {
        let (lo, hi) = ranges[i]
        let cut = if less { threshold } else { threshold.min(hi) + 1 }
        let left = (lo, cut.min(hi))
        let right = (cut.max(lo), hi)
        let (yes, no) = if less { (left, right) } else { (right, left) }
        if yes.0 >= yes.1 {
          continue total
        }
        if no.0 >= no.1 {
          break total + accepted(flows, dest, ranges, depth + 1)
        }
        let branch = ranges.copy()
        branch[i] = yes
        ranges[i] = no
        continue total + accepted(flows, dest, branch, depth + 1)
      }
    }
  } nobreak {
    fail("workflow missing fallback")
  }
}

///|
/// ```mbt check
/// test {
///   assert_eq(@day19.part1("in{A}\n\n{x=1,m=2,a=3,s=4}"), "10")
/// }
/// ```
pub fn part1(input : String) -> String raise {
  guard input.trim().split_once("\n\n") is Some((head, parts)) else {
    fail("missing parts")
  }
  let flows = workflows(head)
  for line in parts.split("\n"); total = 0L {
    let values = ratings(line)
    let point = values.map(v => (v, v + 1))
    if accepted(flows, "in", point, 0) == 0 {
      continue total
    }
    continue values.fold(init=total, (sum, v) => sum + v.to_int64())
  } nobreak {
    total.to_string()
  }
}

///|
/// ```mbt check
/// test {
///   assert_eq(@day19.part2("in{A}"), "256000000000000")
/// }
/// ```
pub fn part2(input : String) -> String raise {
  let text = input.trim()
  let head = match text.split_once("\n\n") {
    Some((head, _)) => head
    None => text
  }
  accepted(workflows(head), "in", FixedArray::make(4, (1, 4001)), 0).to_string()
}
