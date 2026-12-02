# win

Windows commands rebuilt in batch with their own options and messages: choice, clip, forfiles, setx, timeout, where, whoami, WMIC.

| field | value |
|---|---|
| kind | cli |
| version | 0.1.0 |
| category | compat |
| bin | `choice` `clip` `forfiles` `setx` `timeout` `where` `whoami` `WMIC` |
| shim | no |
| depends | [acct][] [argp][] [dt][] |
| license | MIT |

Commands of current Windows, rebuilt in batch with the same options, messages and exit codes. They keep Windows names, so the package writes no shims: put `.babin\win` on `PATH` before `System32` to use them in place of the originals, or call them by path.

A package of [banix](https://github.com/slnknrr-dev/banix-system-in-batchfile-for-sysadmin), a Unix-like userland for Windows written in batch.

## Install

```bat
batget install win
```

## Status

Works. The code follows the second banix calling convention; output and exit codes match the first version. Every command also comes as one `.bat` file in the release.

## License

MIT, see [LICENSE.md](LICENSE.md). По-русски: [README_RU.md](README_RU.md).

[acct]: https://github.com/slnknrr-dev/acct-lib-in-batchfile-for-pm_batget
[argp]: https://github.com/slnknrr-dev/argp-lib-in-batchfile-for-pm_batget
[dt]: https://github.com/slnknrr-dev/dt-lib-in-batchfile-for-pm_batget
