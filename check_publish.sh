#!/bin/bash

# 发布前检查脚本
# 运行方式: chmod +x check_publish.sh && ./check_publish.sh

echo "======================================"
echo "开始发布前检查..."
echo "======================================"
echo ""

# 颜色定义
GREEN='\033[0;32m'
RED='\033[0;31m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# 检查函数
check_step() {
    if [ $? -eq 0 ]; then
        echo -e "${GREEN}✓ $1 通过${NC}"
        return 0
    else
        echo -e "${RED}✗ $1 失败${NC}"
        return 1
    fi
}

# 1. 检查 Git 状态
echo "1. 检查 Git 状态..."
if git diff-index --quiet HEAD --; then
    check_step "Git 工作区干净"
else
    echo -e "${YELLOW}⚠ 工作区有未提交的更改${NC}"
fi
echo ""

# 2. 格式化代码
echo "2. 格式化代码..."
dart format .
check_step "代码格式化"
echo ""

# 3. 分析代码
echo "3. 分析代码..."
dart analyze
check_step "代码分析"
echo ""

# 4. 运行测试
echo "4. 运行测试..."
dart test
check_step "单元测试"
echo ""

# 5. 检查必需文件
echo "5. 检查必需文件..."
files=("README.md" "README_EN.md" "LICENSE" "CHANGELOG.md" "pubspec.yaml" "lib/flutter_cos_client.dart")
all_files_exist=true

for file in "${files[@]}"; do
    if [ -f "$file" ]; then
        echo -e "${GREEN}✓ $file 存在${NC}"
    else
        echo -e "${RED}✗ $file 不存在${NC}"
        all_files_exist=false
    fi
done
echo ""

# 6. 检查敏感信息
echo "6. 检查敏感信息..."
if grep -r "AKIDk\|secretKey.*:" example/ --include="*.dart" | grep -v "YOUR_SECRET" | grep -v "xxx"; then
    echo -e "${RED}✗ 发现敏感信息泄露${NC}"
else
    echo -e "${GREEN}✓ 未发现敏感信息${NC}"
fi
echo ""

# 7. 检查 pubspec.yaml
echo "7. 检查 pubspec.yaml..."
if grep -q "yourusername" pubspec.yaml; then
    echo -e "${YELLOW}⚠ pubspec.yaml 中仍包含占位符 'yourusername'，请替换为实际的 GitHub 用户名${NC}"
else
    echo -e "${GREEN}✓ pubspec.yaml 配置完整${NC}"
fi
echo ""

# 8. 干运行发布
echo "8. 干运行发布测试..."
dart pub publish --dry-run
check_step "发布预检查"
echo ""

# 总结
echo "======================================"
echo "检查完成！"
echo "======================================"
echo ""
echo "如果所有检查都通过，你可以运行以下命令发布："
echo ""
echo -e "${GREEN}dart pub publish${NC}"
echo ""
echo "注意事项："
echo "1. 确保已将 pubspec.yaml 中的 'yourusername' 替换为实际的 GitHub 用户名"
echo "2. 确保 GitHub 仓库已创建并推送代码"
echo "3. 发布前再次检查没有敏感信息泄露"
echo ""
