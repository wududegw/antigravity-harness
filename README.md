# Antigravity Agent Harness

This repository contains the official **Antigravity Harness** meta-skill and guides to design, build, and orchestrate agentic workflows on the Antigravity platform.

## What is Antigravity Harness?

It is a meta-skill designed to analyze a domain or codebase, define a team of specialized agents, and generate the skills they use to automate complex workflows.

## Structure

- SKILL.md: The main meta-skill loader and instructions.
- eferences/: Detailed design guides:
  - gent-design-patterns.md: Best practices for multi-agent architecture (Pipelines, Fan-out, Producer-Reviewer, etc.).
  - orchestrator-template.md: Template for orchestrator agents to manage state and subagents.
  - qa-agent-guide.md: Designing QA/Verification agents.
  - skill-writing-guide.md & skill-testing-guide.md: How to write and verify new skills.
  - 	eam-examples.md: Reference team designs.

## Installation

To install this skill on your Antigravity agent, copy the contents of this repository to your .antigravity/skills/harness/ directory or your global agent config skills folder.
