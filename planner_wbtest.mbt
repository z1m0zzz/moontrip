///|
test "wait until opening, reserve transit to station" {
  let stops : Array[Stop] = [{ opens: 600, closes: 660, duration: 60, outdoor: true }]
  let times = [[0, 10, 20], [10, 0, 15], [20, 15, 0]]
  guard plan(stops, times, [true], 540, 680, false) is Some(route) else { fail("expected route") }
  assert_eq(route.visits.length(), 1)
  assert_eq(route.visits[0].starts, 600)
  assert_eq(route.arrival, 680)
  guard plan(stops, times, [true], 540, 679, false) is Some(short) else { fail("expected direct route") }
  assert_eq(short.visits.length(), 0)
  guard plan(stops, times, [true], 540, 680, true) is Some(rain) else { fail("expected direct route") }
  assert_eq(rain.visits.length(), 0)
}
