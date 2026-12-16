///|
/// Half-open interval [lo, hi).
priv struct Span {
  lo : Int64
  hi : Int64
}

///|
priv struct Rule {
  source : Span
  delta : Int64
}

///|
fn normalize(spans : Array[Span]) -> Array[Span] {
  spans.sort_by((a, b) => a.lo.compare(b.lo))
  let result : Array[Span] = []
  for span in spans {
    if result.last() is Some(prev) && prev.hi >= span.lo {
      result[result.length() - 1] = { lo: prev.lo, hi: prev.hi.max(span.hi), }
    } else {
      result.push(span)
    }
  }
  result
}

///|
/// Sweep sorted disjoint spans and rules together. Only translated pieces
/// change position, and they cannot be translated again within this stage.
fn translate(spans : Array[Span], rules : Array[Rule]) -> Array[Span] raise {
  rules.sort_by((a, b) => a.source.lo.compare(b.source.lo))
  for i in 1..<rules.length() {
    guard rules[i - 1].source.hi <= rules[i].source.lo else {
      fail("Overlapping source ranges")
    }
  }
  let out = []
  for span in spans; cursor = 0 {
    let (pos, next) = for pos = span.lo, i = cursor; pos < span.hi &&
                         i < rules.length(); {
      let { source, delta, } = rules[i]
      if source.hi <= pos {
        continue pos, i + 1
      }
      if source.lo >= span.hi {
        break (pos, i)
      }
      if pos < source.lo {
        out.push(Span::{ lo: pos, hi: source.lo, })
        continue source.lo, i
      }
      let stop = span.hi.min(source.hi)
      out.push({ lo: pos + delta, hi: stop + delta, })
      continue stop, i
    } nobreak {
      (pos, i)
    }
    if pos < span.hi {
      out.push({ lo: pos, hi: span.hi, })
    }
    continue next
  }
  normalize(out)
}
