///|
fn placements_of(
  l : @gridfit.Layout,
  id : Int32,
  s : @gridfit.Shape,
) -> Array[@gridfit.Placement] {
  match l.legal_placements(id, s) {
    Ok(v) => v
    Err(_) => panic()
  }
}

///|
test "domino enumeration is deterministic, symmetric rotations are deduplicated" {
  let l = @gridfit.Layout::empty(make_board(3, 2, []))
  let d = make_shape([{ x: 0, y: 0, }, { x: 1, y: 0, }])
  let options = placements_of(l, 1, d)
  assert_eq(options.length(), 7)
  assert_eq(options[0].turns, 0)
  assert_eq(options[0].origin, { x: 0, y: 0, })
  assert_eq(options[3].origin, { x: 1, y: 1, })
  assert_eq(options[4].turns, 1)
  assert_eq(options[6].origin, { x: 2, y: 0, })
  for p in options {
    assert_true(l.add(p) is Ok(_))
  }
  assert_eq(placements_of(l, 1, d), options)
}

///|
test "enumerator excludes exactly occupied and blocked cells" {
  let b = make_board(3, 2, [{ x: 0, y: 0, }])
  let l = added(
    @gridfit.Layout::empty(b),
    make_piece(5, [{ x: 0, y: 0, }], { x: 2, y: 1, }),
  )
  let dot = make_shape([{ x: 0, y: 0, }])
  let options = placements_of(l, 9, dot)
  assert_eq(options.length(), 4)
  assert_eq(options.map(p => p.origin), [
    { x: 1, y: 0, },
    { x: 2, y: 0, },
    { x: 0, y: 1, },
    { x: 1, y: 1, },
  ])
  assert_true(l.legal_placements(5, dot) is Err(DuplicateId(5)))
}
