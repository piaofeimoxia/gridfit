///|
/// Enumerate unique rotations and board anchors in stable order
/// (clockwise orientation, row, column). Symmetric rotations are deduplicated.
/// Only exact cells are tested, not the enclosing rectangle.
pub fn Layout::legal_placements(
  self : Layout,
  id : Int32,
  shape : Shape,
) -> Result[Array[Placement], PlacementError] {
  if id <= 0 {
    return Err(InvalidId(id))
  }
  if self.find(id) is Some(_) {
    return Err(DuplicateId(id))
  }
  let seen : Array[Shape] = []
  let result : Array[Placement] = []
  for turns in 0..<4 {
    let oriented = shape.rotate(turns)
    let mut duplicate = false
    for s in seen {
      if s == oriented {
        duplicate = true
      }
    }
    if duplicate {
      continue
    }
    seen.push(oriented)
    if oriented.width() > self.board.width() ||
      oriented.height() > self.board.height() {
      continue
    }
    let cells = oriented.cells()
    for y in 0..<(self.board.height() - oriented.height() + 1) {
      for x in 0..<(self.board.width() - oriented.width() + 1) {
        let mut legal = true
        for c in cells {
          let pos = { x: x + c.x, y: y + c.y, }
          if !self.board.is_usable(pos) || self.owner_at(pos) is Some(_) {
            legal = false
            break
          }
        }
        if legal {
          result.push({ id, shape, origin: { x, y, }, turns, })
        }
      }
    }
  }
  Ok(result)
}
