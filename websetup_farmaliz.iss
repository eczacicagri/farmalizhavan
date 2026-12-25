[Setup]
AppId={{8E94A2F0-7C1D-4E53-9B2A-FARMALIZWEB115}}
AppName=Farmaliz (BetaPrim) v11.5.1 Kurulum Yöneticisi
AppVersion=11.5.1
AppVerName=Farmaliz (BetaPrim) v11.5.1 — TRIA & Havan Hibrit
AppPublisher=Farmaliz Bilişim
AppPublisherURL=https://eczacicagri.github.io/farmalizhavan/
CreateAppDir=no
Uninstallable=no
PrivilegesRequired=admin
OutputDir=download
OutputBaseFilename=Farmaliz_Kurulum_v11.5_HavanHibrit
SetupIconFile=assets\farmaliz.ico
Compression=lzma2/normal
SolidCompression=yes
WizardStyle=modern
DisableProgramGroupPage=yes
DisableDirPage=yes
DisableReadyMemo=no

[Languages]
Name: "turkish"; MessagesFile: "compiler:Languages\Turkish.isl"

[Messages]
WelcomeLabel2=Bu sihirbaz, [name/ver] kurulum paketini (275.7 MB) güvenli HTTPS bağlantısı üzerinden indirip SHA-256 bütünlük doğrulaması yaptıktan sonra kurulumu otomatik başlatacaktır.%n%nCanlı Havan (EOS12) veritabanınıza asla yazılmaz (%100 salt-okunur).
ReadyLabel1=Kurulum paketi indirilip doğrulanmaya hazır.
ButtonInstall=&İndir ve Kur

[Code]
var
  DownloadPage: TDownloadWizardPage;
  FullSetupPath: String;
  LaunchedSuccessfully: Boolean;

const
  BASE_URL = 'https://eczacicagri.github.io/farmalizhavan/pkg/v11.5.1/';
  FULL_SHA256 = '546363d957cc125a9a7d82cf1eaed0e610d63d42adcef6a0fcf4caff91ac4e37';

procedure InitializeWizard;
begin
  DownloadPage := CreateDownloadPage(
    'Farmaliz v11.5.1 İndiriliyor',
    'Kurulum paketi güvenli HTTPS üzerinden indiriliyor ve her parça SHA-256 ile doğrulanıyor...',
    nil
  );
  DownloadPage.ShowBaseNameInsteadOfUrl := True;
  LaunchedSuccessfully := False;
end;

function AssembleInstaller(var ErrMsg: String): Boolean;
var
  I, ExitCode: Integer;
  TmpDir, PartPath, ActualHash, CopyCmd: String;
begin
  Result := False;
  TmpDir := ExpandConstant('{tmp}');
  FullSetupPath := TmpDir + '\Farmaliz_Kurulum_v11.5.1_HavanHibrit_Full.exe';
  try
    for I := 1 to 6 do
    begin
      PartPath := TmpDir + '\setup.part' + Format('%.2d', [I]);
      if not FileExists(PartPath) then
      begin
        ErrMsg := 'İndirilen parça bulunamadı: ' + PartPath;
        Exit;
      end;
    end;

    CopyCmd := '/C copy /B /Y ' +
      '"' + TmpDir + '\setup.part01"' + '+' +
      '"' + TmpDir + '\setup.part02"' + '+' +
      '"' + TmpDir + '\setup.part03"' + '+' +
      '"' + TmpDir + '\setup.part04"' + '+' +
      '"' + TmpDir + '\setup.part05"' + '+' +
      '"' + TmpDir + '\setup.part06"' + ' ' +
      '"' + FullSetupPath + '"';

    if (not Exec(ExpandConstant('{cmd}'), CopyCmd, TmpDir, SW_HIDE, ewWaitUntilTerminated, ExitCode)) or (ExitCode <> 0) then
    begin
      ErrMsg := 'Parçalar birleştirilemedi (Hata kodu: ' + IntToStr(ExitCode) + ').';
      Exit;
    end;

    for I := 1 to 6 do
      DeleteFile(TmpDir + '\setup.part' + Format('%.2d', [I]));

    ActualHash := Lowercase(GetSHA256OfFile(FullSetupPath));
    if ActualHash <> FULL_SHA256 then
    begin
      ErrMsg := 'Kurulum dosyasının SHA-256 bütünlük doğrulaması başarısız oldu!' + #13#10 +
                'Beklenen: ' + FULL_SHA256 + #13#10 +
                'Bulunan : ' + ActualHash;
      DeleteFile(FullSetupPath);
      Exit;
    end;

    Result := True;
  except
    ErrMsg := GetExceptionMessage;
  end;
end;

function NextButtonClick(CurPageID: Integer): Boolean;
var
  ErrMsg, Params: String;
  ResultCode: Integer;
begin
  Result := True;
  if CurPageID = wpReady then
  begin
    DownloadPage.Clear;
    DownloadPage.Add(BASE_URL + 'setup.part01', 'setup.part01', '45124e6249a7ce261d86ff62d15a6d6dbaf533bf881f9b7e75410ee2f7525fd1');
    DownloadPage.Add(BASE_URL + 'setup.part02', 'setup.part02', 'b029e142254f71bee7c7cf3fcd8c8abba231d7748ef3fccd0c0b4a417cb53056');
    DownloadPage.Add(BASE_URL + 'setup.part03', 'setup.part03', '4d31455bac6a1f2e99042e2e0fea6ec01b26dd9fe9fe257a64fe423528d3fd37');
    DownloadPage.Add(BASE_URL + 'setup.part04', 'setup.part04', 'f02eb2a3acd105a89c7f29387beb20a68eb2ba794191ef5c31f6b47aa0d393b5');
    DownloadPage.Add(BASE_URL + 'setup.part05', 'setup.part05', '6c8c4e5795acbc0015a050b8dda944d8d8e2b48d497e31d50c17a3abbf224843');
    DownloadPage.Add(BASE_URL + 'setup.part06', 'setup.part06', '66ba5ee00a29ba3210b41c99ccb06e6abeb9662adfaa6d918d1d4d6b796cad08');

    DownloadPage.Show;
    try
      try
        DownloadPage.Download;
        if not AssembleInstaller(ErrMsg) then
        begin
          SuppressibleMsgBox('Kurulum paketi birleştirilemedi:' + #13#10 + ErrMsg, mbCriticalError, MB_OK, IDOK);
          Result := False;
          Exit;
        end;

        Params := '';
        if WizardSilent then
          Params := '/SILENT /NORESTART';

        if not Exec(FullSetupPath, Params, '', SW_SHOWNORMAL, ewWaitUntilTerminated, ResultCode) then
        begin
          SuppressibleMsgBox('Ana kurulum programı başlatılamadı (Hata kodu: ' + IntToStr(ResultCode) + ').', mbCriticalError, MB_OK, IDOK);
          Result := False;
          Exit;
        end;
        LaunchedSuccessfully := True;
      except
        if DownloadPage.AbortedByUser then
          Log('Kullanıcı indirmeyi iptal etti.')
        else
          SuppressibleMsgBox('İndirme sırasında hata oluştu:' + #13#10 + AddPeriod(GetExceptionMessage), mbCriticalError, MB_OK, IDOK);
        Result := False;
      end;
    finally
      DownloadPage.Hide;
    end;
  end;
end;

function ShouldSkipPage(PageID: Integer): Boolean;
begin
  Result := (PageID = wpFinished) and LaunchedSuccessfully;
end;
