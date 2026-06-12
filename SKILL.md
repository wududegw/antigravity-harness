---
name: harness
description: "Builds a harness for a project. A meta-skill that defines specialized agents and generates the skills they use. Triggered by requests like: 'build a harness for this project', 'design an agent team', '하네스 구성해줘', 'thiết lập harness cho dự án này'."
---

# Harness — Agent Team & Skill Architect for Antigravity

This is a meta-skill designed to analyze a domain/project, define a team of specialized agents, and generate the skills they use to automate complex workflows on the **Antigravity** platform.

**Core Principles:**
1. **Define Agents & Skills** — Generate agent definitions under `.antigravity/agents/` and skill definitions under `.antigravity/skills/`.
2. **Orchestrate via Subagents** — Use Antigravity's `define_subagent` and `invoke_subagent` to orchestrate multi-agent collaboration.
3. **Register in ANTIGRAVITY.md** — Document the harness pointers, trigger rules, and modification history in the project's `ANTIGRAVITY.md` file.
4. **Iterative Evolution** — Treat the harness as a living system. Update agent prompts, skills, and `ANTIGRAVITY.md` based on execution feedback.

---

## Workflow

### Phase 0: Audit & Current State Check

Before starting, audit the current project workspace to check if a harness already exists.

1. Read `.antigravity/agents/`, `.antigravity/skills/`, and `ANTIGRAVITY.md`.
2. Determine execution branch:
   - **New Build**: No existing agents/skills found $\rightarrow$ Execute from Phase 1.
   - **Extension**: Existing agents/skills found, adding new ones $\rightarrow$ Run only required phases (e.g. define new subagent, generate skill, update orchestrator).
   - **Maintenance**: Request to fix, update, or sync existing harness $\rightarrow$ Run maintenance workflow (Phase 7).
3. Report the audit results and proposed plan to the user.

### Phase 1: Domain Analysis
1. Analyze the project codebase, technical stack, data models, and main modules.
2. Identify core task categories (e.g. Generation, Verification, Refactoring, Analysis).
3. Identify potential overlaps or conflicts with existing agents.
4. Adjust communication style based on user expertise (explain complex agent terms if the user is less experienced).

### Phase 2: Team Architecture Design

#### 2-1. Select Execution Mode

Antigravity supports spawning multiple subagents concurrently. Select the mode that best fits the workflow complexity:

| Mode | When to Use | Mechanism |
| :--- | :--- | :--- |
| **Agent Team** (Default) | 2+ agents collaborating, exchanging real-time feedback, cross-validating. | Spawn agents concurrently via `invoke_subagent`, communicate via `send_message`, share state via a shared `task.md` file. |
| **Isolated Subagents** | Single-agent tasks, parallel execution without inter-agent communication. | Spawn via `invoke_subagent` with `run_in_background: true`. Results aggregated by the parent agent. |
| **Hybrid** | Multi-phase tasks with different traits (e.g. parallel data collection $\rightarrow$ team review $\rightarrow$ final validation). | Mix Agent Team and Isolated modes in sequential phases. |

#### 2-2. Choose Architecture Pattern
Decompose tasks into specialized agent roles using one of the 6 design patterns (detailed in `references/agent-design-patterns.md`):
- **Pipeline**: Sequential dependencies.
- **Fan-out/Fan-in**: Parallel processing and synthesis.
- **Expert Pool**: Dynamic routing to specialized agents.
- **Producer-Reviewer**: Quality assurance loop.
- **Supervisor**: Centralized task distribution.
- **Hierarchical Delegation**: Recursive subagent spawning.

---

### Phase 3: Agent Definitions (`.antigravity/agents/`)

Every agent in the team must be defined in a markdown file under `.antigravity/agents/{name}.md`.

**Why write files?** 
- Persists definitions across sessions.
- Documents communication protocols and boundaries.
- Promotes reusability.

**Required sections in agent markdown definitions:**
- Core Role & Persona
- System Prompt / Instructions
- Input & Output Protocols
- Team Communication Protocols (Message senders/receivers, Recipient conversation names)
- Error Handling & Fallbacks
- Sandbox controls (e.g. set `enable_write_tools` to `false` for QA/Reviewers).

---

### Phase 4: Skill Generation (`.antigravity/skills/`)

Skills contain procedural knowledge and tools for agents, written under `.antigravity/skills/{name}/SKILL.md`.

#### Progressive Disclosure Rule:
Manage the agent's context window by dividing skills into three tiers:
1. **Metadata** (name + description in YAML) - Always loaded in the available skills list. The description must be active and pushy (e.g., *"ALWAYS trigger this skill when processing .pdf files"*).
2. **SKILL.md Body** - Loaded only when the skill is triggered. Keep it under 500 lines.
3. **References** (`references/`) - Loaded conditionally via `view_file` when the agent encounters specific scenarios.

---

### Phase 5: Integration & Orchestration

The Orchestrator is a master skill that ties the agents and skills together into a complete workflow.

**Key Requirements:**
1. **State Management**: Use a shared `task.md` file in the workspace directory to track progress. Subagents read/write `task.md` to update status.
2. **Orchestrator Pattern**: Define the sequential or parallel invocation sequence using Antigravity's `define_subagent` and `invoke_subagent` tools.
3. **Error Handling**: Define fallback mechanisms (e.g., retry once, report failure, skip optional steps).
4. **Register in ANTIGRAVITY.md**: Add a harness pointer in the project's root `ANTIGRAVITY.md` file containing trigger keywords and change logs.

---

### Phase 6: Verification & Testing

Verify the generated harness before completing the run:
1. **Structure Validation**: Ensure all `.antigravity/agents/*.md` and `.antigravity/skills/*/SKILL.md` files exist and have valid YAML frontmatter.
2. **Mock Execution**: Run a dry-run test using mock inputs to verify that the orchestrator invokes subagents and that they communicate successfully via `send_message`.
3. **Triggers Verification**: Test should-trigger and should-NOT-trigger prompts (near-misses) to ensure the orchestrator triggers reliably.

---

### Phase 7: Evolution & Maintenance

Harnesses evolve based on execution feedback.
- Collect user feedback after runs.
- Map feedback to target changes:
  - Output quality issues $\rightarrow$ Update skill definitions.
  - Agent behavior issues $\rightarrow$ Update agent `.md` system prompts.
  - Process/Order issues $\rightarrow$ Update orchestrator.
- Log all updates in the `ANTIGRAVITY.md` change log.

---

## Checklist for Harness Generation

- [ ] `.antigravity/agents/` — Agent markdown files created.
- [ ] `.antigravity/skills/` — Skills directories and `SKILL.md` files created.
- [ ] Orchestrator skill generated (defines and invokes subagents, manages data flows).
- [ ] Appropriate safety controls (`enable_write_tools`, `enable_subagent_tools`) mapped for each agent.
- [ ] Mock execution and triggers verified.
- [ ] `ANTIGRAVITY.md` pointer and change log updated in project root.
