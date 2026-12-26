///|
test "transfer preserves total items and cell area between boards" {
  let src = added(
    @gridfit.Layout::empty(make_board(3, 2, [])),
    make_piece(1, [{ x: 0, y: 0, }, { x: 1, y: 0, }], { x: 0, y: 0, }),
  )
  let dst = @gridfit.Layout::empty(make_board(2, 3, []))
  match @gridfit.transfer(src, dst, 1, { x: 0, y: 1, }, 1) {
    Ok((s, d)) => {
      assert_eq(s.count(), 0)
      assert_eq(d.count(), 1)
      assert_eq(d.owner_at({ x: 0, y: 1, }), Some(1))
      assert_eq(d.owner_at({ x: 0, y: 2, }), Some(1))
      assert_eq(
        s.used_cells() + d.used_cells(),
        src.used_cells() + dst.used_cells(),
      )
    }
    Err(_) => fail("transfer should succeed")
  }
  assert_eq(src.count(), 1)
  assert_eq(dst.count(), 0)
}

///|
test "destination obstruction, duplicate, missing source never remove anything" {
  let src = added(
    @gridfit.Layout::empty(make_board(2, 2, [])),
    make_piece(1, [{ x: 0, y: 0, }], { x: 0, y: 0, }),
  )
  let blocked = @gridfit.Layout::empty(make_board(2, 1, [{ x: 0, y: 0, }]))
  assert_true(
    @gridfit.transfer(src, blocked, 1, { x: 0, y: 0, }, 0)
    is Err(BlockedCell(_)),
  )
  let dst = added(blocked, make_piece(1, [{ x: 0, y: 0, }], { x: 1, y: 0, }))
  assert_true(
    @gridfit.transfer(src, dst, 1, { x: 1, y: 0, }, 0) is Err(DuplicateId(1)),
  )
  assert_true(
    @gridfit.transfer(src, dst, 2, { x: 1, y: 0, }, 0) is Err(MissingId(2)),
  )
  assert_eq(src.count(), 1)
  assert_eq(dst.count(), 1)
}
