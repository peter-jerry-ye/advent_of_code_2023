///|
fn hash(text : StringView) -> Int32 {
  for c in text; value = 0 {
    continue (value + c.to_int()) * 17 % 256
  } nobreak {
    value
  }
}

///|
/// ```mbt check
/// test {
///   inspect(@day15.part1("HASH"), content="52")
/// }
/// ```
pub fn part1(input : String) -> String raise {
  for step in input.trim().split(","); sum = 0L {
    guard !step.is_empty() else { fail("empty step") }
    continue sum + hash(step).to_int64()
  } nobreak {
    sum.to_string()
  }
}

///|
/// ```mbt check
/// test {
///   inspect(@day15.part2("rn=1,cm=2"), content="5")
/// }
/// ```
pub fn part2(input : String) -> String raise {
  // Map preserves insertion order, including the slot of an updated label.
  let boxes : ReadOnlyArray[Map[StringView, Int32]] = ReadOnlyArray::makei(
    256,
    _ => Map([]),
  )
  for step in input.trim().split(",") {
    lexmatch step {
      (re"^[a-z]+" as label) + re"-$" => boxes[hash(label)].remove(label)
      (re"^[a-z]+" as label) + re"=" + (re"[0-9]+$" as value) =>
        boxes[hash(label)][label] = @string.parse_int(value)
      _ => fail("invalid step")
    }
  }
  for index, lenses in boxes; power = 0L {
    let weighted = for focal in lenses.values(); slot = 1L, sum = 0L {
      continue slot + 1, sum + slot * focal.to_int64()
    } nobreak {
      sum
    }
    continue power + (index + 1).to_int64() * weighted
  } nobreak {
    power.to_string()
  }
}
