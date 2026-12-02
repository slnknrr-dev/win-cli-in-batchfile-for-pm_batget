# win

Команды Windows, пересобранные на batch со своими опциями и сообщениями: choice, clip, forfiles, setx, timeout, where, whoami, WMIC.

| field | value |
|---|---|
| kind | cli |
| version | 0.1.0 |
| category | compat |
| bin | `choice` `clip` `forfiles` `setx` `timeout` `where` `whoami` `WMIC` |
| shim | no |
| depends | [acct][] [argp][] [dt][] |
| license | MIT |

Команды современной Windows, пересобранные на batch с теми же опциями, сообщениями и кодами выхода. У них имена Windows, поэтому пакет не пишет обёрток: поставьте `.babin\win` в `PATH` перед `System32`, чтобы они заменили оригиналы, или вызывайте их по пути.

Пакет [banix](https://github.com/slnknrr-dev/banix-system-in-batchfile-for-sysadmin) — Unix-подобного окружения для Windows на batch.

## Установка

```bat
batget install win
```

## Состояние

Работает. Код следует второму соглашению о вызове banix; вывод и коды выхода совпадают с первой версией. Каждая команда есть и одним файлом `.bat` в релизе.

## Лицензия

MIT, см. [LICENSE.md](LICENSE.md). English: [README.md](README.md).

[acct]: https://github.com/slnknrr-dev/acct-lib-in-batchfile-for-pm_batget
[argp]: https://github.com/slnknrr-dev/argp-lib-in-batchfile-for-pm_batget
[dt]: https://github.com/slnknrr-dev/dt-lib-in-batchfile-for-pm_batget
