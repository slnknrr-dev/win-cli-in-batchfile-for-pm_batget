@rem where([/R dir] [/Q] [/F] [/T] pattern...): N in env:ERRORLEVEL
@rem   locateFilesLikeServer2003Where(options, patterns)
:where
@set ".argp.win=1"&@set ".argp.prog=WHERE"&@set ".argp.code=2"
@for %%V in (rdir quiet quote time) do @set ".wh.%%V="
@goto .argp.parse

@rem arg: /?
:arg.help
@echo(
@echo WHERE [/R dir] [/Q] [/F] [/T] pattern...
@echo(
@echo Description:
@echo     Displays the location of files that match the search pattern.
@echo     By default, the search is done along the current directory and
@echo     in the paths specified by the PATH environment variable.
@echo(
@echo Parameter List:
@echo     /R       Recursively searches and displays the files that match the
@echo              given pattern starting from the specified directory.
@echo(
@echo     /Q       Returns only the exit code, without displaying the list
@echo              of matched files. (Quiet mode)
@echo(
@echo     /F       Displays the matched filename in double quotes.
@echo(
@echo     /T       Displays the file size, last modified date and time for all
@echo              matched files.
@echo(
@echo     pattern  Specifies the search pattern for the files to match.
@echo              Wildcards * and ? can be used in the pattern. The
@echo              "$env:pattern" and "path:pattern" formats can also be
@echo              specified, where "env" is an environment variable and
@echo              the search is done in the specified paths of the "env"
@echo              environment variable. These formats should not be used
@echo              with /R. The search is also done by appending the
@echo              extensions of the PATHEXT variable to the pattern.
@echo(
@echo(     /?      Displays this help message.
@echo(
@echo   NOTE: The tool returns an error level of 0 if the search is
@echo         successful, of 1 if the search is unsuccessful and
@echo         of 2 for failures or errors.
@echo(
@echo Examples:
@echo     WHERE /?
@echo     WHERE myfilename1 myfile????.*
@echo     WHERE $windir:*.*
@echo     WHERE /R c:\windows *.exe *.dll *.bat
@echo     WHERE /Q ??INST*.*
@echo     WHERE "c:\windows;c:\windows\system32:*.dll"
@echo     WHERE /F /T *.dll
@call :wh.clean&@goto .argp.stop

@rem arg: /R dir
:arg[/r]
@set ".argp.ret=wh.r.got"&@goto .argp.take
  :wh.r.got
  @if defined .argp.end (@goto .argp.need)
@set ".wh.rdir="
  @if defined .argp.w (@set ".wh.rdir=%.argp.w:{q}=%")
@goto .argp.next

@rem arg: flags
:arg[/q]
@set ".wh.quiet=1"&@goto .argp.next
:arg[/f]
@set ".wh.quote=1"&@goto .argp.next
:arg[/t]
@set ".wh.time=1"&@goto .argp.next

@rem main(): N in env:ERRORLEVEL
@rem   searchEveryPattern()
:main
@set ".wh.rc=2"
  @if "%argc%" == "0" (@set ".wh.err=Invalid syntax. Search pattern(s) must be specified."&@goto main.fail)
  @if defined .wh.rdir (@if NOT exist "%.wh.rdir%\" (@set ".wh.err=The system cannot find the path specified."&@goto main.fail))
  @if defined .wh.rdir (@for %%D in ("%.wh.rdir%\.") do @set ".wh.rdir=%%~fD")
@set ".wh.rc=0"&@set ".wh.i=0"
  :main.next
@set /a ".wh.i+=1"
  @if %.wh.i% GTR %argc% (@goto main.done)
@call set ".wh.p=%%argv[%.wh.i%]%%"
@call :wh.pattern
  @if defined .wh.err (@set ".wh.rc=2"&@goto main.fail)
  @if NOT defined .wh.hit (@if "%.wh.rc%" == "0" (@set ".wh.rc=1"))
@goto main.next
  :main.done
  @if "%.wh.rc%" == "1" (@if NOT defined .wh.quiet (@echo(INFO: Could not find files for the given pattern^(s^).>&2))
@goto main.end
  :main.fail
  @if defined .wh.quiet (@goto main.end)
@echo(ERROR: %.wh.err%>&2
  :main.end
@call :wh.clean&@set "ERRORLEVEL=%.wh.rc%"&@set ".wh.rc="&@goto .std.err.out

@rem wh.pattern(): B in env:.wh.hit  S in env:.wh.err
@rem   searchOnePatternInItsDirectories(patternIn.wh.p)
:wh.pattern
@set ".wh.hit="&@set ".wh.err="&@set ".wh.dirs=.;%PATH%"&@set ".wh.pat=%.wh.p%"
  @if "%.wh.p:~0,1%" == "$" (@goto wh.pattern.env)
@set ".wh.r=%.wh.p::=%"
  @if "%.wh.r%" == "%.wh.p%" (@goto wh.pattern.go)
@set ".wh.r=%.wh.p%"
@call :wh.last.colon
  @if NOT defined .wh.left (@goto wh.pattern.go)
  @if "%.wh.left:~1%" == "" (@goto wh.pattern.go)
  @if defined .wh.rdir (@set ".wh.err=Invalid syntax. "path:pattern" cannot be used with /R."&@goto :eof)
@set ".wh.dirs=%.wh.left%"
@goto wh.pattern.go
  :wh.pattern.env
  @if defined .wh.rdir (@set ".wh.err=Invalid syntax. "$env:pattern" cannot be used with /R."&@goto :eof)
@set ".wh.r=%.wh.p:~1%"
@call :wh.last.colon
  @if NOT defined .wh.left (@set ".wh.err=Invalid pattern is specified in "path:pattern" format."&@goto :eof)
@set ".wh.dirs="
@call set ".wh.dirs=%%%.wh.left%%%"
  @if NOT defined .wh.dirs (@set ".wh.err=The environment variable "%.wh.left%" cannot be found."&@goto :eof)
  :wh.pattern.go
  @if NOT defined .wh.pat (@set ".wh.err=Invalid pattern is specified in "path:pattern" format."&@goto :eof)
@set ".wh.names="%.wh.pat%""&@set ".wh.rnames=%.wh.pat%"&@set ".wh.wild="
@set ".wh.t=#%.wh.pat%"
  @if NOT "%.wh.t:?=%" == "%.wh.t%" (@set ".wh.wild=1"&@goto wh.pattern.run)
  @if NOT "%.wh.t:**=%" == "%.wh.t%" (@set ".wh.wild=1"&@goto wh.pattern.run)
@for %%E in (%PATHEXT:;= %) do @call set ".wh.names=%%.wh.names%% "%.wh.pat%%%E""&@call set ".wh.rnames=%%.wh.rnames%% %.wh.pat%%%E"
  :wh.pattern.run
  @if defined .wh.rdir (@goto wh.pattern.tree)
@set ".wh.seen=|"
@for %%D in ("%.wh.dirs:;=" "%") do @call :wh.dir "%%~D"
@goto :eof
  :wh.pattern.tree
@for /r "%.wh.rdir%" %%F in (%.wh.rnames%) do @if exist "%%F" @if NOT exist "%%F\" @call :wh.hit "%%~fF" "%%~zF" "%%~tF"
@goto :eof

@rem wh.lastColon(): S in env:.wh.left .wh.pat
@rem   splitAtLastColon(textIn.wh.r)
:wh.last.colon
@set ".wh.left="&@set ".wh.pat=%.wh.r%"&@set ".wh.n=0"
  :wh.last.colon.loop
@set ".wh.t=%.wh.pat::=%"
  @if "%.wh.t%" == "%.wh.pat%" (@goto wh.last.colon.cut)
@set ".wh.pat=%.wh.pat:*:=%"
@goto wh.last.colon.loop
  :wh.last.colon.cut
@set ".wh.t=%.wh.pat%"
  :wh.last.colon.len
  @if defined .wh.t (@set ".wh.t=%.wh.t:~1%"&@set /a ".wh.n+=1"&@goto wh.last.colon.len)
@set /a ".wh.n+=1"
@call set ".wh.left=%%.wh.r:~0,-%.wh.n%%%"
  @if "%.wh.n%" == "1" (@set ".wh.left=%.wh.r:~0,-1%")
@goto :eof

@rem wh.dir(dir): void
@rem   matchNamesInOneDirectory(directory)
:wh.dir
  @if "%~1" == "" (@goto :eof)
@set ".wh.d=%~1"
  @if "%.wh.d:~-1%" == "\" (@set ".wh.d=%.wh.d:~0,-1%")
  @if NOT exist "%.wh.d%\" (@goto :eof)
@for %%D in ("%.wh.d%\.") do @set ".wh.d=%%~fD"
@call set ".wh.t=%%.wh.seen:|%.wh.d%|=%%"
  @if NOT "%.wh.t%" == "%.wh.seen%" (@goto :eof)
@set ".wh.seen=%.wh.seen%%.wh.d%|"
  @if defined .wh.wild (@for %%F in ("%.wh.d%\%.wh.pat%") do @if exist "%%~fF" @if NOT exist "%%~fF\" @call :wh.hit "%%~fF" "%%~zF" "%%~tF")
  @if defined .wh.wild (@goto :eof)
@for %%N in (%.wh.names%) do @for %%F in ("%.wh.d%\%%~N") do @if exist "%%~fF" @if NOT exist "%%~fF\" @call :wh.hit "%%~fF" "%%~zF" "%%~tF"
@goto :eof

@rem wh.hit(path, size, time): void
@rem   printOneMatch(fullPath, size, modified)
:wh.hit
@set ".wh.hit=1"
  @if defined .wh.quiet (@goto :eof)
@set ".wh.o=%~1"
  @if defined .wh.quote (@set .wh.o="%~1")
  @if NOT defined .wh.time (@echo(%.wh.o%&@goto :eof)
@set ".wh.z=          %~2"
@echo(%.wh.z:~-10%   %~3  %.wh.o%
@goto :eof

@rem wh.clean(): void
@rem   removeVariables()
:wh.clean
@for %%P in (argv[ argk[ .wh.) do @for /f "delims==" %%V in ('@set %%P 2^>NUL') do @set "%%V="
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
