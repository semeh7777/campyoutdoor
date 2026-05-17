class ApiConfig {
  // Use 10.0.2.2 for Android emulator pointing to localhost
  // Use localhost 127.0.0.1 for Web/Desktop
  // Use real IP address for physical device
  static const String baseUrl = 'http://10.250.128.163:3000/api';
  static const String mediaBaseUrl = 'http://10.250.128.163:3000';
  static const String successUrl = '$mediaBaseUrl/api/payments/success';
  static const String cancelUrl = '$mediaBaseUrl/api/payments/cancel';

  static String normalizeUrl(String url) {
    if (url.isEmpty) return '';

    // Clean URL from any quotes or whitespace
    String cleanUrl = url.trim().replaceAll('"', '').replaceAll("'", "");

    if (cleanUrl.startsWith('http')) {
      // Parse current base URL to get the correct host and port
      final apiUri = Uri.parse(baseUrl);
      final currentHost = apiUri.host;
      final currentPort = apiUri.port;

      final uri = Uri.parse(cleanUrl);
      
      // If the URL points to our backend (localhost, 127.0.0.1, or any IP with port 3000/5000)
      // we should normalize it to use the current host/port
      if (uri.port == 3000 || uri.port == 5000 || 
          uri.host == 'localhost' || uri.host == '127.0.0.1' ||
          RegExp(r'^\d{1,3}\.\d{1,3}\.\d{1,3}\.\d{1,3}$').hasMatch(uri.host)) {
        
        return uri.replace(
          host: currentHost,
          port: currentPort != 0 ? currentPort : (uri.port == 5000 ? 3000 : uri.port),
        ).toString().replaceAll(':5000', ':3000');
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