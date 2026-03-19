# claude_code_bridge

`claude_code_bridge` 是一个面向本地终端工作流的多模型桥接工具仓库。

它的目标不是只服务单一模型，而是把 Claude、Codex、Gemini、Droid、OpenCode 等不同 CLI / Agent 入口，收敛成一套更容易复用的本地桥接层、守护进程、技能目录和工作流底座。

## 这个仓库解决什么问题

- 让不同 AI CLI 能用更一致的方式被调用
- 把“问答、守护进程、技能、会话、面板、邮件路由”等能力组织进一个本地工具集
- 给多 Agent、本地自动化和跨模型协作提供统一的执行底座

## 核心能力

- 多提供方命令与适配层
- 基于守护进程的会话与调用管理
- 面向 Claude / Codex / Droid 的技能目录
- Web 面板与邮件相关能力
- 针对稳定性与兼容性的测试集合

## 推荐阅读顺序

1. [README_zh.md](./README_zh.md)
2. [docs/memory-first-agent-architecture.md](./docs/memory-first-agent-architecture.md)
3. [docs/caskd-wezterm-daemon-plan.md](./docs/caskd-wezterm-daemon-plan.md)
4. [CHANGELOG.md](./CHANGELOG.md)

## 目录结构

```text
claude_code_bridge/
├─ bin/               # 命令入口
├─ lib/               # 核心实现与适配层
├─ config/            # 配置模板与终端配置
├─ claude_skills/     # Claude 侧技能
├─ codex_skills/      # Codex 侧技能
├─ droid_skills/      # Droid 侧技能
├─ docs/              # 架构与设计说明
├─ mcp/               # MCP / delegation 相关实现
├─ test/              # 测试与回归验证
└─ install.*          # 跨平台安装脚本
```

## 适合谁

- 想把多个 AI CLI 串成统一本地工作流的人
- 想做本地多 Agent 协作底座的人
- 想研究 CLI Agent 适配层、守护进程和技能系统设计的人

## 快速上手

- Windows: [install.ps1](./install.ps1) 或 [install.cmd](./install.cmd)
- macOS / Linux: [install.sh](./install.sh)
- 了解命令入口：`bin/`
- 了解核心实现：`lib/`

## 说明

- 仓库中保留了大量实验性与演进中的设计材料，适合学习和二次开发
- 如果你只想快速理解项目，建议先看 `README_zh.md` 和 `docs/`
