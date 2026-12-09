# H0 Homebrew tap

A project-owned third-party tap for the H0 native compiler, h0-jq JSON queries, h0-mcp local tools, h0-grep text search, h0-md Markdown conversion, h0-redis RESP2 storage, h0-http REST fixtures, h0-sql queries, h0-wasm execution and h0-zip archives on **Linux x86_64**.

Install with Homebrew:

~~~sh
brew install h0lang/h0/h0-jq
~~~

The formula downloads the versioned Linux executable from the official [h0-jq v0.2.5 release](https://github.com/h0lang/h0-jq/releases/tag/v0.2.5) and verifies its pinned SHA256. It installs the command as h0-jq, alongside any existing jq command.

~~~sh
printf '%s\n' '{"z":1,"a":2}' | h0-jq -c keys
# ["a","z"]
~~~

The package version and executable's --version banner both report **0.2.5**. It includes exact decoded duplicate-key selection and consistent length/integer formatting, while retaining strict JSON binding checks.

## Validation and support

The Linux-only CI uses a pinned official Homebrew Linux amd64 container to install each released executable, run strict audit and execute its formula checks. The jq checks cover array length, Unicode scalar length and sorted object keys; MCP checks are described below. The nine tool formulas install released executables rather than building from source. The compiler formula installs the released native toolchain bundle and uses it to compile its test programs.

The released Windows and Linux binaries also passed the [12 key regressions associated with the fix](https://github.com/h0lang/h0-jq/pull/9). This tap's installation proof is containerized Linux only; it does not establish native macOS or native Windows support. Homebrew, its runtime and client dependencies are separate from the downloaded executable.

This is maintained by Project H0. It is not homebrew/core inclusion or Homebrew endorsement. Report packaging problems in this tap's GitHub issues; report h0-jq behavior in [h0lang/h0-jq](https://github.com/h0lang/h0-jq/issues).

Prepared with AI assistance. Apache-2.0; see LICENSE. Third-party components retain their own licenses.

## Native MCP server

~~~sh
brew install h0lang/h0/h0-mcp
brew test h0lang/h0/h0-mcp
~~~

The formula pins [h0-mcp 0.1.11](https://github.com/h0lang/h0-mcp/releases/tag/v0.1.11) by SHA256 and installs the released Linux x64 executable as `h0-mcp`. The server reads JSON-RPC messages from stdin and writes responses to stdout. Its five tools provide SHA-256, Base64 encoding, canonical Base64 decoding into UTF-8 text, H0 source Merkle roots and C ABI layouts.

For a client's stdio configuration, use the absolute executable path under `$(brew --prefix h0lang/h0/h0-mcp)/bin/h0-mcp`; see the [client setup guide](https://github.com/h0lang/h0-mcp#connect-an-mcp-client). Client runtimes remain separate from this native executable.

The formula test checks version 0.1.11, five-tool discovery, Base64 encode/decode references, canonical pad-bit rejection and same-session recovery. It retains four invalid C ABI width lists, two correct layouts and three width-error recovery pings. In the same installed-executable session it also sends two valid token-rich ping frames, one exactly 65,536 bytes before LF, each followed by recovery. All 19 response IDs are checked, with complete envelopes checked for the token-rich and final recovery pings. This bounded package check is separate from the full native protocol suite. The Linux CI installs and strictly audits all ten formulas in the pinned official Homebrew container. The tap supports Linux x86_64.

## Native text search

~~~sh
brew install h0lang/h0/h0-grep
brew test h0lang/h0/h0-grep
~~~

The formula pins [h0-grep 0.2.3](https://github.com/h0lang/h0-grep/releases/tag/v0.2.3) by SHA256 and installs the released Linux x64 executable as `h0-grep`. The formula checks its version, UTF-8 fixed-string output, an extended regular expression, the first-match limit and the no-match exit code. It leaves any existing `grep` command in place.

Version 0.2.3 accepts a literal closing bracket as the first bracket-expression item in BRE and ERE. The formula adds bounded checks for negation, POSIX classes and incomplete-class rejection. The exact-limit EOF correction from 0.2.2 is retained. The native release has separate capacity regression evidence; this tap's bounded formula test does not repeat that suite. The tap supports Linux x86_64 and does not provide macOS or ARM executables. This project-owned tap is separate from homebrew/core.

## Native Markdown conversion

~~~sh
brew install h0lang/h0/h0-md
brew test h0lang/h0/h0-md
~~~

The formula pins [h0-md 0.1.3](https://github.com/h0lang/h0-md/releases/tag/v0.1.3) by SHA256. It preserves exact HTML checks for the same UTF-8 BOM sample supplied as a file and on stdin. Four additional checks accept an exactly 64 MiB document in both modes, compare its complete start/end headings, and reject one extra byte. It does not assume a version-banner option or repeat the full native regression harness.

## Native RESP2 fixture

~~~sh
brew install h0lang/h0/h0-redis
brew test h0lang/h0/h0-redis
~~~

The formula pins [h0-redis 0.2.0](https://github.com/h0lang/h0-redis/releases/tag/v0.2.0) by SHA256. Without arguments it starts on a loopback ephemeral port and prints the port. The test owns only that temporary process: ten exact RESP comparisons cover PING/SET/GET, Hash fields and database selection/isolation. Startup and requests have timeouts; cleanup closes IO, sends TERM, waits up to five seconds, then escalates to KILL and reaps when needed. This formula adds no persistent service and does not run the full upstream server suite.

## Native HTTP fixture

~~~sh
brew install h0lang/h0/h0-http
brew test h0lang/h0/h0-http
~~~

The formula pins [h0-http 0.1.0](https://github.com/h0lang/h0-http/releases/tag/v0.1.0) by SHA256 and installs the released 40,911-byte Linux x64 executable as `h0-http`. Its bounded test starts one owned temporary process with port zero and a public test directory. Seven requests over `127.0.0.1` check health JSON, a static JSON file and missing/PUT/GET/DELETE/missing KV behavior, including exact bodies and both security headers. Proxy use and automatic HTTP retries are disabled. Loopback requests do not establish that the server binds only to loopback.

Startup has a twelve-second timeout and each complete request/check has a five-second timeout. Cleanup uses the existing monotonic child-reaping pattern; no persistent service or port publishing is added. Actual installation, strict audit and formula-test completion in the pinned Homebrew container remain required before this candidate is called validated. This is not the full upstream HTTP, concurrency or security suite.

These additions remain Linux x86_64 only. They do not provide macOS or ARM binaries, homebrew/core inclusion, or an external-adoption claim.

## Native H0 compiler

~~~sh
brew install h0lang/h0/h0
brew test h0lang/h0/h0
~~~

Package **0.1.1.4** pins the [v0.1.1 native bundle, revision r4](https://github.com/h0lang/h0/releases/download/v0.1.1/h0-native-linux-x64-2026-12-09-r4.tar.gz) by SHA256. It preserves the complete CLI, native seed compiler, standard modules, source and examples under libexec. The archive contains [source 1e06f564](https://github.com/h0lang/h0/tree/1e06f5645d43384cc023d668a67312fc46a072d1); the native compiler implementation and seeds are unchanged from r2. The package revision and standalone tool versions are separate from the language version.

The package retains available native check diagnostics to stderr after a failed `h0 build` or `h0 run`, preserving the compilation status and source context. R4 additionally rejects invalid native check arguments consistently, using exact option and target spellings. Three installed-wrapper checks cover unsupported options, a missing target operand and an invalid target before a valid one. The formula also tests an unknown call: check reports E103 and a hint on stdout, while build and run keep exit code 2, leave stdout empty, emit their diagnostic on stderr and leave no failed executable. Positive checks compile the bundled calendar, compare its complete 2026 output against Ruby Date, and compile a UTF-8 Markdown example using automatic installed module routing.

The [published archive verification](https://github.com/h0lang/h0/releases/download/v0.1.1/h0-native-r4-verification-2026-12-09.json) records separate extracted-archive testing. This tap's existing CI installs all ten formulas, runs strict audit and executes their formula checks. Homebrew and POSIX shell utilities remain dependencies; native compiler commands do not require Python or Node.

This project-owned tap supports Linux x86_64. It does not provide macOS or ARM binaries or homebrew/core inclusion.

Fourteen additional installed-command checks exercise seven object-key and length fixtures through stdin and files, including escaped keys, prefix rejection, a long key and a 22,000-scalar Unicode string.

## SQL, WebAssembly and ZIP utilities

~~~sh
brew install h0lang/h0/h0-sql h0lang/h0/h0-wasm h0lang/h0/h0-zip
brew test h0lang/h0/h0-sql
brew test h0lang/h0/h0-wasm
brew test h0lang/h0/h0-zip
~~~

These three formulas pin the official v0.1.0 Linux x64 release executables by SHA256. They provide the commands `h0-sql`, `h0-wasm` and `h0-zip` without replacing `sqlite3`, another WASM runtime or `zip`. Read each source project for its implemented subset and limits.

The bounded SQL check creates a table, inserts two rows and compares complete ordered JSON output. The WebAssembly check writes a 39-byte module, invokes its exported function and checks inspection output. The ZIP check creates a DEFLATE archive, verifies it, compares the complete extracted text and checks the JSON listing against Ruby's CRC-32 reference.

CI installs, strictly audits and tests all ten formulas: the native compiler and nine utilities. This remains a project-owned Linux x86_64 tap; Homebrew and its runtime are separate prerequisites. These checks do not establish full format compatibility or performance. The [r11 portable bundle and scoped verification](https://github.com/h0lang/h0/releases/tag/v0.1.1) provide an alternative direct download for all nine utilities.
