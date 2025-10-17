import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_cos_client/flutter_cos_client.dart';

void main() {
  group('CosClient', () {
    test('should create client with permanent credentials', () {
      final client = CosClient(
        secretId: 'test_secret_id',
        secretKey: 'test_secret_key',
        region: 'ap-guangzhou',
        bucket: 'test-bucket-1250000000',
      );

      expect(client, isNotNull);
    });

    test('should create client with temporary credential provider', () {
      final provider = TemporaryCredentialProvider(
        fetchCredentials: () async {
          return CosCredentialData.fromJson({
            'startTime': 1634567890,
            'expiredTime': 1634571490,
            'requestId': 'test-request-id',
            'credentials': {
              'tmpSecretId': 'test-tmp-secret-id',
              'tmpSecretKey': 'test-tmp-secret-key',
              'sessionToken': 'test-session-token',
            },
          });
        },
      );

      final client = CosClient.withTemporaryCredential(
        temporaryCredentialProvider: provider,
        region: 'ap-guangzhou',
        bucket: 'test-bucket-1250000000',
      );

      expect(client, isNotNull);
    });
  });

  group('CosCredentialData', () {
    test('should parse from JSON correctly', () {
      final json = {
        'startTime': 1634567890,
        'expiredTime': 1634571490,
        'requestId': 'test-request-id',
        'credentials': {
          'tmpSecretId': 'test-tmp-secret-id',
          'tmpSecretKey': 'test-tmp-secret-key',
          'sessionToken': 'test-session-token',
        },
      };

      final data = CosCredentialData.fromJson(json);

      expect(data.startTime, 1634567890);
      expect(data.expiredTime, 1634571490);
      expect(data.requestId, 'test-request-id');
      expect(data.credentials.tmpSecretId, 'test-tmp-secret-id');
      expect(data.credentials.tmpSecretKey, 'test-tmp-secret-key');
      expect(data.credentials.sessionToken, 'test-session-token');
    });

    test('should detect expired credentials', () {
      final now = DateTime.now().millisecondsSinceEpoch ~/ 1000;

      // Expired credential
      final expiredData = CosCredentialData.fromJson({
        'startTime': now - 3600,
        'expiredTime': now - 60, // Expired 1 minute ago
        'requestId': 'test-request-id',
        'credentials': {
          'tmpSecretId': 'test-tmp-secret-id',
          'tmpSecretKey': 'test-tmp-secret-key',
          'sessionToken': 'test-session-token',
        },
      });

      expect(expiredData.isExpired, true);

      // Valid credential
      final validData = CosCredentialData.fromJson({
        'startTime': now,
        'expiredTime': now + 3600, // Expires in 1 hour
        'requestId': 'test-request-id',
        'credentials': {
          'tmpSecretId': 'test-tmp-secret-id',
          'tmpSecretKey': 'test-tmp-secret-key',
          'sessionToken': 'test-session-token',
        },
      });

      expect(validData.isExpired, false);
    });
  });
}
