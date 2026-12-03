# agent-skills

个人维护的跨 Agent 通用 Skills 与全局规则合集，遵循开放 [Agent Skills](https://agentskills.io/) 与 `AGENTS.md` 规范，兼容 **Antigravity、Claude Code、Codex、Cursor、Gemini CLI** 等主流 AI Coding Agent。

## 内容清单

### Skills

| 名称 | 适用场景 | 文档 |
| :--- | :--- | :--- |
| **`exec-report`** | 面向老板与管理层的汇报文档编写与精简：结论先行、结果导向、裁剪排查过程、显露风险与阻塞，内置故障排查、项目进展、技术方案决策与极简同步 4 类模板 | [SKILL.md](./skills/exec-report/SKILL.md) / [模板库](./skills/exec-report/references/templates.md) |
| **`memory`** | 跨 Agent 共享本地与项目记忆维护规范：统一读写 `~/.agents/memory/`，明确公开规则与私有记忆边界 | [SKILL.md](./skills/memory/SKILL.md) |

### 全局规则与共享记忆

- **[rules/AGENTS.md](./rules/AGENTS.md)**：跨 Agent 通用全局规则（沟通与标点规范、代码注释规范、Go struct tag 检查、CodeGraph 约定、共享记忆协议），通过软链同时生效于：
  - Claude Code：`~/.claude/CLAUDE.md`
  - Codex：`~/.codex/AGENTS.md`
  - Antigravity：`~/.gemini/config/GEMINI.md`
- **本机共享记忆（不入库）**：`~/.agents/memory/`
  - `~/.agents/memory/global/`：本机环境、MCP 配置等私有全局记忆
  - `~/.agents/memory/projects/<project>/`：项目级记忆；通过 `scripts/link-project-memory.sh` 将 Claude Code 的 `~/.claude/projects/<encoded>/memory` 软链到此目录，实现 Claude Code、Codex、Antigravity 三端共同读写同一份项目记忆

## 快速安装

### 方式一：通过 `skills` CLI 一键安装 Skills（适合跨机器）

```bash
npx skills add caiflower/agent-skills
```

### 方式二：克隆仓库本地软链（推荐，同时统一 Skills + 全局规则 + 本地记忆）

```bash
git clone git@github.com:caiflower/agent-skills.git ~/code/agent-skills
cd ~/code/agent-skills

# 软链 Skills、全局规则（已有非软链规则文件时加 --backup 自动备份）并初始化 ~/.agents/memory/
./scripts/install-local.sh --backup

# 扫描 ~/code 下已有 Claude Code 记录的仓库，将其项目 memory 软链到 ~/.agents/memory/projects/
./scripts/link-project-memory.sh

# 也可以手动关联单个新仓库
./scripts/link-project-memory.sh /path/to/repo [project-key]
```

本地修改 `rules/AGENTS.md` 或 `skills/*` 后所有 Agent 即时生效。

## 目录结构

```text
agent-skills/
├── README.md
├── rules/
│   └── AGENTS.md                    # 跨 Agent 通用全局规则（软链到三端全局入口）
├── scripts/
│   ├── install-local.sh             # 一键软链 Skills 与全局规则，初始化 ~/.agents/memory/
│   └── link-project-memory.sh       # 将 Claude Code 项目 memory 软链到 ~/.agents/memory/projects/
└── skills/
    ├── exec-report/
    │   ├── SKILL.md
    │   └── references/
    │       └── templates.md
    └── memory/
        └── SKILL.md                 # 跨 Agent 共享记忆读写与维护规范
```

## 维护约定

1. **新增 Skill**：在 `skills/<skill-name>/` 下新建 `SKILL.md`（包含标准 YAML frontmatter），运行 `./scripts/install-local.sh` 立即生效。
2. **新增通用规则**：编辑 `rules/AGENTS.md`（仅放不含敏感信息的通用规则）。
3. **本机/项目私有记忆**：只写入 `~/.agents/memory/`，不要提交到本仓库。
