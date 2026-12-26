///|
/// Edits carry the data necessary to replay an explicit transaction.
#derive(Eq, Debug)
pub(all) enum Edit {
  Insert(Placement)
  Delete(Int32)
  Relocate(Int32, Cell)
  Rotate(Int32, Int32)
  MoveRotate(Int32, Cell, Int32)
}

///|
#derive(Eq, Debug)
pub(all) struct BatchError {
  index : Int32
  reason : PlacementError
}

///|
/// Apply edits in order. Return the first failing index and reason.
/// No externally visible state changes when any edit fails.
pub fn Layout::apply_batch(
  self : Layout,
  edits : Array[Edit],
) -> Result[Layout, BatchError] {
  let mut current = self
  for i in 0..<edits.length() {
    let next = match edits[i] {
      Insert(p) => current.add(p)
      Delete(id) => current.remove(id)
      Relocate(id, to) => current.relocate(id, to)
      Rotate(id, delta) => current.rotate(id, delta)
      MoveRotate(id, to, delta) => current.move_rotate(id, to, delta)
    }
    match next {
      Ok(layout) => current = layout
      Err(reason) => return Err({ index: i, reason, })
    }
  }
  Ok(current)
}
