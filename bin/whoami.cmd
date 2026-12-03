@rem whoami([/USER] [/GROUPS] [/ALL] [/FO format] [/NH] [/UPN|/FQDN|/LOGONID|/PRIV]): N in env:ERRORLEVEL
@rem   printCurrentAccountLikeVistaWhoami(options)
:whoami
@set ".argp.win=1"&@set ".argp.prog=WHOAMI"&@set ".argp.code=1"
@for %%V in (user groups fo nh only) do @set ".wa.%%V="
@goto .argp.parse

@rem arg: /?
:arg.help
@echo(
@echo WHOAMI [/UPN ^| /FQDN ^| /LOGONID]
@echo(
@echo WHOAMI { [/USER] [/GROUPS] [/PRIV] } [/FO format] [/NH]
@echo(
@echo WHOAMI /ALL [/FO format] [/NH]
@echo(
@echo Description:
@echo     This utility can be used to get user name and group information
@echo     along with the respective security identifiers (SID) for the
@echo     user who is currently logged on to the local system.
@echo     If used without any switches, then it displays the user name
@echo     in NTLM format (domain\user).
@echo(
@echo Parameter List:
@echo     /UPN                    Displays the user name in User Principal
@echo                             Name (UPN) format.
@echo     /FQDN                   Displays the user name in Fully Qualified
@echo                             Distinguished Name (FQDN) format.
@echo     /USER                   Displays information on the current user
@echo                             along with the security identifier (SID).
@echo     /GROUPS                 Displays group membership for current user,
@echo                             type of account, security identifiers (SID)
@echo                             and attributes.
@echo     /PRIV                   Displays security privileges of the current
@echo                             user. Needs the native whoami.exe.
@echo     /LOGONID                Displays the logon ID of the current user.
@echo                             Needs the native whoami.exe.
@echo     /ALL                    Displays the current user name, groups
@echo                             belonged to along with the security
@echo                             identifiers (SID) and privileges.
@echo     /FO       format        Specifies the output format to be displayed.
@echo                             Valid values are TABLE, LIST, CSV.
@echo                             Default format is TABLE.
@echo     /NH                     Specifies that the column header should not
@echo                             be displayed in the output. This is
@echo                             valid only for TABLE and CSV formats.
@echo(    /?                      Displays this help message.
@echo(
@echo NOTE: groups come from the local account database, so well-known
@echo       groups such as Everyone are not listed.
@call :wa.clean&@goto .argp.stop

@rem arg: what to show
:arg[/user]
@set ".wa.user=1"&@goto .argp.next
:arg[/groups]
@set ".wa.groups=1"&@goto .argp.next
:arg[/all]
@set ".wa.user=1"&@set ".wa.groups=1"&@goto .argp.next
:arg[/nh]
@set ".wa.nh=1"&@goto .argp.next
:arg[/upn][/fqdn][/logonid][/priv]
@set ".wa.only=%.argp.o%"&@goto .argp.next
:arg[/fo]
@set ".argp.ret=wa.fo.got"&@goto .argp.take
  :wa.fo.got
  @if defined .argp.end (@goto .argp.need)
@set ".wa.fo=%.argp.w%"
@for %%F in (TABLE LIST CSV) do @if /i "%%F" == "%.argp.w%" @set ".wa.fo=%%F"
  @if NOT "%.wa.fo%" == "TABLE" (@if NOT "%.wa.fo%" == "LIST" (@if NOT "%.wa.fo%" == "CSV" (@set ".argp.err=Invalid value '%.argp.w%' for '/FO' option. Valid values are TABLE, LIST, CSV."&@goto .argp.fail)))
@goto .argp.next

@rem main(): N in env:ERRORLEVEL
@rem   printRequestedSections()
:main
@set ".wa.rc=1"
  @if NOT "%argc%" == "0" (@for /f "tokens=1* delims==" %%A in ('@set argv[1] 2^>NUL') do @if "%%A" == "argv[1]" @echo(ERROR: Invalid argument/option - '%%B'.>&2&@echo(Type "WHOAMI /?" for usage.>&2)
  @if NOT "%argc%" == "0" (@goto main.end)
  @if NOT defined .wa.fo (@set ".wa.fo=TABLE")
@set ".wa.sp=                                                                                "
@set ".wa.eq================================================================================="
  @if defined .wa.nh (@if "%.wa.fo%" == "LIST" (@echo(ERROR: Invalid syntax. /NH option is valid only for TABLE and CSV formats.>&2&@echo(Type "WHOAMI /?" for usage.>&2&@goto main.end))
  @if /i "%.wa.only%" == "/upn" (@echo(ERROR: Unable to get User Principal Name ^(UPN^) as the current logged-on user is not a domain user.>&2&@goto main.end)
  @if /i "%.wa.only%" == "/fqdn" (@echo(ERROR: Unable to get Fully Qualified Distinguished Name ^(FQDN^) as the current logged-on user is not a domain user.>&2&@goto main.end)
  @if defined .wa.only (@echo(ERROR: %.wa.only% needs the native whoami.exe.>&2&@goto main.end)
@set ".wa.me=%USERDOMAIN%\%USERNAME%"
@for %%L in (a b c d e f g h i j k l m n o p q r s t u v w x y z) do @call set ".wa.me=%%.wa.me:%%L=%%L%%"
  @if NOT defined .wa.user (@if NOT defined .wa.groups (@echo(%.wa.me%&@set ".wa.rc=0"&@goto main.end))
@call "%~dp0..\..\.balib\acct\sidi.cmd" :.sidi.load "%USERNAME%"
  @if NOT defined .sidi.sid (@echo(ERROR: Unable to get the security identifier of the current user.>&2&@goto main.end)
@set ".wa.rc=0"
  @if defined .wa.user (@call :wa.user)
  @if defined .wa.groups (@call :wa.groups)
  :main.end
@call :wa.clean&@set "ERRORLEVEL=%.wa.rc%"&@set ".wa.rc="&@goto .std.err.out

@rem wa.user(): void
@rem   printUserSection()
:wa.user
  @if NOT "%.wa.fo%" == "CSV" (@call :wa.head "USER INFORMATION" "----------------")
  @if "%.wa.fo%" == "LIST" (@echo(User Name: %.wa.me%&@echo(SID:       %.sidi.sid%&@goto :eof)
  @if "%.wa.fo%" == "CSV" (@if NOT defined .wa.nh (@echo("User Name","SID"))
  @if "%.wa.fo%" == "CSV" (@echo("%.wa.me%","%.sidi.sid%"&@goto :eof)
@set ".wa.t=%.wa.me%"&@call :wa.len
@set ".wa.w1=%.wa.n%"
  @if %.wa.w1% LSS 9 (@set ".wa.w1=9")
@set ".wa.t=%.sidi.sid%"&@call :wa.len
@set ".wa.w2=%.wa.n%"
@set ".wa.a=User Name"&@set ".wa.b=SID"&@call :wa.row2
  @if NOT defined .wa.nh (@call :wa.rule2)
@set ".wa.a=%.wa.me%"&@set ".wa.b=%.sidi.sid%"&@call :wa.row2
@goto :eof
  :wa.row2
  @if defined .wa.nh (@if "%.wa.a%" == "User Name" (@goto :eof))
@set ".wa.p=%.wa.a%%.wa.sp%"
@call set ".wa.p=%%.wa.p:~0,%.wa.w1%%%"
@set ".wa.q=%.wa.b%%.wa.sp%"
@call set ".wa.q=%%.wa.q:~0,%.wa.w2%%%"
@echo(%.wa.p% %.wa.q%
@goto :eof
  :wa.rule2
@call set ".wa.p=%%.wa.eq:~0,%.wa.w1%%% %%.wa.eq:~0,%.wa.w2%%%"
@echo(%.wa.p%
@goto :eof

@rem wa.groups(): void
@rem   printGroupSection()
:wa.groups
@set ".wa.w1=10"&@set ".wa.w2=4"&@set ".wa.w3=3"&@set ".wa.c=0"
@for /l %%I in (1,1,%.sidi.n%) do @call :wa.group.prep %%I
  @if NOT "%.wa.fo%" == "CSV" (@call :wa.head "GROUP INFORMATION" "-----------------")
  @if "%.wa.fo%" == "CSV" (@if NOT defined .wa.nh (@echo("Group Name","Type","SID","Attributes"))
  @if "%.wa.fo%" == "TABLE" (@if NOT defined .wa.nh (@set ".wa.a=Group Name"&@set ".wa.b=Type"&@set ".wa.d=SID"&@call :wa.row4))
  @if "%.wa.fo%" == "TABLE" (@if NOT defined .wa.nh (@call :wa.rule4))
@for /l %%I in (1,1,%.wa.c%) do @call :wa.group.out %%I
@goto :eof
  :wa.group.prep
@call set ".wa.s=%%.sidi.s[%~1]%%"
@call set ".wa.g=%%.sidi.g[%~1]%%"
  @if "%.wa.s:~-4%" == "-513" (@goto :eof)
@set ".wa.ty=Alias"
  @if "%.wa.s:~0,9%" == "S-1-5-32-" (@set ".wa.g=BUILTIN\%.wa.g%") else (@set ".wa.g=%COMPUTERNAME%\%.wa.g%")
@set /a ".wa.c+=1"
@set ".wa.G[%.wa.c%]=%.wa.g%"&@set ".wa.S[%.wa.c%]=%.wa.s%"
@set ".wa.t=%.wa.g%"&@call :wa.len
  @if %.wa.n% GTR %.wa.w1% (@set ".wa.w1=%.wa.n%")
@set ".wa.t=%.wa.s%"&@call :wa.len
  @if %.wa.n% GTR %.wa.w3% (@set ".wa.w3=%.wa.n%")
@set ".wa.w2=5"
@goto :eof
  :wa.group.out
@call set ".wa.a=%%.wa.G[%~1]%%"
@call set ".wa.d=%%.wa.S[%~1]%%"
@set ".wa.b=Alias"&@set ".wa.at=Mandatory group, Enabled by default, Enabled group"
  @if "%.wa.fo%" == "CSV" (@echo("%.wa.a%","%.wa.b%","%.wa.d%","%.wa.at%"&@goto :eof)
  @if "%.wa.fo%" == "LIST" (@echo(Group Name: %.wa.a%&@echo(Type:       %.wa.b%&@echo(SID:        %.wa.d%&@echo(Attributes: %.wa.at%&@echo(&@goto :eof)
@set ".wa.x=%.wa.at%"&@call :wa.row4
@goto :eof
  :wa.row4
@set ".wa.p=%.wa.a%%.wa.sp%"
@call set ".wa.p=%%.wa.p:~0,%.wa.w1%%%"
@set ".wa.q=%.wa.b%%.wa.sp%"
@call set ".wa.q=%%.wa.q:~0,%.wa.w2%%%"
@set ".wa.r=%.wa.d%%.wa.sp%"
@call set ".wa.r=%%.wa.r:~0,%.wa.w3%%%"
  @if "%.wa.a%" == "Group Name" (@echo(%.wa.p% %.wa.q% %.wa.r% Attributes) else (@echo(%.wa.p% %.wa.q% %.wa.r% %.wa.x%)
@goto :eof
  :wa.rule4
@call set ".wa.p=%%.wa.eq:~0,%.wa.w1%%% %%.wa.eq:~0,%.wa.w2%%% %%.wa.eq:~0,%.wa.w3%%% %%.wa.eq:~0,50%%"
@echo(%.wa.p%
@goto :eof

@rem wa.head(title, underline): void
@rem   printSectionTitle(title, underline)
:wa.head
@echo(
@echo(%~1
@echo(%~2
@echo(
@goto :eof

@rem wa.len(): N in env:.wa.n
@rem   lengthOfTextIn.wa.t()
:wa.len
@set ".wa.n=0"
  :wa.len.loop
  @if defined .wa.t (@set ".wa.t=%.wa.t:~1%"&@set /a ".wa.n+=1"&@goto wa.len.loop)
@goto :eof

@rem wa.clean(): void
@rem   removeVariables()
:wa.clean
@for %%P in (argv[ argk[ .wa. .sidi.) do @for /f "delims==" %%V in ('@set %%P 2^>NUL') do @set "%%V="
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
