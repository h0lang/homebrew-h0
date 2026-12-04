# H0 Homebrew tap

A project-owned third-party tap for the released h0-jq JSON tool, h0-mcp local MCP server and h0-grep text search on **Linux x86_64**.

Install with Homebrew:

~~~sh
brew install h0lang/h0/h0-jq
~~~

The formula downloads the versioned Linux executable from the official [h0-jq v0.2.4 release](https://github.com/h0lang/h0-jq/releases/tag/v0.2.4) and verifies its pinned SHA256. It installs the command as h0-jq, alongside any existing jq command.

~~~sh
printf '%s\n' '{"z":1,"a":2}' | h0-jq -c keys
# ["a","z"]
~~~

The package version and executable's --version banner both report **0.2.4**. This patch rejects malformed `--argjson` and `--slurpfile` values instead of silently truncating a value or binding null.

## Validation and support

The Linux-only CI uses a pinned official Homebrew Linux amd64 container to install each released executable, run strict audit and execute its formula checks. The jq checks cover array length, Unicode scalar length and sorted object keys; MCP checks are described below. These formulas install released executables rather than building from source.

The released Windows and Linux binaries also passed the [12 key regressions associated with the fix](https://github.com/h0lang/h0-jq/pull/9). This tap's installation proof is containerized Linux only; it does not establish native macOS or native Windows support. Homebrew, its runtime and client dependencies are separate from the downloaded executable.

This is maintained by Project H0. It is not homebrew/core inclusion or Homebrew endorsement. Report packaging problems in this tap's GitHub issues; report h0-jq behavior in [h0lang/h0-jq](https://github.com/h0lang/h0-jq/issues).

Prepared with AI assistance. Apache-2.0; see LICENSE. Third-party components retain their own licenses.

## Native MCP server

~~~sh
brew install h0lang/h0/h0-mcp
brew test h0lang/h0/h0-mcp
~~~

The formula pins [h0-mcp 0.1.5](https://github.com/h0lang/h0-mcp/releases/tag/v0.1.5) by SHA256 and installs the released Linux x64 executable as `h0-mcp`. The server reads JSON-RPC messages from stdin and writes responses to stdout. Its four tools provide SHA-256, Base64, H0 source Merkle roots and C ABI layouts.

For a client's stdio configuration, use the absolute executable path under `$(brew --prefix h0lang/h0/h0-mcp)/bin/h0-mcp`; see the [client setup guide](https://github.com/h0lang/h0-mcp#connect-an-mcp-client). Client runtimes remain separate from this native executable.

Version 0.1.5 rejects malformed C ABI width lists such as `16` and `1,,4`. The formula test checks implementation version, four-tool discovery, a Base64 reference, four invalid width lists, two correct layouts and three recovery pings in one session. The Linux CI installs and strictly audits all three formulas in the pinned official Homebrew container. This does not establish macOS, ARM or desktop-client installation support.

## Native text search

~~~sh
brew install h0lang/h0/h0-grep
brew test h0lang/h0/h0-grep
~~~

The formula pins [h0-grep 0.2.2](https://github.com/h0lang/h0-grep/releases/tag/v0.2.2) by SHA256 and installs the released Linux x64 executable as `h0-grep`. The formula checks its version, UTF-8 fixed-string output, an extended regular expression, the first-match limit and the no-match exit code. It leaves any existing `grep` command in place.

Version 0.2.2 fixes an exactly 64 MiB unterminated record being rejected at EOF. The native release has separate capacity regression evidence; this tap's bounded formula test does not repeat that suite. The tap supports Linux x86_64 and does not provide macOS or ARM executables. This project-owned tap is separate from homebrew/core.
