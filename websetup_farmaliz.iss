[Setup]
AppId={{8E94A2F0-7C1D-4E53-9B2A-FARMALIZWEB115}}
AppName=Farmaliz (BetaPrim) v11.5.3 Kurulum Yöneticisi
AppVersion=11.5.3
AppVerName=Farmaliz (BetaPrim) v11.5.3 — TRIA & Havan Hibrit
AppPublisher=Farmaliz Bilişim
AppPublisherURL=https://eczacicagri.github.io/farmalizhavan/
CreateAppDir=no
Uninstallable=no
PrivilegesRequired=admin
OutputDir=download
OutputBaseFilename=Farmaliz_Kurulum_v11.5.3_HavanHibrit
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
WelcomeLabel2=Bu sihirbaz, [name/ver] kurulum paketini (275.8 MB) güvenli HTTPS bağlantısı üzerinden indirip SHA-256 bütünlük doğrulaması yaptıktan sonra kurulumu otomatik başlatacaktır.%n%nAyarlar'da yeni Veritabanı & Havan Bağlantısı sekmesi + SQL Server Browser (UDP 1434) otomatik keşif ve uygulama içi tek tıkla güncelleme içerir.
ReadyLabel1=Kurulum paketi indirilip doğrulanmaya hazır.
ButtonInstall=&İndir ve Kur

[Code]
var
  DownloadPage: TDownloadWizardPage;
  FullSetupPath: String;
  LaunchedSuccessfully: Boolean;

const
  BASE_URL = 'https://eczacicagri.github.io/farmalizhavan/pkg/v11.5.3/';
  FULL_SHA256 = '44dec460b2e32090f49f57dbe238e30896693228777f6683eba482d111a1d1e0';

procedure InitializeWizard;
begin
  DownloadPage := CreateDownloadPage(
    'Farmaliz v11.5.3 İndiriliyor',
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
  FullSetupPath := TmpDir + '\Farmaliz_Kurulum_v11.5.3_HavanHibrit_Full.exe';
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
    DownloadPage.Add(BASE_URL + 'setup.part01', 'setup.part01', 'd1bc30ed723465168d682fb31005bcf70a65301e81d0de243651128066ce8441');
    DownloadPage.Add(BASE_URL + 'setup.part02', 'setup.part02', '71683bd4cad61f3dcf9ca81417b5f0163fb7fd0b6d861db7d48e7045558623ab');
    DownloadPage.Add(BASE_URL + 'setup.part03', 'setup.part03', 'd23c2f1caa6f215c98683a747335cb366656e1475e256683f4bff8a671f14f47');
    DownloadPage.Add(BASE_URL + 'setup.part04', 'setup.part04', '169b0ed18ed097f6a38d8e96999d3c2ebcb3c71cff2732b3fa77f7a8f1c22298');
    DownloadPage.Add(BASE_URL + 'setup.part05', 'setup.part05', '2192e3817e4c395312bc14a1c44f3eb794385724f5eb8802298a132589e63459');
    DownloadPage.Add(BASE_URL + 'setup.part06', 'setup.part06', 'e239d2c2eddda35a72d1dff241055a140dbad185a70dec626500fd4fccb2b782');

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
