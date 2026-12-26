///|
/// Request for a piece that has not yet been placed.
#derive(Eq, Debug)
pub(all) struct Unplaced {
  id : Int32
  shape : Shape
}

///|
#derive(Eq, Debug)
pub(all) enum SolveError {
  InvalidBudget
  ProblemTooLarge
  InvalidPieceId(Int32)
  RepeatedPieceId(Int32)
}

///|
#derive(Eq, Debug)
pub(all) enum SolveOutcome {
  Solved(Layout)
  Impossible
  BudgetExhausted
}

///|
#derive(Eq, Debug)
pub(all) struct SolveReport {
  outcome : SolveOutcome
  visited_nodes : Int32
}

///|
/// Exact search on bounded problems, using the fewest-placements heuristic.
/// A node budget is explicit: exhausted searches do not claim impossibility.
pub fn solve(
  initial : Layout,
  pieces : Array[Unplaced],
  max_nodes : Int32,
) -> Result[SolveReport, SolveError] {
  if max_nodes <= 0 || max_nodes > 50000 {
    return Err(InvalidBudget)
  }
  if initial.board().width() * initial.board().height() > 256 ||
    pieces.length() > 12 {
    return Err(ProblemTooLarge)
  }
  let ids : Array[Int32] = []
  for p in pieces {
    if p.id <= 0 {
      return Err(InvalidPieceId(p.id))
    }
    if initial.find(p.id) is Some(_) {
      return Err(RepeatedPieceId(p.id))
    }
    for old in ids {
      if old == p.id {
        return Err(RepeatedPieceId(p.id))
      }
    }
    ids.push(p.id)
  }
  let (outcome, visited_nodes) = search(initial, pieces, 0, max_nodes)
  Ok({ outcome, visited_nodes, })
}

///|
fn search(
  layout : Layout,
  pieces : Array[Unplaced],
  visited : Int32,
  limit : Int32,
) -> (SolveOutcome, Int32) {
  if visited >= limit {
    return (BudgetExhausted, visited)
  }
  let mut count = visited + 1
  if pieces.length() == 0 {
    return (Solved(layout), count)
  }
  let mut required = 0
  for p in pieces {
    required = required + p.shape.area()
  }
  if required > layout.free_cells() {
    return (Impossible, count)
  }
  let mut best_idx = -1
  let mut best : Array[Placement] = []
  for i in 0..<pieces.length() {
    let piece = pieces[i]
    match layout.legal_placements(piece.id, piece.shape) {
      Err(_) => return (Impossible, count)
      Ok(options) => {
        if options.length() == 0 {
          return (Impossible, count)
        }
        if best_idx < 0 || options.length() < best.length() {
          best_idx = i
          best = options
        }
      }
    }
  }
  let remaining = []
  for i in 0..<pieces.length() {
    if i != best_idx {
      remaining.push(pieces[i])
    }
  }
  for option in best {
    match layout.add(option) {
      Ok(next) => {
        let (result, new_count) = search(next, remaining, count, limit)
        count = new_count
        match result {
          Solved(_) | BudgetExhausted => return (result, count)
          Impossible => ()
        }
      }
      Err(_) => ()
    }
  }
  (Impossible, count)
}
