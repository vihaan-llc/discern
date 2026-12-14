# Discern

**Give your AI coding agent a map of your codebase.**

Discern helps your agent find the implementation behind a feature, follow calls across languages and check what a change could affect. It works locally from your source checkout, without compiling the project or setting up a language server.

[See an example](#follow-an-android-binder-call) · [Performance](#performance-on-android) · [Quick start](#quick-start) · [Evaluation and licensing](#evaluation-and-licensing)

> **Preview** · Public downloads have not opened yet. Watch this repository for [releases](https://github.com/vihaan-llc/discern/releases).

## Follow an Android Binder call

> Where does a Java Binder transaction enter native code?

An agent using Discern can follow this path in the Android Open Source Project (AOSP). The line numbers below come from the checkout we tested.

| Step | Evidence |
|---|---|
| Java calls the native method | `BinderProxy.transact` calls `transactNative` in `BinderProxy.java:599`. |
| JNI connects the two names | The registration table at `android_util_Binder.cpp:1779` maps `transactNative` to `android_os_BinderProxy_transact`. |
| C++ forwards the transaction | The implementation starts at `android_util_Binder.cpp:1542` and calls `target->transact` at line 1569. |

The registration table tells you which C++ function Java enters. The next call depends on the runtime target. Discern labels possible dispatch paths separately so your agent can check them before drawing a conclusion.

## What your agent can do

| Ask your agent | What Discern provides |
|---|---|
| “Where do we check camera permissions?” | Natural-language search across code and documentation with source excerpts. |
| “Which overload does this service call?” | Definitions, signatures, caller chains and call-site locations. |
| “What might break if we change this interface?” | References, type relationships, possible dispatch targets and dependent files. |
| “How many manifests mention this permission?” | Matching line and file counts, with optional pages of source matches. |
| “Update this method and check its callers again.” | Symbol-aware edits and incremental index refresh. Review the diff before accepting changes. |

Graph results can be incomplete. For an audit, use full text search within the intended scope and check that the scan completed.

## Performance on Android

In an internal test on Linux x64 under WSL, Discern indexed **852,495 files and 20.3 million symbols** in an AOSP checkout. The full build, including semantic search, took **38 minutes 13 seconds**.

With that index open, the median round trip for a symbol search was **3.47 ms** over a persistent MCP connection. We ran ten measured searches per name after warm-up for `ActivityThread`, `startProcessLocked`, `handleBindApplication`, `IApplicationThread` and `ZygoteConnection`. This measurement excludes startup, natural-language search and model response time. Results vary by hardware and repository.

## Quick start

If you have an evaluation build from Vihaan LLC, verify the package using the instructions supplied with it. Put the executable on your PATH and run these commands from a project you trust.

```sh
discern init --index
discern tool index_status
```

The first command creates the project configuration, stores the index key outside the checkout and builds the encrypted index. To connect your coding agent, choose the command for your client.

| Client | Command | Result |
|---|---|---|
| Claude Code | `discern init --client claude-code` | Updates the project's MCP configuration. |
| Cursor | `discern init --client cursor` | Updates the project's MCP configuration. |
| Codex | `discern init --client codex` | Prints the configuration entry to add. |
| Claude Desktop | `discern init --client claude-desktop` | Prints the configuration entry to add. |

For Cline and other clients that support MCP over standard input and output, set the command to the absolute path of the supplied executable and pass `serve`, `--config` and the absolute path of the project's `discern.toml` as separate arguments.

Try asking your agent to **find the entry point for a feature, trace two callers and cite the source lines for each step**.

## Local operation and privacy

The bundled build includes the models needed for local search. Discern stores its index in an encrypted `.discernx` file. Keep project configuration, index files and keys out of version control. Back up the key separately.

Your agent can receive source excerpts from Discern. Check where your MCP client sends those excerpts and which model provider it uses. For an isolated network, review the entire workflow with your IT team, including the client and model.

## Evaluation and licensing

Discern is commercial software from [Vihaan LLC](https://github.com/vihaan-llc). We plan to offer a **one-time, seven-day evaluation on one machine**. Activation instructions, supported platforms and commercial terms will accompany the first public release.

This repository is the public home for product documentation and release downloads. Use of the software is subject to the agreement supplied by Vihaan LLC. Third-party components retain their respective licenses.

Please keep source code, license files, encryption keys, private repository names and sensitive logs out of public issues.
