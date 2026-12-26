///|
fn report(
  l : @gridfit.Layout,
  p : Array[@gridfit.Unplaced],
  n : Int32,
) -> @gridfit.SolveReport {
  match @gridfit.solve(l, p, n) {
    Ok(r) => r
    Err(_) => panic()
  }
}

///|
test "exact solver returns verified feasible arrangement with holes" {
  let initial = @gridfit.Layout::empty(make_board(3, 2, [{ x: 2, y: 1, }]))
  let l = make_shape([{ x: 0, y: 0, }, { x: 0, y: 1, }, { x: 1, y: 1, }])
  let domino = make_shape([{ x: 0, y: 0, }, { x: 1, y: 0, }])
  let items : Array[@gridfit.Unplaced] = [
    { id: 1, shape: l, },
    { id: 2, shape: domino, },
  ]
  let result = report(initial, items, 100)
  match result.outcome {
    Solved(layout) => {
      assert_eq(layout.count(), 2)
      assert_eq(layout.used_cells(), 5)
      assert_eq(layout.free_cells(), 0)
      assert_eq(layout.owner_at({ x: 2, y: 1, }), None)
      let mut replay = initial
      for p in layout.placements() {
        replay = added(replay, p)
      }
      assert_eq(replay, layout)
    }
    _ => fail("known solution should be found")
  }
  assert_eq(report(initial, items, 100), result)
  assert_eq(initial.count(), 0)
}

///|
test "impossible and budget exhausted are different outcomes" {
  let initial = @gridfit.Layout::empty(
    make_board(2, 2, [{ x: 0, y: 0, }, { x: 1, y: 1, }]),
  )
  let dot = make_shape([{ x: 0, y: 0, }])
  let domino = make_shape([{ x: 0, y: 0, }, { x: 1, y: 0, }])
  assert_true(
    report(initial, [{ id: 1, shape: domino, }], 20).outcome is Impossible,
  )
  let limited = report(
    initial,
    [{ id: 1, shape: dot, }, { id: 2, shape: dot, }],
    1,
  )
  assert_true(limited.outcome is BudgetExhausted)
  assert_eq(limited.visited_nodes, 1)
}

///|
test "solver validates limits and duplicate IDs" {
  let initial = @gridfit.Layout::empty(make_board(3, 3, []))
  let dot = make_shape([{ x: 0, y: 0, }])
  assert_true(
    @gridfit.solve(initial, [{ id: 1, shape: dot, }], 0) is Err(InvalidBudget),
  )
  assert_true(
    @gridfit.solve(
      initial,
      [{ id: 1, shape: dot, }, { id: 1, shape: dot, }],
      100,
    )
    is Err(RepeatedPieceId(1)),
  )
  assert_true(
    @gridfit.solve(initial, [{ id: 0, shape: dot, }], 100)
    is Err(InvalidPieceId(0)),
  )
  assert_true(
    @gridfit.solve(@gridfit.Layout::empty(make_board(64, 64, [])), [], 100)
    is Err(ProblemTooLarge),
  )
}
