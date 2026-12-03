@rem WMIC(alias|path class [where clause] get props|list brief|full|call method args [/value] [/format:f]): N in env:ERRORLEVEL
@rem   queryWmiLikeWmicThroughPowerShell(words)
:WMIC
@set ".argp.win=1"&@set ".argp.prog=WMIC"&@set ".argp.code=44135"
@for %%V in (fmt) do @set ".wm.%%V="
@goto .argp.parse

@rem arg: /?
:arg.help
@echo(
@echo [global switches] ^<command^>
@echo(
@echo The following alias/es are available here:
@echo(
@echo BASEBOARD, BIOS, COMPUTERSYSTEM, CPU, CSPRODUCT, DESKTOPMONITOR, DISKDRIVE,
@echo ENVIRONMENT, GROUP, LOGICALDISK, MEMORYCHIP, NIC, NICCONFIG, OS, PAGEFILE,
@echo PARTITION, PRINTER, PROCESS, PRODUCT, QFE, SERVICE, SHARE, STARTUP,
@echo SYSACCOUNT, TIMEZONE, USERACCOUNT, VOLUME
@echo(
@echo PATH          - Direct access to a WMI class: PATH Win32_Xxx ...
@echo WHERE         - WHERE "wql condition" or WHERE name="value"
@echo GET           - GET [prop[,prop...]]
@echo LIST          - LIST [BRIEF ^| FULL]
@echo CALL          - CALL method [arg[,arg...]]
@echo /VALUE        - same as /FORMAT:LIST
@echo /FORMAT       - /FORMAT:TABLE ^| LIST ^| CSV
@echo(
@echo This WMIC talks to WMI through PowerShell Get-WmiObject, for systems
@echo where wmic.exe has been removed.
@call :wm.clean&@goto .argp.stop

@rem arg: output format
:arg[/value]
@set ".wm.fmt=list"&@goto .argp.next
:arg[/format]
@set ".argp.ret=wm.fmt.got"&@goto .argp.take
  :wm.fmt.got
  @if defined .argp.end (@goto .argp.need)
@set ".wm.fmt="
@for %%F in (table list csv value) do @if /i "%%F" == "%.argp.w%" @set ".wm.fmt=%%F"
  @if "%.wm.fmt%" == "value" (@set ".wm.fmt=list")
  @if NOT defined .wm.fmt (@set ".argp.err=Invalid XSL format (or) file name."&@goto .argp.fail)
@goto .argp.next

@rem main(): N in env:ERRORLEVEL
@rem   resolveAliasAndRunQuery()
:main
@set ".wm.rc=44135"&@set ".wm.i=1"&@set ".wm.cls="&@set ".wm.where="&@set ".wm.props="&@set ".wm.call="&@set ".wm.args="
  @if "%argc%" == "0" (@echo(ERROR: interactive mode is not supported; pass a command.>&2&@goto main.end)
  @if NOT defined .wm.fmt (@set ".wm.fmt=table")
@call :wm.word
  @if /i "%.wm.w%" == "path" (@set /a ".wm.i+=1"&@call :wm.word)
  @if NOT defined .wm.w (@goto main.fail)
@set ".wm.cls=%.wm.w%"
@call :wm.alias
  @if NOT defined .wm.cls (@echo(%.wm.w% - Alias not found.>&2&@goto main.end)
@set /a ".wm.i+=1"&@call :wm.word
  @if /i NOT "%.wm.w%" == "where" (@goto main.verb)
@set /a ".wm.i+=1"&@call :wm.word
@set ".wm.where=%.wm.w%"
@set /a ".wm.i+=1"&@call :wm.word
@call :wm.isverb
  @if NOT defined .wm.v (@if defined .wm.w (@call :wm.where.pair))
  @if NOT defined .wm.v (@if defined .wm.w (@set /a ".wm.i+=1"&@call :wm.word))
  :main.verb
  @if NOT defined .wm.w (@set ".wm.w=get")
  @if /i "%.wm.w%" == "get" (@goto main.get)
  @if /i "%.wm.w%" == "list" (@goto main.list)
  @if /i "%.wm.w%" == "call" (@goto main.call)
@echo(%.wm.w% - Invalid verb.>&2
@goto main.end
  :main.get
@set /a ".wm.i+=1"&@call :wm.word
  @if NOT defined .wm.w (@goto main.run)
@set ".wm.props=%.wm.props%,%.wm.w%"
@goto main.get
  :main.list
@set /a ".wm.i+=1"&@call :wm.word
  @if /i "%.wm.w%" == "full" (@set ".wm.fmt=list"&@goto main.run)
@call :wm.brief
@goto main.run
  :main.call
@set /a ".wm.i+=1"&@call :wm.word
@set ".wm.call=%.wm.w%"
  @if NOT defined .wm.call (@echo(ERROR: method name expected after CALL.>&2&@goto main.end)
  :main.call.arg
@set /a ".wm.i+=1"&@call :wm.word
  @if NOT defined .wm.w (@goto main.run)
@set ".wm.args=%.wm.args%|%.wm.w%"
@goto main.call.arg
  :main.run
  @if defined .wm.props (@set ".wm.props=%.wm.props:~1%")
  @if defined .wm.args (@set ".wm.args=%.wm.args:~1%")
@set ".wm.ps=%WinDir%\System32\WindowsPowerShell\v1.0\powershell.exe"
  @if NOT exist "%.wm.ps%" (@echo(ERROR: PowerShell is required by this WMIC.>&2&@goto main.end)
@set "BANIX_WMI_CLASS=%.wm.cls%"&@set "BANIX_WMI_WHERE=%.wm.where%"&@set "BANIX_WMI_PROPS=%.wm.props%"&@set "BANIX_WMI_FMT=%.wm.fmt%"&@set "BANIX_WMI_CALL=%.wm.call%"&@set "BANIX_WMI_ARGS=%.wm.args%"
@set ".wm.e=JABQAHIAbwBnAHIAZQBzAHMAUAByAGUAZgBlAHIAZQBuAGMAZQA9ACcAUwBpAGwAZQBuAHQAbAB5AEMAbwBuAHQAaQBuAHUAZQAnAAoAJABjAD0AJABlAG4AdgA6AEIAQQBOAEkAWABfAFcATQBJAF8AQwBMAEEAUwBTADsAJAB3AD0AJABlAG4AdgA6AEIAQQBOAEkAWABfAFcATQBJAF8AVwBIAEUAUgBFADsAJABmAD0AJABlAG4AdgA6AEIAQQBOAEkAWABfAFcATQBJAF8ARgBNAFQAOwAkAG0APQAkAGUAbgB2ADoAQgBBAE4ASQBYAF8AVwBNAEkAXwBDAEEATABMAAoAJABwAGwAPQBAACgAKQA7AGkAZgAoACQAZQBuAHYAOgBCAEEATgBJAFgAXwBXAE0ASQBfAFAAUgBPAFAAUwApAHsAJABwAGwAPQAkAGUAbgB2ADoAQgBBAE4ASQBYAF8AVwBNAEkAXwBQAFIATwBQAFMAIAAtAHMAcABsAGkAdAAgACcALAAnAHwAPwB7ACQAXwB9AH0ACgB0AHIAeQB7AGkAZgAoACQAdwApAHsAJAByAD0AQAAoAEcAZQB0AC0AVwBtAGkATwBiAGoAZQBjAHQAIAAtAEMAbABhAHMAcwAgACQAYwAgAC0ARgBpAGwAdABlAHIAIAAkAHcAIAAtAEUAcgByAG8AcgBBAGMAdABpAG8AbgAgAFMAdABvAHAAKQB9AGUAbABzAGUAewAkAHIAPQBAACgARwBlAHQALQBXAG0AaQBPAGIAagBlAGMAdAAgAC0AQwBsAGEAcwBzACAAJABjACAALQBFAHIAcgBvAHIAQQBjAHQAaQBvAG4AIABTAHQAbwBwACkAfQB9AGMAYQB0AGMAaAB7AFsAQwBvAG4AcwBvAGwAZQBdADoAOgBFAHIAcgBvAHIALgBXAHIAaQB0AGUATABpAG4AZQAoACcARQBSAFIATwBSADoAJwApADsAWwBDAG8AbgBzAG8AbABlAF0AOgA6AEUAcgByAG8AcgAuAFcAcgBpAHQAZQBMAGkAbgBlACgAJwBEAGUAcwBjAHIAaQBwAHQAaQBvAG4AIAA9ACAAJwArACQAXwAuAEUAeABjAGUAcAB0AGkAbwBuAC4ATQBlAHMAcwBhAGcAZQApADsAZQB4AGkAdAAgADEAfQAKAGkAZgAoACQAbQApAHsACgAgACQAYQA9AEAAKAApADsAaQBmACgAJABlAG4AdgA6AEIAQQBOAEkAWABfAFcATQBJAF8AQQBSAEcAUwApAHsAJABhAD0AJABlAG4AdgA6AEIAQQBOAEkAWABfAFcATQBJAF8AQQBSAEcAUwAgAC0AcwBwAGwAaQB0ACAAJwBbAHwAXQAnAH0ACgAgACQAdABnAD0AJAByADsAaQBmACgAJAByAC4AQwBvAHUAbgB0ACAALQBlAHEAIAAwACAALQBvAHIAIAAkAG0AIAAtAGUAcQAgACcAYwByAGUAYQB0AGUAJwApAHsAJAB0AGcAPQBAACgAWwB3AG0AaQBjAGwAYQBzAHMAXQAkAGMAKQB9AAoAIABmAG8AcgBlAGEAYwBoACgAJABvACAAaQBuACAAJAB0AGcAKQB7AAoAIAAgAGkAZgAoACQAbwAgAC0AaQBzACAAWwBTAHkAcwB0AGUAbQAuAE0AYQBuAGEAZwBlAG0AZQBuAHQALgBNAGEAbgBhAGcAZQBtAGUAbgB0AEMAbABhAHMAcwBdACkAewAnAEUAeABlAGMAdQB0AGkAbgBnACAAKAAnACsAJABjACsAJwApAC0APgAnACsAJABtACsAJwAoACkAJwB9AGUAbABzAGUAewAnAEUAeABlAGMAdQB0AGkAbgBnACAAKAAnACsAJABvAC4AXwBfAFIARQBMAFAAQQBUAEgAKwAnACkALQA+ACcAKwAkAG0AKwAnACgAKQAnAH0ACgAgACAAdAByAHkAewAkAHAAPQAkAG8ALgBHAGUAdABNAGUAdABoAG8AZABQAGEAcgBhAG0AZQB0AGUAcgBzACgAJABtACkAOwAkAGkAPQAwADsAaQBmACgAJABwACkAewBmAG8AcgBlAGEAYwBoACgAJABxACAAaQBuACAAJABwAC4AUAByAG8AcABlAHIAdABpAGUAcwApAHsAaQBmACgAJABpACAALQBsAHQAIAAkAGEALgBDAG8AdQBuAHQAKQB7ACQAcABbACQAcQAuAE4AYQBtAGUAXQA9ACQAYQBbACQAaQBdAH0AOwAkAGkAKwArAH0AfQA7ACQAbwB1AHQAPQAkAG8ALgBJAG4AdgBvAGsAZQBNAGUAdABoAG8AZAAoACQAbQAsACQAcAAsACQAbgB1AGwAbAApAH0AYwBhAHQAYwBoAHsAJwBFAFIAUgBPAFIAOgAnADsAJwBEAGUAcwBjAHIAaQBwAHQAaQBvAG4AIAA9ACAAJwArACQAXwAuAEUAeABjAGUAcAB0AGkAbwBuAC4ATQBlAHMAcwBhAGcAZQA7AGMAbwBuAHQAaQBuAHUAZQB9AAoAIAAgACcATQBlAHQAaABvAGQAIABlAHgAZQBjAHUAdABpAG8AbgAgAHMAdQBjAGMAZQBzAHMAZgB1AGwALgAnADsAJwBPAHUAdAAgAFAAYQByAGEAbQBlAHQAZQByAHMAOgAnADsAJwBpAG4AcwB0AGEAbgBjAGUAIABvAGYAIABfAF8AUABBAFIAQQBNAEUAVABFAFIAUwAnADsAJwB7ACcACgAgACAAZgBvAHIAZQBhAGMAaAAoACQA"
@set ".wm.e=%.wm.e%cQAgAGkAbgAgACQAbwB1AHQALgBQAHIAbwBwAGUAcgB0AGkAZQBzACkAewAiAGAAdAAiACsAJABxAC4ATgBhAG0AZQArACcAIAA9ACAAJwArACQAcQAuAFYAYQBsAHUAZQArACcAOwAnAH0AOwAnAH0AOwAnAAoAIAB9AAoAIABlAHgAaQB0ACAAMAAKAH0ACgBpAGYAKAAkAHIALgBDAG8AdQBuAHQAIAAtAGUAcQAgADAAKQB7AFsAQwBvAG4AcwBvAGwAZQBdADoAOgBFAHIAcgBvAHIALgBXAHIAaQB0AGUATABpAG4AZQAoACcATgBvACAASQBuAHMAdABhAG4AYwBlACgAcwApACAAQQB2AGEAaQBsAGEAYgBsAGUALgAnACkAOwBlAHgAaQB0ACAAMAB9AAoAaQBmACgAJABwAGwALgBDAG8AdQBuAHQAIAAtAGUAcQAgADAAKQB7ACQAcABsAD0AQAAoACQAcgBbADAAXQAuAFAAcgBvAHAAZQByAHQAaQBlAHMAfAAlAHsAJABfAC4ATgBhAG0AZQB9ACkAfQAKACQAcABsAD0AQAAoACQAcABsAHwAJQB7ACQAbgA9ACQAXwA7ACQAeAA9ACQAcgBbADAAXQAuAFAAcgBvAHAAZQByAHQAaQBlAHMAfAA/AHsAJABfAC4ATgBhAG0AZQAgAC0AZQBxACAAJABuAH0AOwBpAGYAKAAkAHgAKQB7ACQAeAAuAE4AYQBtAGUAfQBlAGwAcwBlAHsAWwBDAG8AbgBzAG8AbABlAF0AOgA6AEUAcgByAG8AcgAuAFcAcgBpAHQAZQBMAGkAbgBlACgAJwBOAG8AZABlACAALQAgACcAKwAkAGUAbgB2ADoAQwBPAE0AUABVAFQARQBSAE4AQQBNAEUAKQA7AFsAQwBvAG4AcwBvAGwAZQBdADoAOgBFAHIAcgBvAHIALgBXAHIAaQB0AGUATABpAG4AZQAoACcARQBSAFIATwBSADoAJwApADsAWwBDAG8AbgBzAG8AbABlAF0AOgA6AEUAcgByAG8AcgAuAFcAcgBpAHQAZQBMAGkAbgBlACgAJwBEAGUAcwBjAHIAaQBwAHQAaQBvAG4AIAA9ACAASQBuAHYAYQBsAGkAZAAgAHEAdQBlAHIAeQAnACkAOwBlAHgAaQB0ACAAMQB9AH0AfABTAG8AcgB0AC0ATwBiAGoAZQBjAHQAKQAKAGYAdQBuAGMAdABpAG8AbgAgAFYAKAAkAG8ALAAkAG4AKQB7ACQAdgA9ACQAbwAuAFAAcgBvAHAAZQByAHQAaQBlAHMAWwAkAG4AXQAuAFYAYQBsAHUAZQA7AGkAZgAoACQAdgAgAC0AaQBzACAAWwBhAHIAcgBhAHkAXQApAHsAJwB7ACcAKwAoACgAJAB2AHwAJQB7ACcAIgAnACsAJABfACsAJwAiACcAfQApACAALQBqAG8AaQBuACAAJwAsACcAKQArACcAfQAnAH0AZQBsAHMAZQBpAGYAKAAkAHYAIAAtAGUAcQAgACQAbgB1AGwAbAApAHsAJwAnAH0AZQBsAHMAZQB7AFsAcwB0AHIAaQBuAGcAXQAkAHYAfQB9AAoAaQBmACgAJABmACAALQBlAHEAIAAnAGMAcwB2ACcAKQB7ACcAJwA7ACcATgBvAGQAZQAsACcAKwAoACQAcABsACAALQBqAG8AaQBuACAAJwAsACcAKQA7AGYAbwByAGUAYQBjAGgAKAAkAG8AIABpAG4AIAAkAHIAKQB7ACQAZQBuAHYAOgBDAE8ATQBQAFUAVABFAFIATgBBAE0ARQArACcALAAnACsAKAAoACQAcABsAHwAJQB7AFYAIAAkAG8AIAAkAF8AfQApACAALQBqAG8AaQBuACAAJwAsACcAKQB9ADsAZQB4AGkAdAAgADAAfQAKAGkAZgAoACQAZgAgAC0AZQBxACAAJwBsAGkAcwB0ACcAKQB7AGYAbwByAGUAYQBjAGgAKAAkAG8AIABpAG4AIAAkAHIAKQB7ACcAJwA7ACcAJwA7AGYAbwByAGUAYQBjAGgAKAAkAG4AIABpAG4AIAAkAHAAbAApAHsAJABuACsAJwA9ACcAKwAoAFYAIAAkAG8AIAAkAG4AKQB9AH0AOwAnACcAOwAnACcAOwBlAHgAaQB0ACAAMAB9AAoAJAB3AGQAPQBAAHsAfQA7AGYAbwByAGUAYQBjAGgAKAAkAG4AIABpAG4AIAAkAHAAbAApAHsAJAB3AGQAWwAkAG4AXQA9ACQAbgAuAEwAZQBuAGcAdABoADsAZgBvAHIAZQBhAGMAaAAoACQAbwAgAGkAbgAgACQAcgApAHsAJABsAD0AKABWACAAJABvACAAJABuACkALgBMAGUAbgBnAHQAaAA7AGkAZgAoACQAbAAgAC0AZwB0ACAAJAB3AGQAWwAkAG4AXQApAHsAJAB3AGQAWwAkAG4AXQA9ACQAbAB9AH0AfQAKACgAJABwAGwAfAAlAHsAJABfAC4AUABhAGQAUgBpAGcAaAB0ACgAJAB3AGQAWwAkAF8AXQArADIAKQB9ACkAIAAtAGoAbwBpAG4AIAAnACcACgBmAG8AcgBlAGEAYwBoACgAJABvACAAaQBuACAAJAByACkAewAoACQAcABsAHwAJQB7ACQAbgA9ACQAXwA7ACgAVgAgACQAbwAgACQAbgApAC4AUABhAGQAUgBpAGcAaAB0ACgAJAB3AGQAWwAkAG4AXQArADIAKQB9ACkAIAAtAGoAbwBpAG4AIAAnACcAfQAKACcAJwAKAA=="
@"%.wm.ps%" -NoProfile -NonInteractive -EncodedCommand %.wm.e%
@call :wm.rc
@for %%V in (CLASS WHERE PROPS FMT CALL ARGS) do @set "BANIX_WMI_%%V="
@goto main.end
  :main.fail
@echo(ERROR: class name expected after PATH.>&2
  :main.end
@call :wm.clean&@set "ERRORLEVEL=%.wm.rc%"&@set ".wm.rc="&@goto .std.err.out

@rem wm.rc(): N in env:.wm.rc
@rem   rememberExitCodeOfPowerShell()
:wm.rc
@set ".wm.rc=%ERRORLEVEL%"
@goto :eof

@rem wm.word(): S in env:.wm.w .wm.k
@rem   positionalWordAtIndex()
:wm.word
@set ".wm.w="&@set ".wm.k="
@call set ".wm.w=%%argv[%.wm.i%]%%"
@call set ".wm.k=%%argk[%.wm.i%]%%"
@goto :eof

@rem wm.isverb(): B in env:.wm.v
@rem   currentWordIsVerb()
:wm.isverb
@set ".wm.v="
@for %%V in (get list call) do @if /i "%%V" == "%.wm.w%" @set ".wm.v=1"
  @if NOT defined .wm.w (@set ".wm.v=1")
@goto :eof

@rem wm.wherePair(): S in env:.wm.where
@rem   rejoinNameEqualsValueSplitByCmd()
:wm.where.pair
  @if "%.wm.k%" == "q" (@set ".wm.where=%.wm.where%='%.wm.w%'") else (@set ".wm.where=%.wm.where%=%.wm.w%")
@goto :eof

@rem wm.alias(): S in env:.wm.cls
@rem   classOfWmicAlias(nameIn.wm.cls)
:wm.alias
  @if /i "%.wm.cls:~0,6%" == "Win32_" (@goto :eof)
  @if /i "%.wm.cls:~0,4%" == "CIM_" (@goto :eof)
@set ".wm.a=%.wm.cls%"&@set ".wm.cls="
@for %%A in (baseboard:BaseBoard bios:BIOS computersystem:ComputerSystem cpu:Processor csproduct:ComputerSystemProduct desktopmonitor:DesktopMonitor diskdrive:DiskDrive environment:Environment group:Group logicaldisk:LogicalDisk memorychip:PhysicalMemory nic:NetworkAdapter nicconfig:NetworkAdapterConfiguration os:OperatingSystem pagefile:PageFileUsage partition:DiskPartition printer:Printer process:Process product:Product qfe:QuickFixEngineering service:Service share:Share startup:StartupCommand sysaccount:SystemAccount timezone:TimeZone useraccount:UserAccount volume:Volume) do @for /f "tokens=1,2 delims=:" %%B in ("%%A") do @if /i "%%B" == "%.wm.a%" @set ".wm.cls=Win32_%%C"
@goto :eof

@rem wm.brief(): S in env:.wm.props
@rem   briefPropertiesOfClass()
:wm.brief
@set ".wm.props=,Caption,Name"
  @if /i "%.wm.cls%" == "Win32_OperatingSystem" (@set ".wm.props=,BuildNumber,Organization,RegisteredUser,SerialNumber,SystemDirectory,Version")
  @if /i "%.wm.cls%" == "Win32_Process" (@set ".wm.props=,HandleCount,Name,Priority,ProcessId,ThreadCount,WorkingSetSize")
  @if /i "%.wm.cls%" == "Win32_Service" (@set ".wm.props=,ExitCode,Name,ProcessId,StartMode,State,Status")
  @if /i "%.wm.cls%" == "Win32_LogicalDisk" (@set ".wm.props=,DeviceID,DriveType,FreeSpace,ProviderName,Size,VolumeName")
  @if /i "%.wm.cls%" == "Win32_UserAccount" (@set ".wm.props=,AccountType,Caption,Domain,FullName,Name,SID")
  @if /i "%.wm.cls%" == "Win32_QuickFixEngineering" (@set ".wm.props=,Caption,CSName,Description,FixComments,HotFixID,InstallDate,InstalledBy,InstalledOn,Name,ServicePackInEffect,Status")
@goto :eof

@rem wm.clean(): void
@rem   removeVariables()
:wm.clean
@for %%P in (argv[ argk[ .wm.) do @for /f "delims==" %%V in ('@set %%P 2^>NUL') do @set "%%V="
@set "argc="
@goto :eof

@rem argp.parse(args...): goto main
@rem   parseCommandLineArgumentsInCallerFrame(commandLine)
:.argp.parse
@set ".argp.src=%~f0"&@set ".argp.name=%~n0"&@set ".argp.cli="
  @if NOT exist "%~f0" (@for %%E in (.cmd .bat) do @if exist "%~f0%%E" @set ".argp.src=%~f0%%E")
  :.argp.parse.init
@call "%~dp0..\..\.balib\argp\argp.cmd" :.argp.begin
  @if defined .argp.err (@goto .argp.parse.fail)
  :.argp.parse.cap
@call "%~dp0..\..\.balib\argp\argp.cmd" :.argp.cap.pre
@(
  @echo on
  @for %%# in (%%#) do rem # %1 #
) >"%.argp.tmp%"
@call "%~dp0..\..\.balib\argp\argp.cmd" :.argp.cap.post
  @if defined .argp.end (@goto .argp.parse.run)
@shift /1
@goto .argp.parse.cap
  :.argp.parse.run
@call "%~dp0..\..\.balib\argp\argp.cmd" :.argp.step
  @if defined .argp.err (@goto .argp.parse.fail)
  @if defined .argp.done (@goto .argp.parse.done)
@call :%.argp.hit%
  @if defined .argp.halt (@set ".argp.halt="&@goto .std.err.out)
@goto .argp.parse.run
  :.argp.parse.done
  @if defined .argp.cli (@echo(argc=%argc%&@call "%~dp0..\..\.balib\argp\argp.cmd" :.argp.clean&@set "ERRORLEVEL=0"&@goto .std.err.out)
@call "%~dp0..\..\.balib\argp\argp.cmd" :.argp.clean
@goto main
  :.argp.parse.fail
@call "%~dp0..\..\.balib\argp\argp.cmd" :.argp.fail.out
@goto .std.err.out

@rem argp.next(): void
@rem   returnFromHandlerToParser()
:.argp.next
@goto :eof

@rem argp.stop(): void in env:.argp.halt
@rem   endProgramFromHandler()
:.argp.stop
@call "%~dp0..\..\.balib\argp\argp.cmd" :.argp.clean all
@set ".argp.halt=1"&@goto :eof

@rem argp.take(): goto .argp.ret
@rem   takeValueForHandler()
:.argp.take
@call "%~dp0..\..\.balib\argp\argp.cmd" :.argp.pop
@goto %.argp.ret%

@rem argp.peek(): goto .argp.ret
@rem   lookAtNextWordForHandler()
:.argp.peek
@call "%~dp0..\..\.balib\argp\argp.cmd" :.argp.look
@goto %.argp.ret%

@rem argp.need(): void in env:.argp.halt ERRORLEVEL
@rem   failForMissingValue()
:.argp.need
@call "%~dp0..\..\.balib\argp\argp.cmd" :.argp.need.err
  :.argp.fail
@call "%~dp0..\..\.balib\argp\argp.cmd" :.argp.fail.out
@set ".argp.halt=1"&@goto :eof

@rem std.errOut(): N in env:ERRORLEVEL
@rem   returnFrozenErrorLevel()
:.std.err.out
  @set "ERRORLEVEL="&@call "%WinDir%\System32\cmd.exe" /D /K @exit /B %ERRORLEVEL%
