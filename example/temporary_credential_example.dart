import 'dart:io';
import 'package:dio/dio.dart';
import 'package:flutter_cos_client/flutter_cos_client.dart';

Future<void> main(List<String> args) async {
  // 创建临时秘钥提供者
  final credentialProvider = TemporaryCredentialProvider(
    fetchCredentials: () async {
      // 从服务器获取临时凭据
      // 这里需要替换为你的实际服务器API地址
      final dio = Dio();
      final response = await dio.get('http://localhost:3000/common/cos-sts');

      // 假设服务器返回的数据格式符合 CosCredentialData
      return CosCredentialData.fromJson(response.data['data']);
    },
  );

  // 使用临时密钥创建COS客户端
  final cosClient = CosClient.withTemporaryCredential(
    temporaryCredentialProvider: credentialProvider,
    region: 'ap-guangzhou',
    bucket: 'your-bucket-1250000000',
  );

  // 上传文件
  final file = File('/Users/xiaobaozi/Downloads/带中文测试.png');
  print('开始上传文件...');

  final result = await cosClient.putObjectFromFile(
    objectKey: '带中文测试.png',
    file: file,
    onProgress: (count, total) {
      final progress = (count / total * 100).toStringAsFixed(2);
      print('上传进度: $progress%');
    },
  );

  print(result);

  if (result.success) {
    print('文件上传成功！');
    print('文件URL: ${result.url}');
  } else {
    print('文件上传失败: ${result.message}');
  }
}
