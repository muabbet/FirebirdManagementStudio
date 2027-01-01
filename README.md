# Firebird Management Studio

Firebird için sade, ücretsiz ve açık kaynak yönetim aracı. SSMS'e (SQL Server Management Studio) benzer bir görünüm, ama "kafa karışmasın" ilkesiyle: bir iş için tek yol, kısa menüler, anlaşılır Türkçe / İngilizce / Almanca mesajlar.

*English: a simple, free and open-source management tool for Firebird (2.5 - 5.0), inspired by SSMS. One exe, no installation, Windows 64-bit. The interface is available in Turkish, English and German.*

> **Kişisel proje, destek sınırlı.** Boş zamanda yavaş yavaş geliştirilir. Fikir ve önerileriniz çok değerlidir (GitHub Issues).

## İndirme ve çalıştırma

[Son sürümü indirin](https://github.com/muabbet/FirebirdManagementStudio/releases/latest), zip dosyasını açın, `FirebirdManagementStudio.exe` dosyasını çalıştırın. Kurulum yok; Firebird istemcisi, diller ve ikonlar exe'nin içindedir.

- **Windows 10/11, 64 bit gerekir.** 32 bit Windows'ta, Windows 7 ve 8.1'de desteklenmez; Windows 7 ve 8.1'de program açılırken `api-ms-win-crt-string-l1-1-0.dll` eksik hatası verir.
- Bağlanmak için ağda ya da yerelde çalışan bir Firebird sunucusu gerekir (2.5, 3.0, 4.0 veya 5.0).
- Bağlantı penceresindeki **Sunucular** düğmesi ağdaki Firebird sunucularını bulur.

## Neler yapar?

- **Gezme:** Kayıtlı bağlantılar (klasörlere konabilir, aynı anda birden fazlası açık kalabilir). Tablolar, View'lar, Prosedürler, Trigger'lar, Domain'ler, Exception'lar, Generator'lar. Tablolar dalına çift tıklayınca tüm tablolar listesi (ad, alan sayısı, açıklama, başlığa tıklayınca sıralama, alt bölümde alanlar).
- **SQL editörü:** Renklendirme, `F5` ile çalıştırma, çoklu komut, `Ctrl+Boşluk` otomatik tamamlama, sorgu planı. **SQL geçmişi ve sık kullanılan sorgular:** çalıştırdığınız sorgular birikir (**Geçmiş** düğmesi), adlandırıp sık kullanılanlara ekleyebilirsiniz; seçtiğiniz sorgu editörün sonuna eklenir, kendiliğinden çalışmaz. Şifre içeren komutlar kaydedilmez, "Geçmişi temizle" kayıtları silmez, tarihli bir yan dosyaya taşır. Sonuçlar parça parça yüklenir; ızgarada sıralama, zebra, NULL gösterimi, otomatik genişlik, `Ctrl+C` (Excel'e yapıştırılır), uzun metin ve BLOB kısaltma.
- **Tablo yapısı:** Kolon ekle, adını ve tipini değiştir, sil; index ve kısıt (PK, UNIQUE, FK, CHECK) ekle ve sil; yeni tablo (SQL ile ya da **gridde kolonları tasarlayarak**, canlı SQL önizlemesiyle), tablo sil; bağımlılıklar. Her yönetim işleminin SQL'i alt alanda görünür.
- **Tablo verisi:** Tablo sekmesi önce ilk 100 satırı gösterir, aşağı indikçe 100'er satır daha yüklenir. Kolon başlığına tıklayınca satırlar **sunucuda** sıralanır (tablonun tamamı sıralanır, yalnız ekrandaki satırlar değil). **Düzenle** kipiyle hücre düzeltme, yeni kayıt ekleme ve kayıt silme (değişiklikler önce bellekte bekler; **Kaydet**'te net onayla tek işlemde çalışır, hata olursa hiçbiri uygulanmaz); **CSV'den içe aktarma** (ayraç ve kodlama tahmini, önizleme, kolon eşleme, tek işlem); tüm kayıtları silme (tablo adını yazdırarak); tabloyu **başka bir veritabanına kopyalama** (yapı ve veri).
- **Tablo filtresi:** Kolon başlıklarının altındaki **filtre satırı**: kutuya yazıp Enter'a basın (`ali` içerir, `ali*` ile başlar, `>10`, `<>5`, `10..20` arası, `2026-11-09` tarih, `-` boş, `!-` boş değil); yazarken kolonun mevcut değerlerinden en çok 10 tanesi **öneri listesi** olarak çıkar, seçince filtre uygulanır. Hücreye sağ tıkla da filtrelenir, istenirse üstteki kutuya `WHERE` koşulu yazılır. Filtre sunucuda çalışır; çalışan SQL alt alanda görünür; **Dışa aktar** filtreyi ve sıralamayı uygular.
- **İlişkili kayıtlar ve kolon özeti:** Tablo gridinde yabancı anahtar hücresine sağ tıklayıp **Bağlı kayda git** ile ana kaydı filtreli yeni sekmede açın; **Bu kaydı kullananlar** ile hangi tabloda kaç kaydın bu kaydı kullandığını görüp birini açın (birleşik anahtarlar dahil). Kolon başlığına sağ tıklayıp **Kolon özeti** ile filtreye uyan satırlarda sayı, dolu/boş, en küçük/en büyük, sayı kolonunda toplam ve ortalamayı görün; hesap sunucuda yapılır, yalnız ekrandaki satırlara bakılmaz.
- **Kolon işlemleri:** Kolonlar sekmesinde seçili kolon için **Birincil anahtar yap** (kolon boş olabiliyorsa Firebird 3.0 ve üstünde önce NOT NULL, sonra PRIMARY KEY; komutlar onay penceresinde yazılı) ve **Otomatik artan yap** (generator ve BEFORE INSERT trigger'ı, her Firebird sürümünde; numara kolondaki en büyük değerden devam eder). Firebird 2.5'te kolonun NOT NULL durumu sonradan değiştirilemediği için boş olabilen kolona birincil anahtar eklenemez; program nedenini ve çözümü yazar.
- **Script üretme:** Tabloya sağ tık > **Script üret** > CREATE, SELECT, INSERT, UPDATE, DELETE. Komutlar yeni sorgu sekmesinde açılır, çalıştırılmaz; UPDATE ve DELETE'in `WHERE`'i birincil anahtardan kurulur ve doldurulmadan hiçbir kayda dokunmaz.
- **Sorgu sonucu filtresi:** Tek bir `SELECT`'in sonucunda da kolon başlıklarının altında filtre satırı çıkar (sunucuda süzer; `Dışa aktar` süzülmüş sonucu aktarır).
- **SQL dosyası aç / kaydet:** Şeritte **SQL aç** (birden çok `.sql` dosyası, her biri yeni sorgu sekmesinde, çalıştırılmaz), **Kaydet** ve **Farklı kaydet** (`Ctrl+O`, `Ctrl+S`, `Ctrl+Shift+S`); `.sql` dosyası pencereye sürüklenip bırakılabilir. Kodlama otomatik anlaşılır. Değişmiş sekme kapatılırken Kaydet / Kaydetme / İptal sorulur.
- **INSERT script olarak dışa aktarma:** **Dışa aktar** penceresinde tablo ya da sorgu sonucunu `INSERT` komutları olarak yeni sorgu sekmesinde açma (çalıştırılmaz; en çok 50.000 satır, ikili BLOB NULL yazılır).
- **Veritabanı dokümanı:** Şeritte **Yönetim > Doküman**: tablo, kolon, kısıt, index, view, prosedür, trigger, generator, exception ve domain'leri tek bir HTML dosyasına yazar (internet ve JavaScript gerekmez, açıklamalar dahil). İlerleme penceresi ve iptal vardır.
- **Veri farkı:** Şeritte **Yönetim > Veri farkı**: iki tabloyu birincil anahtarla karşılaştırır (yalnız kaynakta, farklı, yalnız hedefte, aynı) ve hedefi kaynağa eşitleyen komutları yeni sekmede açar; komutlar **çalıştırılmaz**.
- **Sürüm denetimi:** Program açılırken arka planda GitHub'dan son sürümü sorar (ağ yoksa sessiz kalır); yeni sürüm varsa onayınızla zip dosyasını Indirilenler klasörüne indirir, çalışan programı değiştirmez. Hakkında penceresinde **Güncellemeyi denetle** düğmesi.
- **Tablo ve kolon açıklaması:** Tablo sekmesinin Kolonlar bölümünde **Açıklama** kolonu ile **Kolon açıklaması** ve **Tablo açıklaması** düğmeleri (`COMMENT ON`; boş bırakırsanız açıklama kaldırılır, çalışan SQL görünür).
- **Zamanlanmış otomatik yedek:** Şeritte **Yönetim > Yedek planla**: seçili bağlantı için klasör, her gün saat ve tutulacak yedek sayısı seçilir; Windows Görev Zamanlayıcı'ya görev kurulur (program kapalıyken de çalışır, kaçırılan yedek bilgisayar açılınca alınır). Şifre kayıtlı bağlantıdan okunur, hiçbir yere düz yazılmaz. Hiçbir yedek silinmez: fazlası klasörün `Eski` alt klasörüne taşınır. Pencerede **Şimdi yedekle** ve son kayıtlar vardır; program açılırken yedek başarısızsa, 2 günden eskiyse ya da görev silinmişse uyarı yazar.
- **Yedeği doğrula:** **Yedek planla** penceresinde en yeni yedeği yeni bir dosyaya geri yükler (canlı veritabanına dokunmaz; dosya silinmez, `Dogrulama` klasöründe kalır), tablo sayılarını ve kayıt sayılarını canlıyla karşılaştırır. Yalnız bu bilgisayardaki sunucuda çalışır.
- **Veritabanı özellikleri:** Şeritte **Yönetim > Veritabanı özellikleri**: sayfa boyutu, ODS, dialect, karakter seti, sweep aralığı, forced writes ve yer ayırma görünür; son üçü (`gfix` ile, bağlantılar açıkken, onay penceresiyle) değiştirilebilir.
- **Trigger aktif/pasif:** Ağaçta trigger'a sağ tık > **Pasif yap** / **Aktif yap** (onay penceresi, tek işlemde `ALTER TRIGGER`).
- **Ağaçta açıklama:** Tablo, view, prosedür, trigger, domain, exception ve generator'a sağ tık > **Açıklama** (`COMMENT ON`, boş bırakılırsa kaldırılır).
- **Küçük kolaylıklar:** Ağaçta nesne seçiliyken `Ctrl+C` adını panoya kopyalar; prosedüre sağ tık > **Çalıştırma komutu** (`SELECT * FROM` ya da `EXECUTE PROCEDURE`, parametreler `NULL` yer tutucu, çalıştırılmaz); tablo sekmesinde **Kayıt say** (`COUNT(*)`, filtreyle); view'a çift tıklayınca ilk 100 satır yeni sorgu sekmesinde gelir; SQL editöründe `Ctrl+Shift+7` (ya da `Ctrl+/`) seçili satırları yorum yapar ya da yorumu kaldırır.
- **Sonuç gridine sağ tık:** **Kopyala**, **Başlıklarla kopyala** ve **Kolonu IN listesi olarak kopyala** (yüklenmiş satırların değerleri, tekrarsız, `('a', 'b')` ya da `(1, 2)` biçiminde; NULL alınmaz).
- **Ağaç süzgeci:** Ağacın üstündeki kutuya yazdıkça açık bağlantılarda yalnız adında o yazı geçen nesneler kalır (sunucuya gidilmez, `Esc` temizler).
- **Satırı INSERT olarak kopyala:** Tablo gridinde sağ tık; seçili satırlar `INSERT INTO ...` komutu olarak panoya gelir, hiçbir şey çalışmaz.
- **Sorgu parametreleri:** Sorguda `:AD` varsa çalıştırmadan önce değerler küçük bir pencerede sorulur (sekme son değerleri hatırlar).
- **Oturumu geri getirme:** Açılışta son oturumdaki bağlantılar ve sorgu/tablo sekmeleri geri getirilsin mi diye sorulur; sorgular çalıştırılmaz.
- **Kayıt kartı:** Gridde sağ tık > **Kayıt kartı**; seçili kaydın kolonları alt alta ayrı pencerede, Önceki / Sonraki ile gezilir (yalnız okur).
- **Elle transaction:** Sorgu şeridinde **İşlem başlat**, **Commit**, **Rollback**. İşlem açıkken sekmenin komutları Commit'e kadar kalıcı olmaz, başka bağlantılar görmez; sekme başlığı ve durum çubuğu işlemi gösterir; açık işlemli sekme kapatılırken Commit / Rollback / İptal sorulur.
- **SQL biçimlendirme:** Sorgu editöründe `Ctrl+Shift+F` ya da **Biçimlendir**: seçili yazıyı (seçim yoksa tümünü) satırlara böler ve anahtar kelimeleri büyük harf yapar; yalnız boşluk ve harf büyüklüğü değişir, çalıştırmaz, `Ctrl+Z` ile geri alınır.
- **Bul / Değiştir:** `Ctrl+F` / `Ctrl+H`: sonrakini bul, değiştir, tümünü değiştir (büyük/küçük harf ve tüm kelime seçenekleriyle; tek adımda geri alınır).
- **Editörde satır işlemleri:** `Ctrl+D` satırı (ya da seçili satırları) çoğaltır, `Alt+Yukarı` / `Alt+Aşağı` taşır, `Ctrl+Shift+K` siler, `Ctrl+G` satıra gider, `Ctrl+Shift+U` / `Ctrl+U` seçili yazıyı büyük / küçük harf yapar.
- **IN listesi:** `Ctrl+Shift+L` seçili satırları `('a', 'b')` listesine çevirir, `Ctrl+Shift+V` panodaki satırları (örneğin Excel kolonu) IN listesi olarak yapıştırır. `Ctrl+Z` ile geri alınır.
- **Sonuç gridinde kopyalama (sağ tık):** "Kolon adlarını kopyala" (`A, B, C`), tablo sekmesinde "Kolonlarla SELECT kopyala" (`SELECT A, B, C FROM TABLO`) ve "JSON olarak kopyala" (yüklenmiş satırlar, her satır bir nesne; NULL `null`, tarih ISO yazı, ikili BLOB `null`).
- **Kısayollar penceresi, F3, Ctrl+F, sekme adı, yol kopyalama:** `F1` (ya da Görünüm > Kısayollar) bütün klavye kısayollarını bir listede gösterir; editörde `F3` / `Shift+F3` sonraki / önceki eşleşmeyi bulur; tablo sekmesinde `Ctrl+F` filtre kutusuna geçer; sekmeye sağ tık "Sekmeyi yeniden adlandır"; bağlantıya sağ tık "Yolu kopyala"; Görünüm > "Ağacı daralt"; ağaçta `Enter` çift tık gibi açar, `F5` seçili bağlantıyı yeniler; pencere başlığı açık sekmenin adını gösterir.
- **JSON olarak dışa aktar, INSERT kopyala:** Dışa aktar penceresinde dosya adı `.json` ile biterse (ya da dosya seçerken JSON filtresi seçilirse) sonuç JSON dizisi olarak yazılır; sorgu sonucuna sağ tık "Satırı INSERT olarak kopyala" (`TABLO_ADI` yazılır, çalıştırılmaz).
- **Sekme geçişi ve SQL değeri kopyalama:** `Ctrl+Tab` / `Ctrl+Shift+Tab` sonraki / önceki sekmeye, `Alt+1` .. `Alt+9` o sıradaki sekmeye geçer; sonuç gridine ve tablo sekmesine sağ tık "Değeri SQL olarak kopyala" aktif hücreyi `'metin'`, `12` ya da `NULL` biçiminde panoya alır.
- **Komut ve liste kısayolları:** `Ctrl+Enter` imlecin bulunduğu komutu (seçim varsa seçimi) çalıştırır, `F5` hepsini; tablo, tablo listesi ve kullanıcılar sekmesinde `F5` yeniler; editörde `Ctrl+Shift+L` seçili satırları `('a', 'b')` ya da `(1, 2)` biçiminde IN listesine çevirir.
- **Sekmeyi geri aç ve çoğalt:** `Ctrl+Shift+T` son kapatılan sorgu sekmesini geri getirir; sekmeye sağ tıkla **Sekmeyi çoğalt**. Sorgular kendiliğinden çalışmaz.
- **Değer dağılımı:** Kolon başlığına sağ tık; her değerin kaç kez geçtiği yeni sorgu sekmesinde listelenir.
- **Kaydı çoğalt:** Tablo düzenleme kipinde sağ tık; kaydın değerleriyle yeni kayıt eklenir (birincil anahtar, BLOB ve hesaplanan kolonlar boş kalır), **Kaydet**'te onayla yazılır.
- **Tümünü kopyala:** Sorgu sonucu gridinde sağ tık; yüklenmiş satırların hepsi, istenirse kolon adlarıyla, panoya gelir.
- **Boyut raporu:** Şeritte **Yönetim > Boyut**: veritabanı dosya boyutu ve tablo başına kayıt, kolon ve index sayısı (yalnız okur).
- **Bağlantıyı sına, canlı veritabanı işareti:** Bağlantı penceresinde **Sına** (hiçbir şey kaydetmeden bağlanıp sürümü gösterir) ve **Şifreyi göster** (yalnız yeni yazılan şifre; kayıtlı şifre gösterilmez). **Canlı veritabanı** işaretli bağlantı ağaçta kırmızı görünür, durum çubuğunda CANLI yazar ve tehlikeli işlem onaylarının başına uyarı eklenir.
- **Arama ve toplamlar:** Geçmiş penceresinde arama; kayıt kartında kolon araması ve **Boşları gizle**; gridde Ctrl+tıkla birden fazla satır seçip sayı kolonuna sağ tık > **Seçili satırların toplamı**.
- **Uzun iş ve oturum:** 5 saniyeden uzun sorgu bittiğinde başka programdaysanız görev çubuğu yanıp söner; oturum dakikada bir de kaydedilir. **Dışa aktar** penceresinde **Bitince dosyayı klasörde göster**.
- **Sorguyu durdur:** Uzun süren sorguda geçen süreyi gösteren bir pencere çıkar; **Sorguyu durdur** (ya da `Esc`) sunucudaki komutu iptal eder.
- **Grid sağ tık:** **Markdown olarak kopyala**, **CSV olarak kopyala**, **Kolona git**, **Kayda git**, **Sonuçta bul** (`F3` sonrakine gider). Kayıt kartında değeri (BLOB dahil) dosyaya kaydedebilirsiniz.
- **Sekme ve mesaj alanı menüleri:** Diğer ya da sağdaki sekmeleri kapat, sekmeyi sola / sağa taşı, son SQL dosyaları, dosyanın klasörünü aç; mesajları temizle ve dosyaya kaydet.
- **Editör sağ tık ve satır kaydırma:** Geri al, Kes, Kopyala, Yapıştır, Tümünü seç ve **Satır kaydırma** (seçim hatırlanır).
- **Ağaçta yeni kısayollar:** Script'i panoya kopyala, adı sorguya ekle, daldaki adları kopyala, trigger'ın tablosunu aç, yerel bağlantıda veritabanı klasörünü aç; bağlantı listesini **dışa / içe aktar** (şifreler dosyaya yazılmaz).
- **Liste kopyalama ve panel boyutu:** Tablo listesi, tablo yapısı, aktif bağlantılar, SQL geçmişi, Ara ve Boyut listeleri panoya kopyalanır; sol ağacın genişliği ve mesaj alanının yüksekliği hatırlanır.
- **Bağlantı ağacı:** Klasör içinde klasör (sürükle-bırak, "Alt klasör ekle") ve şeritte **Tüm bağlantıları kes**.
- **Arama:** Şeritte **Yönetim > Ara**: tablo, view, prosedür, trigger ve exception adlarında ve kolon adlarında arar; istenirse view, prosedür ve trigger kaynak metinlerinin içinde de arar (eşleşen satır görünür). Sonuca çift tıklayınca nesne açılır.
- **Ağaçta kolonlar ve sürükle-bırak:** Tablo ve view'ın altında kolonlar (tip, PK, NOT NULL) açılır; nesne ya da kolon adı ağaçtan editöre sürüklenir.
- **Editörde gezinme:** `F12` imlecin üstündeki nesneyi açar; sağ tık **\* yerine kolon adlarını yaz** (tek tablolu `SELECT`); `Ctrl+P` ile **Hızlı aç**; `Ctrl+R` sonuç alanını gizler.
- **Sonuç ve sekmeler:** Gridde **kolonu gizle**, **bu değere göre süz**, **sonucu ayrı pencerede tut**; sekmeyi **sabitle** (toplu kapatmada açık kalır); tablo sekmesinde **DDL** alt sekmesi; **HTML** olarak dışa aktarma; tablo listesinde arama.
- **Bağlantı rengi ve yeniden bağlanma:** Bağlantıya renk verilir (ağaç ve sekme şeridi); bağlantı koparsa yeniden bağlanılsın mı diye sorulur, komut kendiliğinden tekrar çalışmaz.
- **Veritabanı:** Yeni veritabanı oluşturma (karakter seti seçilir, var olan dosya ezilmez); sorguda `CREATE`/`ALTER`/`DROP` sonrası ağacın kendiliğinden yenilenmesi; **aktif bağlantılar** (kim bağlı, ne çalışıyor, en eski işlem; onaylı bağlantı koparma).
- **Nesne yönetimi:** Prosedür, trigger ve view düzenleme; domain, exception ve generator oluşturma, düzenleme, silme. Script üretme (`CREATE`) ve tüm veritabanının metadata çıkarımı.
- **Kullanıcılar ve yetkiler:** Kullanıcı yönetimi; tablo, view ve prosedür yetkilerini görüntüleme, verme ve geri alma.
- **Bakım:** Veritabanı bakımı: önce ayrıntılı rapor (tablo ve index durumu, temizlenecek kayıtlar, yeniden kurulacak index'ler, bozuk kayıt taraması, işlem sayaçları), onaydan sonra sweep, index yeniden kurma ve istatistik yenileme; bakım sonrası "önce → sonra" farkı. **Yeniden yarat** (yedekle ve yeni dosyaya geri yükle) ile dosya küçülür. İlerleme çubuğu, geçen süre ve iptal vardır. SYSDBA ya da yetkili kullanıcı gerekir.
- **Index önerisi:** Sorgu sekmesinde **Index öner**: sorgunun planında index'siz taranan büyük tablolar için hangi kolonlara index konabileceğini söyler (önce sabit değerli koşullar, sonra JOIN kolonları), onayınızla oluşturur ve planı önce / sonra gösterir.
- **Yedek ve kopyalama:** `gbak` ile yedekleme ve geri yükleme (2.5, 3.0, 4.0 ve 5.0 sunucularında; ilerleme çubuğu ve dosya boyutuyla); bağlantıya sağ tık > **Veritabanını kopyala** (yedekle ve yeni dosyaya geri yükle; var olan dosya ezilmez) ve **Klonla** (bağlantıyı çoğalt); tablo verisini CSV olarak dışa aktarma.
- **Çoklu veritabanı:** Aynı `SELECT`'i birçok veritabanında çalıştırıp sonuçları tek tabloda birleştirme; iki veritabanının şema farkı; birçok veritabanında `UPDATE` (önce önizleme, sonra net bir onay penceresi).
- **Güvenlik ilkeleri:** Tehlikeli işlemler (silme, `WHERE`'siz güncelleme, toplu işlem) net bir onay penceresi ister. Hiçbir şey sessizce silinmez.

## Bilinen sınırlar

- **Kiril alfabesi:** WIN1251 karakter setli veritabanında gerçek Kiril metin bozuk görünebilir (FireDAC, WIN1251'i Windows'un kod sayfasıyla çözüyor). Denerseniz sonucu Issues'a yazmanız çok yardımcı olur. Türkçe karakterler (WIN1254 ve gerçek veritabanlarında denenen biçimler) sorunsuz.
- **Toplu güncelleme önizlemesi** satır verisini geri alır ama tetikleyicilerin dış etkilerini (generator değeri, dış dosya, UDF) geri alamaz.
- **Tablo kopyalama** yabancı anahtarları, tetikleyicileri, yetkileri ve generator değerlerini kopyalamaz (pencerede yazar). Tablo tasarımında yabancı anahtar ve index yoktur, tablo oluştuktan sonra tablo sekmesinden eklenir.
- **Düzenleme kipi** yalnızca birincil anahtarı olan tablolarda açılır. Boş metin hücresi boş yazı (`''`) olarak kalır, NULL yapmanın ayrı yolu yoktur; CSV içe aktarmada boş hücre NULL olur.
- Hedeflenen Firebird sürümleri 2.5, 3.0, 4.0 ve 5.0'dır. Gerçek veritabanında 2.5.9 ve 5.0.4 ile denendi; önceki sürümlerdeki özellikler mantık testleriyle 3.0.14 ve 4.0.7 ile de denendi. **0.20 sürümündeki yeni özellikler 2.5.9, 3.0.14 ve 4.0.7'de testle denendi, 4.0.7'de ekranda da gösterildi.** **0.19 sürümündeki sorguyu durdurma 2.5.9, 3.0.14 ve 4.0.7'de testle denendi; kopyalama ve menü özellikleri 3.0.14 ve/veya 4.0.7'de testle denendi, 2.5'te denenmedi.** **0.18 sürümündeki bağlantı sınama, canlı veritabanı işareti, arama, toplam ve klasörde gösterme özellikleri 4.0.7'de testle denendi; 2.5 ve 3.0'da denenmedi. 0.17 sürümünde gelen 14 editör kısayolu (satır birleştirme, sıralama, tekrar atma, tırnak vb.) sadelik için 0.18'de kaldırıldı.** **0.17 sürümündeki editör kısayolları (Ctrl+Enter, satır birleştirme, sıralama, tekrar atma, tırnak, IN listesi, sayım sorgusu vb.) ve sonuç gridi sağ tık kopyalama (kolon adları, SELECT, JSON) gerçek SynEdit ve bellek tablosu üzerinde testle, Ctrl+Enter, satır kısayolları, F5 ile sekme yenileme ve grid menüleri 4.0.7'de elle denendi.** **0.16 sürümündeki sekmeyi geri açma, sekmeyi çoğaltma ve değer dağılımı 3.0.14 ve 4.0.7'de testle, 4.0.7'de elle de denendi.** **0.15 sürümündeki editör kısayolları (büyük/küçük harf, satır silme, satıra git) gerçek SynEdit üzerinde testle denendi; yazı boyu, sekme kısayolları ve sorgu sonucunda kolon özeti 4.0.7'de elle denendi.** **0.14 sürümündeki kaydı çoğaltma ve boyut raporu 3.0.14 ve 4.0.7'de testle denendi; bul / değiştir, kaydı çoğaltma, tümünü kopyalama ve satır çoğaltma/taşıma 4.0.7'de, boyut raporu 3.0.14 ve 4.0.7'de elle de denendi; SQL biçimlendirme yalnız testle denendi.** **0.13 sürümündeki sorgu parametreleri ve elle transaction 3.0.14 ve 4.0.7'de testle denendi; ağaç süzgeci, oturumu geri getirme, kayıt kartı ve elle transaction 3.0.14'te elle de denendi.** **0.12 sürümündeki ağaçta açıklama, çalıştırma komutu, kayıt sayma ve view verisi 3.0.14 ve 4.0.7'de testle denendi; sonuç gridi sağ tık menüsü 3.0.14'te elle denendi.** **0.11 sürümündeki yedek planı, yedeği doğrulama, veritabanı özellikleri, trigger aktif/pasif yapma ve açıklama yazma 3.0.14 ve 4.0.7'de geçici veritabanıyla testle denendi; yedek planı ve trigger aktif/pasif yapma 2.5.9'da elle de denendi, yedeği doğrulama elle denenmedi.** **0.10 sürümündeki Doküman ve Veri farkı 5.0.4'te testle denendi; yetkisiz kullanıcı cümlesi 4.0.7'de denendi. 0.9 sürümündeki birincil anahtar / otomatik artan yapma, script üretme ve sorgu sonucu filtresi 3.0.14 ve 4.0.7'de geçici veritabanıyla testle denendi; filtre satırı 2.5.9'da elle de denendi. 0.8 sürümündeki ilişkili kayıtlar, kolon özeti ve arama özellikleri 3.0.14 ve 4.0.7'de geçici veritabanıyla testle denendi. 0.6 sürümündeki bakım, veritabanı kopyalama ve yedek 2.5.9, 3.0.14, 4.0.7 ve 5.0.4'te denendi. 0.5 sürümündeki özellikler (veri düzenleme, içe aktarma, tablo kopyalama, tasarım, aktif bağlantılar) yalnızca 2.5.9 ve 5.0.4'te denendi; 3.0 ve 4.0'da henüz denenmedi.**
- Arayüzün bazı pencereleri yalnızca sahibi tarafından elle denendi; her aşamanın raporunda neyin denenmediği yazılıdır.

## Yeni dil ekleme

Program Türkçe, İngilizce ve Almanca gelir; bu üç dil her sürümde eksiksiz tutulur. Başka bir dili herkes ekleyebilir, kod derlemek gerekmez:

1. `%LOCALAPPDATA%\FirebirdYonetici\paket\Diller` klasörünü açın (program bir kez çalışmış olmalı).
2. `en.json` dosyasını kopyalayıp adını dil koduna çevirin (örneğin `ru.json`, `pt-BR.json`).
3. Dosyadaki `DIL_ADI` değerini dilin kendi adıyla yazın (örneğin `Русский`), diğer değerleri çevirin.
4. Programı yeniden açın; dil seçim listesinde görünür.

Çevirmediğiniz anahtarlar İngilizce görünür, program bozulmaz. Yeni sürümlerde eklenen anahtarlar topluluk dillerinde İngilizce kalabilir. Çevirinizi GitHub Issues üzerinden gönderirseniz sürüme ekleyebiliriz.

## Derleme

RAD Studio 12 (Athens) gerekir. SQL editörü için **SynEdit (TurboPack)** kütüphane yolunda olmalıdır (kaynak: https://github.com/TurboPack/SynEdit, depoda yer almaz). Firebird 5.0 64 bit istemci dosyaları `SonDerleme.bat` başındaki `FBKAYNAK` yolundan alınır; kendi bilgisayarınıza göre değiştirin.

- IDE: `Kaynak\FirebirdManagementStudio.dproj` dosyasını açın, **Win64 / Release** derleyin.
- Komut satırı: `Derle.bat` (rsvars.bat + msbuild). Önce `PaketHazirla.bat` çalışır: diller, ikonlar, tema ve Firebird istemcisi `Kaynak\Paket.zip` olur ve exe'nin içine gömülür. Çıktı `bin\Win64\Release\FirebirdManagementStudio.exe`.
- Dağıtım paketi: `Dagit.bat` (derlenmiş exe ile lisans dosyalarını zipler, `dagitim\` klasörüne koyar).

Tek bir `fbclient.dll` (5.0, 64 bit) yüklenir; 2.5, 3.0, 4.0 ve 5.0 sunuculara onunla bağlanılır.

## Güvenlik

- Bağlantı şifreleri diske düz yazılmaz. İstenirse Windows DPAPI ile şifrelenir ve yalnızca aynı Windows kullanıcısı çözebilir.
- Bağlantı dosyası `%APPDATA%\FirebirdYonetici\baglantilar.json`. `.gitignore` bunu, `*.fdb` dosyalarını ve derleme çıktılarını dışarıda tutar.

## Deneme

`Test` klasöründe komut satırı deneme programları vardır (`SorguTest`, `DDLTest`, `CokluSorguTest`, `SemaFarkTest`, `TopluGuncelleTest`, `GorunumTest` vb.). Her biri kendi `...Derle.bat` dosyasıyla derlenir, kendi geçici veritabanını açar, gerçek verilere dokunmaz ve hata sayısını çıkış kodu olarak verir. Kullanıcı için gerekmez.

## Katkı ve geri bildirim

Hata, fikir ve öneri için GitHub Issues kullanın: [Fikir ve öneri yaz](https://github.com/muabbet/FirebirdManagementStudio/issues/new/choose) (hazır şablonlar var). Programda **Hakkında** penceresindeki **Fikir ve öneri** düğmesi de aynı sayfayı açar. Proje kişisel olduğundan yanıt süresi garanti edilmez. Kod yazım ilkeleri (basit, sade, formlar ince) `CLAUDE.md` dosyasındadır.

## Lisans

Projenin kendi kodu **MIT** lisansıdır (`LICENSE`). Kullanılan harici bileşenlerin lisansları `LISANSLAR.md` dosyasında listelenir (SynEdit: MPL 1.1, Firebird istemcisi: IDPL, Tabler Icons: MIT).
