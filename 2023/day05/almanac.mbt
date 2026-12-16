///|
fn numbers(line : StringView) -> Array[Int64] raise {
  let values = []
  for rest = line.trim(); !rest.is_empty(); {
    lexmatch rest {
      ((re"^[0-9]+" as token) + re"[ \t]*", after=tail) => {
        values.push(@string.parse_int64(token))
        continue tail
      }
      _ => fail("Expected seed number")
    }
  }
  values
}

///|
fn span(start : Int64, length : Int64) -> Span raise {
  let hi = start + length
  guard hi >= start else { fail("Range exceeds Int64") }
  { lo: start, hi, }
}

///|
fn solve(input : String, pairs~ : Bool) -> String raise {
  let lines = input.trim().split("\n")
  guard lines.next() is Some([.. "seeds:", .. rest]) else {
    fail("Expected seed list")
  }
  let seeds = numbers(rest)
  let initial = []
  if pairs {
    guard seeds.length() % 2 == 0 else { fail("Unpaired seed range") }
    for i in 0..<(seeds.length() / 2) {
      let length = seeds[2 * i + 1]
      if length > 0 {
        initial.push(span(seeds[2 * i], length))
      }
    }
  } else {
    for n in seeds {
      initial.push(span(n, 1))
    }
  }
  guard !initial.is_empty() else { fail("No seeds") }
  for raw in lines; ranges = normalize(initial), rules = None {
    let line = raw.trim()
    if line.is_empty() {
      continue ranges, rules
    }
    if line.has_suffix(" map:") {
      if rules is Some(stage) {
        continue translate(ranges, stage), Some([])
      }
      continue ranges, Some([])
    }
    guard rules is Some(stage) else { fail("Expected map header") }
    let (dest, src, length) = lexmatch line {
      (re"^[0-9]+" as dest) +
      re"[ \t]+" +
      (re"[0-9]+" as src) +
      re"[ \t]+" +
      (re"[0-9]+$" as length) =>
        (
          @string.parse_int64(dest),
          @string.parse_int64(src),
          @string.parse_int64(length),
        )
      _ => fail("Expected three-column rule")
    }
    if length > 0 {
      ignore(span(dest, length))
      stage.push({ source: span(src, length), delta: dest - src, })
    }
    continue ranges, rules
  } nobreak {
    let locations = match rules {
      Some(stage) => translate(ranges, stage)
      None => ranges
    }
    locations[0].lo.to_string()
  }
}

///|
/// Find the minimum location of individual seeds; `seeds: 8 2` starts at 2.
pub fn part1(input : String) -> String raise {
  solve(input, pairs=false)
}

///|
/// Find the minimum for seed ranges; `seeds: 8 2` covers 8 and 9.
pub fn part2(input : String) -> String raise {
  solve(input, pairs=true)
}
