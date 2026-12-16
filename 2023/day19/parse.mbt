///|
priv enum Rule {
  Compare(Int32, Bool, Int32, String)
  Default(String)
}

///|
fn field(c : Char) -> Int32 raise {
  match c {
    'x' => 0
    'm' => 1
    'a' => 2
    's' => 3
    _ => fail("unknown rating")
  }
}

///|
fn workflows(text : StringView) -> Map[String, Array[Rule]] raise {
  let result = Map([])
  for line in text.split("\n") {
    let (name, body) = lexmatch line {
      (re"^[a-zA-Z0-9_]+" as name) +
      re"[{]" +
      (re"[^{}]+" as body) +
      re"[}]$" => (name, body)
      _ => fail("malformed workflow")
    }
    let rules : Array[Rule] = []
    for item in body.split(",") {
      let rule : Rule = lexmatch item {
        re"^" +
        (re"[xmas]" as key) +
        (re"[<>]" as op) +
        (re"[0-9]+" as number) +
        re":" +
        (re"[a-zA-Z0-9_]+$" as dest) =>
          Compare(
            field(key),
            op == '<',
            @string.parse_int(number),
            dest.to_owned(),
          )
        re"^[a-zA-Z0-9_]+$" => Default(item.to_owned())
        _ => fail("malformed rule")
      }
      rules.push(rule)
    }
    result[name.to_owned()] = rules
  }
  result
}

///|
fn ratings(line : StringView) -> FixedArray[Int32] raise {
  guard line is ['{', .. body, '}'] else { fail("malformed part") }
  let values = FixedArray::make(4, 0)
  for entry in body.split(",") {
    let (i, value) = lexmatch entry {
      re"^" + (re"[xmas]" as key) + re"=" + (re"[0-9]+$" as number) =>
        (field(key), @string.parse_int(number))
      _ => fail("malformed rating")
    }
    guard values[i] == 0 && value >= 1 && value <= 4000 else {
      fail("invalid rating")
    }
    values[i] = value
  }
  guard !values.contains(0) else { fail("missing rating") }
  values
}
