///|
fn make_piece(
  id : Int32,
  cells : Array[@gridfit.Cell],
  origin : @gridfit.Cell,
) -> @gridfit.Placement {
  { id, shape: make_shape(cells), origin, turns: 0, }
}

///|
fn added(l : @gridfit.Layout, p : @gridfit.Placement) -> @gridfit.Layout {
  match l.add(p) {
    Ok(next) => next
    Err(_) => panic()
  }
}

///|
test "immutable layouts track exact occupied cell owners and capacity" {
  let b = make_board(3, 3, [{ x: 2, y: 2, }])
  let empty = @gridfit.Layout::empty(b)
  let p = make_piece(3, [{ x: 0, y: 0, }, { x: 0, y: 1, }, { x: 1, y: 1, }], {
    x: 0,
    y: 0,
  })
  let l = added(empty, p)
  assert_eq(empty.count(), 0)
  assert_eq(empty.free_cells(), 8)
  assert_eq(l.count(), 1)
  assert_eq(l.used_cells(), 3)
  assert_eq(l.free_cells(), 5)
  assert_eq(l.owner_at({ x: 1, y: 0, }), None)
  assert_eq(l.owner_at({ x: 0, y: 1, }), Some(3))
  let q = make_piece(4, [{ x: 0, y: 0, }], { x: 1, y: 0, })
  let l2 = added(l, q)
  assert_eq(l2.count(), 2)
  assert_eq(l.count(), 1)
  assert_eq(l2.owner_at({ x: 1, y: 0, }), Some(4))
  let copy = l2.placements()
  copy[0] = q
  assert_eq(l2.find(3), Some(p))
}

///|
test "collision, duplicate ID and blocked cell are rejected atomically" {
  let l = added(
    @gridfit.Layout::empty(make_board(2, 2, [{ x: 1, y: 1, }])),
    make_piece(7, [{ x: 0, y: 0, }], { x: 0, y: 0, }),
  )
  let bad = make_piece(9, [{ x: 0, y: 0, }], { x: 0, y: 0, })
  assert_true(l.add(bad) is Err(OccupiedCell(_, 7)))
  assert_true(
    l.add({ ..bad, id: 7, origin: { x: 1, y: 0, }, }) is Err(DuplicateId(7)),
  )
  assert_true(l.add({ ..bad, origin: { x: 1, y: 1, }, }) is Err(BlockedCell(_)))
  assert_eq(l.count(), 1)
  assert_eq(l.free_cells(), 2)
}
