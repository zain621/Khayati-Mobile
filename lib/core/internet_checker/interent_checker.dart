abstract class NetworkInfo {
  Future<bool> get isConnected;
}

class NetworkInfoImp implements NetworkInfo {
  NetworkInfoImp();

  /// Always allow the request. Connectivity pings were a false "no internet"
  /// on every screen; Dio reports a real failure if the API is unreachable.
  @override
  Future<bool> get isConnected async => true;
}
