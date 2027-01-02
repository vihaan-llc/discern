# <img src="discern.png" width="42" alt="" align="absmiddle"> Discern

**Give your AI coding agent a map of your codebase.**

Discern helps your agent find the implementation behind a feature, follow calls across languages and check what a change could affect. It works locally from your source checkout, without compiling the project or setting up a language server.

**[discern-mcp.com](https://discern-mcp.com/)** · [See an example](#follow-an-android-binder-call) · [Performance](#performance-on-android) · [Quick start](#quick-start) · [VS Code companion](#vs-code-companion) · [Evaluation and licensing](#evaluation-and-licensing)

> **[Latest verified release](https://github.com/vihaan-llc/discern/tree/latest) · [Linux x86-64 download](https://discern-mcp.com/latest/linux-x64)** · **[Support](https://discern-mcp.com/support) · [Contact Sales](mailto:sales@discern-mcp.com)** · Free for seven days from activation. No email, registration or payment required. [Evaluation terms](EULA.md)

## Follow an Android Binder call

> Where does a Java Binder transaction enter native code?

An agent using Discern can follow this path in the Android Open Source Project (AOSP). The line numbers below come from the checkout we tested.

| Step | Evidence |
|---|---|
| Java calls the native method | `BinderProxy.transact` calls `transactNative` in `BinderProxy.java:599`. |
| JNI connects the two names | The registration table at `android_util_Binder.cpp:1779` maps `transactNative` to `android_os_BinderProxy_transact`. |
| C++ forwards the transaction | The implementation starts at `android_util_Binder.cpp:1542` and calls `target->transact` at line 1569. |

The registration table tells you which C++ function Java enters. The next call depends on the runtime target. Discern labels possible dispatch paths separately so your agent can check them before drawing a conclusion.

[Walk through the Binder trace from Java to C++](https://discern-mcp.com/guides/android-binder)

## What your agent can do

| Ask your agent | What Discern provides |
|---|---|
| “Where does this MAX custom operator run?” | Trace a literal Python operator name to the Mojo registration, implementation and supported GPU launches. |
| “Which Python code could a CUDA kernel change affect?” | A path through the native launcher and PyTorch operator registration back to the Python caller, with source lines. |
| “Where does this settings link go?” | A route and its screen component for supported navigation patterns in React, Next.js, Angular, Vue, SvelteKit, Astro, Expo Router and TanStack Router. |
| “Where do we check camera permissions?” | Natural-language search across code and documentation with source excerpts. |
| “Which C# methods call this native function?” | Follow P/Invoke imports across different names, then trace callers of the managed wrapper. Verify the platform when several implementations match. |
| “Which overload does this service call?” | Definitions, signatures, caller chains and call-site locations. |
| “What might break if we change this interface?” | References, type relationships, possible dispatch targets and dependent files. |
| “Which public methods could be affected if I change this native function?” | Use `get_relations` with `kind=impact` to trace up to five hops by default. Follow the numbered paths back to the change and check inferred links against the source. |
| “How many manifests mention this permission?” | Matching line and file counts, with optional pages of source matches. |
| “Update this method and check its callers again.” | Symbol-aware edits and incremental index refresh. Review the diff before accepting changes. |

**New in preview.34** · [Trace RTL signals](https://discern-mcp.com/guides/rtl-signal-tracing) through generate blocks, identify assertion macros and filter Verilog or SystemVerilog relationships by build defines.

For example, pass `"rtl_flags":"-DSIM -UDEBUG"` to `get_relations` with `kind=callers` or `kind=callees`. You can compare configurations using one index. Discern keeps uncertain branches visible. Check the elaborated design to confirm active instances and clock crossings.

When reviewing a C or C++ call, use `edge_kinds=native_hints` in the callers or callees view to inspect inferred calls separately. Use `edge_kinds=direct_calls` to exclude those hints. In MCP, pass `"cpp_flags":"-DDEBUG -UFAST_PATH"` to filter supported conditional branches. Unknown conditions can still appear in the results. Verify the active configuration before editing.

**Which definition did you mean?** When a short name matches independent definitions, `get_symbol` and the caller, callee, reference and impact views of `get_relations` show candidate IDs and locations. Retry with an ID as `symbol` or pass both `file` and `symbol`.

Try `discern tool get_relations kind=changes diff=staged` in an indexed Git checkout. For named endpoints, use `discern tool get_relations kind=trace symbol=Checkout.submit to=Ledger.write` with names or IDs from your project.

HTTP matches are inferred within one project. Discern can match a literal request such as `/orders/7` to `/orders/:id` and check direct property reads after a local fetch and JSON parse. Field checks require a supported handler with a literal JSON response. Dynamic requests and payloads can leave gaps. Check the cited source and partial-result indicators.

Graph results can be incomplete. For an audit, use full text search within the intended scope and check that the scan completed.

## Performance on Android

**21.1 million symbols in 32 minutes on one laptop.** In our December 21 AOSP run, [Discern preview.5](https://github.com/vihaan-llc/discern/releases/tag/v0.1.0-preview.5) for Linux indexed 953,628 files (10.20 GB of selected source) without compiling Android. It mapped 24,115,588 relationships and generated 8,388,608 semantic entries, reaching the configured limit.

| Full AOSP build | Measurement |
|---|---:|
| Code graph | 15m 17s |
| Semantic index | 16m 45s |
| Total elapsed time | **32m 02s** |
| Maximum resident memory | 6.67 GiB |
| Fresh encrypted index | 25.61 GB |

We used a Ryzen AI 7 350 laptop with 12 logical CPUs and 11.7 GiB of RAM available to Linux under WSL. GNU time measured the fresh build with models already on disk. The job also used swap and temporary disk space. The graph covers supported files after ignore rules and a 2 MiB per-file limit. Results vary by hardware and checkout.

With that index open, the median round trip for a symbol search was **5.33 ms** over a persistent MCP connection. We ran ten measured searches per name after warm-up for `ActivityThread`, `startProcessLocked`, `handleBindApplication`, `IApplicationThread` and `ZygoteConnection`. This measurement excludes startup, natural-language search and model response time.

## Benchmarks and guides

- [We indexed AOSP in 32 minutes on a laptop](https://discern-mcp.com/blog/local-aosp-code-search)
- [Compare search and call tracing on Android](https://discern-mcp.com/guides/compare)
- [Search by meaning when you don’t know the function name](https://discern-mcp.com/guides/semantic-code-search)
- [Benchmark your coding agent with and without Discern](https://discern-mcp.com/guides/evaluation)

[Browse all Discern guides](https://discern-mcp.com/guides)

## Quick start

[Latest release notes](https://discern-mcp.com/latest) · [Latest Linux and VS Code downloads with signatures](https://github.com/vihaan-llc/discern/tree/latest) · [All releases](https://github.com/vihaan-llc/discern/releases)

Use the [online installer](https://discern-mcp.com/#setup) for the latest verified preview. The commands below are pinned to the version shown so the archive, signature and verification key stay together.

**Upgrading to preview.34?** Back up the current index and its matching key before updating. Disconnect clients and run `discern service stop` in the project directory. Upgrade every client that shares the index before allowing any writes. Your license and original trial expiry carry over. A preview.33 index opens directly. Run `discern index --full --standalone` with clients stopped to capture new hardware and software relationships in unchanged files.

If you already use the preceding preview, reconnect your clients after upgrading. This licensing update requires no index rebuild.

When upgrading from preview.7 or earlier, also check your configuration.

- Remove `--backend`, `--fjall-*` and `--semantic-ann-vector-storage` from scripts. Standard storage settings in older configuration files still work.
- Discern now treats every file named `discern.toml` as project input, even with `--config`. Keep the root and index inside the project. For custom key or index locations, review the settings and pass a differently named file outside the checkout with `--config`. Keep the original key for existing indexes.
- For logging, set `DISCERN_LOG_FILE` in your environment or use a trusted external configuration. Discern ignores log and model path overrides in project files.

### 1. Download and verify

The release key signs the checksum file. The long-term publication key signs a record that binds the version, the release key fingerprint and the Linux archive digest. Check the publication key fingerprint against a trusted copy from the [security page](https://discern-mcp.com/security#trust).

#### Offline verification

1. Obtain [verify-release.sh](verify-release.sh) and [keys/site-v1-public.pem](keys/site-v1-public.pem) through a trusted channel, preserving the directory structure. Review the script and its pinned publication key fingerprint before relying on it.
2. Transfer the Linux archive, release public PEM, SHA256SUMS, SHA256SUMS.sig and [signed release record](https://github.com/vihaan-llc/discern/releases/download/v0.1.0-preview.34/discern-v0.1.0-preview.34-linux-x64.record) into one directory. Use the same version for all five files.
3. On the isolated machine, run this command from the documentation directory with Bash, OpenSSL and GNU core utilities.

```sh
bash verify-release.sh --offline v0.1.0-preview.34 /path/to/downloads
```

Continue only on exit code 0. Code 1 means verification failed. Code 3 means verification was incomplete, for example because an input is missing or the GitHub lookup was blocked. Without `--offline`, the script uses the local record first and contacts the GitHub API only when the record is absent. It never replaces a rejected local record with an online one. Check your intended version separately, since older signed releases remain valid.

#### Connected download

Use **Linux x86-64 with glibc 2.39 or newer**. We tested this preview on Ubuntu 24.04 under WSL. The [release](https://github.com/vihaan-llc/discern/releases/tag/v0.1.0-preview.34) includes local search models and the executable in a single [Linux archive](https://github.com/vihaan-llc/discern/releases/download/v0.1.0-preview.34/discern-v0.1.0-preview.34-linux-x64.tar.gz). The GitHub-generated source archives contain documentation only.

Run these commands in a new directory with Bash, curl and OpenSSL. The trial clock starts only when you accept the terms. For an isolated network, transfer the verified files through your approved IT process.

```bash
(
  set -euo pipefail
  url=https://github.com/vihaan-llc/discern/releases/download/v0.1.0-preview.34
  for file in discern-v0.1.0-preview.34-linux-x64.tar.gz SHA256SUMS SHA256SUMS.sig discern-v0.1.0-preview.34-public.pem discern-v0.1.0-preview.34-linux-x64.record; do
    curl -fL --retry 2 "$url/$file" -o "$file"
  done
  key=discern-v0.1.0-preview.34-public.pem
  fingerprint=$(openssl pkey -pubin -in "$key" -outform DER | sha256sum | cut -d' ' -f1)
  test "$fingerprint" = "6cb899c2532a928951550c07cea954dea223743376a4069f596bc236f69e189c"
  openssl dgst -sha256 -verify "$key" -signature SHA256SUMS.sig SHA256SUMS
  sha256sum --check SHA256SUMS
  tar -xzf discern-v0.1.0-preview.34-linux-x64.tar.gz
)
```

Continue only if you see `Verified OK` and the archive reports `OK`. The [public verification key](keys/discern-v0.1.0-preview.34-public.pem) is specific to this release. Its SHA-256 fingerprint is also on [Vihaan LLC’s profile](https://github.com/vihaan-llc). An independent copy of the fingerprint offers additional assurance.

### 2. Activate offline

Use your regular Linux account. The following commands add the extracted directory to this terminal's PATH. Keep it in a permanent location if you will connect an editor.

```sh
export PATH="$PWD/discern-v0.1.0-preview.34-linux-x64:$PATH"
discern trial activate
```

Review the [agreement](EULA.md). If you agree, type `I ACCEPT` and press Enter. Any other answer cancels. The confirmation shows your expiry in UTC. To check it again, run `discern trial status`. Normal commands, including help, require an active trial or a valid license. If you already have a license, skip trial activation and follow the [offline license instructions](#offline-licenses).

### 3. Index a project

Change to the root of a trusted project and run the following commands.

```sh
discern init --index
discern tool index_status
```

The first command creates a minimal `discern.toml`, stores a separate key for this checkout in your user configuration directory, and builds the code graph and semantic index in `.discernx`. Use `discern init` without `--index` to set up the project and build later with `discern index`. To connect your coding agent, choose the command for your client.

| Client | Command | Result |
|---|---|---|
| Claude Code | `discern init --client claude-code` | Updates the project's MCP configuration. |
| Cursor | `discern init --client cursor` | Updates the project's MCP configuration. |
| Codex | `discern init --client codex` | Prints the configuration entry to add. |
| Claude Desktop | `discern init --client claude-desktop` | Prints the configuration entry to add. |

For Cline and other clients that support MCP over standard input and output, set the command to the absolute path of the supplied executable and pass `serve`, `--config` and the absolute path of the project's `discern.toml` as separate arguments.

If the environment blocks local service connections, use `discern serve --read-only` for MCP. To refresh the index, close all readers and writers, run `discern index --standalone` in the project, then reconnect.

Try asking your agent to **find the entry point for a feature, trace two callers and cite the source lines for each step**.

## VS Code companion

**Use the same index as your agent.** Search for a symbol or describe a behavior in the Discern sidebar, open the source and follow callers and callees. Right-click a symbol in the editor for **Find Definition (Discern)** or **Find References (Discern)**.

After [verifying the Linux download](#1-download-and-verify), run these commands in the same download directory. The companion is optional and uses the Discern executable and license on the workspace host.

```bash
(
  set -euo pipefail
  url=https://github.com/vihaan-llc/discern/releases/download/v0.1.0-preview.34
  package=discern-companion-0.2.3.vsix
  for file in "$package" "$package.sig"; do
    curl -fL --retry 2 "$url/$file" -o "$file"
  done
  openssl dgst -sha256 -verify discern-v0.1.0-preview.34-public.pem \
    -signature "$package.sig" "$package"
)
```

1. After `Verified OK`, run **Extensions: Install from VSIX…** in VS Code and choose `discern-companion-0.2.3.vsix`. For WSL, open the folder in a WSL window and enable the extension on the WSL side.
2. Open your trusted project. If needed, set `discern.executablePath` in User Settings to the absolute path of the Discern executable you verified.
3. Select **Discern** in the Activity Bar and check **Status**. If your agent uses a custom configuration, use **Discern: Choose MCP Configuration** to select that same file. An existing index is ready to use. For a new project, choose **Initialize or Update Index**.

## Local operation and privacy

The bundled build includes the models needed for local search. Discern stores its index in an encrypted `.discernx` file. Keep project configuration, index files and keys out of version control. Back up the key separately.

Your agent can receive source excerpts from Discern. Check where your MCP client sends those excerpts and which model provider it uses. For an isolated network, review the entire workflow with your IT team, including the client and model.

## Evaluation and licensing

Discern is proprietary software from [Vihaan LLC](https://github.com/vihaan-llc), San Diego, California. **The [public evaluation agreement](EULA.md) governs use.** One user may evaluate the software on one Linux account on one machine for 168 consecutive hours, across multiple projects. Internal benchmarking and commercial due diligence are welcome. For company use, make sure you have authority to accept the terms.

The trial is free and ends automatically. There is no automatic billing. Reinstalling does not extend the evaluation. At expiry, new searches and MCP requests stop. Your projects, indexes and keys remain on your machine. Production use requires a separate license.

Share the release link with colleagues so they can activate their own copies. Redistribution and reverse engineering are restricted as described in the agreement, subject to applicable law. Third-party components retain their own licenses. Results can be incomplete. Review citations and edits before relying on them.

### Offline licenses

Subscription files require preview.29 or later. Each seat covers one installation. You can activate a paid license after your evaluation ends.

1. As the Linux user who runs Discern, run `discern license request --output installation.request`. The request contains an installation identifier and format version.
2. Upload the request in [Discern licenses](https://license.discern-mcp.com/account) using the purchasing email or pass it to your Enterprise administrator. For a manual order, follow your private fulfillment instructions.
3. Transfer the signed file to the same account and machine. Run `discern license install discern-seat-1.license` with your actual filename, then `discern license status`. On an isolated network, use your approved transfer process for both files.

Enterprise administrators can download all assigned seats in one ZIP when every file is ready. Keep the archive private. Match each seat to your deployment records with the installation suffix in `manifest.json`. Deliver only the matching file to each user. For scripted deployment under that user’s account, run `discern license install "$seat_file" && discern license status` and check the new dates.

Install a replacement file after each paid renewal. Your index and keys stay in place. Installed Individual (preview.31+) and Enterprise (preview.30+) subscription seats continue offline for seven days after the paid term ends, including after cancellation or a failed payment. Check both dates with `discern license status`. The window is fixed to the signed paid-through date. Expired files cannot be installed. Evaluation and manually issued licenses keep their original deadlines.

## Contact and commercial licensing

[Pricing](https://discern-mcp.com/pricing) · [Subscription terms](https://discern-mcp.com/terms) · [Privacy](https://discern-mcp.com/privacy) · [Refunds](https://discern-mcp.com/refunds)

For [private support](https://discern-mcp.com/support), email [support@discern-mcp.com](mailto:support@discern-mcp.com). We aim to reply within two business days. This is a target, with no guaranteed response time.

For sales, invoices or purchase order inquiries, email [sales@discern-mcp.com](mailto:sales@discern-mcp.com).

[GitHub issues](https://github.com/vihaan-llc/discern/issues) are public. Keep code, installation requests, licenses, credentials and sensitive logs private.

© 2026 Vihaan LLC. All rights reserved.
