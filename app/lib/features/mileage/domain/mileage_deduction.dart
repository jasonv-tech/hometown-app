/// IRS standard mileage deduction math. The business standard mileage rate is
/// published yearly by the IRS; trips are valued at that rate × miles driven.
class MileageDeduction {
  const MileageDeduction._();

  /// IRS business standard mileage rate (USD per mile). 2025 rate = $0.70/mi.
  /// Update annually when the IRS publishes the new rate.
  static const double ratePerMile = 0.70;

  /// Dollar deduction for a given distance in miles.
  static double forMiles(double miles) => miles * ratePerMile;
}
