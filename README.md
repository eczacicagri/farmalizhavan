# Farmaliz (BetaPrim) — TRIA & Havan Hibrit İndirme Portalı

Bu depo, **Farmaliz (BetaPrim) v11.5 — TRIA & Havan Hibrit** kurulum dosyasının **GitHub Pages** indirme web sitesini ve otomatik güncelleme manifestini (`version.json`) barındırır.

- **Web Sitesi (GitHub Pages):** https://eczacicagri.github.io/farmalizhavan/
- **Doğrudan Kurulum İndirme (GitHub Releases):** https://github.com/eczacicagri/farmalizhavan/releases/latest/download/Farmaliz_Kurulum_v11.5_HavanHibrit.exe
- **Otomatik Güncelleme Manifesti:** https://eczacicagri.github.io/farmalizhavan/version.json

## Neden `.exe` Dosyası GitHub Releases'a Yükleniyor?
GitHub standart Git depolarında tek dosya üst sınırı **100 MB**'dır (`Farmaliz_Kurulum_v11.5_HavanHibrit.exe` boyutu **270.1 MB**). **GitHub Releases** ise 2 GB'a kadar ücretsiz ve yüksek hızlı CDN indirme bağlantısı sunar; `index.html` indirme butonu ve `version.json` doğrudan `releases/latest/download/...` adresine bağlıdır.

## Yayınlama Adımları (Tek Seferlik)
1. GitHub'da **`farmalizhavan`** adında yeni bir **Public** depo oluşturun (`https://github.com/new`).
2. Bu klasörde `github_yayinla.ps1` betiğini çalıştırın (veya `git push -u origin main`).
3. **Releases → Draft a new release** ekranında tag olarak **`v11.5.0`** yazıp `Farmaliz_Kurulum_v11.5_HavanHibrit.exe` dosyasını sürükle-bırak ile ekleyin ve **Publish release**'e basın.
4. **Settings → Pages** ekranında Source: **Deploy from a branch**, Branch: **`main` / `(root)`** seçip **Save**'e basın — 1 dakika içinde `https://eczacicagri.github.io/farmalizhavan/` yayına girer.
