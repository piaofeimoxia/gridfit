///|
#derive(ToJson, FromJson)
struct SnapshotPiece {
  id : Int32
  cells : Array[Cell]
  origin : Cell
  turns : Int32
}

///|
#derive(ToJson, FromJson)
struct Snapshot {
  version : Int32
  width : Int32
  height : Int32
  blocked : Array[Cell]
  pieces : Array[SnapshotPiece]
}

///|
#derive(Eq, Debug)
pub(all) enum SnapshotError {
  InputTooLarge
  InvalidJson
  UnsupportedVersion(Int32)
  InvalidBoard(BoardError)
  InvalidShape(Int32, ShapeError)
  InvalidPlacement(PlacementError)
}

///|
/// Versioned portable layout description, without internal owner-cache data.
pub fn Layout::to_json(self : Layout) -> String {
  let snapshot : Snapshot = {
    version: 1,
    width: self.board.width(),
    height: self.board.height(),
    blocked: self.board.blocked_cells(),
    pieces: self
    .placements()
    .map(p => {
      id: p.id,
      cells: p.shape.cells(),
      origin: p.origin,
      turns: p.turns,
    }),
  }
  @json.to_json(snapshot).stringify()
}

///|
/// Reconstruct board and occupancy through validated public constructors.
/// Reject duplicate keys, unsupported versions, invalid dimensions and overlaps.
pub fn layout_from_json(input : String) -> Result[Layout, SnapshotError] {
  if input.length() > 1048576 {
    return Err(InputTooLarge)
  }
  let snapshot : Snapshot = @json.from_json(
    @json.parse(input, reject_duplicate_keys=true),
  ) catch {
    _ => return Err(InvalidJson)
  }
  if snapshot.version != 1 {
    return Err(UnsupportedVersion(snapshot.version))
  }
  let board = match
    Board::new(snapshot.width, snapshot.height, snapshot.blocked) {
    Err(e) => return Err(InvalidBoard(e))
    Ok(b) => b
  }
  let mut layout = Layout::empty(board)
  // The number of pieces cannot exceed the maximum cell capacity.
  if snapshot.pieces.length() > board.capacity() {
    return Err(InvalidPlacement(OutsideBoard))
  }
  for item in snapshot.pieces {
    let shape = match Shape::from_cells(item.cells) {
      Err(e) => return Err(InvalidShape(item.id, e))
      Ok(s) => s
    }
    match
      layout.add({ id: item.id, shape, origin: item.origin, turns: item.turns, }) {
      Err(e) => return Err(InvalidPlacement(e))
      Ok(next) => layout = next
    }
  }
  Ok(layout)
}
