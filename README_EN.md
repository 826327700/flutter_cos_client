# flutter_cos_client

[![pub package](https://img.shields.io/pub/v/flutter_cos_client.svg)](https://pub.dev/packages/flutter_cos_client)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](https://opensource.org/licenses/MIT)

A Flutter plugin for uploading files to Tencent Cloud COS (Cloud Object Storage).

English | [简体中文](README.md)

## Features

- ✅ Upload files using permanent credentials
- ✅ Upload files using temporary credentials (recommended)
- ✅ Auto-cache temporary credentials to avoid repeated requests
- ✅ Upload progress callback support
- ✅ Upload byte data (Base64, in-memory data, etc.)
- ✅ Upload local files
- ✅ Auto-detect file MIME types
- ✅ Support for Chinese filenames and paths
- ✅ Complete Tencent Cloud signature algorithm implementation

## Installation

Add this to your package's `pubspec.yaml` file:

```yaml
dependencies:
  flutter_cos_client: ^0.0.1
```

## Usage

### Method 1: Upload Local Files (Using Permanent Credentials)

```dart
import 'dart:io';
import 'package:flutter_cos_client/flutter_cos_client.dart';

Future<void> main() async {
  // Create COS client
  final cosClient = CosClient(
    secretId: 'YOUR_SECRET_ID',
    secretKey: 'YOUR_SECRET_KEY',
    region: 'ap-guangzhou',
    bucket: 'your-bucket-1250000000',
  );

  // Upload file
  final file = File('/path/to/your/file.png');
  final result = await cosClient.putObjectFromFile(
    objectKey: 'folder/file.png',
    file: file,
    onProgress: (count, total) {
      print('Upload progress: ${(count / total * 100).toStringAsFixed(2)}%');
    },
  );

  if (result.success) {
    print('Upload successful! File URL: ${result.url}');
  } else {
    print('Upload failed: ${result.message}');
  }
}
```

### Method 2: Upload Byte Data (Memory, Base64, etc.)

```dart
import 'dart:convert';
import 'package:flutter_cos_client/flutter_cos_client.dart';

Future<void> main() async {
  final cosClient = CosClient(
    secretId: 'YOUR_SECRET_ID',
    secretKey: 'YOUR_SECRET_KEY',
    region: 'ap-guangzhou',
    bucket: 'your-bucket-1250000000',
  );

  // Example 1: Upload text bytes
  final textBytes = utf8.encode('Hello, COS!');
  final result1 = await cosClient.putObject(
    objectKey: 'test/hello.txt',
    fileBytes: textBytes,
    fileName: 'hello.txt', // For auto-detecting Content-Type
  );

  // Example 2: Upload Base64 data
  final base64String = 'iVBORw0KGgoAAAANS...'; // Base64 string
  final base64Bytes = base64.decode(base64String);
  final result2 = await cosClient.putObject(
    objectKey: 'test/image.png',
    fileBytes: base64Bytes,
    contentType: 'image/png', // Specify Content-Type directly
  );

  print('Upload successful! File URL: ${result2.url}');
}
```

### Method 3: Using Temporary Credentials (Recommended for Production)

Temporary credentials are more secure and suitable for client-side use.

```dart
import 'dart:io';
import 'package:dio/dio.dart';
import 'package:flutter_cos_client/flutter_cos_client.dart';

Future<void> main() async {
  // Create temporary credential provider
  final credentialProvider = TemporaryCredentialProvider(
    fetchCredentials: () async {
      // Fetch temporary credentials from your server
      final dio = Dio();
      final response = await dio.get('https://your-api.com/cos/credentials');
      return CosCredentialData.fromJson(response.data);
    },
  );

  // Create COS client with temporary credentials
  final cosClient = CosClient.withTemporaryCredential(
    temporaryCredentialProvider: credentialProvider,
    region: 'ap-guangzhou',
    bucket: 'your-bucket-1250000000',
  );

  // Upload file
  final file = File('/path/to/your/file.png');
  final result = await cosClient.putObjectFromFile(
    objectKey: 'folder/file.png',
    file: file,
    onProgress: (count, total) {
      print('Upload progress: ${(count / total * 100).toStringAsFixed(2)}%');
    },
  );

  if (result.success) {
    print('Upload successful! File URL: ${result.url}');
  }
}
```

## Server-side Temporary Credentials API

If using temporary credentials, you need to provide a server endpoint that returns credentials in the following format:

```json
{
  "startTime": 1634567890,
  "expiredTime": 1634571490,
  "requestId": "xxxxxxxx-xxxx-xxxx-xxxx-xxxxxxxxxxxx",
  "credentials": {
    "tmpSecretId": "AKIDxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx",
    "tmpSecretKey": "xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx",
    "sessionToken": "xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx"
  }
}
```

## API Reference

### CosClient

#### Constructors

- `CosClient({...})` - Create client with permanent credentials
- `CosClient.withTemporaryCredential({...})` - Create client with temporary credential provider

#### Methods

- **`putObject({...})`** - Upload byte data to COS
  - `objectKey` - Object key (required)
  - `fileBytes` - File byte data (required)
  - `fileName` - Filename for auto-detecting Content-Type (optional)
  - `contentType` - Content-Type (optional)
  - `onProgress` - Upload progress callback (optional)

- **`putObjectFromFile({...})`** - Upload local file to COS (convenience method)
  - `objectKey` - Object key (required)
  - `file` - File object (required)
  - `contentType` - Content-Type (optional)
  - `onProgress` - Upload progress callback (optional)

### TemporaryCredentialProvider

Temporary credential provider that auto-caches credentials and avoids repeated requests within the validity period.

#### Constructor

- `TemporaryCredentialProvider({required fetchCredentials})` - Create temporary credential provider

#### Methods

- `getCredentials()` - Get valid temporary credentials (auto-handles caching)
- `clearCache()` - Clear cached credentials

## Important Notes

1. **Security**: Permanent credentials should not be hardcoded in client code. Use temporary credentials instead.
2. **Caching**: Temporary credentials are cached in memory and automatically refreshed 5 minutes before expiration.
3. **Region Settings**: Ensure `region` and `bucket` settings match your Tencent Cloud Console configuration.

## FAQ

### How to get Tencent Cloud COS SecretId and SecretKey?

1. Login to [Tencent Cloud Console](https://console.cloud.tencent.com/)
2. Go to Access Management -> API Key Management
3. Create or view existing API keys

### Why are temporary credentials recommended?

Temporary credentials offer several advantages:
- Short validity period, quickly expires even if leaked
- Precise permission control
- Does not expose permanent credentials
- Follows Tencent Cloud security best practices

### How to implement server-side temporary credential API?

Please refer to the official Tencent Cloud documentation: [Temporary Credential Generation Guide](https://cloud.tencent.com/document/product/436/14048)

## Contributing

Issues and Pull Requests are welcome!

## License

MIT License - See [LICENSE](LICENSE) file for details

## Related Links

- [Tencent Cloud COS Documentation](https://cloud.tencent.com/document/product/436)
- [Temporary Credential Generation Guide](https://cloud.tencent.com/document/product/436/14048)
- [API Signature Documentation](https://cloud.tencent.com/document/product/436/7778)
