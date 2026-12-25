[Setup]
AppId={{8E94A2F0-7C1D-4E53-9B2A-FARMALIZWEB115}
AppName=Farmaliz (BetaPrim) v11.5 Kurulum Yöneticisi
AppVersion=11.5.0
AppVerName=Farmaliz (BetaPrim) v11.5 — TRIA & Havan Hibrit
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
WelcomeLabel2=Bu sihirbaz, [name/ver] kurulum paketini (270.1 MB) güvenli HTTPS bağlantısı üzerinden indirip SHA-256 bütünlük doğrulaması yaptıktan sonra kurulumu otomatik başlatacaktır.%n%nCanlı Havan (EOS12) veritabanınıza asla yazılmaz (%100 salt-okunur).
ReadyLabel1=Kurulum paketi indirilip doğrulanmaya hazır.
ButtonInstall=&İndir ve Kur

[Code]
var
  DownloadPage: TDownloadWizardPage;
  FullSetupPath: String;
  LaunchedSuccessfully: Boolean;

const
  BASE_URL = 'https://eczacicagri.github.io/farmalizhavan/pkg/v11.5.0/';
  FULL_SHA256 = '6469cee9a981a4314f5fb47e264fa902419682606f2ff47016a0b9f8db607d21';

procedure InitializeWizard;
begin
  DownloadPage := CreateDownloadPage(
    'Farmaliz v11.5 İndiriliyor',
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
  FullSetupPath := TmpDir + '\Farmaliz_Kurulum_v11.5_HavanHibrit_Full.exe';
  try
    for I := 1 to 6 do
    begin
      PartPath := TmpDir + '\setup.part0' + IntToStr(I);
      if not FileExists(PartPath) then
      begin
        ErrMsg := 'İndirilen parça bulunamadı: ' + PartPath;
        Exit;
      end;
    end;

    CopyCmd := '/C copy /B /Y ' +
      '"' + TmpDir + '\setup.part01"+' +
      '"' + TmpDir + '\setup.part02"+' +
      '"' + TmpDir + '\setup.part03"+' +
      '"' + TmpDir + '\setup.part04"+' +
      '"' + TmpDir + '\setup.part05"+' +
      '"' + TmpDir + '\setup.part06" ' +
      '"' + FullSetupPath + '"';

    if (not Exec(ExpandConstant('{cmd}'), CopyCmd, TmpDir, SW_HIDE, ewWaitUntilTerminated, ExitCode)) or (ExitCode <> 0) then
    begin
      ErrMsg := 'Parçalar birleştirilemedi (Hata kodu: ' + IntToStr(ExitCode) + ').';
      Exit;
    end;

    for I := 1 to 6 do
      DeleteFile(TmpDir + '\setup.part0' + IntToStr(I));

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
    DownloadPage.Add(BASE_URL + 'setup.part01', 'setup.part01', '02c779786b490f6419942376371f3905364aebfd68a2fd11a09c6e4ad0a02a52');
    DownloadPage.Add(BASE_URL + 'setup.part02', 'setup.part02', '854613c71c21431ecf2a27520630c8b4ccb38e9ba62853df100805404da20a9d');
    DownloadPage.Add(BASE_URL + 'setup.part03', 'setup.part03', 'bdb75370ce524c09c8c90f48dc234edbf749bb829fc4754d1584e323933648b9');
    DownloadPage.Add(BASE_URL + 'setup.part04', 'setup.part04', '861615869b5533780e2ef7998cfbf2e040949b8f5d0b5d77ac0448a56d5537f4');
    DownloadPage.Add(BASE_URL + 'setup.part05', 'setup.part05', '15ac8cde1207d8cfcccd24eb7e8e397b26c1b7eef51a5deb459fbbe5795cb96b');
    DownloadPage.Add(BASE_URL + 'setup.part06', 'setup.part06', 'b05e0748d2b3df43bbe3e6e36cc82626787c491072607827b0a1bd39cfe9efe9');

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
