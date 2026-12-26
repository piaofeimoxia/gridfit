///|
/// Independent bit-mask oracle for 3x3 boards. It does not use Gridfit's
/// canonicalizer, rotation, placement check, contacts, or search code.
fn oracle_masks(orientations : Array[Array[(Int32, Int32)]]) -> Array[Int32] {
  let masks = []
  for cells in orientations {
    for ay in 0..<3 {
      for ax in 0..<3 {
        let mut valid = true
        let mut mask = 0
        for pair in cells {
          let (dx, dy) = pair
          let x = ax + dx
          let y = ay + dy
          if x >= 3 || y >= 3 {
            valid = false
            break
          }
          mask = mask | (1 << (y * 3 + x))
        }
        if valid {
          masks.push(mask)
        }
      }
    }
  }
  masks
}

///|
test "independent exhaustive oracle: all 512 obstacle masks" {
  let l_masks = oracle_masks([
    [(0, 0), (0, 1), (1, 1)],
    [(0, 0), (1, 0), (0, 1)],
    [(0, 0), (1, 0), (1, 1)],
    [(1, 0), (0, 1), (1, 1)],
  ])
  let d_masks = oracle_masks([[(0, 0), (1, 0)], [(0, 0), (0, 1)]])
  let items : Array[@gridfit.Unplaced] = [
    {
      id: 1,
      shape: make_shape([{ x: 0, y: 0, }, { x: 0, y: 1, }, { x: 1, y: 1, }]),
    },
    { id: 2, shape: make_shape([{ x: 0, y: 0, }, { x: 1, y: 0, }]), },
  ]
  for mask in 0..<512 {
    let blocked : Array[@gridfit.Cell] = []
    for pos in 0..<9 {
      if (mask & (1 << pos)) != 0 {
        blocked.push({ x: pos % 3, y: pos / 3, })
      }
    }
    let mut expected = false
    for a in l_masks {
      for b in d_masks {
        if (a & b) == 0 && ((a | b) & mask) == 0 {
          expected = true
        }
      }
    }
    let initial = @gridfit.Layout::empty(make_board(3, 3, blocked))
    let found = report(initial, items, 5000)
    match found.outcome {
      Solved(layout) => {
        assert_true(expected)
        let mut occupied = 0
        for y in 0..<3 {
          for x in 0..<3 {
            if layout.owner_at({ x, y, }) is Some(_) {
              occupied = occupied | (1 << (y * 3 + x))
            }
          }
        }
        assert_eq(occupied & mask, 0)
        assert_eq(layout.used_cells(), 5)
        assert_eq(layout.count(), 2)
      }
      Impossible => assert_false(expected)
      BudgetExhausted => fail("oracle fixture must fit the node budget")
    }
  }
}
