///|
#derive(Eq, Debug)
pub(all) enum BoardError {
  InvalidDimensions
  InvalidBlockedCell(Cell)
  DuplicateBlockedCell(Cell)
}

///|
/// Board stores an immutable rectangular mask and supports blocked cells.
/// Maximum 64 x 64 keeps enumeration and allocation bounded.
#derive(Eq, Debug)
struct Board {
  w : Int32
  h : Int32
  unavailable : Array[Bool]
  blocked_count : Int32
}

///|
pub fn Board::new(
  width : Int32,
  height : Int32,
  blocked : Array[Cell],
) -> Result[Board, BoardError] {
  if width <= 0 || width > 64 || height <= 0 || height > 64 {
    return Err(InvalidDimensions)
  }
  let mask = Array::make(width * height, false)
  for c in blocked {
    if c.x < 0 || c.x >= width || c.y < 0 || c.y >= height {
      return Err(InvalidBlockedCell(c))
    }
    let i = c.y * width + c.x
    if mask[i] {
      return Err(DuplicateBlockedCell(c))
    }
    mask[i] = true
  }
  Ok({
    w: width,
    h: height,
    unavailable: mask,
    blocked_count: blocked.length(),
  })
}

///|
pub fn Board::width(self : Board) -> Int32 {
  self.w
}

///|
pub fn Board::height(self : Board) -> Int32 {
  self.h
}

///|
pub fn Board::capacity(self : Board) -> Int32 {
  self.w * self.h - self.blocked_count
}

///|
pub fn Board::contains(self : Board, c : Cell) -> Bool {
  c.x >= 0 && c.x < self.w && c.y >= 0 && c.y < self.h
}

///|
pub fn Board::is_usable(self : Board, c : Cell) -> Bool {
  self.contains(c) && !self.unavailable[c.y * self.w + c.x]
}

///|
pub fn Board::blocked_cells(self : Board) -> Array[Cell] {
  let cells = []
  for y in 0..<self.h {
    for x in 0..<self.w {
      if !self.is_usable({ x, y, }) {
        cells.push({ x, y, })
      }
    }
  }
  cells
}
