import 'dart:convert';
import 'dart:io';
import 'package:crypto/crypto.dart';
import 'package:dio/dio.dart';
import 'package:mime/mime.dart';

/// 临时云 API 凭据
class CosCredential {
  /// 临时密钥 Id
  final String tmpSecretId;

  /// 临时密钥 Key
  final String tmpSecretKey;

  /// 请求时需要用的 token 字符串
  final String sessionToken;

  CosCredential({
    required this.tmpSecretId,
    required this.tmpSecretKey,
    required this.sessionToken,
  });

  factory CosCredential.fromJson(Map<String, dynamic> json) {
    return CosCredential(
      tmpSecretId: json['tmpSecretId'] as String,
      tmpSecretKey: json['tmpSecretKey'] as String,
      sessionToken: json['sessionToken'] as String,
    );
  }
}

/// COS 临时凭据数据
class CosCredentialData {
  /// 密钥的起始时间，是 UNIX 时间戳
  final int startTime;

  /// 密钥的失效时间，是 UNIX 时间戳
  final int expiredTime;

  /// 临时云 API 凭据
  final CosCredential credentials;

  /// 请求 ID
  final String requestId;

  CosCredentialData({
    required this.startTime,
    required this.expiredTime,
    required this.credentials,
    required this.requestId,
  });

  factory CosCredentialData.fromJson(Map<String, dynamic> json) {
    return CosCredentialData(
      startTime: json['startTime'] as int,
      expiredTime: json['expiredTime'] as int,
      credentials:
          CosCredential.fromJson(json['credentials'] as Map<String, dynamic>),
      requestId: json['requestId'] as String,
    );
  }

  /// 检查凭据是否已过期（提前5分钟判断为过期）
  bool get isExpired {
    final now = DateTime.now().millisecondsSinceEpoch ~/ 1000;
    return now >= (expiredTime - 300); // 提前5分钟过期
  }
}

/// 临时秘钥提供者
class TemporaryCredentialProvider {
  /// 获取临时凭据的异步函数
  final Future<CosCredentialData> Function() fetchCredentials;

  /// 缓存的临时凭据
  CosCredentialData? _cachedCredentials;

  TemporaryCredentialProvider({
    required this.fetchCredentials,
  });

  /// 获取有效的临时凭据（如果缓存的凭据已过期，则重新获取）
  Future<CosCredentialData> getCredentials() async {
    if (_cachedCredentials == null || _cachedCredentials!.isExpired) {
      _cachedCredentials = await fetchCredentials();
    }
    return _cachedCredentials!;
  }

  /// 清除缓存的凭据
  void clearCache() {
    _cachedCredentials = null;
  }
}

/// 腾讯云COS客户端
class CosClient {
  /// Secret ID（永久密钥）
  final String? secretId;

  /// Secret Key（永久密钥）
  final String? secretKey;

  /// 临时秘钥提供者
  final TemporaryCredentialProvider? temporaryCredentialProvider;

  /// 地域，例如：ap-beijing
  final String region;

  /// 存储桶名称，格式：bucketname-appid
  final String bucket;

  /// Dio实例
  late final Dio _dio;

  /// 构造函数（使用永久密钥）
  CosClient({
    required this.secretId,
    required this.secretKey,
    required this.region,
    required this.bucket,
    BaseOptions? dioOptions,
  })  : temporaryCredentialProvider = null,
        assert(secretId != null && secretKey != null,
            'secretId and secretKey cannot be null when using permanent credentials') {
    _dio = Dio(dioOptions ?? BaseOptions());
  }

  /// 构造函数（使用临时密钥提供者）
  CosClient.withTemporaryCredential({
    required this.temporaryCredentialProvider,
    required this.region,
    required this.bucket,
    BaseOptions? dioOptions,
  })  : secretId = null,
        secretKey = null {
    _dio = Dio(dioOptions ?? BaseOptions());
  }

