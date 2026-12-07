class ApiUrls {
  static const String baseUrl = "https://api.zygoot.com";
  static const String apiVersion = "/api/v1";

  /// Auth Endpoints
  static const String requestOtp = "/onboard/auth/whatsapp/request-otp";
  static const String verifyOtp = "/onboard/auth/whatsapp/verify-otp";
  static const String completeProfile = "/onboard/auth/complete-profile";

  /// Document Upload & Storage Endpoints
  static const String uploadsPresign = "/uploads/presign";
  static String vendorDocuments(String vendorId) => "/vendors/$vendorId/documents";
  static String vendorDocumentFileUrl(String vendorId, String documentId) =>
      "/vendors/$vendorId/documents/$documentId/file-url";

  /// Vendor Profile Endpoints
  static String vendorProfile(String vendorId) => "/vendors/$vendorId";
}
