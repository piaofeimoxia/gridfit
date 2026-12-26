///|
test "batch failure rolls back even after prior edits succeeded" {
  let original = added(
    @gridfit.Layout::empty(make_board(3, 1, [])),
    make_piece(1, [{ x: 0, y: 0, }], { x: 0, y: 0, }),
  )
  let edits : Array[@gridfit.Edit] = [
    Relocate(1, { x: 1, y: 0, }),
    Insert(make_piece(2, [{ x: 0, y: 0, }], { x: 1, y: 0, })),
  ]
  match original.apply_batch(edits) {
    Err(e) => {
      assert_eq(e.index, 1)
      assert_true(e.reason is OccupiedCell(_, 1))
    }
    Ok(_) => fail("batch must fail")
  }
  assert_eq(original.owner_at({ x: 0, y: 0, }), Some(1))
  assert_eq(original.owner_at({ x: 1, y: 0, }), None)
}

///|
test "valid transaction replay produces deterministic independent snapshot" {
  let original = @gridfit.Layout::empty(make_board(4, 2, []))
  let edits : Array[@gridfit.Edit] = [
    Insert(make_piece(1, [{ x: 0, y: 0, }, { x: 0, y: 1, }], { x: 0, y: 0, })),
    MoveRotate(1, { x: 1, y: 0, }, 1),
    Insert(make_piece(2, [{ x: 0, y: 0, }], { x: 3, y: 1, })),
  ]
  assert_eq(original.apply_batch(edits), original.apply_batch(edits))
  match original.apply_batch(edits) {
    Ok(after) => {
      assert_eq(after.count(), 2)
      assert_eq(after.used_cells(), 3)
      assert_eq(after.owner_at({ x: 2, y: 0, }), Some(1))
    }
    Err(_) => fail("valid batch")
  }
  assert_eq(original.apply_batch([]), Ok(original))
  assert_eq(original.count(), 0)
}
