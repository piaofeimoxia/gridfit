///|
test "L-shape rotation" {
  let shape : Array[@gridfit.Cell] = [
    { x: 0, y: 0, },
    { x: 0, y: 1, },
    { x: 1, y: 1, },
  ]
  let expected : Array[@gridfit.Cell] = [
    { x: 1, y: 0, },
    { x: 0, y: 0, },
    { x: 0, y: 1, },
  ]
  assert_eq(@gridfit.rotate_clockwise(shape), expected)
}

///|
test "four clockwise turns preserve normalized coordinates" {
  let shape : Array[@gridfit.Cell] = [
    { x: 0, y: 0, },
    { x: 0, y: 1, },
    { x: 1, y: 1, },
  ]
  let mut rotated = shape
  for _ in 0..<4 {
    rotated = @gridfit.rotate_clockwise(rotated)
  }
  assert_eq(rotated, shape)
}

///|
test "empty input" {
  assert_eq(@gridfit.rotate_clockwise([]), [])
}
