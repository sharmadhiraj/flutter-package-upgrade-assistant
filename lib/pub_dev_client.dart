import "dart:convert";
import "dart:io";

class PubDevClient {
  final HttpClient _client = HttpClient()
    ..connectionTimeout = const Duration(seconds: 10);

  Future<String?> fetchLatestVersion(String packageName) async {
    try {
      final request = await _client
          .getUrl(Uri.parse("https://pub.dev/api/packages/$packageName"))
          .timeout(const Duration(seconds: 15));
      final response = await request.close().timeout(
        const Duration(seconds: 15),
      );
      if (response.statusCode != HttpStatus.ok) {
        await response.drain<void>();
        stderr.writeln("$packageName: pub.dev returned ${response.statusCode}");
        return null;
      }
      final body = await utf8.decodeStream(response);
      final json = jsonDecode(body) as Map<String, dynamic>;
      return (json["latest"] as Map<String, dynamic>)["version"] as String;
    } catch (error) {
      stderr.writeln("$packageName: could not fetch latest version ($error)");
      return null;
    }
  }

  void close() => _client.close();
}
