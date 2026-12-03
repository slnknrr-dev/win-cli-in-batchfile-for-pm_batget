@rem forfiles([/P path] [/M mask] [/S] [/C command] [/D [+|-]date|days]): N in env:ERRORLEVEL
@rem   runCommandForEachFileLikeServer2003Forfiles(options)
:forfiles
@set ".argp.win=1"&@set ".argp.prog=FORFILES"&@set ".argp.code=1"
@for %%V in (p m s c d) do @set ".ff.%%V="
@goto .argp.parse

@rem arg: /?
:arg.help
@echo(
@echo FORFILES [/P pathname] [/M searchmask] [/S]
@echo          [/C command] [/D [+ ^| -] {date ^| dd}]
@echo(
@echo Description:
@echo     Selects a file (or set of files) and executes a
@echo     command on that file. This is helpful for batch jobs.
@echo(
@echo Parameter List:
@echo     /P    pathname      Indicates the path to start searching.
@echo                         The default folder is the current working
@echo                         directory (.).
@echo(
@echo     /M    searchmask    Searches files according to a searchmask.
@echo                         The default searchmask is '*' .
@echo(
@echo     /S                  Instructs forfiles to recurse into
@echo                         subdirectories. Like "DIR /S".
@echo(
@echo     /C    command       Indicates the command to execute for each file.
@echo                         Command strings should be wrapped in double
@echo                         quotes.
@echo(
@echo                         The default command is "cmd /c echo @file".
@echo(
@echo                         The following variables can be used in the
@echo                         command string:
@echo                         @file    - returns the name of the file.
@echo                         @fname   - returns the file name without
@echo                                    extension.
@echo                         @ext     - returns only the extension of the
@echo                                    file.
@echo                         @path    - returns the full path of the file.
@echo                         @relpath - returns the relative path of the
@echo                                    file.
@echo                         @isdir   - returns "TRUE" if a file type is
@echo                                    a directory, and "FALSE" for files.
@echo                         @fsize   - returns the size of the file in
@echo                                    bytes.
@echo                         @fdate   - returns the last modified date of the
@echo                                    file.
@echo                         @ftime   - returns the last modified time of the
@echo                                    file.
@echo(
@echo                         Hexadecimal characters such as 0x09 are not
@echo                         translated by this implementation.
@echo(
@echo     /D    date          Selects files with a last modified date greater
@echo                         than or equal to (+), or less than or equal to
@echo                         (-), the specified date using the short date
@echo                         format of the system. Alternatively, it can
@echo                         be a number of days in the range 0 - 32768.
@echo                         "+" is taken as default sign if not specified.
@echo(
@echo(    /?                  Displays this help message.
@echo(
@echo Examples:
@echo     FORFILES /?
@echo     FORFILES
@echo     FORFILES /P C:\WINDOWS /S /M DNS*.*
@echo     FORFILES /S /M *.txt /C "cmd /c type @file | more"
@echo     FORFILES /P C:\ /S /M *.bat
@echo     FORFILES /D -30 /M *.exe
@echo              /C "cmd /c echo @path 0x09 was changed 30 days ago"
@echo     FORFILES /M *.exe /D +1
@call :ff.clean&@goto .argp.stop

@rem arg: options with a value
:arg[/p]
@set ".ff.want=p"&@goto ff.take
:arg[/m]
@set ".ff.want=m"&@goto ff.take
:arg[/c]
@set ".ff.want=c"&@goto ff.take
:arg[/d]
@set ".ff.want=d"&@goto ff.take
  :ff.take
@set ".argp.ret=ff.took"&@goto .argp.take
  :ff.took
  @if defined .argp.end (@goto .argp.need)
@set ".ff.%.ff.want%="
  @if defined .argp.w (@set .ff.%.ff.want%=%.argp.e%)
  @if "%.ff.want%" == "c" (@goto .argp.next)
  @if defined .argp.w (@set ".ff.t=%.argp.w:{q}=%")
  @if defined .argp.w (@call set ".ff.%.ff.want%=%%.ff.t%%")
@goto .argp.next

@rem arg: /S
:arg[/s]
@set ".ff.s=1"&@goto .argp.next

@rem main(): N in env:ERRORLEVEL
@rem   selectFilesAndRunCommand()
:main
@set ".ff.rc=1"
  @if NOT "%argc%" == "0" (@for /f "tokens=1* delims==" %%A in ('@set argv[1] 2^>NUL') do @if "%%A" == "argv[1]" @echo(ERROR: Invalid argument/option - '%%B'.>&2&@echo(Type "FORFILES /?" for usage.>&2)
  @if NOT "%argc%" == "0" (@goto main.end)
  @if NOT defined .ff.p (@set ".ff.p=.")
  @if NOT defined .ff.m (@set ".ff.m=*")
  @if NOT defined .ff.c (@set ".ff.c=cmd /c echo @file")
  @if NOT exist "%.ff.p%\" (@echo(ERROR: The directory name is invalid.>&2&@goto main.end)
@for %%D in ("%.ff.p%\.") do @set ".ff.root=%%~fD"
  @if "%.ff.root:~-1%" == "\" (@set ".ff.root=%.ff.root:~0,-1%")
@call :ff.date
  @if defined .ff.err (@echo(ERROR: %.ff.err%>&2&@goto main.end)
@set ".ff.hit="
  @if defined .ff.s (@for /f "delims=" %%F in ('@dir /b /s /a "%.ff.root%\%.ff.m%" 2^>NUL') do @call :ff.one "%%F")
  @if NOT defined .ff.s (@for /f "delims=" %%F in ('@dir /b /a "%.ff.root%\%.ff.m%" 2^>NUL') do @call :ff.one "%.ff.root%\%%F")
  @if NOT defined .ff.hit (@echo(ERROR: No files found with the specified search criteria.>&2&@goto main.end)
@set ".ff.rc=0"
  :main.end
@call :ff.clean&@set "ERRORLEVEL=%.ff.rc%"&@set ".ff.rc="&@goto .std.err.out

@rem ff.date(): S in env:.ff.lim .ff.sign .ff.err
@rem   parseDateFilter(valueIn.ff.d)
:ff.date
@set ".ff.lim="&@set ".ff.sign=+"&@set ".ff.err="
  @if NOT defined .ff.d (@goto :eof)
@set ".ff.v=%.ff.d%"
  @if "%.ff.v:~0,1%" == "+" (@set ".ff.v=%.ff.v:~1%")
  @if "%.ff.v:~0,1%" == "-" (@set ".ff.sign=-"&@set ".ff.v=%.ff.v:~1%")
@set ".ff.t=#%.ff.v%"
@for %%C in (0 1 2 3 4 5 6 7 8 9) do @call set ".ff.t=%%.ff.t:%%C=%%"
@call "%~dp0..\..\.balib\dt\dt.cmd" :.dt.now
  @if "%.ff.t%" == "#" (@set /a ".ff.lim=%.dt.n%%.ff.sign%%.ff.v%"&@goto :eof)
@call "%~dp0..\..\.balib\dt\dt.cmd" :.dt.iso "%.ff.v%"
  @if NOT defined .dt.iso (@set ".ff.err=Invalid date specified for /D."&@goto :eof)
@call "%~dp0..\..\.balib\dt\dt.cmd" :.dt.jdn "%.dt.iso%"
@set ".ff.lim=%.dt.n%"
@goto :eof

@rem ff.one(path): void
@rem   filterOneEntryAndRunCommand(fullPath)
:ff.one
  @if NOT defined .ff.lim (@goto ff.one.run)
@for %%F in ("%~1") do @set ".ff.ft=%%~tF"
@call "%~dp0..\..\.balib\dt\dt.cmd" :.dt.iso "%.ff.ft%"
@call "%~dp0..\..\.balib\dt\dt.cmd" :.dt.jdn "%.dt.iso%"
  @if "%.ff.sign%" == "+" (@if %.dt.n% LSS %.ff.lim% (@goto :eof))
  @if "%.ff.sign%" == "-" (@if %.dt.n% GTR %.ff.lim% (@goto :eof))
  :ff.one.run
  @if NOT defined .ff.hit (@echo()
@set ".ff.hit=1"
@for %%F in ("%~1") do @set ".ff.vfile="%%~nxF""&@set ".ff.vname="%%~nF""&@set ".ff.vpath="%%~fF""&@set ".ff.vsize=%%~zF"&@set ".ff.vt=%%~tF"&@set ".ff.vdir=%%~dpF"&@set ".ff.vx=%%~xF"
@set ".ff.vext="""
  @if defined .ff.vx (@set .ff.vext="%.ff.vx:~1%")
@set ".ff.visdir=FALSE"
  @if exist "%~1\" (@set ".ff.visdir=TRUE"&@set ".ff.vsize=0")
@for /f "tokens=1,*" %%A in ("%.ff.vt%") do @set ".ff.vdate=%%A"&@set ".ff.vtime=%%B:00"
@set ".ff.vrel=%~1"
@call set ".ff.vrel=%%.ff.vrel:%.ff.root%=%%"
@set .ff.vrel=".%.ff.vrel%"
@set ".ff.x=%.ff.c%"
@call set ".ff.x=%%.ff.x:@relpath=%.ff.vrel%%%"
@call set ".ff.x=%%.ff.x:@path=%.ff.vpath%%%"
@call set ".ff.x=%%.ff.x:@fname=%.ff.vname%%%"
@call set ".ff.x=%%.ff.x:@file=%.ff.vfile%%%"
@call set ".ff.x=%%.ff.x:@ext=%.ff.vext%%%"
@call set ".ff.x=%%.ff.x:@isdir=%.ff.visdir%%%"
@call set ".ff.x=%%.ff.x:@fsize=%.ff.vsize%%%"
@call set ".ff.x=%%.ff.x:@fdate=%.ff.vdate%%%"
@call set ".ff.x=%%.ff.x:@ftime=%.ff.vtime%%%"
@pushd "%.ff.vdir%"
@%.ff.x%
@popd
@goto :eof

@rem ff.clean(): void
@rem   removeVariables()
:ff.clean
@for %%P in (argv[ argk[ .ff. .dt.) do @for /f "delims==" %%V in ('@set %%P 2^>NUL') do @set "%%V="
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
