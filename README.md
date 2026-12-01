# agent-skills

个人维护的跨 Agent 通用 Skills 合集，遵循开放 [Agent Skills](https://agentskills.io/) 规范，兼容 **Antigravity、Claude Code、Codex、Cursor、Gemini CLI** 等主流 AI Coding Agent。

## Skill 清单

| 名称 | 适用场景 | 文档 |
| :--- | :--- | :--- |
| **`exec-report`** | 面向老板与管理层的汇报文档编写与精简：结论先行、结果导向、裁剪排查过程、显露风险与阻塞，内置故障排查、项目进展、技术方案决策与极简同步 4 类模板 | [SKILL.md](./skills/exec-report/SKILL.md) / [模板库](./skills/exec-report/references/templates.md) |

## 快速安装

### 方式一：通过 `skills` CLI 一键安装（推荐，跨机器）

```bash
npx skills add caiflower/agent-skills
```

### 方式二：克隆仓库本地软链（适合开发调试）

```bash
git clone git@github.com:caiflower/agent-skills.git ~/code/agent-skills
cd ~/code/agent-skills
./scripts/install-local.sh
```

安装脚本会将 `skills/*` 软链到 `~/.agents/skills/`，并自动同步软链到 `~/.claude/skills/` 与 `~/.codex/skills/`，本地修改仓库内容后所有 Agent 即时生效。

## 目录结构

```text
agent-skills/
├── README.md
├── scripts/
│   └── install-local.sh         # 一键软链到本机各 Agent 全局目录（幂等安全）
└── skills/
    └── exec-report/
        ├── SKILL.md             # 核心规范（跨 Agent 通用，无特定 CLI 强绑定）
        └── references/
            └── templates.md     # 4 类汇报场景模板
```

## 维护与新增 Skill

1. 在 `skills/<skill-name>/` 下新建 `SKILL.md`，头部包含标准 YAML frontmatter（`name`、`description`）。
2. 长模板、详细参考资料放在 `skills/<skill-name>/references/` 下，按需读取。
3. 运行 `./scripts/install-local.sh` 在本机各 Agent 中立即生效，提交并推送到 `main` 分支即可。
