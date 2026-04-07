# 青账 QingZhang

> 一款中文、轻量、本地优先的个人记账 App。  
> 目标是用更少的操作，完成更清晰的收支记录。

青账是一个基于 Flutter 开发的移动端记账应用，首发面向 Android。  
它提供完整的个人记账核心流程，支持 `支出`、`收入`、`转账` 三类流水，支持账户管理、分类管理、流水筛选和统计分析，适合日常个人财务记录场景。

## 项目亮点

- 中文界面：默认中文文案，面向中文用户直接可用
- 本地优先：数据存储在本地 SQLite，无需登录即可使用
- 记账高频流程完整：支持支出、收入、转账三种常见记账场景
- 账户视角清晰：支持现金、银行卡、支付宝、微信等账户管理
- 统计直观：支持月度收支、分类占比、趋势查看
- Android 可交付：已可成功构建 Debug / Release APK

## 功能概览

### 首页

- 查看本月收入、支出、结余摘要
- 快速进入记一笔
- 查看账户总览和最近流水

### 流水

- 按月份查看流水记录
- 支持按类型、账户、分类筛选
- 支持中文关键词搜索备注和分类

### 记一笔

- 支持 `支出 / 收入 / 转账`
- 默认中文分类
- 底部弹层快速录入，适合手机单手操作

### 统计

- 月度收支趋势
- 分类占比
- 收支对比

### 我的

- 管理账户
- 管理分类
- 查看应用基础配置

## 技术栈

- Flutter
- flutter_riverpod
- go_router
- drift
- SQLite
- fl_chart
- intl
- flutter_localizations

## 项目结构

```text
lib/
├─ app/                # 应用入口、路由、全局配置
├─ application/        # Riverpod providers / 业务状态组织
├─ core/               # 主题、工具方法、格式化等
├─ data/               # Drift 数据库、仓储实现、初始化数据
├─ domain/             # 领域模型、仓储接口、统计服务
└─ presentation/       # 页面与组件
```

## 快速开始

### 环境要求

- Flutter Stable
- Java 17
- Android SDK

### 运行项目

```bash
flutter pub get
flutter run
```

## 构建 APK

```bash
flutter build apk --debug
flutter build apk --release
```

默认输出路径：

- `build/app/outputs/flutter-apk/app-debug.apk`
- `build/app/outputs/flutter-apk/app-release.apk`

## 测试与校验

当前仓库状态下，以下命令已可通过：

```bash
flutter analyze
flutter test
flutter build apk --debug
flutter build apk --release
```

## 本地化 SQLite 说明

为了避免 `sqlite3` 在构建过程中从外部网络下载 Android 预编译动态库超时，项目已经将相关依赖本地化处理：

- 本地 SQLite 二进制位于 `third_party/sqlite`
- 本地覆写的 `sqlite3` 包位于 `third_party/sqlite3_local`
- 主项目通过 `dependency_overrides` 使用这份本地包

这意味着当前仓库在现有环境下可以更稳定地完成测试和 APK 构建。

## 当前版本范围

首版暂不包含以下能力：

- 登录 / 账号体系
- 云同步
- 家庭共享
- 预算管理
- 提醒
- 数据导出
- 应用锁
- 深色模式

## 适用场景

- 个人日常消费记录
- 多账户资金流转记录
- 中文用户的轻量级本地记账需求
- 作为 Flutter + Riverpod + Drift 的完整项目示例

## License

当前仓库暂未添加开源许可证。  
如果你准备公开发布到 GitHub，建议补充 `LICENSE` 文件后再开放源码。
