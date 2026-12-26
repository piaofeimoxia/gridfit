///|
test "contacts count shared edges once and not diagonals or self edges" {
  let b = make_board(4, 3, [])
  let initial = @gridfit.Layout::empty(b)
  let l = added(
    added(
      added(
        initial,
        make_piece(10, [{ x: 0, y: 0, }, { x: 0, y: 1, }], { x: 0, y: 0, }),
      ),
      make_piece(2, [{ x: 0, y: 0, }, { x: 0, y: 1, }], { x: 1, y: 0, }),
    ),
    make_piece(3, [{ x: 0, y: 0, }], { x: 2, y: 2, }),
  )
  assert_eq(l.contacts(), [{ first: 2, second: 10, edges: 2, }])
  let next = success(l.relocate(3, { x: 2, y: 1, }))
  assert_eq(next.contacts(), [
    { first: 2, second: 3, edges: 1, },
    { first: 2, second: 10, edges: 2, },
  ])
  assert_eq(l.contacts(), [{ first: 2, second: 10, edges: 2, }])
}