  /// 获取存储桶的Host
  String get _host => '$bucket.cos.$region.myqcloud.com';

  /// 上传对象（字节数据）
  ///
  /// [objectKey] 对象键（Key）是对象在存储桶中的唯一标识，例如：folder/file.txt
  /// [fileBytes] 要上传的文件字节数据
  /// [fileName] 文件名，用于自动推断Content-Type（可选）
  /// [contentType] 文件的Content-Type，如果不指定则根据fileName自动判断或使用默认值
  /// [onProgress] 上传进度回调
  Future<CosUploadResult> putObject({
    required String objectKey,
    required List<int> fileBytes,
    String? fileName,
    String? contentType,
    void Function(int count, int total)? onProgress,
  }) async {
    // 确保objectKey以/开头
    if (!objectKey.startsWith('/')) {
      objectKey = '/$objectKey';
    }

    final fileLength = fileBytes.length;

    // 计算Content-MD5
    final md5Digest = md5.convert(fileBytes);
    final contentMd5 = base64.encode(md5Digest.bytes);

    // 确定Content-Type
    if (contentType == null) {
      if (fileName != null) {
        contentType = _getContentType(fileName);
      } else {
        contentType = 'application/octet-stream';
      }
    }

    // 获取密钥（永久或临时）
    String currentSecretId;
    String currentSecretKey;
    String? sessionToken;

    if (temporaryCredentialProvider != null) {
      // 使用临时密钥
      final credentials = await temporaryCredentialProvider!.getCredentials();
      currentSecretId = credentials.credentials.tmpSecretId;
      currentSecretKey = credentials.credentials.tmpSecretKey;
      sessionToken = credentials.credentials.sessionToken;
    } else {
      // 使用永久密钥
      currentSecretId = secretId!;
      currentSecretKey = secretKey!;
      sessionToken = null;
    }

    // 获取当前时间和过期时间
    final now = DateTime.now().millisecondsSinceEpoch ~/ 1000;
    final expires = now + 3600; // 1小时后过期

    // 构建请求头（如果使用临时密钥，需要包含 x-cos-security-token）
    final headers = {
      'content-length': fileLength.toString(),
      'content-md5': contentMd5,
      'content-type': contentType,
      'host': _host,
    };
    if (sessionToken != null) {
      headers['x-cos-security-token'] = sessionToken;
    }

    // 生成签名
    final authorization = _generateAuthorization(
      method: 'put',
      uri: objectKey,
      headers: headers,
      queryParams: {},
      now: now,
      expires: expires,
      secretId: currentSecretId,
      secretKey: currentSecretKey,
    );

    // 构建请求URL
    final url = 'https://$_host$objectKey';

    // 构建实际请求头
    final requestHeaders = {
      'Authorization': authorization,
      'Content-Type': contentType,
      'Content-Length': fileLength,
      'Content-MD5': contentMd5,
      'Host': _host,
    };
    if (sessionToken != null) {
      requestHeaders['x-cos-security-token'] = sessionToken;
    }

    try {
      // 发送PUT请求
      final response = await _dio.put(
        url,
        data: Stream.fromIterable(fileBytes.map((e) => [e])),
        options: Options(
          headers: requestHeaders,
          contentType: contentType,
          responseType: ResponseType.plain,
          validateStatus: (status) => status != null && status < 500,
        ),
        onSendProgress: onProgress,
      );

      if (response.statusCode == 200) {
        return CosUploadResult(
          success: true,
          statusCode: response.statusCode!,
          etag: response.headers.value('etag'),
          message: 'Upload successful',
          url: url,
        );
      } else {
        return CosUploadResult(
          success: false,
          statusCode: response.statusCode!,
          message: 'Upload failed: ${response.statusMessage}, ${response.data}',
        );
      }
    } catch (e) {
      return CosUploadResult(
        success: false,
        statusCode: -1,
        message: 'Upload error: $e',
      );
    }
  }

