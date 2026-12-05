# Vendored upstream source

MojoTUI vendors the Moji source package from:

- Repository: https://github.com/zharia/moji
- Upstream version: 0.2.0
- Upstream commit: `6cdab9d08cd7390f8e5ee0b9f61d64340f90c44e`
- Source directory: `src/moji/`
- Imported snapshot: 2026-12-05
- Upstream licences: MIT OR Apache-2.0

The Mojo source files in this directory are copied from that exact commit.
The upstream licence texts are retained as `LICENSE-MIT` and
`LICENSE-APACHE`.

This is a vendored source snapshot, not a Git submodule and not a Conda
package dependency. MojoTUI compiles this package with the same exact Mojo
compiler used to compile MojoTUI itself. The package build installs the
resulting `moji.mojoc` alongside `mojotui.mojoc`.

To update the snapshot:

1. Review the intended upstream commit and its Mojo compiler compatibility.
2. Copy the complete `src/moji/` directory and both licence files.
3. Update the upstream version, commit, and import date in this file.
4. Run the full MojoTUI source, package, and three-platform consumer gates.

Do not update this dependency by floating branch or tag.
