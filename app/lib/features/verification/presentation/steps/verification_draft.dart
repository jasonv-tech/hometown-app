import 'package:flutter/foundation.dart';

/// Mutable draft shared across the verification wizard steps. Held by the
/// wizard and passed down so each step reads and writes the same instance.
class VerificationDraft extends ChangeNotifier {
  String businessName = '';
  String ein = '';
  String serviceAreaZip = '';
  int serviceRadiusMi = 25;

  String? idFrontPath;
  String? idBackPath;
  String? selfiePath;
  final List<String> portfolioPaths = [];

  bool agreedTerms = false;
  bool agreed10dlc = false;

  /// Step 1 is complete once the business name and ZIP are present.
  bool get businessInfoComplete =>
      businessName.trim().isNotEmpty && serviceAreaZip.trim().isNotEmpty;

  /// Step 2 is complete once all three identity photos are captured.
  bool get identityComplete =>
      idFrontPath != null && idBackPath != null && selfiePath != null;

  /// Both agreements must be checked to submit.
  bool get agreementComplete => agreedTerms && agreed10dlc;

  void notify() => notifyListeners();
}
