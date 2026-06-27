# github-mcp-ocarina

Repo governance as tests. Point a YAML rondo at a GitHub repository and assert it meets policy: it ships a license, it is documented, it has real history. Read-only, no LLM.

This drives the [GitHub MCP server](https://github.com/github/github-mcp-server) with [Ocarina](https://github.com/msradam/ocarina). Each check is a declarative assertion you can commit, loop over many repos, and run in CI.

## Policy you can commit

Each rule is a tool call and an `expect`, reading structured JSON straight from the GitHub MCP server. The rondo loops over repos, fails the run the moment a rule fails, and behaves the same on your laptop and in CI. It is the policy itself: declarative, reviewable, versioned next to your code, and run like any other test.

## Prerequisites

- [Ocarina](https://github.com/msradam/ocarina): `go install github.com/msradam/ocarina@latest`
- Node.js (for `npx`).
- A GitHub token with read access:

```bash
export GITHUB_PERSONAL_ACCESS_TOKEN=$(gh auth token)   # or a fine-grained read-only PAT
```

## Run

```bash
git clone https://github.com/msradam/github-mcp-ocarina
cd github-mcp-ocarina
ocarina play rondos/governance.yaml
```

Point it at your own repo with `-e`:

```bash
ocarina play rondos/governance.yaml -e owner=your-org -e repo=your-repo
```

Or use the Makefile: `make smoke`, `make governance`, `make test`.

## What each rondo does

| Rondo | What it asserts |
|---|---|
| `rondos/smoke.yaml` | The token works and the server can read a file. |
| `rondos/governance.yaml` | The target repo ships a `LICENSE`, has a `README.md`, and has commit history. |

## Which server this uses

This repo runs the npx reference server (`@modelcontextprotocol/server-github`) because it needs no Docker, which keeps clone-and-run simple. GitHub's official [github-mcp-server](https://github.com/github/github-mcp-server) is the production server and exposes the same idea with a wider tool set; it runs via Docker. The rondos here target the reference server's tool names.

## In CI

`.github/workflows/ci.yml` uses the workflow's built-in `GITHUB_TOKEN`, so the governance checks run on every push against a public repo with no extra secrets.

## How it works

No model in the loop. Each step calls a GitHub MCP tool (`get_file_contents`, `list_commits`), `grab`s a value from the JSON with a [gjson](https://github.com/tidwall/gjson) path, and asserts it with `expect`. See the [Ocarina docs](https://github.com/msradam/ocarina).

## License

MIT.
