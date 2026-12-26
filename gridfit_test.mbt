///|
fn make_shape(cells : Array[@gridfit.Cell]) -> @gridfit.Shape {
  match @gridfit.Shape::from_cells(cells) {
    Ok(s) => s
    Err(_) => panic()
  }
}

///|
test "rotations preserve origin and occupied cells" {
  let shape = make_shape([{ x: 0, y: 0, }, { x: 0, y: 1, }, { x: 1, y: 1, }])
  let expected : Array[@gridfit.Cell] = [
    { x: 0, y: 0, },
    { x: 1, y: 0, },
    { x: 0, y: 1, },
  ]
  assert_eq(shape.rotate(1).cells(), expected)
  assert_eq(shape.rotate(4), shape)
  assert_eq(shape.rotate(-1), shape.rotate(3))
  assert_eq(shape.rotate(1).area(), shape.area())
}

///|
test "canonicalization sorts and translates, without aliasing" {
  let input : Array[@gridfit.Cell] = [
    { x: 5, y: 8, },
    { x: 4, y: 8, },
    { x: 4, y: 7, },
  ]
  let shape = make_shape(input)
  input[0] = { x: 99, y: 99, }
  let copy = shape.cells()
  copy[0] = { x: 99, y: 99, }
  assert_eq(shape.width(), 2)
  assert_eq(shape.height(), 2)
  assert_eq(shape.cells(), [{ x: 0, y: 0, }, { x: 0, y: 1, }, { x: 1, y: 1, }])
}

///|
test "malformed shapes are rejected" {
  assert_true(@gridfit.Shape::from_cells([]) is Err(EmptyShape))
  assert_true(
    @gridfit.Shape::from_cells([{ x: 1, y: 1, }, { x: 1, y: 1, }])
    is Err(DuplicateCell),
  )
  assert_true(
    @gridfit.Shape::from_cells([{ x: 2147483647, y: 1, }])
    is Err(CoordinateOutOfRange),
  )
  assert_true(
    @gridfit.Shape::from_cells(Array::make(257, { x: 0, y: 0, }))
    is Err(TooManyCells),
  )
}

///|
test "asymmetric dimensions rotate and disconnected shapes work" {
  let shape = make_shape([{ x: 1, y: 4, }, { x: 3, y: 4, }])
  assert_eq(shape.width(), 3)
  assert_eq(shape.rotate(1).height(), 3)
  assert_eq(shape.rotate(1).width(), 1)
  assert_eq(shape.rotate(1).area(), 2)
}
