NanOnux MindFlow

NanOnux MindFlow is a cross-platform AI orchestration platform that combines local AI models, cloud AI services, automation workflows, developer tools, and third-party integrations into a single application.

Built with Flutter and Riverpod, MindFlow runs on Android, Windows, Linux, and Web, with optional support for macOS and a lightweight iOS version.

The goal of the project is to create a personal AI operating environment where users can interact with multiple AI models, automate tasks, manage projects, and integrate external services through a unified interface.

Key Capabilities
Local AI Execution

MindFlow supports running local AI models directly on the user’s device using:

llama.cpp for GGUF models

MLC LLM for compiled mobile/desktop models

Users can download and manage models inside the application and switch between different runtimes.

Cloud AI Integration

The platform can connect to external AI providers including:

OpenAI

Google (Gemini)

Anthropic (Claude)

This allows users to combine local AI privacy with powerful cloud models when needed.

AI Agent Orchestration

MindFlow includes a multi-layer AI system capable of:

planning complex tasks

selecting tools

executing actions

learning from results

Agents can run automation workflows, manage projects, and interact with external services.

Automation and Integrations

The platform includes a workflow automation engine inspired by tools like n8n.

Users can connect services such as:

Google Calendar

Google Drive

Gmail

Slack

Discord

GitHub

Notion

Workflows can trigger AI actions, send notifications, run scripts, or deploy projects.

Developer Sandbox

MindFlow includes an isolated workspace where AI and users can:

create software projects

run scripts

manage files

execute terminal commands

This enables AI-assisted development and experimentation in a safe environment.

Extensible Plugin System

The platform supports plugins that can add:

integrations

automation nodes

developer tools

AI capabilities

A future marketplace will allow users to install community-built extensions.

Data Architecture

MindFlow uses two local databases:

SQLite for configuration, settings, integrations, and workflows

ObjectBox for chat history, embeddings, and AI memory

This design allows efficient storage of both structured data and vector search.

Target Platforms

Phase 1

Android

Windows

Linux

Web (limited)

Phase 2

macOS

Phase 3 (Lite)

iOS (chat + automation only)

Vision

NanOnux MindFlow aims to become a personal AI workspace that brings together:

AI assistants

automation systems

developer tools

integrations

local AI privacy

into one unified platform.