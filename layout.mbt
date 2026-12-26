///|
/// Immutable board snapshot. Zero denotes empty, positive values identify items.
#derive(Eq, Debug)
struct Layout {
  board : Board
  items : Array[Placement]
  occupied : Array[Int32]
}

///|
pub fn Layout::empty(board : Board) -> Layout {
  {
    board,
    items: [],
    occupied: Array::make(board.width() * board.height(), 0),
  }
}

///|
pub fn Layout::board(self : Layout) -> Board {
  self.board
}

///|
pub fn Layout::placements(self : Layout) -> Array[Placement] {
  self.items.map(p => p)
}

///|
pub fn Layout::count(self : Layout) -> Int32 {
  self.items.length()
}

///|
pub fn Layout::find(self : Layout, id : Int32) -> Placement? {
  for p in self.items {
    if p.id == id {
      return Some(p)
    }
  }
  None
}

///|
/// Query a cell's positive owner ID. Outside and empty return None.
pub fn Layout::owner_at(self : Layout, cell : Cell) -> Int32? {
  if !self.board.contains(cell) {
    return None
  }
  let owner = self.occupied[cell.y * self.board.width() + cell.x]
  if owner == 0 {
    None
  } else {
    Some(owner)
  }
}

///|
pub fn Layout::used_cells(self : Layout) -> Int32 {
  let mut used = 0
  for owner in self.occupied {
    if owner != 0 {
      used = used + 1
    }
  }
  used
}

///|
pub fn Layout::free_cells(self : Layout) -> Int32 {
  self.board.capacity() - self.used_cells()
}

///|
/// Add a piece only if all occupied cells are legal and disjoint.
/// On failure the original snapshot remains unchanged.
pub fn Layout::add(
  self : Layout,
  p : Placement,
) -> Result[Layout, PlacementError] {
  if self.find(p.id) is Some(_) {
    return Err(DuplicateId(p.id))
  }
  match self.board.footprint(p) {
    Err(e) => Err(e)
    Ok(cells) => {
      for c in cells {
        if self.owner_at(c) is Some(owner) {
          return Err(OccupiedCell(c, owner))
        }
      }
      let next = self.occupied.map(x => x)
      for c in cells {
        next[c.y * self.board.width() + c.x] = p.id
      }
      let items = self.items.map(x => x)
      items.push(p)
      Ok({ board: self.board, items, occupied: next, })
    }
  }
}
