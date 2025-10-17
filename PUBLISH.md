# 发布到 pub.dev 指南

## 发布前检查清单

在发布包到 pub.dev 之前，请确保以下项目都已完成：

### 1. 文件完整性检查

- ✅ `README.md` - 中文文档完整
- ✅ `README_EN.md` - 英文文档完整
- ✅ `LICENSE` - MIT 许可证
- ✅ `CHANGELOG.md` - 更新日志完整
- ✅ `pubspec.yaml` - 包信息完整
- ✅ `lib/flutter_cos_client.dart` - 主库文件
- ✅ `test/flutter_cos_client_test.dart` - 单元测试
- ✅ `.pubignore` - 排除不需要发布的文件

### 2. pubspec.yaml 检查

确保 `pubspec.yaml` 包含以下信息：

```yaml
name: flutter_cos_client
description: 一个用于上传文件到腾讯云 COS（对象存储）的 Flutter 插件，支持永久密钥和临时密钥两种方式，支持字节数据和文件上传。
version: 0.0.1
homepage: https://github.com/yourusername/flutter_cos_client
repository: https://github.com/yourusername/flutter_cos_client
issue_tracker: https://github.com/yourusername/flutter_cos_client/issues
```

⚠️ **重要**：请将 `yourusername` 替换为你的实际 GitHub 用户名。

### 3. 代码质量检查

运行以下命令检查代码质量：

```bash
# 分析代码
dart analyze

# 运行测试
dart test

# 格式化代码
dart format .

# 检查发布准备情况
dart pub publish --dry-run
```

### 4. 版本号规范

遵循语义化版本控制（Semantic Versioning）：

- **0.0.1** - 初始版本
- **0.1.0** - 新增功能
- **0.1.1** - Bug 修复
- **1.0.0** - 稳定版本

### 5. 示例代码检查

- ✅ 示例代码中不包含真实的密钥信息
- ✅ 示例代码中不包含个人路径信息
- ✅ 所有示例都可以正常运行（替换占位符后）

## 发布步骤

### 步骤 1: 登录 pub.dev

```bash
dart pub login
```

这将打开浏览器，让你使用 Google 账号登录。

### 步骤 2: 干运行（测试发布）

```bash
dart pub publish --dry-run
```

这会检查包是否符合 pub.dev 的要求，但不会真正发布。

检查输出信息，确保：
- 没有错误
- 没有警告（或警告是可以接受的）
- 包大小合理（通常应小于 100MB）

### 步骤 3: 正式发布

```bash
dart pub publish
```

按照提示确认发布。

### 步骤 4: 验证发布

访问 https://pub.dev/packages/flutter_cos_client 确认包已成功发布。

检查以下内容：
- 包信息显示正确
- README 显示正确
- 版本号正确
- 依赖项正确

## 发布后维护

### 更新版本

1. 修改代码
2. 更新 `CHANGELOG.md`，记录变更
3. 更新 `pubspec.yaml` 中的版本号
4. 运行 `dart pub publish --dry-run` 检查
5. 运行 `dart pub publish` 发布新版本

### 处理 Issue

- 及时回复 GitHub Issues
- 修复 bug 并发布新版本
- 采纳有价值的功能建议

### 文档维护

- 保持 README 更新
- 添加更多示例
- 更新 API 文档

## 注意事项

1. **不可撤回**：发布到 pub.dev 的版本无法删除或撤回
2. **版本号唯一**：每个版本号只能使用一次
3. **包名唯一**：包名在 pub.dev 上必须是唯一的
4. **许可证清晰**：确保许可证信息清晰明确
5. **安全性**：不要在代码中包含任何敏感信息

## 常见问题

### Q: 发布时提示包名已被占用怎么办？

A: 需要更改包名。在 `pubspec.yaml` 中修改 `name` 字段，同时更新所有相关引用。

### Q: 如何撤回已发布的版本？

A: 无法撤回。但可以发布新版本来修复问题，或者标记版本为 discontinued。

### Q: 发布后发现 bug 怎么办？

A: 尽快修复并发布新版本（增加修订号，如 0.0.1 -> 0.0.2）。

### Q: 如何获得更多的下载量？

A: 
- 提供清晰的文档和示例
- 积极维护和更新
- 在社区中分享
- 解决用户的 Issues
- 保持高质量的代码

## 相关链接

- [pub.dev 发布指南](https://dart.dev/tools/pub/publishing)
- [语义化版本控制](https://semver.org/lang/zh-CN/)
- [Flutter 包开发指南](https://flutter.dev/docs/development/packages-and-plugins/developing-packages)
