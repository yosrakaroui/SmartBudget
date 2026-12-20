/// A savings target the user contributes to over time.
class SavingsGoal {
  const SavingsGoal({
    required this.id,
    required this.name,
    required this.target,
    this.saved = 0,
  });

  final String id;
  final String name;

  /// Always positive.
  final double target;
  final double saved;

  /// Progress in [0, 1]; 0 when the target is not positive.
  double get progress => target <= 0 ? 0 : (saved / target).clamp(0.0, 1.0);
  bool get isReached => target > 0 && saved >= target;
  double get remaining => (target - saved).clamp(0.0, double.infinity);

  SavingsGoal copyWith({String? id, String? name, double? target, double? saved}) =>
      SavingsGoal(
        id: id ?? this.id,
        name: name ?? this.name,
        target: target ?? this.target,
        saved: saved ?? this.saved,
      );
}
