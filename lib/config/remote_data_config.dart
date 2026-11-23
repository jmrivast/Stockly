/// Firestore es el almacén principal; el modo SQLite queda para desarrollo local.
const remoteDataEnabled = bool.fromEnvironment(
  'STOCKLY_REMOTE_DATA',
  defaultValue: true,
);
