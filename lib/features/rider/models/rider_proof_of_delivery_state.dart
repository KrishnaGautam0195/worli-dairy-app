/// Supported presentation-only proof methods for Rider Module 7.
enum RiderProofMethod {
  photo('Delivery photo'),
  timestampGps('Timestamp with GPS location');

  const RiderProofMethod(this.label);

  final String label;
}

/// Source label for the static local photo placeholder preview.
enum RiderPhotoPlaceholderSource {
  camera('Camera Photo Placeholder'),
  gallery('Gallery Image Placeholder');

  const RiderPhotoPlaceholderSource(this.label);

  final String label;
}
