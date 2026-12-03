# H0 Homebrew tap

A project-owned third-party tap for the released h0-jq JSON command-line tool on **Linux x86_64**.

Install with Homebrew:

~~~sh
brew install h0lang/h0/h0-jq
~~~

The formula downloads the versioned Linux executable from the official [h0-jq v0.2.3 release](https://github.com/h0lang/h0-jq/releases/tag/v0.2.3) and verifies its pinned SHA256. It installs the command as h0-jq, alongside any existing jq command.

~~~sh
printf '%s\n' '{"z":1,"a":2}' | h0-jq -c keys
# ["a","z"]
~~~

The package version is **0.2.3**. The executable's legacy --version banner still prints **h0-jq 0.2.2**; use the release tag and checksum to identify the package. This distinction is also documented in the release notes.

## Validation and support

Installation and strict audit were tested with the pinned official Homebrew Linux amd64 container image. The formula checks array length, Unicode scalar length and sorted object keys. The included Linux-only CI workflow installs the release, runs strict audit and executes all three formula checks. It does not build h0-jq from source.

The released Windows and Linux binaries also passed the [12 key regressions associated with the fix](https://github.com/h0lang/h0-jq/pull/9). This tap's installation proof is containerized Linux only; it does not establish native macOS or native Windows support. Homebrew, its runtime and client dependencies are separate from the downloaded executable.

This is maintained by Project H0. It is not homebrew/core inclusion or Homebrew endorsement. Report packaging problems in this tap's GitHub issues; report h0-jq behavior in [h0lang/h0-jq](https://github.com/h0lang/h0-jq/issues).

Prepared with AI assistance. Apache-2.0; see LICENSE. Third-party components retain their own licenses.
