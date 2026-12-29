default_prompt := "Get the current date, then go to https://simonwillison.net/, find the latest blog post by Simon, summarize it, and give it a rating out of 10."

default_chrome_prompt := "Check my Google Calendar list out the meetings I have booked for the next 5 days"

default_qa_prompt := "Navigate to https://news.ycombinator.com/. Verify the front page loads with posts. Click 'More' to go to the next page. Verify page 2 loads with a new set of posts. Go back to page 1. Click into the first post's comments link. Verify the comments page loads and at least one comment is visible."

# List available commands
default:
    @just --list

# Refuse to skip permission checks on a machine that holds real credentials
_container-only:
    @test -f /.dockerenv || { echo "This recipe skips permission checks, so it only runs inside a container. See devcontainer/README.md." >&2; exit 1; }

# Playwright skill — direct (headless by default) - use as a sanity that everything is wired up correctly and to test basic functionality of the skill. Container only.
test-playwright-skill headed="true" prompt=default_prompt: _container-only
    claude --dangerously-skip-permissions --model opus "/playwright-bowser (headed: {{headed}}) {{prompt}}"

# Chrome skill — direct (requires --chrome). Needs your real Chrome, so it runs on the host with normal permission checks.
test-chrome-skill prompt=default_chrome_prompt:
    claude --model opus --chrome "/claude-bowser {{prompt}}"

# QA agent — structured user story validation. Container only.
test-qa headed="true" prompt=default_qa_prompt: _container-only
    claude --dangerously-skip-permissions --model opus "Use a @bowser-qa-agent: (headed: {{headed}}) {{prompt}}"

# UI Review — parallel user story validation across all YAML stories. Container only.
ui-review headed="true" filter="" *flags="": _container-only
    claude --dangerously-skip-permissions --model opus "/bowser:ui-review {{headed}} {{filter}} {{flags}}"
