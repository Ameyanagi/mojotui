# Known limitations

MojoTUI is experimental and pre-1.0. Its public APIs may change.

Important boundaries include:
- Windows is not currently a supported platform.
- The current compiler pin is exact Mojo 1.0.0; the 1.2.0 migration is pending.
- Terminal protocol support is bounded by the parser and backend capabilities documented in the repository.
- Inline output uses a fixed-height region; dynamically growing inline output is not a current promise.
- A terminal cannot be restored after an uncatchable process kill such as SIGKILL.
- Canvas-style arbitrary drawing is deliberately deferred.
- A general-purpose async executor is outside the project's scope.
- The runtime adapter contract does not imply integration with private Mojo runtime APIs.
- Ratatui inspiration does not imply Rust or Ratatui API compatibility.

The canonical limitation register is [docs/limitations.md](https://github.com/zharia/mojotui/blob/main/docs/limitations.md).
