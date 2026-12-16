///|
fn match_count(line : StringView) -> Int32 raise {
  let numbers = lexmatch line {
    (re"^Card[ \t]+[0-9]+[ \t]*:[ \t]*", after=rest) => rest
    _ => fail("Expected scratchcard header")
  }
  let winners : Map[Int32, Unit] = Map([])
  for rest = numbers, owned = false, count = 0; !rest.is_empty(); {
    lexmatch rest {
      (re"^\|[ \t]*", after=tail) => {
        guard !owned else { fail("Duplicate scratchcard separator") }
        continue tail, true, count
      }
      ((re"^[0-9]+" as token) + re"[ \t]*", after=tail) => {
        let number = @string.parse_int(token)
        if !owned {
          winners[number] = ()
        } else if winners.contains(number) {
          winners.remove(number)
          continue tail, owned, count + 1
        }
        continue tail, owned, count
      }
      _ => fail("Expected scratchcard number")
    }
  } nobreak {
    guard owned else { fail("Expected scratchcard separator") }
    count
  }
}

///|
fn matches(input : String) -> Array[Int32] raise {
  let counts = []
  for line in input.split("\n") {
    let card = line.trim()
    if !card.is_empty() {
      counts.push(match_count(card))
    }
  }
  counts
}

///|
/// Sum card scores; a card with three matches contributes 4.
pub fn part1(input : String) -> String raise {
  for count in matches(input); total = 0L {
    if count > 0 {
      continue total + (1L << (count - 1))
    }
    continue total
  } nobreak {
    total.to_string()
  }
}

///|
/// Count originals and copies; a single card always contributes 1.
pub fn part2(input : String) -> String raise {
  let counts = matches(input)
  // Each award affects one contiguous interval of subsequent cards.
  let changes = FixedArray::make(counts.length() + 1, 0L)
  for i, count in counts; copies = 1L, total = 0L {
    let current = copies + changes[i]
    let stop = (i + 1 + count).min(counts.length())
    changes[i + 1] += current
    changes[stop] -= current
    continue current, total + current
  } nobreak {
    total.to_string()
  }
}
