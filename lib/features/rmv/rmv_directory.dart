class RmvDirectory {
  const RmvDirectory._();

  static const homeUrl = "https://www.mass.gov/rmv";
  static const myRmvUrl = "https://www.mass.gov/myrmv";
  static const registrationRenewUrl =
      "https://www.mass.gov/how-to/renew-your-vehicle-or-trailer-registration";
  static const renewUrl =
      "https://www.mass.gov/how-to/renew-your-real-or-standard-passenger-class-d-or-motorcycle-class-m-drivers-license";
  static const contactCenter = "8573688000";
  static const contactCenterDisplay = "857-368-8000";
  static const seniorAppointmentLine = "8573688005";
  static const seniorAppointmentDisplay = "857-368-8005";

  static String telUri([String digits = contactCenter]) => "tel:$digits";
}
