/// Error codes raised by the Provider data layer.
///
/// The UI converts these codes into localized messages, so the data layer
/// never stores user-facing English text.
enum ProviderErrorCode {
  notProvider,
  missingService,
  branchClosed,
  queuePaused,
  invalidInput,
  updateFailed,
  unknown,
}

class ProviderException implements Exception {
  const ProviderException(this.code, {this.details});

  final ProviderErrorCode code;
  final String? details;

  @override
  String toString() =>
      'ProviderException($code${details == null ? '' : ': $details'})';
}
