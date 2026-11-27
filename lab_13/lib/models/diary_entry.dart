class DiaryEntry {
  final String id;
  final String photoPath;
  final String caption;
  final double latitude;
  final double longitude;
  final double accuracy;
  final String timestamp;

  const DiaryEntry({
    required this.id,
    required this.photoPath,
    required this.caption,
    required this.latitude,
    required this.longitude,
    required this.accuracy,
    required this.timestamp,
  });
}