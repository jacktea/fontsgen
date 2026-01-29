# OnlyOffice Fonts Generator (fontsgen)

这个工具用于处理 OnlyOffice 编辑器所需的字体文件。它利用 OnlyOffice 的 `allfontsgen` 二进制工具，将原始字体文件（如 `.ttf`, `.otf`）转换为编辑器可用的资源。

## 功能特性

- **Web 字体转换**：生成适用于 Web 端加载的字体资源。
- **生成 AllFonts.js**：自动生成前端和 x2t 模块所需的字体列表索引文件。
- **字体预览生成**：为每个字体生成缩略图，用于编辑器字体下拉列表的展示。
- **二进制索引**：生成 `font_selection.bin` 用于快速字体选择。
- **容器化运行**：通过 Docker 封装，无需在本地安装复杂的依赖库。

## 目录结构

- `allfontsgen`: 核心二进制工具。
- `lib`: `allfontsgen` 运行所需的动态链接库。
- `rust-wrapper/`: 一个用 Rust 编写的轻量级包装器，负责清理输出目录和设置运行时环境。
- `Dockerfile`: 定义了工具的 Docker 镜像。
- `build.sh`: 构建 Docker 镜像的脚本。
- `run.sh`: 运行工具的入口脚本。

## 快速开始

### 1. 环境准备

确保你的系统中已安装 **Docker**。

### 2. 构建镜像

执行以下脚本构建 Docker 镜像：

```bash
./build.sh
```

这将创建一个名为 `jacktea/allfontsgen:latest` 的镜像。

### 3. 生成字体

使用 `run.sh` 脚本来处理字体。你需要提供存放原始字体的目录和输出目录：

```bash
./run.sh /path/to/your/fonts /path/to/output
```

**示例：**

```bash
./run.sh ./my-fonts ./dist
```

## 输出内容说明

成功运行后，输出目录将包含以下结构：

- `AllFonts.js`: 供 Web 端使用的字体元数据。
- `font_selection.bin`: 字体选择二进制索引。
- `fonts/`: 包含处理后的字体文件（通常是 .woff 格式）。
- `font_thumbs/`: 包含字体的预览图像（.png）。
- `x2t/AllFonts.js`: 供 OnlyOffice x2t 模块使用的内部字体元数据。

## 与 office-viewer-core 集成

生成的字体资源通常需要部署到 Web 服务器上，并配置给编辑器和 x2t 模块：

1. **部署资源**：将生成的 `fonts/`、`font_thumbs/` 以及 `AllFonts.js` 放置在 Web 服务器的静态资源目录下。
2. **x2t 配置**：在调用 `x2t.wasm` 时，确保 `params.xml` 中的 `m_sFontDir` 指向包含 `AllFonts.js` (对应 `x2t/AllFonts.js`) 和 `font_selection.bin` 的目录。
3. **编辑器加载**：编辑器前端会请求 `AllFonts.js` 来获取可用字体列表，并根据需要从 `fonts/` 目录加载具体的字体文件。

## 技术细节

- 该工具基于 OnlyOffice 的开源核心组件。
- 内部使用了一个 Rust 编写的 Entrypoint (`allfontsgen-wrapper`)，它在调用真正的 `allfontsgen` 之前会负责创建必要的子目录（`fonts`, `font_thumbs`, `x2t`）并清空旧的输出内容。
- 运行环境基于 `distroless` 镜像，保持了极小的镜像体积和较高的安全性。

## 许可证

本项目采用 [Apache License 2.0](LICENSE) 协议。
