@rem timeout([/T] timeout [/NOBREAK]): N in env:ERRORLEVEL
@rem   waitLikeVistaTimeout(seconds, noBreak)
:timeout
@set ".argp.win=1"&@set ".argp.prog=TIMEOUT"&@set ".argp.code=1"
@for %%V in (t nobreak) do @set ".to.%%V="
@goto .argp.parse

@rem arg: /?
:arg.help
@echo(
@echo TIMEOUT [/T] timeout [/NOBREAK]
@echo(
@echo Description:
@echo     This utility accepts a timeout parameter to wait for the specified
@echo     time period (in seconds) or until any key is pressed. It also
@echo     accepts a parameter to ignore the key press.
@echo(
@echo Parameter List:
@echo     /T        timeout       Specifies the number of seconds to wait.
@echo                             Valid range is -1 to 99999 seconds.
@echo(
@echo     /NOBREAK                Ignore key presses and wait specified time.
@echo(
@echo(    /?                      Displays this help message.
@echo(
@echo NOTE: A timeout value of -1 means to wait indefinitely for a key press.
@echo       cmd cannot watch the keyboard while it waits, so a positive
@echo       timeout always runs to the end; CTRL+C still breaks it.
@echo(
@echo Examples:
@echo     TIMEOUT /?
@echo     TIMEOUT /T 10
@echo     TIMEOUT /T 300 /NOBREAK
@echo     TIMEOUT /T -1
@call :to.clean&@goto .argp.stop

@rem arg: /T seconds
:arg[/t]
@set ".argp.ret=to.took"&@goto .argp.take
  :to.took
  @if defined .argp.end (@goto .argp.need)
@set ".to.t=%.argp.w%"
@goto .argp.next

@rem arg: /NOBREAK
:arg[/nobreak]
@set ".to.nobreak=1"&@goto .argp.next

@rem main(): N in env:ERRORLEVEL
@rem   validateAndWait()
:main
@set ".to.rc=1"
  @if NOT defined .to.t (@if "%argc%" == "1" (@set ".to.t=%argv[1]%"&@set "argc=0"))
  @if NOT "%argc%" == "0" (@echo(ERROR: Invalid syntax. Default option is not allowed more than '1' time^(s^).>&2&@echo(Type "TIMEOUT /?" for usage.>&2&@goto main.end)
  @if NOT defined .to.t (@echo(ERROR: Invalid syntax. Default option is not allowed more than '0' time^(s^).>&2&@echo(Type "TIMEOUT /?" for usage.>&2&@goto main.end)
@set ".to.z=#%.to.t%"
  @if "%.to.z:~1,1%" == "-" (@set ".to.z=#%.to.t:~1%")
@for %%C in (0 1 2 3 4 5 6 7 8 9) do @call set ".to.z=%%.to.z:%%C=%%"
  @if NOT "%.to.z%" == "#" (@goto main.range)
  @if "%.to.t%" == "#" (@goto main.range)
@set /a ".to.n=%.to.t%" 2>NUL
  @if NOT "%.to.n%" == "%.to.t%" (@goto main.range)
  @if %.to.n% LSS -1 (@goto main.range)
  @if %.to.n% GTR 99999 (@goto main.range)
@set ".to.rc=0"
  @if "%.to.n%" == "-1" (@goto main.forever)
  @if "%.to.n%" == "0" (@goto main.end)
@echo(
@echo(Waiting for %.to.n% seconds, press CTRL+C to quit ...
@set /a ".to.n+=1"
@call "%WinDir%\System32\ping.exe" -n %.to.n% 127.0.0.1 >NUL
@goto main.end
  :main.forever
@echo(
  @if defined .to.nobreak (@echo(Press CTRL+C to quit ...) else (@echo(Press any key to continue ...)
  @if defined .to.nobreak (@goto main.loop)
@call "%WinDir%\System32\xcopy.exe" /w /l "%~f0" "%~f0" >NUL 2>NUL
@goto main.end
  :main.loop
@call "%WinDir%\System32\ping.exe" -n 3600 127.0.0.1 >NUL
@goto main.loop
  :main.range
@echo(ERROR: Invalid value for timeout (/T) specified. Valid range is -1 to 99999.>&2
  :main.end
@call :to.clean&@set "ERRORLEVEL=%.to.rc%"&@set ".to.rc="&@goto .std.err.out

@rem to.clean(): void
@rem   removeVariables()
:to.clean
@for %%P in (argv[ argk[ .to.) do @for /f "delims==" %%V in ('@set %%P 2^>NUL') do @set "%%V="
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
