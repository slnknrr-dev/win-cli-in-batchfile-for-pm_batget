@rem clip(< input): N in env:ERRORLEVEL
@rem   copyStandardInputToClipboardLikeVistaClip()
:clip
@set ".argp.win=1"&@set ".argp.prog=CLIP"&@set ".argp.code=1"
@goto .argp.parse

@rem arg: /?
:arg.help
@echo(
@echo CLIP
@echo(
@echo Description:
@echo     Redirects output of command line tools to the Windows clipboard.
@echo     This text output can then be pasted into other programs.
@echo     The text goes through PowerShell (Windows Forms clipboard); on
@echo     systems without PowerShell, such as Windows XP, through mshta.exe.
@echo(
@echo Parameter List:
@echo(    /?                  Displays this help message.
@echo(
@echo Examples:
@echo     DIR ^| CLIP         Places a copy of the current directory
@echo                         listing into the Windows clipboard.
@echo(
@echo     CLIP ^< README.TXT  Places a copy of the text from readme.txt
@echo                         on to the Windows clipboard.
@goto .argp.stop

@rem main(): N in env:ERRORLEVEL
@rem   spoolInputThenSetClipboard()
:main
@set ".cl.rc=1"
  @if NOT "%argc%" == "0" (@for /f "tokens=1* delims==" %%A in ('@set argv[1] 2^>NUL') do @if "%%A" == "argv[1]" @echo(ERROR: Invalid argument/option - '%%B'.>&2&@echo(Type "CLIP /?" for usage.>&2)
  @if NOT "%argc%" == "0" (@goto main.end)
@call :.argp.tmp.new
@set ".cl.f=%.argp.tmp%"&@set ".argp.tmp="
@"%WinDir%\System32\find.exe" /v "" >"%.cl.f%"
@set ".cl.js=%.cl.f:\=\\%"
@set ".cl.ps=%WinDir%\System32\WindowsPowerShell\v1.0\powershell.exe"
  @if NOT exist "%.cl.ps%" (@if exist "%WinDir%\System32\mshta.exe" (@goto main.mshta))
  @if NOT exist "%.cl.ps%" (@echo(ERROR: Neither PowerShell nor mshta.exe is available.>&2&@goto main.done)
@set "BANIX_CLIP_FILE=%.cl.f%"
@call "%.cl.ps%" -NoProfile -NonInteractive -STA -Command "Add-Type -AssemblyName System.Windows.Forms;$t=[IO.File]::ReadAllText($env:BANIX_CLIP_FILE,[Text.Encoding]::GetEncoding([Globalization.CultureInfo]::CurrentCulture.TextInfo.OEMCodePage));if($t){[Windows.Forms.Clipboard]::SetText($t)}else{[Windows.Forms.Clipboard]::Clear()}" >NUL 2>NUL
@set "BANIX_CLIP_FILE="&@set ".cl.rc=0"
@goto main.done
  :main.mshta
@call "%WinDir%\System32\mshta.exe" "javascript:try{var s=new ActiveXObject('Scripting.FileSystemObject').OpenTextFile('%.cl.js%',1);var t=s.AtEndOfStream?'':s.ReadAll();s.Close();clipboardData.setData('Text',t)}catch(e){}close()"
@set ".cl.rc=0"
  :main.done
@del "%.cl.f%" >NUL 2>NUL
  :main.end
@set "ERRORLEVEL=%.cl.rc%"
@for %%P in (argv[ argk[ .cl.) do @for /f "delims==" %%V in ('@set %%P 2^>NUL') do @set "%%V="
@set "argc="&@goto .std.err.out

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
