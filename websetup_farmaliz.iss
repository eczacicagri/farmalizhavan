[Setup]
AppId={{8E94A2F0-7C1D-4E53-9B2A-FARMALIZWEB115}}
AppName=Farmaliz (BetaPrim) v11.5.2 Kurulum Yöneticisi
AppVersion=11.5.2
AppVerName=Farmaliz (BetaPrim) v11.5.2 — TRIA & Havan Hibrit
AppPublisher=Farmaliz Bilişim
AppPublisherURL=https://eczacicagri.github.io/farmalizhavan/
CreateAppDir=no
Uninstallable=no
PrivilegesRequired=admin
OutputDir=download
OutputBaseFilename=Farmaliz_Kurulum_v11.5.2_HavanHibrit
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
WelcomeLabel2=Bu sihirbaz, [name/ver] kurulum paketini (275.8 MB) güvenli HTTPS bağlantısı üzerinden indirip SHA-256 bütünlük doğrulaması yaptıktan sonra kurulumu otomatik başlatacaktır.%n%nAğdaki Havan & TRIA sunucularını ve aktarılmış eski reçete/alış sınırlarını otomatik algılar (%100 salt-okunur EOS12).
ReadyLabel1=Kurulum paketi indirilip doğrulanmaya hazır.
ButtonInstall=&İndir ve Kur

[Code]
var
  DownloadPage: TDownloadWizardPage;
  FullSetupPath: String;
  LaunchedSuccessfully: Boolean;

const
  BASE_URL = 'https://eczacicagri.github.io/farmalizhavan/pkg/v11.5.2/';
  FULL_SHA256 = '8cf0fc75953bb75bb46c6bf6ae408ac91289edfa517368df9825e32f16f10c0e';

procedure InitializeWizard;
begin
  DownloadPage := CreateDownloadPage(
    'Farmaliz v11.5.2 İndiriliyor',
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
  FullSetupPath := TmpDir + '\Farmaliz_Kurulum_v11.5.2_HavanHibrit_Full.exe';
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
    DownloadPage.Add(BASE_URL + 'setup.part01', 'setup.part01', 'd4d4a39a86c88a13a6944f93089830b7920a8343bd960222069352ce765352a4');
    DownloadPage.Add(BASE_URL + 'setup.part02', 'setup.part02', 'a02829714f500141fc5f59f7cfb8ae91f0a6d3c0bd1bbb4155870792ed6fd149');
    DownloadPage.Add(BASE_URL + 'setup.part03', 'setup.part03', 'b3a06b4f06b86af8e8c60d91a2e0640af240066d77d9afefe09e9e26075facda');
    DownloadPage.Add(BASE_URL + 'setup.part04', 'setup.part04', '6081517a1ab2f20347b7e473ea6791d4c87f70261522a152a1816dcdea04721c');
    DownloadPage.Add(BASE_URL + 'setup.part05', 'setup.part05', '42655fb24d7c6634788ca1a566986c08f8da7866c6825e2c852e3e3bf9af780f');
    DownloadPage.Add(BASE_URL + 'setup.part06', 'setup.part06', '6fa167549b4779529746da9a480d888abc139d8035167d681c2ed058169ef6bd');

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
          Params := '/SILENT /NORESTART /CLOSEAPPLICATIONS';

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
