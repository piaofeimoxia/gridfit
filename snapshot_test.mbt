///|
test "snapshot roundtrip rebuilds canonical shapes and occupancy" {
  let b = make_board(4, 3, [{ x: 3, y: 2, }])
  let l = added(@gridfit.Layout::empty(b), {
    ..make_piece(2, [{ x: 0, y: 0, }, { x: 0, y: 1, }, { x: 1, y: 1, }], {
      x: 1,
      y: 0,
    }),
    turns: 1,
  })
  let raw = l.to_json()
  assert_eq(@gridfit.layout_from_json(raw), Ok(l))
  match @gridfit.layout_from_json(raw) {
    Ok(decoded) => assert_eq(decoded.to_json(), raw)
    Err(_) => fail("roundtrip")
  }
}

///|
test "malformed and ambiguous snapshots rejected" {
  assert_true(@gridfit.layout_from_json("{") is Err(InvalidJson))
  assert_true(
    @gridfit.layout_from_json(
      "{\"version\":1,\"version\":1,\"width\":2,\"height\":2,\"blocked\":[],\"pieces\":[]}",
    )
    is Err(InvalidJson),
  )
  assert_true(
    @gridfit.layout_from_json(
      "{\"version\":2,\"width\":2,\"height\":2,\"blocked\":[],\"pieces\":[]}",
    )
    is Err(UnsupportedVersion(2)),
  )
  assert_true(
    @gridfit.layout_from_json(
      "{\"version\":1,\"width\":2.5,\"height\":2,\"blocked\":[],\"pieces\":[]}",
    )
    is Err(InvalidJson),
  )
}

///|
test "snapshot invalid pieces cannot introduce duplicate IDs, overlaps or fake area" {
  let header = "{\"version\":1,\"width\":2,\"height\":2,\"blocked\":[],\"pieces\":["
  let first = "{\"id\":1,\"cells\":[{\"x\":0,\"y\":0}],\"origin\":{\"x\":0,\"y\":0},\"turns\":0}"
  let second = "{\"id\":2,\"cells\":[{\"x\":0,\"y\":0}],\"origin\":{\"x\":0,\"y\":0},\"turns\":0}"
  assert_true(
    @gridfit.layout_from_json(header + first + "," + first + "]}")
    is Err(InvalidPlacement(DuplicateId(1))),
  )
  assert_true(
    @gridfit.layout_from_json(header + first + "," + second + "]}")
    is Err(InvalidPlacement(OccupiedCell(_, 1))),
  )
  let duplicate = "{\"id\":2,\"cells\":[{\"x\":0,\"y\":0},{\"x\":0,\"y\":0}],\"origin\":{\"x\":0,\"y\":0},\"turns\":0}"
  assert_true(
    @gridfit.layout_from_json(header + duplicate + "]}")
    is Err(InvalidShape(2, DuplicateCell)),
  )
}
