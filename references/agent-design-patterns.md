# Agent Team Design Patterns for Antigravity

## Execution Modes: Antigravity Agent Team vs. Isolated Subagents

Antigravity leverages subagents to decompose complex tasks. Understanding the execution modes is key to selecting the right team architecture.

### 1. Antigravity Agent Team (Default Mode)

In this mode, multiple subagents are spawned concurrently using a single `invoke_subagent` call. The subagents run in parallel, communicate with each other using `send_message`, and coordinate tasks via a shared file (e.g. `task.md` or `_workspace/state.json`).

```
[Parent Agent / Orchestrator]
       │
       ├──── invoke_subagent (spawns Team)
       │
 [Subagent A] <─── send_message ───> [Subagent B]
       │                                  │
       └───────── Read/Write ─────────────┘
                         │
                    [task.md]
```

**Key Tools:**
- `define_subagent`: Registers each agent role, system prompt, and security parameters.
- `invoke_subagent`: Spawns the team members.
- `send_message`: Sends text messages between subagents using their unique conversation IDs.

**Safety & Sandbox Controls:**
Antigravity allows setting granular tool permissions when defining subagents:
- `enable_write_tools`: Set to `true` for developer agents; set to `false` for reviewer, analyst, or QA agents.
- `enable_subagent_tools`: Set to `true` only if an agent needs to recursively spawn its own subagents.

---

### 2. Isolated Subagents (Parallel Execution)

The orchestrator calls `invoke_subagent` with `run_in_background: true` for multiple subagents, but the subagents do not communicate with each other. They work independently and return their final results to the orchestrator.

```
[Parent Agent / Orchestrator]
       ├──── invoke_subagent (Subagent A, run_in_background=true) ──> Returns Result
       └──── invoke_subagent (Subagent B, run_in_background=true) ──> Returns Result
```

**Key Characteristics:**
- Lightweight and fast.
- No coordination overhead between subagents.
- Excellent for independent data collection, parallel refactoring, or multi-module analysis.

---

### Mode Selection Decision Tree

```
Are there 2 or more agents needed?
├── Yes ──> Do they need to coordinate or review each other's work?
│           ├── Yes ──> Antigravity Agent Team (Default)
│           │           (Real-time feedback, peer review, collaborative logic)
│           │
│           └── No  ──> Isolated Subagents (Parallel)
│                       (Independent tasks, file processing, data scraping)
│
└── No (1 agent) ──> Single Subagent
```

---

## 6 Team Architecture Patterns on Antigravity

### 1. Pipeline
Sequential execution. Subagent B starts after Subagent A finishes and writes its output.
* **Implementation:** Orchestrator calls Subagent A $\rightarrow$ reads output $\rightarrow$ calls Subagent B with A's output.
* **Best for:** Phase-based workflows (e.g. Analysis $\rightarrow$ Code Generation $\rightarrow$ Compilation $\rightarrow$ Documentation).

### 2. Fan-out/Fan-in
Parallel execution followed by synthesis.
* **Implementation:** Orchestrator spawns Subagents A, B, and C in parallel (`run_in_background: true`), waits for all to complete, reads their outputs from `_workspace/`, and passes them to a Synthesis Subagent.
* **Best for:** Broad market research, multi-module code analysis, or parallel unit test generation.

### 3. Expert Pool
Dynamic routing.
* **Implementation:** Orchestrator analyzes input and calls `invoke_subagent` only for the matching expert agent.
* **Best for:** Code review (routes to Security Expert, Performance Expert, or API Expert depending on file type).

### 4. Producer-Reviewer
A developer and reviewer working in a loop.
* **Implementation:** 
  1. Orchestrator defines `developer_agent` (`enable_write_tools: true`) and `reviewer_agent` (`enable_write_tools: false`).
  2. Orchestrator spawns them concurrently.
  3. `developer_agent` writes code and sends a message to `reviewer_agent` via `send_message`.
  4. `reviewer_agent` reviews and replies with feedback.
  5. The loop repeats (max 2-3 times) until `reviewer_agent` approves.

### 5. Supervisor
Central coordinator with worker pool.
* **Implementation:** Orchestrator acts as Supervisor, maintaining `task.md`. Workers check `task.md`, assign themselves tasks, complete them, and update `task.md`.
* **Best for:** Large migrations, bulk file updates.

### 6. Hierarchical Delegation
Recursive spawning.
* **Implementation:** Parent agent spawns a Team Lead agent (`enable_subagent_tools: true`). The Team Lead then spawns specialized developer subagents.
* **Best for:** Deep, multi-layered codebases.

---

## Agent Definition Structure (`.antigravity/agents/{name}.md`)

```markdown
---
name: agent-name
description: "1-2 sentence description. Key trigger keywords."
---

# Agent Name — Role Summary

You are a specialized subagent for [domain].

## Core Role
1. Core duty 1
2. Core duty 2

## Working Principles
- Rule 1
- Rule 2

## Input/Output Protocol
- Input: Path/format of input files
- Output: Path/format of output files

## Team Communication Protocol (For Agent Team mode)
- Messages to send: Target agent name, payload description
- Messages to receive: Target agent name, expected inputs

## Error Handling
- Fallback strategy when tools fail
```
