#define MyAppName "The letter editor pro"
#define MyAppPublisher "Yuvald12321"
#define MyAppURL "https://github.com/Yuvald12321/"
#define MyAppExeName "The letter editor pro.exe"
#define MyAppAssocName "Letter file"
#define MyAppAssocExt ".txt"
#define MyAppAssocExt2 ".let"
#define MyAppAssocExt3 ".letter"
#define MyAppAssocKey "LetterFileText"
#define MyAppIconDarkName "logo-dark.ico"
#define MyAppIconLightName "logo-light.ico"
#define MyAppIconName "logo.ico"
#define MyAppFileIconName "file logo.ico"
#define MyAppContextVerb "Letterwrapper"

[Setup]
AppId={{57076A3A-B75D-4CD6-92F4-EF4B435D84C1}
AppName={#MyAppName}
AppVerName={#MyAppName}
AppPublisher={#MyAppPublisher}
AppPublisherURL={#MyAppURL}
DefaultDirName={localappdata}\{#MyAppName}
UninstallDisplayIcon={app}\{#MyAppExeName}
ArchitecturesAllowed=x64compatible
ArchitecturesInstallIn64BitMode=x64compatible
DisableProgramGroupPage=yes
PrivilegesRequired=lowest
ChangesAssociations=yes
OutputDir=D:\python projects\letter editor pro\dist
OutputBaseFilename=The letter editor pro installer
SolidCompression=yes
WizardStyle=modern windows11

[Languages]
Name: "english"; MessagesFile: "compiler:Default.isl"

[Tasks]
Name: "desktopicon"; Description: "{cm:CreateDesktopIcon}"; GroupDescription: "{cm:AdditionalIcons}"

[Files]
Source: "D:\python projects\letter editor pro\dist\{#MyAppExeName}"; DestDir: "{app}"; Flags: ignoreversion
Source: "D:\python projects\letter editor pro\{#MyAppIconDarkName}"; DestDir: "{app}"; DestName: "{#MyAppIconName}"; Flags: ignoreversion; Check: IsDarkIconSelected
Source: "D:\python projects\letter editor pro\{#MyAppIconLightName}"; DestDir: "{app}"; DestName: "{#MyAppIconName}"; Flags: ignoreversion; Check: not IsDarkIconSelected
Source: "D:\python projects\letter editor pro\{#MyAppIconDarkName}"; Flags: dontcopy
Source: "D:\python projects\letter editor pro\{#MyAppIconLightName}"; Flags: dontcopy
Source: "D:\python projects\letter editor pro\{#MyAppFileIconName}"; DestDir: "{app}"; Flags: ignoreversion

[Registry]
Root: HKA; Subkey: "Software\Classes\{#MyAppAssocExt}"; ValueType: string; ValueName: ""; ValueData: "{#MyAppAssocKey}"; Flags: uninsdeletevalue
Root: HKA; Subkey: "Software\Classes\{#MyAppAssocExt2}"; ValueType: string; ValueName: ""; ValueData: "{#MyAppAssocKey}"; Flags: uninsdeletevalue
Root: HKA; Subkey: "Software\Classes\{#MyAppAssocExt3}"; ValueType: string; ValueName: ""; ValueData: "{#MyAppAssocKey}"; Flags: uninsdeletevalue
Root: HKA; Subkey: "Software\Classes\{#MyAppAssocKey}"; ValueType: string; ValueName: ""; ValueData: "{#MyAppAssocName}"; Flags: uninsdeletekey
Root: HKA; Subkey: "Software\Classes\{#MyAppAssocExt2}"; ValueType: string; ValueName: "PerceivedType"; ValueData: "text"; Flags: uninsdeletevalue
Root: HKA; Subkey: "Software\Classes\{#MyAppAssocExt2}"; ValueType: string; ValueName: "Content Type"; ValueData: "text/plain"; Flags: uninsdeletevalue
Root: HKA; Subkey: "Software\Classes\{#MyAppAssocExt3}"; ValueType: string; ValueName: "PerceivedType"; ValueData: "text"; Flags: uninsdeletevalue
Root: HKA; Subkey: "Software\Classes\{#MyAppAssocExt3}"; ValueType: string; ValueName: "Content Type"; ValueData: "text/plain"; Flags: uninsdeletevalue
Root: HKA; Subkey: "Software\Classes\{#MyAppAssocKey}\DefaultIcon"; ValueType: string; ValueName: ""; ValueData: """{app}\{#MyAppFileIconName}"""; Flags: uninsdeletekey
Root: HKA; Subkey: "Software\Classes\{#MyAppAssocKey}\shell\open\command"; ValueType: string; ValueName: ""; ValueData: """{app}\{#MyAppExeName}"" ""%1"""

[Icons]
Name: "{autoprograms}\{#MyAppName}"; Filename: "{app}\{#MyAppExeName}"; IconFilename: "{app}\{#MyAppIconName}"
Name: "{autodesktop}\{#MyAppName}"; Filename: "{app}\{#MyAppExeName}"; Tasks: desktopicon; IconFilename: "{app}\{#MyAppIconName}"

[Run]
Filename: "{app}\{#MyAppExeName}"; Description: "Launch {#MyAppName}"; Flags: nowait postinstall skipifsilent

[Code]
const
  WS_CHILD = $40000000;
  WS_VISIBLE = $10000000;
  SS_ICON = $00000003;
  IMAGE_ICON = 1;
  LR_LOADFROMFILE = $00000010;
  STM_SETICON = $0170;

var
  IconPage: TWizardPage;
  DarkIconRadio: TNewRadioButton;
  LightIconRadio: TNewRadioButton;
  DarkPreviewIcon: THandle;
  LightPreviewIcon: THandle;
  DarkPreviewWindow: THandle;
  LightPreviewWindow: THandle;

const
  { Keep this list to formats that are normally plain text.  Registry verbs
    cannot inspect a file's bytes or determine its character encoding. }
  TextFileExtensions =
    '.txt,.text,.md,.markdown,.rst,.log,.csv,.tsv,.json,.xml,.yaml,.yml,' +
    '.ini,.cfg,.conf,.toml,.properties,.py,.pyw,.html,.htm,.xhtml,.css,' +
    '.js,.mjs,.cjs,.ts,.tsx,.jsx,.java,.c,.h,.cpp,.cxx,.cc,.hpp,.cs,' +
    '.go,.rs,.rb,.php,.pl,.sh,.ps1,.bat,.cmd,.sql,.r,.lua,.vb,.let,.letter';

function CreateWindowEx(
  dwExStyle: DWORD; lpClassName, lpWindowName: String; dwStyle: DWORD;
  x, y, nWidth, nHeight: Integer; hWndParent, hMenu, hInstance: THandle;
  lpParam: Integer): THandle;
  external 'CreateWindowExW@user32.dll stdcall';

function LoadImage(
  hInst: THandle; lpszName: String; uType: UINT; cxDesired, cyDesired: Integer;
  fuLoad: UINT): THandle;
  external 'LoadImageW@user32.dll stdcall';

function SendMessage(
  hWnd: THandle; Msg: UINT; wParam, lParam: Longint): Longint;
  external 'SendMessageW@user32.dll stdcall';

procedure InitializeWizard;
var
  DarkIconPath: String;
  LightIconPath: String;
begin
  IconPage := CreateCustomPage(
    wpSelectDir,
    'Choose an icon style',
    'Choose the icon used for shortcuts and the context menu.');

  IconPage.Surface.Width := IconPage.SurfaceWidth;

  DarkIconRadio := TNewRadioButton.Create(IconPage);
  DarkIconRadio.Parent := IconPage.Surface;
  DarkIconRadio.Caption := 'Dark icon (recommended)';
  DarkIconRadio.SetBounds(96, 26, IconPage.SurfaceWidth - 96, 24);
  DarkIconRadio.Checked := True;

  LightIconRadio := TNewRadioButton.Create(IconPage);
  LightIconRadio.Parent := IconPage.Surface;
  LightIconRadio.Caption := 'Light icon';
  LightIconRadio.SetBounds(96, 112, IconPage.SurfaceWidth - 96, 24);

  ExtractTemporaryFile('{#MyAppIconDarkName}');
  ExtractTemporaryFile('{#MyAppIconLightName}');
  DarkIconPath := ExpandConstant('{tmp}\{#MyAppIconDarkName}');
  LightIconPath := ExpandConstant('{tmp}\{#MyAppIconLightName}');

  DarkPreviewIcon := LoadImage(0, DarkIconPath, IMAGE_ICON, 64, 64, LR_LOADFROMFILE);
  LightPreviewIcon := LoadImage(0, LightIconPath, IMAGE_ICON, 64, 64, LR_LOADFROMFILE);

  DarkPreviewWindow := CreateWindowEx(
    0, 'STATIC', '', WS_CHILD or WS_VISIBLE or SS_ICON,
    18, 18, 64, 64, IconPage.Surface.Handle, 0, 0, 0);
  LightPreviewWindow := CreateWindowEx(
    0, 'STATIC', '', WS_CHILD or WS_VISIBLE or SS_ICON,
    18, 104, 64, 64, IconPage.Surface.Handle, 0, 0, 0);

  SendMessage(DarkPreviewWindow, STM_SETICON, DarkPreviewIcon, 0);
  SendMessage(LightPreviewWindow, STM_SETICON, LightPreviewIcon, 0);
end;

function IsDarkIconSelected: Boolean;
begin
  Result := DarkIconRadio.Checked;
end;

procedure RegisterTextFileContextMenu;
var
  Extensions: TArrayOfString;
  I: Integer;
  VerbKey: String;
begin
  Extensions := StringSplit(TextFileExtensions, ',');
  for I := 0 to GetArrayLength(Extensions) - 1 do begin
    VerbKey := 'Software\Classes\SystemFileAssociations\' + Extensions[I] +
      '\shell\{#MyAppContextVerb}';
    RegWriteStringValue(HKA, VerbKey, '', '&Letter this');
    RegWriteStringValue(HKA, VerbKey, 'Icon',
      ExpandConstant('{app}\{#MyAppIconName}'));
    RegWriteStringValue(HKA, VerbKey + '\command', '',
      '"' + ExpandConstant('{app}\{#MyAppExeName}') + '" "%1"');
  end;
end;

procedure UnregisterTextFileContextMenu;
var
  Extensions: TArrayOfString;
  I: Integer;
begin
  Extensions := StringSplit(TextFileExtensions, ',');
  for I := 0 to GetArrayLength(Extensions) - 1 do
    RegDeleteKeyIncludingSubkeys(HKA,
      'Software\Classes\SystemFileAssociations\' + Extensions[I] +
      '\shell\{#MyAppContextVerb}');
end;

procedure CurStepChanged(CurStep: TSetupStep);
begin
  if CurStep = ssInstall then begin
    { Remove the pre-1.0 all-files verb when upgrading. }
    RegDeleteKeyIncludingSubkeys(HKA,
      'Software\Classes\*\shell\{#MyAppContextVerb}');
    RegisterTextFileContextMenu;
  end;
end;

procedure CurUninstallStepChanged(CurUninstallStep: TUninstallStep);
begin
  if CurUninstallStep = usUninstall then begin
    UnregisterTextFileContextMenu;
    RegDeleteKeyIncludingSubkeys(HKA,
      'Software\Classes\*\shell\{#MyAppContextVerb}');
  end;
end;
