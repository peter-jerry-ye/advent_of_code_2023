///|
test "non-coprime periods and residues above 32 bits" {
  assert_true(merge(3, 6, 5, 8) == Some((21L, 24L)))
  assert_true(merge(2, 6, 5, 8) == None)
  assert_true(merge(0, 10000000000, 1, 3) == Some((10000000000L, 30000000000L)))
}
