# Personal setup

Clone with `git clone --recurse-submodules git@github.com:ZhenyuC-Dev/setup.git`.

The `obsidian` submodule contains vault settings, templates, Vim configuration and the local Bujo Equals plugin. Personal notes and credentials stay outside version control.

The `surge` submodule contains the Surge profile template, modules and rules. See [its README](surge/README.md) for local configuration. Push changes to the Surge repository before committing the updated pointer here.

After pulling, run `git submodule update --init --recursive` to check out the pinned version.

[Bujo Equals](https://github.com/ZhenyuC-Dev/bujo-equals) is developed separately. The vault includes the three installable files from [0.1.0](https://github.com/ZhenyuC-Dev/bujo-equals/releases/tag/0.1.0).

## Set up a new host

With Git, Node.js, GitHub CLI and SSH access configured, run the following in a directory where setup and bujo-equals can sit side by side.

```sh
git clone --recurse-submodules git@github.com:ZhenyuC-Dev/setup.git setup
cd setup
./install.sh
git publish --check
```

Git does not copy local aliases during clone. Run the installer once per checkout. It clones the sibling plugin repository if missing and registers git publish locally in all three repositories. Keep the directory names as shown.

Run `git publish` from any of the three repositories to push committed changes to GitHub and mirror Obsidian to the internal server. It checks the tagged plugin files, creates a missing GitHub release and verifies the download. An unreachable internal server produces a nonzero exit even if GitHub succeeds.

For a new plugin version, update manifest.json, commit and tag the version without a v prefix. Copy main.js, styles.css and manifest.json into obsidian/.obsidian/plugins/bujo-equals/, commit in obsidian, then commit the updated submodule pointer in setup.
