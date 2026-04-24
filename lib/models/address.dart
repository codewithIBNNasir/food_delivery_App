class Address {
  const Address({
    required this.id,
    required this.label,
    required this.line1,
    required this.city,
    required this.latitude,
    required this.longitude,
  });

  final String id;
  final String label;
  final String line1;
  final String city;
  final double latitude;
  final double longitude;

  String get fullText => '$line1, $city';
}
