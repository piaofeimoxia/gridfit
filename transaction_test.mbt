///|
fn success(
  result : Result[@gridfit.Layout, @gridfit.PlacementError],
) -> @gridfit.Layout {
  match result {
    Ok(l) => l
    Err(_) => panic()
  }
}

///|
test "moves may overlap own old cells and retain item order" {
  let b = make_board(4, 3, [])
  let p = make_piece(1, [{ x: 0, y: 0, }, { x: 1, y: 0, }], { x: 0, y: 0, })
  let q = make_piece(2, [{ x: 0, y: 0, }], { x: 3, y: 2, })
  let initial = added(added(@gridfit.Layout::empty(b), p), q)
  let moved = success(initial.relocate(1, { x: 1, y: 0, }))
  assert_eq(moved.owner_at({ x: 0, y: 0, }), None)
  assert_eq(moved.owner_at({ x: 1, y: 0, }), Some(1))
  assert_eq(moved.owner_at({ x: 2, y: 0, }), Some(1))
  assert_eq(initial.owner_at({ x: 0, y: 0, }), Some(1))
  assert_eq(moved.placements()[0].id, 1)
  assert_eq(moved.placements()[1], q)
}

///|
test "rotation at edge fails; combined move and rotate upon legal new anchor succeeds" {
  let b = make_board(3, 2, [])
  let p = make_piece(1, [{ x: 0, y: 0, }, { x: 1, y: 0, }], { x: 1, y: 1, })
  let initial = added(@gridfit.Layout::empty(b), p)
  assert_true(initial.rotate(1, 1) is Err(OutsideBoard))
  let changed = success(initial.move_rotate(1, { x: 2, y: 0, }, 1))
  assert_eq(changed.owner_at({ x: 2, y: 0, }), Some(1))
  assert_eq(changed.owner_at({ x: 2, y: 1, }), Some(1))
  assert_eq(initial.owner_at({ x: 1, y: 1, }), Some(1))
  assert_eq(initial.used_cells(), changed.used_cells())
}

///|
test "moving across another owner never modifies original; removal returns new state" {
  let b = make_board(3, 1, [])
  let l = added(
    added(
      @gridfit.Layout::empty(b),
      make_piece(1, [{ x: 0, y: 0, }], { x: 0, y: 0, }),
    ),
    make_piece(2, [{ x: 0, y: 0, }], { x: 1, y: 0, }),
  )
  assert_true(l.relocate(1, { x: 1, y: 0, }) is Err(OccupiedCell(_, 2)))
  assert_true(l.remove(3) is Err(MissingId(3)))
  let r = success(l.remove(1))
  assert_eq(r.count(), 1)
  assert_eq(r.free_cells(), 2)
  assert_eq(l.count(), 2)
  assert_eq(r.owner_at({ x: 1, y: 0, }), Some(2))
}
