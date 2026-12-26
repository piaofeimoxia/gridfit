///|
fn main {
  let input : Array[@gridfit.Cell] = [
    { x: 0, y: 0, },
    { x: 0, y: 1, },
    { x: 1, y: 1, },
  ]
  match @gridfit.Shape::from_cells(input) {
    Ok(shape) => {
      println("90-degree clockwise rotation of an L-shaped cell set:")
      for cell in shape.rotate(1).cells() {
        println("(\{cell.x}, \{cell.y})")
      }
    }
    Err(_) => println("Invalid shape")
  }
}
