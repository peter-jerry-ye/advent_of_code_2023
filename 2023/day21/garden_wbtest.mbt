///|
test "sample including transient before quadratic growth" {
  let sample =
    #|...........
    #|.....###.#.
    #|.###.##..#.
    #|..#.#...#..
    #|....#.#....
    #|.##..S####.
    #|.##..#...#.
    #|.......##..
    #|.##.#.####.
    #|.##..##.##.
    #|...........
  assert_eq(reachable(sample, 6, tiled=false), 16L)
  assert_eq(reachable(sample, 10, tiled=true), 50L)
  assert_eq(reachable(sample, 50, tiled=true), 1594L)
  assert_eq(reachable(sample, 100, tiled=true), 6536L)
  assert_eq(reachable(sample, 5000, tiled=true), 16733044L)
}
