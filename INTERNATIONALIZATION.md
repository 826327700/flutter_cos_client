# 国际化说明 (Internationalization)

## 代码国际化原则

为了使包符合国际化标准并方便全球开发者使用，我们遵循以下原则：

### ✅ 允许使用中文的地方

1. **代码注释** - 所有注释可以使用中文
   ```dart
   /// 临时云 API 凭据
   class CosCredential {
       /// 临时密钥 Id
       final String tmpSecretId;
   }
   ```

2. **文档文件** - README.md 等文档可以有中文版本
   - `README.md` - 中文文档
   - `README_EN.md` - 英文文档

3. **示例代码中的打印输出** - 示例中的 `print` 语句可以使用中文

### ❌ 必须使用英文的地方

1. **错误消息** - 所有 message 字段必须使用英文
   ```dart
   // ✅ 正确
   return CosUploadResult(
       success: true,
       message: 'Upload successful',
   );
   
   // ❌ 错误
   return CosUploadResult(
       success: true,
       message: '上传成功',
   );
   ```

2. **异常消息** - 所有异常提示必须使用英文
   ```dart
   // ✅ 正确
   assert(secretId != null, 'secretId cannot be null');
   
   // ❌ 错误
   assert(secretId != null, 'secretId 不能为空');
   ```

3. **类名、变量名、函数名** - 必须使用英文
   ```dart
   // ✅ 正确
   class CosUploadResult {}
   
   // ❌ 错误
   class Cos上传结果 {}
   ```

4. **常量字符串** - 代码中的常量字符串必须使用英文

## 当前实现

### 已完成的国际化改进

- ✅ `CosUploadResult` 的 `message` 字段现在使用英文
  - `'Upload successful'` - 上传成功
  - `'Upload failed: ...'` - 上传失败
  - `'Upload error: ...'` - 上传异常

- ✅ `assert` 语句使用英文
  - `'secretId and secretKey cannot be null when using permanent credentials'`

- ✅ 保留所有中文注释，便于中文开发者理解

### 消息对照表

| 中文 | 英文 | 使用场景 |
|------|------|----------|
| 上传成功 | Upload successful | 上传成功时的消息 |
| 上传失败 | Upload failed | 上传失败时的消息 |
| 上传异常 | Upload error | 上传出现异常时的消息 |
| secretId 和 secretKey 不能为空 | secretId and secretKey cannot be null | 断言消息 |

## 为什么这样做？

### 1. 便于全球开发者使用
英文是编程世界的通用语言，使用英文错误消息可以：
- 让不懂中文的开发者也能理解错误信息
- 便于在 Stack Overflow 等国际社区搜索解决方案
- 符合 pub.dev 的国际化规范

### 2. 保持代码可读性
中文注释可以：
- 帮助中文开发者快速理解代码逻辑
- 降低学习曲线
- 提高代码维护效率

### 3. 符合最佳实践
- Flutter 官方推荐使用英文作为代码中的字符串
- 大多数流行的 pub.dev 包都遵循此原则
- 便于包的长期维护和国际化

## 未来计划

如果需要更完善的国际化支持，可以考虑：

1. **使用国际化包**
   ```yaml
   dependencies:
     intl: ^0.18.0
   ```

2. **创建多语言消息文件**
   ```
   lib/
     l10n/
       messages_en.dart
       messages_zh.dart
   ```

3. **在运行时根据语言选择消息**
   ```dart
   String getMessage(String key, String locale) {
     // 根据 locale 返回对应语言的消息
   }
   ```

但对于当前版本（v0.0.1），使用英文消息已经足够满足需求。

## 检查清单

在发布新版本前，请确保：

- [ ] 所有错误消息使用英文
- [ ] 所有异常消息使用英文
- [ ] 所有 assert 消息使用英文
- [ ] 所有用户可见的字符串使用英文
- [ ] 代码注释可以使用中文（为了可读性）
- [ ] 文档同时提供中英文版本

---

遵循这些原则，可以确保包既符合国际化标准，又保持对中文开发者的友好性。