  /// 从文件上传对象（便捷方法）
  ///
  /// [objectKey] 对象键（Key）是对象在存储桶中的唯一标识，例如：folder/file.txt
  /// [file] 要上传的文件
  /// [contentType] 文件的Content-Type，如果不指定则根据文件扩展名自动判断
  /// [onProgress] 上传进度回调
  Future<CosUploadResult> putObjectFromFile({
    required String objectKey,
    required File file,
    String? contentType,
    void Function(int count, int total)? onProgress,
  }) async {
    final fileBytes = await file.readAsBytes();
    return putObject(
      objectKey: objectKey,
      fileBytes: fileBytes,
      fileName: file.path,
      contentType: contentType,
      onProgress: onProgress,
    );
  }

  /// 生成Authorization签名
  String _generateAuthorization({
    required String method,
    required String uri,
    required Map<String, String> headers,
    required Map<String, String> queryParams,
    required int now,
    required int expires,
    required String secretId,
    required String secretKey,
  }) {
    // 1. 生成 KeyTime
    final keyTime = '$now;$expires';

    // 2. 生成 SignKey
    final signKey = _hmacSha1(secretKey, keyTime);

    // 3. 生成 UrlParamList 和 HttpParameters
    final urlParamList = _generateParamList(queryParams);
    final httpParameters = _generateHttpParameters(queryParams);

    // 4. 生成 HeaderList 和 HttpHeaders
    final headerList = _generateParamList(headers);
    final httpHeaders = _generateHttpParameters(headers);

    // 5. 生成 HttpString
    final httpString =
        '${method.toLowerCase()}\n$uri\n$httpParameters\n$httpHeaders\n';

    // 6. 生成 StringToSign
    final httpStringSha1 = sha1.convert(utf8.encode(httpString)).toString();
    final stringToSign = 'sha1\n$keyTime\n$httpStringSha1\n';

    // 7. 生成 Signature
    final signature = _hmacSha1(signKey, stringToSign);

    // 8. 生成 Authorization
    return 'q-sign-algorithm=sha1'
        '&q-ak=$secretId'
        '&q-sign-time=$keyTime'
        '&q-key-time=$keyTime'
        '&q-header-list=$headerList'
        '&q-url-param-list=$urlParamList'
        '&q-signature=$signature';
  }

  /// HMAC-SHA1加密
  String _hmacSha1(String key, String data) {
    final hmac = Hmac(sha1, utf8.encode(key));
    final digest = hmac.convert(utf8.encode(data));
    return digest.toString();
  }

  /// 生成参数列表（key排序后用;分隔）
  String _generateParamList(Map<String, String> params) {
    if (params.isEmpty) return '';
    final keys = params.keys.toList()..sort();
    return keys.map((k) => k.toLowerCase()).join(';');
  }

  /// 生成HTTP参数字符串（key=value格式，用&分隔，需要URL编码）
  String _generateHttpParameters(Map<String, String> params) {
    if (params.isEmpty) return '';
    final keys = params.keys.toList()..sort();
    return keys
        .map((k) =>
            '${Uri.encodeComponent(k.toLowerCase())}=${Uri.encodeComponent(params[k]!)}')
        .join('&');
  }

  /// 根据文件路径获取Content-Type
  String _getContentType(String filePath) {
    return lookupMimeType(filePath) ?? 'application/octet-stream';
  }
}

/// COS上传结果
class CosUploadResult {
  /// 是否成功
  final bool success;

  /// HTTP状态码
  final int statusCode;

  /// ETag（文件的唯一标识）
  final String? etag;

  /// 消息
  final String? message;

  /// 对象的COS访问地址
  final String? url;

  CosUploadResult({
    required this.success,
    required this.statusCode,
    this.etag,
    this.message,
    this.url,
  });

  @override
  String toString() {
    return 'CosUploadResult{success: $success, statusCode: $statusCode, etag: $etag, message: $message, url: $url}';
  }
}
