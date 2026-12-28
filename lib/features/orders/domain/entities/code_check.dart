/// What the server said about a delivery code.
sealed class CodeCheck {
  const CodeCheck();
}

class CodeAccepted extends CodeCheck {
  const CodeAccepted();
}

class CodeRefused extends CodeCheck {
  const CodeRefused(this.attemptsLeft);

  /// 0 once the code is locked.
  final int attemptsLeft;
}
