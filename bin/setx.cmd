@rem setx(var value [/M] | var /K regpath [/M]): N in env:ERRORLEVEL
@rem   storePermanentVariableLikeVistaSetx(name, value, machine)
:setx
@set ".argp.win=1"&@set ".argp.prog=SETX"&@set ".argp.code=1"
@for %%V in (m k) do @set ".sx.%%V="
@goto .argp.parse

@rem arg: /?
:arg.help
@echo(
@echo SetX has three ways of working:
@echo(
@echo Syntax 1:
@echo     SETX var value [/M]
@echo(
@echo Syntax 2:
@echo     SETX var /K registry_path [/M]
@echo(
@echo Syntax 3:
@echo     SETX /F file {var {/A x,y ^| /R x,y string}[/M] ^| /X} [/D delimiters]
@echo     (not available in this implementation)
@echo(
@echo Description:
@echo     Creates or modifies environment variables in the user or system
@echo     environment. Can set variables based on arguments or regkeys.
@echo     The new value is seen by programs started afterwards; running
@echo     programs are told about the change through PowerShell when it
@echo     is present.
@echo(
@echo Parameter List:
@echo     var                 Specifies the environment variable to set.
@echo(
@echo     value               Specifies a value to be assigned to the
@echo                         environment variable.
@echo(
@echo     /K    registry      Specifies that the variable is set based
@echo                         on information from a registry key.
@echo                         Path should be specified in the format of
@echo                         hive\key\...\value. For example,
@echo                         HKEY_LOCAL_MACHINE\System\CurrentControlSet\
@echo                         Control\TimeZoneInformation\StandardName.
@echo(
@echo     /M                  Specifies that the variable should be set in
@echo                         the system wide (HKEY_LOCAL_MACHINE)
@echo                         environment. The default is to set the
@echo                         variable under the HKEY_CURRENT_USER
@echo                         environment.
@echo(
@echo(    /?                  Displays this help message.
@echo(
@echo NOTE: 1) SETX writes variables to the master environment in the registry.
@echo(
@echo       2) On a local system, variables created or modified by this tool
@echo          will be available in future command windows but not in the
@echo          current CMD.exe command window.
@echo(
@echo       3) Values longer than 1024 characters are truncated.
@echo(
@echo Examples:
@echo     SETX MACHINE COMPAQ
@echo     SETX MACHINE "COMPAQ COMPUTER" /M
@echo     SETX MYPATH "%%PATH%%"
@echo     SETX TZONE /K HKEY_LOCAL_MACHINE\System\CurrentControlSet\Control\TimeZoneInformation\StandardName
@call :sx.clean&@goto .argp.stop

@rem arg: /M
:arg[/m]
@set ".sx.m=1"&@goto .argp.next

@rem arg: /K registry_path
:arg[/k]
@set ".argp.ret=sx.k.got"&@goto .argp.take
  :sx.k.got
  @if defined .argp.end (@goto .argp.need)
@set ".sx.k="
  @if defined .argp.w (@set ".sx.k=%.argp.w:{q}=%")
@goto .argp.next

@rem arg: unsupported syntax 3 and remote switches
:arg[/f][/a][/r][/d][/x][/s][/u][/p]
@set ".argp.err=Option '%.argp.o%' is not supported by this implementation."&@call :sx.clean&@goto .argp.fail

@rem main(): N in env:ERRORLEVEL
@rem   validateReadAndStore()
:main
@set ".sx.rc=1"
  @if "%argc%" == "0" (@set ".sx.err=Invalid syntax."&@goto main.fail)
  @if defined .sx.k (@if NOT "%argc%" == "1" (@set ".sx.err=Invalid syntax."&@goto main.fail))
  @if NOT defined .sx.k (@if NOT "%argc%" == "2" (@set ".sx.err=Invalid syntax."&@if %argc% GTR 2 (@goto main.extra) else (@goto main.fail)))
@set ".sx.var=%argv[1]%"
  @if NOT defined .sx.var (@set ".sx.err=Invalid syntax."&@goto main.fail)
@set ".sx.val="
  @if NOT defined .sx.k (@set ".sx.val=%argv[2]%")
  @if defined .sx.k (@call :sx.regread)
  @if defined .sx.err (@goto main.fail)
  @if defined .sx.k (@echo(Extracted value is: %.sx.val%)
@set ".sx.t=#%.sx.val%"
  @if NOT "%.sx.t:~1025%" == "" (@set ".sx.t=%.sx.t:~0,1025%"&@echo(WARNING: The data being saved is truncated to 1024 characters.)
@set ".sx.hive=HKCU\Environment"
  @if defined .sx.m (@set ".sx.hive=HKLM\SYSTEM\CurrentControlSet\Control\Session Manager\Environment")
@set ".sx.type=REG_SZ"
@for /f "delims=%%" %%A in ("%.sx.t%") do @if NOT "%%A" == "%.sx.t%" @set ".sx.type=REG_EXPAND_SZ"
@set ".sx.d=%.sx.t:~1%"
  @if defined .sx.d (@set .sx.d=%.sx.d:"=\"%)
  @if "%.sx.t:~-1%" == "\" (@set ".sx.d=%.sx.d%\")
  @if defined BANIX_DRYRUN (@echo(+ reg add "%.sx.hive%" /v "%.sx.var%" /t %.sx.type% /d "%.sx.d%" /f&@goto main.ok)
@call "%WinDir%\System32\reg.exe" add "%.sx.hive%" /v "%.sx.var%" /t %.sx.type% /d "%.sx.d%" /f >NUL 2>NUL
  @if errorlevel 1 (@set ".sx.err=Access to the registry path is denied."&@goto main.fail)
@call :sx.broadcast
  :main.ok
@echo(
@echo(SUCCESS: Specified value was saved.
@set ".sx.rc=0"&@goto main.end
  :main.extra
@for /f "tokens=1* delims==" %%A in ('@set argv[3] 2^>NUL') do @if "%%A" == "argv[3]" @set ".sx.err=Invalid argument/option - '%%B'."
  :main.fail
@echo(ERROR: %.sx.err%>&2
@echo(Type "SETX /?" for usage.>&2
  :main.end
@call :sx.clean&@set "ERRORLEVEL=%.sx.rc%"&@set ".sx.rc="&@goto .std.err.out

@rem sx.regread(): S in env:.sx.val .sx.err
@rem   valueOfRegistryPath(pathIn.sx.k)
:sx.regread
@set ".sx.key=%.sx.k%"&@set ".sx.name="
  :sx.regread.split
  @if "%.sx.key:~-1%" == "\" (@goto sx.regread.query)
@set ".sx.name=%.sx.key:~-1%%.sx.name%"&@set ".sx.key=%.sx.key:~0,-1%"
  @if defined .sx.key (@goto sx.regread.split)
@set ".sx.err=Invalid key path."&@goto :eof
  :sx.regread.query
@set ".sx.key=%.sx.key:~0,-1%"
@set ".sx.val="&@set ".sx.found="
@for /f "tokens=1,2*" %%A in ('@call "%WinDir%\System32\reg.exe" query "%.sx.key%" /v "%.sx.name%" 2^>NUL') do @if /i "%%A" == "%.sx.name%" @set ".sx.found=1"&@set ".sx.val=%%C"
  @if NOT defined .sx.found (@set ".sx.err=The registry path specified cannot be found.")
@goto :eof

@rem sx.broadcast(): void
@rem   tellRunningProgramsThatEnvironmentChanged()
:sx.broadcast
@set ".sx.ps=%WinDir%\System32\WindowsPowerShell\v1.0\powershell.exe"
  @if NOT exist "%.sx.ps%" (@echo(INFO: running programs were not notified; they see the value after the next logon.>&2&@goto :eof)
@for /f "delims=" %%R in ('""%.sx.ps%" -NoProfile -NonInteractive -EncodedCommand JABQAHIAbwBnAHIAZQBzAHMAUAByAGUAZgBlAHIAZQBuAGMAZQA9ACcAUwBpAGwAZQBuAHQAbAB5AEMAbwBuAHQAaQBuAHUAZQAnAAoAQQBkAGQALQBUAHkAcABlACAALQBOAGEAbQBlAHMAcABhAGMAZQAgAEIAYQBuAGkAeAAgAC0ATgBhAG0AZQAgAFcAaQBuACAALQBNAGUAbQBiAGUAcgBEAGUAZgBpAG4AaQB0AGkAbwBuACAAJwBbAEQAbABsAEkAbQBwAG8AcgB0ACgAIgB1AHMAZQByADMAMgAuAGQAbABsACIALABDAGgAYQByAFMAZQB0AD0AQwBoAGEAcgBTAGUAdAAuAFUAbgBpAGMAbwBkAGUAKQBdAHAAdQBiAGwAaQBjACAAcwB0AGEAdABpAGMAIABlAHgAdABlAHIAbgAgAEkAbgB0AFAAdAByACAAUwBlAG4AZABNAGUAcwBzAGEAZwBlAFQAaQBtAGUAbwB1AHQAKABJAG4AdABQAHQAcgAgAGgALAB1AGkAbgB0ACAAbQAsAFUASQBuAHQAUAB0AHIAIAB3ACwAcwB0AHIAaQBuAGcAIABsACwAdQBpAG4AdAAgAGYALAB1AGkAbgB0ACAAdAAsAG8AdQB0ACAAVQBJAG4AdABQAHQAcgAgAHIAKQA7ACcACgAkAHIAPQBbAFUASQBuAHQAUAB0AHIAXQA6ADoAWgBlAHIAbwAKAFsAdgBvAGkAZABdAFsAQgBhAG4AaQB4AC4AVwBpAG4AXQA6ADoAUwBlAG4AZABNAGUAcwBzAGEAZwBlAFQAaQBtAGUAbwB1AHQAKABbAEkAbgB0AFAAdAByAF0AMAB4AGYAZgBmAGYALAAwAHgAMQBBACwAWwBVAEkAbgB0AFAAdAByAF0AOgA6AFoAZQByAG8ALAAnAEUAbgB2AGkAcgBvAG4AbQBlAG4AdAAnACwAMgAsADUAMAAwADAALABbAHIAZQBmAF0AJAByACkACgAnAG8AawAnAAoA" 2^>NUL') do @set ".sx.ok=%%R"
@goto :eof

@rem sx.clean(): void
@rem   removeVariables()
:sx.clean
@for %%P in (argv[ argk[ .sx.) do @for /f "delims==" %%V in ('@set %%P 2^>NUL') do @set "%%V="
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
