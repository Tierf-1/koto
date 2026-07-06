# 黄金岛防线 / Gold Island 工程文档目录

本目录用于存放项目相关的工程文档、开发规范、AI 提示词等，供新窗口/新会话快速获取项目上下文。

## 文档管理规范

> **删除旧有文档，只保留最新的。**
> 
> 旧版文档通过 GitHub 历史版本管理。当技术栈、框架版本、项目结构或核心约定发生变化时，应直接更新或替换本文档，而不是保留多份历史文档。

## 文档清单

| 文件 | 说明 |
|---|---|
| [project_overview.md](./project_overview.md) | 项目概览：技术栈、目录结构、运行方式、当前功能 |
| [ai_coding_spec.md](./ai_coding_spec.md) | 本项目 AI 辅助开发综合规范（QFramework + Godot MCP） |
| [qframework_guide.md](./qframework_guide.md) | QFramework（Godot 版）使用指南、架构说明、AI 提示词 |
| [godot_mcp_guide.md](./godot_mcp_guide.md) | Godot MCP Server 工具清单、调用规范、AI 提示词 |

## 工程目录说明

- **Godot 工程根目录**：`koto-client/`
- **设计文档目录**：`design/`
- **工程技术文档目录**：`doc/`（本目录）

## 使用建议

- 新窗口启动时，优先阅读 `project_overview.md` 了解当前项目状态。
- 在让 AI 生成代码前，将 `ai_coding_spec.md` 中的提示词片段加入系统提示（System Prompt）。
- 当项目需求、框架版本或插件版本发生变化时，同步更新本文档；旧版本仅通过 Git 历史追溯。
