import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter_cos_client/flutter_cos_client.dart';

Future<void> main(List<String> args) async {
  // 创建 COS 客户端
  final cosClient = CosClient(
    secretId: 'YOUR_SECRET_ID',
    secretKey: 'YOUR_SECRET_KEY',
    region: 'ap-guangzhou',
    bucket: 'your-bucket-1250000000',
  );

  // 示例1: 上传字节数据
  print('示例1: 上传字节数据');
  final textBytes = utf8.encode('Hello, COS!');
  final result1 = await cosClient.putObject(
    objectKey: 'test/hello.txt',
    fileBytes: textBytes,
    fileName: 'hello.txt', // 用于自动推断 Content-Type
    onProgress: (count, total) {
      print('上传进度: ${(count / total * 100).toStringAsFixed(2)}%');
    },
  );
  print('上传结果: $result1\n');

  // 示例2: 上传 Base64 数据
  print('示例2: 上传 Base64 数据');
  final base64String =
      'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNk+M9QDwADhgGAWjR9awAAAABJRU5ErkJggg=='; // 1x1 像素的透明 PNG
  final base64Bytes = base64.decode(base64String);
  final result2 = await cosClient.putObject(
    objectKey: 'test/pixel.png',
    fileBytes: base64Bytes,
    contentType: 'image/png', // 直接指定 Content-Type
  );
  print('上传结果: $result2\n');

  // 示例3: 上传 Uint8List 数据
  print('示例3: 上传 Uint8List 数据');
  final uint8List =
      Uint8List.fromList([0x48, 0x65, 0x6C, 0x6C, 0x6F]); // "Hello"
  final result3 = await cosClient.putObject(
    objectKey: 'test/bytes.bin',
    fileBytes: uint8List,
    // 不指定 fileName 和 contentType，将使用默认的 application/octet-stream
  );
  print('上传结果: $result3\n');

  // 示例4: 使用 JSON 数据上传
  print('示例4: 上传 JSON 数据');
  final jsonData = {
    'name': 'Flutter COS Client',
    'version': '1.0.0',
    'description': 'A Flutter package for Tencent Cloud COS',
  };
  final jsonBytes = utf8.encode(jsonEncode(jsonData));
  final result4 = await cosClient.putObject(
    objectKey: 'test/data.json',
    fileBytes: jsonBytes,
    contentType: 'application/json',
  );
  print('上传结果: $result4');

  if (result4.success) {
    print('JSON 文件 URL: ${result4.url}');
  }
}
