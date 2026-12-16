///|
fn solve(input : String, ratios~ : Bool) -> String raise {
  let rows = ReadOnlyArray::from_iter(input.trim().split("\n"))
  let gears : Map[(Int32, Int32), Array[Int64]] = Map([])
  // Part 1 can stop at the first symbol. Part 2 must record every adjacent star.
  fn contribution(
    y : Int32,
    start : Int32,
    stop : Int32,
    value : Int64,
  ) -> Int64 {
    for j in (y - 1).max(0)..<(y + 2).min(rows.length()) {
      for i in (start - 1).max(0)..<(stop + 1).min(rows[j].length()) {
        let cell = rows[j][i]
        if cell is ('.' | '0'..<='9') {
          continue
        }
        if !ratios {
          return value
        }
        if cell == '*' {
          let key = (i, j)
          match gears.get(key) {
            None => gears[key] = [value]
            Some(values) => values.push(value)
          }
        }
      }
    }
    0L
  }
  let sum = for y, row in rows; sum = 0L {
    guard row.length() == rows[0].length() else { fail("Ragged schematic") }
    let subtotal = for start = 0, total = 0L; start < row.length(); {
      if !(row[start] is ('0'..<='9')) {
        continue start + 1, total
      }
      let (x, value) = for x = start, value = 0L; x < row.length() &&
                          row[x] is ('0'..<='9'); {
        continue x + 1, value * 10 + (row[x].to_int() - 48).to_int64()
      } nobreak {
        (x, value)
      }
      // Visit each neighbor once for the entire number, not once per digit.
      continue x, total + contribution(y, start, x, value)
    } nobreak {
      total
    }
    continue sum + subtotal
  } nobreak {
    sum
  }
  for _, values in gears; total = sum {
    if values is [a, b] {
      continue total + a * b
    }
    continue total
  } nobreak {
    total.to_string()
  }
}

///|
/// Sum numbers touching a symbol, e.g. `1*2` yields 3.
pub fn part1(input : String) -> String raise {
  solve(input, ratios=false)
}

///|
/// Sum products at stars touching exactly two numbers, e.g. `1*2` yields 2.
pub fn part2(input : String) -> String raise {
  solve(input, ratios=true)
}
