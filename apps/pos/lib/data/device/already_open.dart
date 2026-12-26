/// The app is open in another browser tab or window. Two of them writing
/// the same records would undo each other's work.
class AlreadyOpen implements Exception {
  const AlreadyOpen();
}
