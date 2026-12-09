# Abhinav Singh: resume

**Latest PDF (always current):** https://github.com/OfficialAbhinavSingh/resume/releases/download/latest/Abhinav_Singh_Resume.pdf

The numbers on it (merged PRs, project stars, open PRs) are pulled live from GitHub and the PDF is rebuilt when they change. Content changes arrive as pull requests and are published once merged.

- `resume.tex`: the resume. Numbers are macros like `\TotalPRs`, defined in the generated `stats.tex`.
- `config/stats.json`: what each number counts.
- `scripts/update_stats.py`: fetches the numbers. `scripts/build.sh`: builds and enforces 1 page. `scripts/publish.sh`: refresh + publish.
