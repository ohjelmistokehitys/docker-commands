# Automation and reproducibility

DevOps teams automate recurring tasks such as building, testing, and releasing
software. Automation makes the process repeatable and helps teams detect
problems earlier.

Infrastructure and application environments should be described and managed
consistently rather than relying on undocumented manual changes. Versioning
these definitions makes changes reviewable and helps recreate an environment
when needed.

Good automation is understandable, maintained alongside the project, and
designed to fail visibly when an important step does not succeed. It should
also avoid embedding credentials in files or logs.

Further reading: [GitHub: Understanding GitHub Actions](https://docs.github.com/actions/about-github-actions/understanding-github-actions)
