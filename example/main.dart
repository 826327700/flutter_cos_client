import 'dart:io';

import 'package:flutter_cos_client/flutter_cos_client.dart';

Future<void> main(List<String> args) async {
  CosClient cosClient = CosClient(
    secretId: 'xxx',
    secretKey: 'xxx',
    region: 'xxx-xxx',
    bucket: 'xxx-xxx',
  );

  CosUploadResult result = await cosClient.putObjectFromFile(
    objectKey: 'xxxx.png',
    file: File('/Users/xxx/Downloads/xxxx.png'),
    onProgress: (count, total) {
      print('progress: ${count / total}');
    },
  );

  print(result);
}
