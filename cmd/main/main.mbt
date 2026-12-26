///|
fn main {
  let input : Array[@gridfit.Cell] = [
    { x: 0, y: 0, },
    { x: 0, y: 1, },
    { x: 1, y: 1, },
  ]
  println("90-degree clockwise rotation of an L-shaped cell set:")
  for cell in @gridfit.rotate_clockwise(input) {
    println("(\{cell.x}, \{cell.y})")
  }
}
