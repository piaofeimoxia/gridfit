///|
test "orientation and holes obey real occupied coordinates" {
  let board = make_board(3, 3, [{ x: 1, y: 0, }])
  let p : @gridfit.Placement = {
    id: 1,
    shape: make_shape([{ x: 0, y: 0, }, { x: 0, y: 1, }, { x: 1, y: 1, }]),
    origin: { x: 0, y: 0, },
    turns: 0,
  }
  assert_true(board.fits(p))
  assert_eq(
    board.footprint(p),
    Ok([{ x: 0, y: 0, }, { x: 0, y: 1, }, { x: 1, y: 1, }]),
  )
  assert_true(board.footprint({ ..p, turns: 1, }) is Err(BlockedCell(_)))
  assert_true(board.fits({ ..p, origin: { x: 1, y: 1, }, }))
}

///|
test "extreme anchors safely fail before arithmetic" {
  let b = make_board(2, 2, [])
  let p : @gridfit.Placement = {
    id: 1,
    shape: make_shape([{ x: 0, y: 0, }]),
    origin: { x: 0, y: 0, },
    turns: 0,
  }
  assert_true(
    b.footprint({ ..p, origin: { x: 2147483647, y: 0, }, }) is Err(OutsideBoard),
  )
  assert_true(
    b.footprint({ ..p, origin: { x: -2147483647 - 1, y: 0, }, })
    is Err(OutsideBoard),
  )
  assert_true(b.footprint({ ..p, id: 0, }) is Err(InvalidId(0)))
  assert_true(b.fits({ ..p, origin: { x: 1, y: 1, }, }))
}
