/// Where the over-the-air update of the app stands. A failed one is an error
/// of the cubit or the repo.
enum AppUpdate {
  /// This build cannot be updated over the air, because Shorebird did not
  /// make it.
  unavailable,

  /// The app runs the newest update. Shorebird also says this without a
  /// connection.
  upToDate,

  /// A newer update was found and is on its way to the device.
  downloading,

  /// The update is on the device, and runs the next time the app starts.
  ready,
}
