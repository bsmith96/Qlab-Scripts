---
title: "Contributing"
type: "developer"
---

[Home](/Qlab-Scripts/docs/Home/) › [Contents](/Qlab-Scripts/docs/Contents/) › Development

# 🤝 Contribute to QLab Advanced Scripts

A reproducible bug, a useful preset or a clearer example is a good first contribution. [Open an issue](https://github.com/antoniondc/Qlab-Scripts/issues/new) with the script name, versions, selection, steps, expected result and actual behavior. Remove private show data.

## Test a fork

1. [Fork the repository](https://github.com/antoniondc/Qlab-Scripts/fork). Clone your fork, create a branch and change one behavior.

```sh
git clone https://github.com/YOUR-USERNAME/Qlab-Scripts.git
cd Qlab-Scripts
git switch -c recall/master-minus-three
```

2. Follow [Creating a Recall](/Qlab-Scripts/docs/Creating-a-Recall/) or [First script](/Qlab-Scripts/docs/First-Script/). In Manager choose **Local Folder** to test uncommitted changes. For a published branch choose GitHub, enter your fork URL, refresh and select the branch.
3. Review `git diff` and `git status`. Stage only your intended files. Commit and push your branch to your fork.
4. [Open a pull request](https://github.com/antoniondc/Qlab-Scripts/compare) against the project. Include the behavior change, affected majors, dependencies, [tests](/Qlab-Scripts/docs/Testing/), risks and documentation changes.

The wiki has a separate Git history. Follow the [documentation checklist](/Qlab-Scripts/docs/Documentation/) for screenshots and examples. Attach proposed Markdown or link a documentation issue from the code PR. Preserve original attribution and follow the [coding standards](/Qlab-Scripts/docs/Coding-Standards/).
