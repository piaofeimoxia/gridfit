///|
/// Integer grid cell; x increases right, y increases down.
#derive(Eq, Debug, ToJson, FromJson)
pub(all) struct Cell {
  x : Int32
  y : Int32
}

///|
#derive(Eq, Debug)
pub(all) enum ShapeError {
  EmptyShape
  TooManyCells
  CoordinateOutOfRange
  DuplicateCell
}

///|
/// A bounded, normalized, duplicate-free set of cells in row-major order.
/// Fields are private to prevent external mutation of the invariant.
#derive(Eq, Debug)
struct Shape {
  occupied : Array[Cell]
  w : Int32
  h : Int32
}

///|
fn cell_before(a : Cell, b : Cell) -> Bool {
  a.y < b.y || (a.y == b.y && a.x < b.x)
}

///|
fn canonical(cells : Array[Cell]) -> Array[Cell] {
  let mut min_x = cells[0].x
  let mut min_y = cells[0].y
  for c in cells {
    if c.x < min_x {
      min_x = c.x
    }
    if c.y < min_y {
      min_y = c.y
    }
  }
  let result = cells.map(c => { x: c.x - min_x, y: c.y - min_y, })
  for i in 1..<result.length() {
    let key = result[i]
    let mut j = i
    while j > 0 && cell_before(key, result[j - 1]) {
      result[j] = result[j - 1]
      j = j - 1
    }
    result[j] = key
  }
  result
}

///|
/// Build a canonical shape. Limits deliberately prevent integer overflow and
/// bound normalization cost. Disconnected sets are supported.
pub fn Shape::from_cells(cells : Array[Cell]) -> Result[Shape, ShapeError] {
  if cells.length() == 0 {
    return Err(EmptyShape)
  }
  if cells.length() > 256 {
    return Err(TooManyCells)
  }
  for c in cells {
    if c.x < -1000000 || c.x > 1000000 || c.y < -1000000 || c.y > 1000000 {
      return Err(CoordinateOutOfRange)
    }
  }
  let normalized = canonical(cells)
  let mut w = 0
  let mut h = 0
  for i in 0..<normalized.length() {
    let c = normalized[i]
    if i > 0 && c == normalized[i - 1] {
      return Err(DuplicateCell)
    }
    if c.x >= w {
      w = c.x + 1
    }
    if c.y >= h {
      h = c.y + 1
    }
  }
  Ok({ occupied: normalized, w, h, })
}

///|
pub fn Shape::cells(self : Shape) -> Array[Cell] {
  self.occupied.map(c => c)
}

///|
pub fn Shape::width(self : Shape) -> Int32 {
  self.w
}

///|
pub fn Shape::height(self : Shape) -> Int32 {
  self.h
}

///|
pub fn Shape::area(self : Shape) -> Int32 {
  self.occupied.length()
}

///|
/// Rotate clockwise, normalizing each result. Negative turns rotate anticlockwise.
pub fn Shape::rotate(self : Shape, turns : Int32) -> Shape {
  let n = (turns % 4 + 4) % 4
  let mut result = self
  for _ in 0..<n {
    let transformed = result.occupied.map(c => {
      x: result.h - 1 - c.y,
      y: c.x,
    })
    result = { occupied: canonical(transformed), w: result.h, h: result.w, }
  }
  result
}
