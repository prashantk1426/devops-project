# Merge conflict

Branches `feature/setup-fix` and `feature/readme-cleanup` both changed the description line of `README.md`.
After pull request #1 was merged, pull request #2 conflicted.

Resolved on the feature branch:

    git checkout feature/readme-cleanup
    git pull --no-rebase origin main
    git checkout --ours README.md
    git add README.md
    git commit -m "fix: resolve README conflict"
    git push

`--ours` kept the cleaned README from `feature/readme-cleanup`; pull request #2 was then merged.
