///|
/// Integer grid cell; x increases right, y increases down.
#derive(Eq, Debug)
pub(all) struct Cell {
  x : Int32
  y : Int32
}

///|
/// Translate nonempty cell sets to their top-left origin.
/// Caller supplies unique coordinates; input is not modified.
pub fn normalize(cells : Array[Cell]) -> Array[Cell] {
  if cells.length() == 0 {
    return []
  }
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
  cells.map(c => { x: c.x - min_x, y: c.y - min_y, })
}

///|
/// Rotate occupied cells clockwise by 90 degrees then normalize.
/// Empty sets remain empty; rectangular and nonrectangular shapes both work.
pub fn rotate_clockwise(cells : Array[Cell]) -> Array[Cell] {
  normalize(cells.map(c => { x: -c.y, y: c.x, }))
}
