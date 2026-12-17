
; ML Launcher - Inno Setup Installer

[Setup]
AppId={{B33F91CE-CD51-4C06-A370-7C59BDB2E1D0}
AppName=ML Launcher
AppVersion=1.0
AppPublisher=JMBA Softwares
AppPublisherURL=http://phobosfreeware.blogspot.com.br
AppSupportURL=http://phobosfreeware.blogspot.com.br
AppUpdatesURL=http://phobosfreeware.blogspot.com.br

; Instalação por usuário, sem necessidade de administrador
DefaultDirName={localappdata}\Programs\JMBA Softwares\ML Launcher
DefaultGroupName=ML Launcher
PrivilegesRequired=lowest

DisableDirPage=no
DisableProgramGroupPage=yes

OutputDir=D:\
OutputBaseFilename=MLL_Setup_1.0

SetupIconFile=D:\GitHUB\ML-Launcher_Games\MLLauncher_Icon.ico

Compression=lzma2
SolidCompression=yes
WizardStyle=modern

[Languages]
Name: "brazilianportuguese"; MessagesFile: "compiler:Languages\BrazilianPortuguese.isl"

[Tasks]
Name: "desktopicon"; Description: "{cm:CreateDesktopIcon}"; Flags: unchecked

[Files]
Source: "D:\ML\*"; DestDir: "{app}"; Flags: ignoreversion recursesubdirs createallsubdirs; Excludes: "*.lnk,*.iss,*.bat"

[Icons]
Name: "{group}\ML Launcher"; Filename: "{app}\MLLauncher.exe"; IconFilename: "{app}\BIN\MLLauncher_Icon.ico"
Name: "{userdesktop}\ML Launcher"; Filename: "{app}\MLLauncher.exe"; Tasks: desktopicon; IconFilename: "{app}\BIN\MLLauncher_Icon.ico"
Name: "{group}\Uninstall"; Filename: "{uninstallexe}"; IconFilename: "{app}\BIN\Uninstall_Icon.ico"

[Registry]
Root: HKCU; Subkey: "Software\ML Launcher\Registro"; Flags: uninsdeletekey

[Run]
Filename: "{app}\MLLauncher.exe"; Description: "{cm:LaunchProgram,ML Launcher}"; Flags: nowait postinstall skipifsilent
