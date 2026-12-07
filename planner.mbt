///|
pub struct Stop {
  opens : Int
  closes : Int
  duration : Int
  outdoor : Bool
}

///|
pub struct Visit {
  id : Int
  starts : Int
  ends : Int
}

///|
pub struct Route {
  visits : Array[Visit]
  travel_minutes : Int
  arrival : Int
}

///|
/// Stops occupy matrix indices 0..n-1, followed by the hotel and station.
/// Each visit must finish before closing. Maximize visits, then minimize transit.
pub fn plan(
  stops : Array[Stop],
  travel : Array[Array[Int]],
  selected : Array[Bool],
  start : Int,
  deadline : Int,
  rainy : Bool,
) -> Route? {
  let n = stops.length()
  if n > 8 || selected.length() != n || travel.length() != n + 2 ||
    start < 0 || deadline > 1440 || start >= deadline {
    return None
  }
  for row in travel {
    if row.length() != n + 2 { return None }
    for minutes in row {
      if minutes < 0 || minutes > 1440 { return None }
    }
  }
  for stop in stops {
    if stop.opens < 0 || stop.closes > 1440 || stop.opens >= stop.closes ||
      stop.duration <= 0 || stop.duration > 1440 { return None }
  }
  let path : Array[Visit] = []
  let used = Array::make(n, false)
  let mut best : Route? = None
  fn search(pos : Int, now : Int, spent : Int) -> Unit {
    let arrival = now + travel[pos][n + 1]
    let cost = spent + travel[pos][n + 1]
    let improves = match best {
      None => true
      Some(old) => path.length() > old.visits.length() ||
        (path.length() == old.visits.length() &&
        (cost < old.travel_minutes || (cost == old.travel_minutes && arrival < old.arrival)))
    }
    if arrival <= deadline && improves {
      let snapshot : Array[Visit] = []
      for visit in path { snapshot.push(visit) }
      best = Some({ visits: snapshot, travel_minutes: cost, arrival, })
    }
    for i in 0..<n {
      let stop = stops[i]
      if used[i] || !selected[i] || (rainy && stop.outdoor) { continue }
      let at = now + travel[pos][i]
      let begins = if at < stop.opens { stop.opens } else { at }
      let ends = begins + stop.duration
      if ends > stop.closes || ends > deadline { continue }
      used[i] = true
      path.push({ id: i, starts: begins, ends, })
      search(i, ends, spent + travel[pos][i])
      ignore(path.pop())
      used[i] = false
    }
  }
  search(n, start, 0)
  best
}
