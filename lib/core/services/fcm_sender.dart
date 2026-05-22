// lib/core/services/fcm_sender.dart
//
// Sends FCM push notifications directly from the app using the HTTP v1 API.
// Works on the FREE Spark plan — no Cloud Functions or Blaze plan required.

import 'dart:convert';
import 'package:dart_jsonwebtoken/dart_jsonwebtoken.dart';
import 'package:http/http.dart' as http;

class FcmSender {
  static const _projectId   = 'tenthousepro-34483';
  static const _clientEmail = 'firebase-adminsdk-fbsvc@tenthousepro-34483.iam.gserviceaccount.com';
  static const _privateKey  = '''
-----BEGIN PRIVATE KEY-----
MIIEvQIBADANBgkqhkiG9w0BAQEFAASCBKcwggSjAgEAAoIBAQDauj9HJp3fET44
swn72V9t20OkzRwcQ5ods6WBtSDPIe51GaJM9K2cHKciHaMCpOmA1WmDazcwhKdU
Ggbb1Rf46OFKNVpsJElwKV2Uw92nZ/BeTgv/szI0AIV9CX3lqXjH9I/NCXBQlghU
EPB5W0L2aQOvpuNuMBGvQdZemSZvkYPPX77t1txlSaFehsq6IizHtnuuH/meu6KR
BLdD0b7hqO60SnDGVzzpj1ABaPjtS8S2G+klOn15zRphwAcSYP1rH74m69kczx+Y
NK2lW2YIVKZSQDlLJHHXYPIFBRJPgdvpbkqI031WfDZVj5tsOvtk5/8Uq6nWs1cU
22dxuM3PAgMBAAECggEAYr4F5wcF6jgMkOgyr6GYNS3xQare79uM7a+2HfI5F4lH
71FdNcSXw4wj34DloEH2sBSoB44VYi/golUFl6SBp/rqCehAI+XVyW7DMm+h1vtT
Rh+RxyOMnHFH0gTA8zcosYw0huml7JtusxTams6aUkdiRJ/guFO3CBl+v0IAWgjO
/2gCzrQzhOlPGSscdxFO78vYcsTHKP1VabGyEBNSJ4OETHpHGOwOHNPVZiEICpdA
DckthcDZbn0rRu3aU+YQBfLHjF6AUR9MvUjNdhWi13e/OyAGcFVpJQnMejK91gNL
U7nDwkReIY8FO3WnuNquBNDoLJhphv9EP37LskSlAQKBgQD9qBMIajFLFsAb1pjT
uXvu2+RYUZ/pigkWk0VhN+hYsalQlpUO46YF4EnVt5xyqKIV/EN3UH8I5Ii7/Lib
jZN3Qn1OGredaJ/WnaI3Y04xX7rMVI3mHfIGtqQx+mjfSZuqjycXaLUj90Lr+lF2
gGiswiXQPanYIJgciiSlNNgojwKBgQDcv4/WzNKp7ECPxY10kc9KWrC4GL0ZkPa+
iBhbjTk+oyJ9ZDTBH9/ckqSNUxsFSzFwPoQWHwV+zI2J0DEq0NKLFzff+Dc9CiT0
dCoWDJXgWqJ7HWOs3iWVEo5S4OS1f/ZYMdNlWH+r9FFfcpj0AvArO63XKETBd3Qi
K0y8K/MmwQKBgQDsErrz//E0k03kGstNcbmYSmqwj/cmYWOn8RSHMIM72M1dxWeg
3dosadwN3b7rL2r6zzbzGqXAXwGrA7/EdfUi72yzfkYZZ8Aq+7Z3miKx7QhrFt6h
pokUGnOiWA22kkkgae7V6It9l6he+y9J/KRu9JpAvsMN9Pfcx+znHNF4nQKBgEiE
/iIY49RC8urIgbIb/Ld2l7vDFMyDXSw21ZmuCXJUcY40D0iqygZSfpCXDrdsfm9b
elUyF8ISPSVbKevg8moTVJ3Vk4AQBxfv2auosswjumErxIUT7dDNacg8baZaxXkv
1TzkF/1LpDfxE+KF3JS3ZGLcrcnJDnPzOaBP5++BAoGAYtmBCyRT1QGuSblHwaUw
Vvas40gL7a/KTFKMwt+0iod1DYh2gZMNKofCYS4PQ4tRMiGWnvQ7GernsJZ0Mp7+
cXHFEWtMdTLW695p4i/M0I9MFHES03Zl8jES+9m+S0IXM0tl34JpKUh65UmxBnTU
wvNOU6X1LOPMvFNOFmCrqA8=
-----END PRIVATE KEY-----
''';

  // Access-token cache — avoids a new Google auth round-trip per notification.
  static String?   _cachedToken;
  static DateTime? _tokenExpiry;

  /// Send a push notification to a single device by its FCM registration token.
  static Future<void> sendToDevice({
    required String fcmToken,
    required String title,
    required String body,
    String type      = '',
    String bookingId = '',
  }) async {
    try {
      final accessToken = await _getAccessToken();
      if (accessToken == null) return;

      await http.post(
        Uri.parse(
            'https://fcm.googleapis.com/v1/projects/${_projectId}/messages:send'),
        headers: {
          'Authorization': 'Bearer $accessToken',
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          'message': {
            'token': fcmToken,
            'notification': {'title': title, 'body': body},
            'data': {'type': type, 'bookingId': bookingId},
            'android': {
              'priority': 'HIGH',
              'notification': {
                'channel_id': 'tenthouse_channel',
                'sound': 'default',
              },
            },
            'apns': {
              'payload': {
                'aps': {'sound': 'default', 'badge': 1},
              },
            },
          },
        }),
      );
    } catch (_) {
      // Push failure is non-fatal — Firestore stream is the foreground fallback.
    }
  }

  // ── OAuth2 access-token via service-account JWT ──────────────────────────
  static Future<String?> _getAccessToken() async {
    // Return cached token if it still has more than 60 s left.
    if (_cachedToken != null &&
        _tokenExpiry != null &&
        DateTime.now().isBefore(
            _tokenExpiry!.subtract(const Duration(seconds: 60)))) {
      return _cachedToken;
    }

    final now = DateTime.now();

    final jwt = JWT({
      'iss': _clientEmail,
      'sub': _clientEmail,
      'aud': 'https://oauth2.googleapis.com/token',
      'iat': now.millisecondsSinceEpoch ~/ 1000,
      'exp': (now.millisecondsSinceEpoch ~/ 1000) + 3600,
      'scope': 'https://www.googleapis.com/auth/firebase.messaging',
    });

    final signedJwt = jwt.sign(
      RSAPrivateKey(_privateKey),
      algorithm: JWTAlgorithm.RS256,
    );

    final response = await http.post(
      Uri.parse('https://oauth2.googleapis.com/token'),
      headers: {'Content-Type': 'application/x-www-form-urlencoded'},
      body: {
        'grant_type': 'urn:ietf:params:oauth:grant-type:jwt-bearer',
        'assertion': signedJwt,
      },
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body) as Map<String, dynamic>;
      _cachedToken = data['access_token'] as String?;
      _tokenExpiry = now.add(const Duration(seconds: 3600));
      return _cachedToken;
    }
    return null;
  }
}
