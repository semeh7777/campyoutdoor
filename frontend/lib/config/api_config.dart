class ApiConfig {
  // Use 10.0.2.2 for Android emulator pointing to localhost
  // Use localhost 127.0.0.1 for Web/Desktop
  // Use real IP address for physical device
  static const String baseUrl = 'http://192.168.1.19:3000/api';
  static const String mediaBaseUrl = 'http://192.168.1.19:3000';
  static const String successUrl = '$mediaBaseUrl/api/payments/success';
  static const String cancelUrl = '$mediaBaseUrl/api/payments/cancel';

  static String normalizeUrl(String url) {
    if (url.isEmpty) return '';

    // Clean URL from any quotes or whitespace
    String cleanUrl = url.trim().replaceAll('"', '').replaceAll("'", "");

    if (cleanUrl.startsWith('http')) {
      // Parse current base URL to get the correct host
      final apiUri = Uri.parse(baseUrl);
      final host = apiUri.host; // e.g., 192.168.1.19 or 10.0.2.2

      // If it contains localhost or 127.0.0.1 (common in DB from admin project)
      if (cleanUrl.contains('localhost') || cleanUrl.contains('127.0.0.1')) {
        // Replace host
        cleanUrl = cleanUrl
            .replaceAll('localhost', host)
            .replaceAll('127.0.0.1', host);
        
        // Handle port mismatch: admin project uses 5000, mobile uses 3000
        // The mobile backend serves admin uploads from its own /uploads route
        cleanUrl = cleanUrl.replaceAll(':5000', ':3000');
      }
      return cleanUrl;
    }

    // Prepend media base URL for relative paths
    if (cleanUrl.startsWith('/')) {
      return '$mediaBaseUrl$cleanUrl';
    }
    return '$mediaBaseUrl/$cleanUrl';
  }
}



// page hedhi fiha les configurations mta3 api, ken 7ab tbadl lbase url mta3 api, badlou houni w bech ykoun effect 3la kol les appels mta3 api fel app.