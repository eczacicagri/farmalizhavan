[Setup]
AppId={{8E94A2F0-7C1D-4E53-9B2A-FARMALIZWEB115}}
AppName=Farmaliz (BetaPrim) v11.5.4 Kurulum Yöneticisi
AppVersion=11.5.4
AppVerName=Farmaliz (BetaPrim) v11.5.4 — TRIA & Havan Hibrit
AppPublisher=Farmaliz Bilişim
AppPublisherURL=https://eczacicagri.github.io/farmalizhavan/
CreateAppDir=no
Uninstallable=no
PrivilegesRequired=admin
OutputDir=download
OutputBaseFilename=Farmaliz_Kurulum_v11.5.4_HavanHibrit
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
WelcomeLabel2=Bu sihirbaz, [name/ver] kurulum paketini (275.9 MB) güvenli HTTPS bağlantısı üzerinden indirip SHA-256 bütünlük doğrulaması yaptıktan sonra kurulumu otomatik başlatacaktır.%n%nİTS ↔ Havan Stok Karşılaştırma, TRIA+Havan Satış & Karekod Denetimi ve sorunsuz tek tıkla otomatik güncelleme içerir.
ReadyLabel1=Kurulum paketi indirilip doğrulanmaya hazır.
ButtonInstall=&İndir ve Kur

[Code]
var
  DownloadPage: TDownloadWizardPage;
  FullSetupPath: String;
  LaunchedSuccessfully: Boolean;

const
  BASE_URL = 'https://eczacicagri.github.io/farmalizhavan/pkg/v11.5.4/';
  FULL_SHA256 = '3e19d01e2e7b8b5af727937a850caad709dd34acf843815afe3f2d2aae6eb851';

procedure InitializeWizard;
begin
  DownloadPage := CreateDownloadPage(
    'Farmaliz v11.5.4 İndiriliyor',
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
  FullSetupPath := TmpDir + '\Farmaliz_Kurulum_v11.5.4_HavanHibrit_Full.exe';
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
    DownloadPage.Add(BASE_URL + 'setup.part01', 'setup.part01', '6cd853c4a0eafbfbbd3f17df13bf26a9bf324fc367bd11ab73cc84fb0821da38');
    DownloadPage.Add(BASE_URL + 'setup.part02', 'setup.part02', 'a18725a6a55726eb299213efc4428fe7288c649dfe56e4ea5ea6f97fbe9df670');
    DownloadPage.Add(BASE_URL + 'setup.part03', 'setup.part03', 'db2b6fd5f3982bf3ea4ffa52036e71522eab14c7def3b51be2e04ee22a5e3e2d');
    DownloadPage.Add(BASE_URL + 'setup.part04', 'setup.part04', 'd4378860384ecabfb0c59926c2010b07dfabaf9fa070cd66b078b5bda12f2480');
    DownloadPage.Add(BASE_URL + 'setup.part05', 'setup.part05', '38938909e382a53bcc783f78d733326bfe13f4beeb0f8f2ccf5ab2495d30df03');
    DownloadPage.Add(BASE_URL + 'setup.part06', 'setup.part06', 'd4100e93533bb1dc82a523339cf75f516ba821a40a4228170c1156dce0627685');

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
