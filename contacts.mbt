///|
/// Symmetric shared-edge count between two distinct piece IDs.
#derive(Eq, Debug)
pub(all) struct Contact {
  first : Int32
  second : Int32
  edges : Int32
}

///|
/// Count every shared orthogonal edge once by checking right and down.
/// Diagonal contact, interior edges of a single piece, and holes count as zero.
pub fn Layout::contacts(self : Layout) -> Array[Contact] {
  let result : Array[Contact] = []
  let board = self.board()
  for y in 0..<board.height() {
    for x in 0..<board.width() {
      if self.owner_at({ x, y, }) is Some(a) {
        for neighbor in [{ x: x + 1, y, }, { x, y: y + 1, }] {
          if self.owner_at(neighbor) is Some(b) {
            if a == b {
              continue
            }
            let first = if a < b { a } else { b }
            let second = if a < b { b } else { a }
            let mut idx = -1
            for i in 0..<result.length() {
              if result[i].first == first && result[i].second == second {
                idx = i
                break
              }
            }
            if idx < 0 {
              result.push({ first, second, edges: 1, })
            } else {
              result[idx] = { ..result[idx], edges: result[idx].edges + 1, }
            }
          }
        }
      }
    }
  }
  for i in 1..<result.length() {
    let key = result[i]
    let mut j = i
    while j > 0 &&
          (
            result[j - 1].first > key.first ||
            (
              result[j - 1].first == key.first &&
              result[j - 1].second > key.second
            )
          ) {
      result[j] = result[j - 1]
      j = j - 1
    }
    result[j] = key
  }
  result
}
