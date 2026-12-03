@rem choice([/C choices] [/N] [/CS] [/T timeout /D choice] [/M text]): N in env:ERRORLEVEL
@rem   askForOneKeyLikeVistaChoice(options)
:choice
@set ".argp.win=1"&@set ".argp.prog=CHOICE"&@set ".argp.code=255"
@for %%V in (c n cs t d m) do @set ".ch.%%V="
@goto .argp.parse

@rem arg: /?
:arg.help
@echo(
@echo CHOICE [/C choices] [/N] [/CS] [/T timeout /D choice] [/M text]
@echo(
@echo Description:
@echo     This tool allows users to select one item from a list
@echo     of choices and returns the index of the selected choice.
@echo(
@echo Parameter List:
@echo    /C    choices       Specifies the list of choices to be created.
@echo                        Default list is "YN".
@echo(
@echo    /N                  Hides the list of choices in the prompt.
@echo                        The message before the prompt is displayed
@echo                        and the choices are still enabled.
@echo(
@echo    /CS                 Enables case-sensitive choices to be selected.
@echo                        By default, the utility is case-insensitive.
@echo(
@echo    /T    timeout       The number of seconds to pause before a default
@echo                        choice is made. Acceptable values are from 0 to
@echo                        9999. Needs the native choice.exe; without it
@echo                        the tool waits for a key.
@echo(
@echo    /D    choice        Specifies the default choice after nnnn seconds.
@echo                        Character must be in the set of choices specified
@echo                        by /C option and must also specify nnnn with /T.
@echo(
@echo    /M    text          Specifies the message to be displayed before
@echo                        the prompt. If not specified, the utility
@echo                        displays only a prompt.
@echo(
@echo(   /?                  Displays this help message.
@echo(
@echo    NOTE:
@echo    The ERRORLEVEL environment variable is set to the index of the
@echo    key that was selected from the set of choices. The first choice
@echo    listed returns a value of 1, the second a value of 2, and so on.
@echo    If no key can be read, an ERRORLEVEL value of 255 is returned.
@echo    One key is read without Enter through xcopy /W, so it works on
@echo    Windows XP as well.
@call :ch.clean&@goto .argp.stop

@rem arg: options with a value
:arg[/c]
@set ".ch.want=c"&@goto ch.take
:arg[/t]
@set ".ch.want=t"&@goto ch.take
:arg[/d]
@set ".ch.want=d"&@goto ch.take
:arg[/m]
@set ".ch.want=m"&@goto ch.take
  :ch.take
@set ".argp.ret=ch.took"&@goto .argp.take
  :ch.took
  @if defined .argp.end (@goto .argp.need)
@set ".ch.%.ch.want%="
  @if defined .argp.w (@set ".ch.t0=%.argp.w:{q}=%")
  @if defined .argp.w (@call set ".ch.%.ch.want%=%%.ch.t0%%")
@goto .argp.next

@rem arg: flags
:arg[/n]
@set ".ch.n=1"&@goto .argp.next
:arg[/cs]
@set ".ch.cs=1"&@goto .argp.next

@rem main(): N in env:ERRORLEVEL
@rem   validatePromptAndReadKey()
:main
@set ".ch.rc=255"&@set ".ch.err="
  @if NOT "%argc%" == "0" (@for /f "tokens=1* delims==" %%A in ('@set argv[1] 2^>NUL') do @if "%%A" == "argv[1]" @set ".ch.err=Invalid argument/option - '%%B'.")
  @if defined .ch.err (@goto main.fail)
  @if NOT defined .ch.c (@set ".ch.c=YN")
  @if NOT defined .ch.cs (@for %%L in (A B C D E F G H I J K L M N O P Q R S T U V W X Y Z) do @call set ".ch.c=%%.ch.c:%%L=%%L%%")
  @if defined .ch.d (@if NOT defined .ch.t (@set ".ch.err=Invalid syntax. /D can only be specified when /T is specified."&@goto main.fail))
  @if defined .ch.t (@if NOT defined .ch.d (@set ".ch.err=Invalid syntax. Default choice not specified in /D."&@goto main.fail))
  @if defined .ch.t (@call :ch.number)
  @if defined .ch.err (@goto main.fail)
@call :ch.list
  @if defined .ch.err (@goto main.fail)
  @if defined .ch.d (@set ".ch.k=%.ch.d%"&@call :ch.index)
  @if defined .ch.d (@if "%.ch.i%" == "0" (@set ".ch.err=Invalid syntax. The default choice is not one of the set of choices specified."&@goto main.fail))
  @if defined .ch.t (@if exist "%WinDir%\System32\choice.exe" (@goto main.native))
  @if defined .ch.t (@echo(WARNING: timeout needs choice.exe; waiting for a key.>&2)
@set ".ch.p=%.ch.m%"
  @if NOT defined .ch.n (@if defined .ch.p (@set ".ch.p=%.ch.p% [%.ch.show%]?") else (@set ".ch.p=[%.ch.show%]?"))
@call :ch.base
  :main.read
  @if defined .ch.p (@<NUL set /p ".ch.z=%.ch.p%")
@set ".ch.k="
@for /f "delims=" %%K in ('@call "%WinDir%\System32\xcopy.exe" /w /l "%~f0" "%~f0" 2^>NUL') do @if NOT defined .ch.k @set ".ch.k=%%K"
  @if "%.ch.k%" == "%.ch.base%" (@echo(&@goto main.end)
  @if NOT defined .ch.k (@echo(&@goto main.end)
@set ".ch.k=%.ch.k:~-1%"
@call :ch.index
  @if "%.ch.i%" == "0" (@echo(&@goto main.read)
@echo(%.ch.sel%
@set ".ch.rc=%.ch.i%"
@goto main.end
  :main.native
@set ".ch.x=/C "%.ch.c%" /T %.ch.t% /D "%.ch.d%""
  @if defined .ch.n (@set ".ch.x=%.ch.x% /N")
  @if defined .ch.cs (@set ".ch.x=%.ch.x% /CS")
  @if defined .ch.m (@call "%WinDir%\System32\choice.exe" %.ch.x% /M "%.ch.m%") else (@call "%WinDir%\System32\choice.exe" %.ch.x%)
@call :ch.rc
@goto main.end
  :main.fail
@echo(ERROR: %.ch.err%>&2
@echo(Type "CHOICE /?" for usage.>&2
  :main.end
@call :ch.clean&@set "ERRORLEVEL=%.ch.rc%"&@set ".ch.rc="&@goto .std.err.out

@rem ch.rc(): N in env:.ch.rc
@rem   rememberExitCodeOfNativeChoice()
:ch.rc
@set ".ch.rc=%ERRORLEVEL%"
@goto :eof

@rem ch.number(): S in env:.ch.err
@rem   checkTimeoutRange()
:ch.number
@set ".ch.z=#%.ch.t%"
@for %%C in (0 1 2 3 4 5 6 7 8 9) do @call set ".ch.z=%%.ch.z:%%C=%%"
  @if NOT "%.ch.z%" == "#" (@set ".ch.err=Invalid syntax. Value for /T must be in the range 0 to 9999."&@goto :eof)
  @if NOT "%.ch.t:~4%" == "" (@set ".ch.err=Invalid syntax. Value for /T must be in the range 0 to 9999.")
@goto :eof

@rem ch.list(): S in env:.ch.show .ch.err
@rem   buildBracketListAndRejectDuplicates()
:ch.list
@set ".ch.show="&@set ".ch.j=0"&@set ".ch.seen=#"
  :ch.list.loop
@call set ".ch.x=%%.ch.c:~%.ch.j%,1%%"
  @if NOT defined .ch.x (@goto ch.list.done)
  @if defined .ch.cs (@call :ch.dup.cs) else (@call :ch.dup)
  @if defined .ch.err (@goto :eof)
@set ".ch.seen=%.ch.seen%%.ch.x%#"
@set ".ch.show=%.ch.show%,%.ch.x%"
@set /a ".ch.j+=1"
@goto ch.list.loop
  :ch.list.done
@set ".ch.show=%.ch.show:~1%"
@goto :eof
  :ch.dup
@call set ".ch.z=%%.ch.seen:#%.ch.x%#=%%"
  @if NOT "%.ch.z%" == "%.ch.seen%" (@set ".ch.err=Duplicate choices are not allowed.")
@goto :eof
  :ch.dup.cs
@for %%S in ("%.ch.seen:#=" "%") do @if "%%~S" == "%.ch.x%" @set ".ch.err=Duplicate choices are not allowed."
@goto :eof

@rem ch.index(): N in env:.ch.i  S in env:.ch.sel
@rem   positionOfKeyInChoices(keyIn.ch.k)
:ch.index
@set ".ch.i=0"&@set ".ch.j=0"&@set ".ch.sel="
  :ch.index.loop
@call set ".ch.x=%%.ch.c:~%.ch.j%,1%%"
  @if NOT defined .ch.x (@goto :eof)
@set /a ".ch.j+=1"
  @if defined .ch.cs (@if "%.ch.x%" == "%.ch.k%" (@set ".ch.i=%.ch.j%"&@set ".ch.sel=%.ch.x%"&@goto :eof))
  @if NOT defined .ch.cs (@if /i "%.ch.x%" == "%.ch.k%" (@set ".ch.i=%.ch.j%"&@set ".ch.sel=%.ch.x%"&@goto :eof))
@goto ch.index.loop

@rem ch.base(): S in env:.ch.base
@rem   promptTextOfXcopyWithoutKey()
:ch.base
@set ".ch.base="
@for /f "delims=" %%K in ('@call "%WinDir%\System32\xcopy.exe" /w /l "%~f0" "%~f0" ^<NUL 2^>NUL') do @if NOT defined .ch.base @set ".ch.base=%%K"
@goto :eof

@rem ch.clean(): void
@rem   removeVariables()
:ch.clean
@for %%P in (argv[ argk[ .ch.) do @for /f "delims==" %%V in ('@set %%P 2^>NUL') do @set "%%V="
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
