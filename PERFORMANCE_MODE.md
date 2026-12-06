# Open WebUI Lite performance mode

This fork keeps the upstream Open WebUI interface and adds conservative defaults for small-context local models.

## What changes

- Context compaction is enabled by default.
- The fallback compaction threshold is 2,500 estimated prompt tokens.
- When a request exposes `num_ctx` (or `context_length`), compaction starts at 62% of that context window, leaving headroom for system prompts, tool schemas, retrieval and generated output.
- Usage accounting uses prompt/input tokens only. Completion tokens are not counted as part of the next prompt.
- The fallback token estimate is intentionally conservative for code, JSON and multilingual text.
- Summaries contain only the older messages being removed, are capped at 1,800 characters, and do not replay the full chat to the summarizer.
- Deferred tool loading is enabled by default, but only when the combined schemas are large enough to justify the discovery overhead. Tool names are not redundantly listed in the system prompt.

## Environment overrides

```env
ENABLE_CONTEXT_COMPACTION=true
CONTEXT_COMPACTION_TOKEN_THRESHOLD=2500
ENABLE_TOOL_SEARCH=true
TOOL_SEARCH_LIST_TOOLS=false
```

Set `ENABLE_CONTEXT_COMPACTION=false` or `ENABLE_TOOL_SEARCH=false` to restore the upstream behavior for those features.

## Important behavior

Context compaction is a safeguard, not a way to increase the model's actual context window. It summarizes older turns before the prompt grows too large. A compaction event requires an additional model call, so it only occurs when the configured budget is crossed.

For a 4,096-token model, a 2,500-token fallback budget leaves roughly 1,600 tokens for the system prompt, tool schemas, retrieved content and response headroom. The estimate is deliberately conservative; the provider's actual tokenizer and hidden prompt additions can differ.

## Benchmark checklist

Compare the same model, same prompt and same context settings before and after the patch:

1. Time to first token.
2. Prompt evaluation tokens and prompt evaluation rate.
3. Generation tokens per second.
4. Whether tool-enabled requests stay within the context window.
5. Whether older decisions and constraints survive a compaction.

Do not compare total response time alone: compaction adds a summarization call only when the history crosses its budget.
