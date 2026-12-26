///|
/// Transfer exactly one item from source to destination. Target acceptance
/// (including duplicate IDs) is checked before the source is changed.
/// Both arguments are immutable, and the two snapshots are returned together.
pub fn transfer(
  source : Layout,
  destination : Layout,
  id : Int32,
  origin : Cell,
  delta : Int32,
) -> Result[(Layout, Layout), PlacementError] {
  match source.find(id) {
    None => Err(MissingId(id))
    Some(p) => {
      let turns = ((p.turns % 4 + delta % 4) % 4 + 4) % 4
      match destination.add({ ..p, origin, turns, }) {
        Err(e) => Err(e)
        Ok(next_destination) =>
          match source.remove(id) {
            Err(e) => Err(e)
            Ok(next_source) => Ok((next_source, next_destination))
          }
      }
    }
  }
}
