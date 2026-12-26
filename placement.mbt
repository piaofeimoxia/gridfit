///|
/// Placement is a request, not proof of validity. Shape is checked and
/// immutable; origin and orientation are validated by the target board.
#derive(Eq, Debug)
pub(all) struct Placement {
  id : Int32
  shape : Shape
  origin : Cell
  turns : Int32
}

///|
#derive(Eq, Debug)
pub(all) enum PlacementError {
  InvalidId(Int32)
  OutsideBoard
  BlockedCell(Cell)
  OccupiedCell(Cell, Int32)
  DuplicateId(Int32)
  MissingId(Int32)
}

///|
pub fn Placement::oriented_shape(self : Placement) -> Shape {
  self.shape.rotate(self.turns)
}

///|
/// Check dimensions before adding coordinates, including enormous malformed
/// origins and a shape with gaps. Only occupied cells must be usable.
pub fn Board::footprint(
  self : Board,
  p : Placement,
) -> Result[Array[Cell], PlacementError] {
  if p.id <= 0 {
    return Err(InvalidId(p.id))
  }
  let shape = p.oriented_shape()
  if p.origin.x < 0 ||
    p.origin.y < 0 ||
    shape.width() > self.w ||
    shape.height() > self.h ||
    p.origin.x > self.w - shape.width() ||
    p.origin.y > self.h - shape.height() {
    return Err(OutsideBoard)
  }
  let occupied = shape
    .cells()
    .map(c => { x: p.origin.x + c.x, y: p.origin.y + c.y, })
  for c in occupied {
    if !self.is_usable(c) {
      return Err(BlockedCell(c))
    }
  }
  Ok(occupied)
}

///|
pub fn Board::fits(self : Board, p : Placement) -> Bool {
  self.footprint(p) is Ok(_)
}
