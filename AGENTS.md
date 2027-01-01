# 项目约定

## 版本号

- 应用版本号统一维护在根目录 `pubspec.yaml` 的 `version` 字段中。
- 版本号格式固定为 `MAJOR.MINOR.YYYYMMDD`，例如 `1.0.20270101`。
- 版本号后不得添加 `+N`、`-N` 等构建号或迭代后缀。
- 同一天需要再次迭代发布时，将末尾日期向后顺延一天，例如 `1.0.20270101` 改为 `1.0.20270102`。
- 不要单独修改 Android 或 iOS 的平台构建号：Android 的 `versionCode` 和 iOS 的 `CFBundleVersion` 会自动从 `pubspec.yaml` 的日期版本号推导；iOS 的测试 target 使用 `FLUTTER_BUILD_NAME`。
- 应用内展示的版本必须从系统安装包信息读取（`package_info_plus`），不要在页面或本地化文案中硬编码版本号。
- iOS 原生 DSP 的 `MusicHelperDSP.podspec` 版本也从 `pubspec.yaml` 读取；第三方依赖和构建工具链版本不属于应用版本，不要与它混同。
- 发布前运行 `git diff --check`，并确认 `pubspec.yaml` 中的版本号符合上述格式。
