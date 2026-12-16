///|
fn parse_draw(draw : StringView) -> (Int64, Int64, Int64) raise {
  for item in draw.split(","); r = 0L, g = 0L, b = 0L {
    let (n, color) = lexmatch item.trim() {
      (re"^[0-9]+" as count) + re"[ \t]+" + (re"[a-z]+$" as color) =>
        (@string.parse_int64(count), color)
      _ => fail("Expected cube count and color")
    }
    match color {
      "red" => continue r + n, g, b
      "green" => continue r, g + n, b
      "blue" => continue r, g, b + n
      _ => fail("Unknown cube color")
    }
  } nobreak {
    (r, g, b)
  }
}

///|
fn solve(input : String, power~ : Bool) -> String raise {
  for line in input.split("\n"); total = 0L {
    if line.trim().is_empty() {
      continue total
    }
    let (id, draws) = lexmatch line.trim() {
      (re"^Game[ \t]+" + (re"[0-9]+" as number) + re"[ \t]*:", after=draws) =>
        (@string.parse_int64(number), draws)
      _ => fail("Expected game header")
    }
    let (red, green, blue) = for
      draw in draws.split(";")
      red = 0L, green = 0L, blue = 0L {
      let (r, g, b) = parse_draw(draw)
      continue red.max(r), green.max(g), blue.max(b)
    } nobreak {
      (red, green, blue)
    }
    if power {
      continue total + red * green * blue
    } else if red <= 12 && green <= 13 && blue <= 14 {
      continue total + id
    }
    continue total
  } nobreak {
    total.to_string()
  }
}

///|
/// Sum feasible game IDs; `Game 9: 12 red` contributes 9.
pub fn part1(input : String) -> String raise {
  solve(input, power=false)
}

///|
/// Sum minimum bag powers; `Game 9: 12 red` contributes 0.
pub fn part2(input : String) -> String raise {
  solve(input, power=true)
}
