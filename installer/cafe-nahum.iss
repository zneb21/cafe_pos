; Windows installer for the Café Nahum register, built with Inno Setup 6:
;   iscc /DAppVersion=1.0.0 installer\cafe-nahum.iss
; Run "flutter build windows --release" in apps\pos first.

#ifndef AppVersion
  #error Give the version: iscc /DAppVersion=1.0.0 installer\cafe-nahum.iss
#endif
#define Built "..\apps\pos\build\windows\x64\runner\Release"

[Setup]
; Never change this id: Windows uses it to update instead of installing twice.
AppId={{7C0B5F0E-6B0C-4C2B-9C55-0B6B4C2D9A71}
AppName=Café Nahum
AppVersion={#AppVersion}
AppPublisher=Café Nahum
DefaultDirName={autopf}\Cafe Nahum
DisableProgramGroupPage=yes
DisableDirPage=yes
; For the person using this computer, without an administrator password.
PrivilegesRequired=lowest
ArchitecturesAllowed=x64compatible
ArchitecturesInstallIn64BitMode=x64compatible
; Windows 10 and 11.
MinVersion=10.0
OutputDir=..\build\installer
OutputBaseFilename=cafe-nahum-{#AppVersion}-setup
SetupIconFile=..\apps\pos\windows\runner\resources\app_icon.ico
UninstallDisplayIcon={app}\nahum_pos.exe
UninstallDisplayName=Café Nahum
Compression=lzma2
SolidCompression=yes
WizardStyle=modern
; Never replace files under a running register.
CloseApplications=yes
RestartApplications=no

[InstallDelete]
; Files of the old version that the new one no longer has. Records are kept
; somewhere else and are never touched.
Type: filesandordirs; Name: "{app}\data"
Type: files; Name: "{app}\*.dll"

[Files]
Source: "{#Built}\*"; DestDir: "{app}"; Flags: ignoreversion recursesubdirs createallsubdirs

[Icons]
Name: "{autoprograms}\Café Nahum"; Filename: "{app}\nahum_pos.exe"
Name: "{autodesktop}\Café Nahum"; Filename: "{app}\nahum_pos.exe"

[Run]
Filename: "{app}\nahum_pos.exe"; Description: "Open Café Nahum"; Flags: nowait postinstall skipifsilent

[Messages]
ConfirmUninstall=Remove %1 from this computer?%n%nSales and settings stay on this computer, so they are there again if you install it later. Save a backup first if you are moving to another device.
