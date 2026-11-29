import type { Plugin } from "@opencode-ai/plugin"

// Keeps single tool results small, for a local model whose whole session has to fit in
// one context window. The config's tool_output cap only applies to shell output; the
// built-in read and grep tools return up to ~50 KB each (a whole facts file is ~13k
// tokens), and a brainstorm session spent 58% of its window on such reads.
//
// - read without an explicit limit reads READ_DEFAULT_LINES lines; read's own notice
//   says how to continue with offset.
// - any result of read, grep, glob or list longer than MAX_RESULT_CHARS is cut, with a
//   note telling the model how to ask for less.

const READ_DEFAULT_LINES = 200
const MAX_RESULT_CHARS = 12_000
const CAPPED_TOOLS = new Set(["read", "grep", "glob", "list"])

export const ContextGuard: Plugin = async () => ({
  "tool.execute.before": async (input, output) => {
    if (input.tool === "read" && output.args && output.args.limit === undefined) {
      output.args.limit = READ_DEFAULT_LINES
    }
  },
  "tool.execute.after": async (input, output) => {
    if (!CAPPED_TOOLS.has(input.tool) || typeof output.output !== "string") return
    const size = output.output.length
    if (size <= MAX_RESULT_CHARS) return
    const hint =
      input.tool === "read"
        ? "Read a smaller range with offset and limit, or grep for what you need first."
        : "Narrow it: a more specific pattern, a path, or a file glob."
    output.output =
      output.output.slice(0, MAX_RESULT_CHARS) +
      `\n\n[context guard: cut at ${MAX_RESULT_CHARS} of ${size} characters. ${hint}]`
  },
})
