///|
fn shape(cells : Array[@gridfit.Cell]) -> @gridfit.Shape {
  match @gridfit.Shape::from_cells(cells) {
    Ok(s) => s
    Err(_) => panic()
  }
}

///|
fn board(
  w : Int32,
  h : Int32,
  blocked : Array[@gridfit.Cell],
) -> @gridfit.Board {
  match @gridfit.Board::new(w, h, blocked) {
    Ok(b) => b
    Err(_) => panic()
  }
}

///|
fn show(layout : @gridfit.Layout) -> Unit {
  let b = layout.board()
  for y in 0..<b.height() {
    let line = StringBuilder()
    for x in 0..<b.width() {
      let c : @gridfit.Cell = { x, y, }
      if !b.is_usable(c) {
        line.write_string("# ")
      } else {
        match layout.owner_at(c) {
          Some(n) => line.write_string("\{n} ")
          None => line.write_string(". ")
        }
      }
    }
    println(line.to_string())
  }
}

///|
fn main {
  let lshape = shape([{ x: 0, y: 0, }, { x: 0, y: 1, }, { x: 1, y: 1, }])
  let domino = shape([{ x: 0, y: 0, }, { x: 1, y: 0, }])
  // Scenario 1: exact fit around a blocked cell.
  let initial = @gridfit.Layout::empty(board(3, 2, [{ x: 2, y: 1, }]))
  match
    @gridfit.solve(
      initial,
      [{ id: 1, shape: lshape, }, { id: 2, shape: domino, }],
      200,
    ) {
    Ok({ outcome: Solved(solved), visited_nodes, }) => {
      println("1. Exact packing: \{visited_nodes} search nodes")
      show(solved)
      // Scenario 2: transfer a piece to a staging board, rotating it.
      let staging = @gridfit.Layout::empty(board(2, 3, []))
      match @gridfit.transfer(solved, staging, 2, { x: 0, y: 1, }, 1) {
        Ok((source, destination)) => {
          println("2. Atomic transfer, source and destination:")
          show(source)
          show(destination)
          // Scenario 3: persistence / reload through validated JSON.
          let raw = destination.to_json()
          match @gridfit.layout_from_json(raw) {
            Ok(restored) => {
              println(
                "3. Reloaded snapshot: identical=\{restored==destination}",
              )
              show(restored)
            }
            Err(_) => println("Snapshot error")
          }
        }
        Err(_) => println("Transfer error")
      }
    }
    _ => println("No verified solution")
  }
}
