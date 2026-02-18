DateTime utcToLocal(DateTime value) {
  if (value.isUtc) {
    return value.toLocal();
  }
  // Backward-compatible handling for legacy backend timestamps that were
  // serialized without timezone info but represent UTC.
  return DateTime.utc(
    value.year,
    value.month,
    value.day,
    value.hour,
    value.minute,
    value.second,
    value.millisecond,
    value.microsecond,
  ).toLocal();
}

