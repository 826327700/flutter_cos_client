#!/bin/bash

# 发布到官方 pub.dev 的脚本
# 临时取消中国镜像源设置

echo "======================================"
echo "准备发布到官方 pub.dev"
echo "======================================"
echo ""

# 显示当前环境变量
echo "当前镜像源设置："
echo "PUB_HOSTED_URL: $PUB_HOSTED_URL"
echo "FLUTTER_STORAGE_BASE_URL: $FLUTTER_STORAGE_BASE_URL"
echo ""

# 保存当前的环境变量
OLD_PUB_HOSTED_URL=$PUB_HOSTED_URL
OLD_FLUTTER_STORAGE_BASE_URL=$FLUTTER_STORAGE_BASE_URL

# 取消镜像源设置
unset PUB_HOSTED_URL
unset FLUTTER_STORAGE_BASE_URL

echo "已临时取消镜像源设置，将使用官方 pub.dev"
echo ""

# 执行发布
echo "开始发布..."
dart pub publish

# 保存发布结果
PUBLISH_RESULT=$?

# 恢复环境变量
if [ ! -z "$OLD_PUB_HOSTED_URL" ]; then
    export PUB_HOSTED_URL=$OLD_PUB_HOSTED_URL
fi

if [ ! -z "$OLD_FLUTTER_STORAGE_BASE_URL" ]; then
    export FLUTTER_STORAGE_BASE_URL=$OLD_FLUTTER_STORAGE_BASE_URL
fi

echo ""
echo "======================================"
if [ $PUBLISH_RESULT -eq 0 ]; then
    echo "✅ 发布成功！"
    echo ""
    echo "访问以下地址查看包："
    echo "https://pub.dev/packages/flutter_cos_client"
else
    echo "❌ 发布失败，请检查错误信息"
fi
echo "======================================"
echo ""
echo "环境变量已恢复为："
echo "PUB_HOSTED_URL: $PUB_HOSTED_URL"
echo "FLUTTER_STORAGE_BASE_URL: $FLUTTER_STORAGE_BASE_URL"
