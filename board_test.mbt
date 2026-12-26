///|
fn make_board(
  w : Int32,
  h : Int32,
  blocked : Array[@gridfit.Cell],
) -> @gridfit.Board {
  match @gridfit.Board::new(w, h, blocked) {
    Ok(b) => b
    Err(_) => panic()
  }
}

///|
test "board mask remains immutable" {
  let blocked : Array[@gridfit.Cell] = [{ x: 2, y: 0, }, { x: 0, y: 1, }]
  let board = make_board(3, 2, blocked)
  blocked[0] = { x: 0, y: 0, }
  let copy = board.blocked_cells()
  copy[0] = { x: 0, y: 0, }
  assert_eq(board.capacity(), 4)
  assert_false(board.is_usable({ x: 2, y: 0, }))
  assert_false(board.is_usable({ x: 0, y: 1, }))
  assert_true(board.is_usable({ x: 0, y: 0, }))
  assert_false(board.is_usable({ x: -1, y: 0, }))
  assert_false(board.is_usable({ x: 3, y: 1, }))
  assert_false(board.contains({ x: 1, y: 2, }))
  assert_eq(board.blocked_cells(), [{ x: 2, y: 0, }, { x: 0, y: 1, }])
}

///|
test "invalid boards fail without allocation overflow" {
  assert_true(@gridfit.Board::new(0, 1, []) is Err(InvalidDimensions))
  assert_true(@gridfit.Board::new(65, 1, []) is Err(InvalidDimensions))
  assert_true(@gridfit.Board::new(1, 2147483647, []) is Err(InvalidDimensions))
  assert_true(
    @gridfit.Board::new(1, 1, [{ x: 1, y: 0, }]) is Err(InvalidBlockedCell(_)),
  )
  assert_true(
    @gridfit.Board::new(1, 1, [{ x: 0, y: 0, }, { x: 0, y: 0, }])
    is Err(DuplicateBlockedCell(_)),
  )
}
