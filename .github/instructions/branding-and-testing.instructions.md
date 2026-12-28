---
name: branding-and-testing
description: Guidelines for branding conventions and testing practices in the HERE AND NOW AI Chatbot project
---

# Branding and Testing Conventions

This file contains project-wide conventions for branding and testing in the HERE AND NOW AI Chatbot.

## Branding Conventions

- **Nothing brand-related is hardcoded.** Every name, colour, URL, and image comes from `public/branding.json`. Editing that file alone must restyle the app. If you find yourself typing "HERE AND NOW AI" into a component, stop and check if the value should come from `branding.json` instead.

- **Branding is presentation-only.** A branding failure must never prevent the chatbot from functioning. Branding is presentation; chat is the product.

- **Branding is loaded relative to deployment base path.** The `loadBranding()` function fetches branding.json relative to `import.meta.env.BASE_URL`. For GitHub Pages deployment at `/gemma-ai-chatbot-react/`, the fetch should use `/gemma-ai-chatbot-react/branding.json`, not `/branding.json`.

- **Test cases before test code.** Documented test cases live in `docs/test-cases/`, written before implementation. This is a standing preference, not a one-off.

## Testing Conventions

- **Never commit `.env`.** It holds a live API key and is gitignored.

- **Issue → branch → PR → merge.** No direct commits to `main`. Put `Closes #N` in the PR body, never close issues by hand.

- **Three separate hook systems** (easily confused — they fire at different moments):

  | Path | Fires when |
  |------|------------|
  | `.husky/pre-commit` | anyone runs `git commit` (lint-staged + full suite) |
  | `.github/hooks/` | GitHub Copilot edits a file |
  | `.claude/settings.json` | Claude Code edits a file |
  | `.github/workflows/` | push to main / PR (this is the real gate) |

- **Project memory** is tracked in:
  - `@.claude/memory/session-state.md`
  - `@.claude/memory/decisions.md`
  - `@.claude/memory/architecture.md`
  - `@.claude/memory/gotchas.md`

## Conventions from CLAUDE.md

- Build for deployed path with `BASE_PATH=/gemma-ai-chatbot-react npm run build`
- Logo and avatar images are hosted on `raw.githubusercontent.com`, a third party outside our control
- `branding.json` is a trusted, repo-controlled file (not user-supplied)
- The app is deployed to GitHub Pages at `/gemma-ai-chatbot-react/`, never at the domain root
