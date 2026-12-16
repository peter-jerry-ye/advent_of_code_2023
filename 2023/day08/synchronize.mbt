///|
// Return gcd and the coefficient of a in Bézout's identity.
fn bezout(a : BigInt, b : BigInt) -> (BigInt, BigInt) {
  for x = a, y = b, u = 1N, v = 0N; y != 0; {
    continue y, x % y, v, u - x / y * v
  } nobreak {
    (x, u)
  }
}

///|
fn synchronize(orbits : ArrayView[Orbit], cutoff : BigInt) -> BigInt raise {
  // Each pass intersects the previous residue classes with one more orbit.
  let (residues, modulus) = for orbit in orbits; residues = [0N], modulus = 1N {
    let period = BigInt::from_int(orbit.period)
    let (gcd, inverse) = bezout(modulus, period)
    let reduced = period / gcd
    let merged = []
    for t in orbit.prefix..<orbit.hits.length() {
      if !orbit.hits[t] {
        continue
      }
      // Solve a + modulus*k = t (mod period), even for non-coprime periods.
      for a in residues {
        let delta = BigInt::from_int(t) - a
        if delta % gcd == 0 {
          let k = (delta / gcd * inverse % reduced + reduced) % reduced
          merged.push(a + modulus * k)
        }
      }
    }
    guard !merged.is_empty() else { fail("No simultaneous finish") }
    continue merged, modulus * reduced
  } nobreak {
    (residues, modulus)
  }
  for a in residues; earliest = cutoff + modulus {
    let time = if a >= cutoff {
      a
    } else {
      a + (cutoff - a + modulus - 1) / modulus * modulus
    }
    continue if time < earliest { time } else { earliest }
  } nobreak {
    earliest
  }
}
