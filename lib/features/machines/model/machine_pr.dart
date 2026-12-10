import 'machine.dart';
import 'pr_entry.dart';

/// Bir makinedeki kişisel rekor: tahmini 1RM'i en yüksek kayıt.
class MachinePr {
  const MachinePr({required this.machine, required this.best});

  final Machine machine;
  final PrEntry best;
}
