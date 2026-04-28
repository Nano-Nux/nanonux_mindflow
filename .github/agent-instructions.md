# 🧠 NanOnux MindFlow

**Production-ready, backend-free architecture** featuring local-first AI orchestration, cloud integration, and a secure sandbox environment.

---

## 🎯 Project Summary
NanOnux MindFlow is a high-performance ecosystem designed for:
* **AI Orchestration Mobile App:** Built with Flutter.
* **Local-first AI Platform:** Privacy-centric execution.
* **AI-Powered Automation:** Integrated development and execution environment.

### ✅ Core Highlights
* **Hybrid AI:** Local + Cloud + Remote AI (VPS like Ollama).
* **3-Layer Orchestration:** Advanced agentic reasoning.
* **Integrations:** Native support + n8n hooks.
* **Security:** Isolated sandbox system for safe code execution.

---

## 🧩 Core Capabilities

### 🤖 1. Unified AI System
| Source | Technologies / Providers |
| :--- | :--- |
| **Local AI** | GGUF (llama.cpp), MLC |
| **Cloud AI** | OpenAI, Google (Gemini), Anthropic |
| **Remote AI (VPS)** | Ollama, OpenAI-compatible APIs, Custom endpoints |

### 🧠 2. AI Orchestration (3-Layer System)
1.  **Communication Agent:** Parses and understands user intent.
2.  **Planning Agent:** Deconstructs complex tasks into logical steps.
3.  **Execution Agent:** Interfaces with tools to complete the plan.

### 🔧 3. Tool System (Safe Execution)
* **No raw shell access:** All actions are mediated.
* **Approved Tools:** Only whitelisted commands allowed.
* **Human-in-the-loop:** Optional execution approval for sensitive tasks.

### 🧠 4. Memory System (RAG)
* **Structured Data:** Handled via SQLite.
* **Vector Memory:** ObjectBox for local embeddings and similarity search.

### 🔄 5. Workflow Automation (Clawbot-style)
* **Logic:** Trigger → Condition → Action.
* **Triggers:** Supports Time, Webhooks, and AI-driven events.

### 🔌 6. Integrations & n8n
* **Native:** Google Services, Email, Discord, Telegram.
* **n8n:** Bi-directional workflow triggers and external automation.

### 🐧 7. Sandbox Execution Environment
* Local containerized execution with file system isolation and resource limits.

### 🎮 8. Future Capabilities
* App generation (Web/Mobile).
* Minecraft-style game generator.
* Roblox Studio logic systems.

---

## 🏗️ Folder Structure

lib/
├── core/                    # Config, Router, Constants
├── ui/                      # Design System & Design Tokens
├── services/                # DB (SQLite/ObjectBox), API, Auth
├── orchestrator/            # AI Logic & Memory Bridge
├── agents/                  # Comm, Planning, Execution agents
├── models/                  # Runtime (Local/Cloud/Remote)
├── tools/                   # Base tools & Whitelists
├── memory/                  # Embeddings & RAG
├── workflows/               # Engine & Trigger logic
├── integrations/            # Providers (Google, n8n, etc.)
├── sandbox/                 # Container & Resource management
├── features/                # UI Screens (Chat, Settings, etc.)
└── main.dart


core/
│
├── config/
├── constants/
├── router/
├── errors/
├── utils/
└── types/

ui/
│
├── theme/
├── responsive/
├── layout/
├── components/
├── widgets/
├── design_tokens/
└── utils/

services/
│
├── database/
│   ├── sqlite_service.dart
│   └── objectbox_service.dart
│
├── api/
│   ├── cloud_api_service.dart
│   ├── remote_model_service.dart   ← NEW
│   └── webhook_service.dart
│
├── auth/
│   └── oauth_service.dart
│
├── storage/
├── permissions/
└── logger/

orchestrator/
│
├── ai_orchestrator.dart
│
├── planner/
├── executor/
├── communication/
└── memory_bridge/

agents/
│
├── base_agent.dart
├── communication_agent.dart
├── planning_agent.dart
└── execution_agent.dart

models/
│
├── entities/
│
├── registry/
│
├── runtime/
│   ├── local/
│   │   ├── llama_cpp/
│   │   └── mlc/
│   │
│   ├── cloud/
│   │   ├── openai/
│   │   ├── gemini/
│   │   └── anthropic/
│   │
│   └── remote/
│       ├── ollama/
│       ├── openai_compatible/
│       └── custom_http/
│
└── executor/


tools/
│
├── base_tool.dart
│
├── system/
├── file/
├── network/
└── dev/

memory/
│
├── embeddings/
├── vector_store/
└── rag/

workflows/
│
├── engine/
├── triggers/
├── actions/
├── conditions/
└── models/

integrations/
│
├── base/
├── registry/
├── oauth/
│
├── providers/
│   ├── google/
│   ├── discord/
│   ├── email/
│   └── webhook/
│
└── n8n/

sandbox/
│
├── container_manager/
├── command_whitelist/
├── filesystem_guard/
├── resource_limiter/
└── execution_guard/

features/
│
├── chat/
├── models/
├── workflows/
├── integrations/
├── sandbox/
├── settings/
└── debug/

---

**Enforcement & Usage**

- **Scope:** Workspace-wide (loaded for project-scoped requests).
- **Primary focus:** Flutter/Dart files and project-level prompts/agents; useful for CI and docs edits as well.
- **Default enforcement:** Soft guidance — the instruction recommends conventions and examples but does not block tools or actions.
- **Optional enforcement:** If you want stricter rules, we can add hooks (format/lint on commit) or blocking lifecycle hooks; tell me and I will add them.

Example prompts to exercise these instructions:

- "Scaffold the Flutter app `nanonux_mindflow` for Android, Windows, Linux, Web, iOS, and macOS using `flutter_riverpod`. Provide copy-paste commands and `lib/main.dart`."
- "Refactor `lib/widgets/login.dart` to use a centralized theme and `flutter_riverpod` providers; show the updated file only."
- "Add a pre-commit hook that runs `dart format` and `dart analyze` and fail the commit if issues remain; show the hook config."

If you'd like workspace-wide enforcement or specific `applyTo` globs instead, tell me which files or folders to target and whether rules should be 'soft' or 'hard' (hooks/blocking).
