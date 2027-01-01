abstract interface class ShiftCodeDataSource {
  /// Whether Gebha's own drivers may sign in, live. Readable before sign-in.
  Stream<bool> watchEnabled();

  /// Uses the code, and answers with the token to sign in with. Repeat it with
  /// the same [requestId] until an answer comes, because a code works once.
  Future<String> redeem(String code, {required String requestId});

  Future<void> signIn(String token);
}
