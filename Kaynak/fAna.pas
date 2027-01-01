{ fAna.pas- Ana form: sol agac, sag sekmeler, alt sonuc alani, ust arac cubugu.
  Form sadece arayuzu bilir; is uBaglanti, uMetadata, uSorgu unit'lerindedir.

  Agac: kokte klasorler ve kayitli baglantilar durur. Baglanti acilinca altinda yedi dal (Tablolar, View'lar,
  Prosedurler, Trigger'lar, Domain'ler, Exception'lar, Generator'lar) dolar. Birden fazla
  baglanti ayni anda acik olabilir. Her agac dugumunun Data alani bir
  TAgacOgesi'ni gosterir; dugumun ne oldugu orada yazar. }
unit fAna;

interface

uses
  Winapi.Windows, Winapi.Messages, Winapi.ShellAPI, System.SysUtils, System.Classes, System.Generics.Collections,
  Vcl.Controls, Vcl.Dialogs, Vcl.Graphics, Vcl.Forms, Vcl.ComCtrls, Vcl.ExtCtrls, Vcl.StdCtrls,
  Vcl.Menus, Vcl.ImgList, Vcl.VirtualImageList, Vcl.BaseImageCollection,
  Vcl.ImageCollection, Vcl.Clipbrd,
  uDil, uIkon, uSerit, uOnay, uBaglanti, uMetadata, uSorgu, uDDL, fBaglanti, fMetinSor, fMetadataCikar, fYedek,
  fTabloSekme, fSorguSekme, fKullanicilar, fProsedurSekme, fGeneratorDeger, uProsedur, uNesneYonet, uYetki, fYetkiler, fCokluSorgu, fTopluGuncelle, fTabloListe, fSemaFark, fHakkinda, uYonetici, uYedekPlan, fYedekPlan, fVeritabaniOzellik, fBoyut, fTabloKopya, fAktifBaglanti, fTabloTasarim, fBakim, uKlonla, uYedek, fIlerleme, fIndeksOner, uAra, fAra, uSqlDosya, uDokuman, fVeriFark, uGuncelleme, uUygulama,
  System.IOUtils, System.Math, fHizliAc, uSonDosya, uTetikleyiciDurum, uAciklama, uOturum, uKapatilan, uEditor, fBulDegistir, fKisayollar, fBekle;

type
  TAgacTuru = (atKlasor, atBaglanti, atDal, atNesne, atKolon);

  { Dalin icindeki bir nesne: agacta gorunen yazi (tetikleyicide tablo adiyla), asil ad ve ikon. }
  TDalNesnesi = record
    Metin: string;
    Ad: string;
    Ikon: Integer;
    Pasif: Boolean;
    Duzenlenemez: Boolean;
  end;

  { Agac dugumunun kimligi. BaglantiAd: dugumun ait oldugu kayitli baglanti
    (klasorde bos). Ad: klasor adi veya nesne adi. DalNo: dal ve nesne icin. }
  TAgacOgesi = class
    Tur: TAgacTuru;
    BaglantiAd: string;
    Ad: string;
    DalNo: Integer;
    { Yalniz tetikleyici nesnesinde: pasif ise agacta soluk cizilir; DDL tetikleyicisinde script/duzenleme yok. }
    Pasif: Boolean;
    Duzenlenemez: Boolean;
    { Yalniz baglanti dugumunde: canli veritabani (agacta kirmizi). }
    Canli: Boolean;
    { Yalniz baglanti dugumunde: secilen renk (0 = yok). }
    RenkNo: Integer;
    { Yalniz dal dugumunde: sunucudan okunan tum nesneler. Agac suzgeci bunlardan adi uyanlari gosterir
      (suzgec degisince sunucuya gidilmez). }
    Tumu: TArray<TDalNesnesi>;
  end;

  TfrmAna = class(TForm)
    pnlUst: TPanel;
    pnlDil: TPanel;
    cmbDil: TComboBox;
    btnYonetici: TButton;
    stbDurum: TStatusBar;
    pnlSol: TPanel;
    edtSuzgec: TEdit;
    tvNesneler: TTreeView;
    bolSol: TSplitter;
    pnlSag: TPanel;
    pcCalisma: TPageControl;
    bolAlt: TSplitter;
    memSonuc: TMemo;
    icIkonlar: TImageCollection;
    vilIkonlar: TVirtualImageList;
    pmNesne: TPopupMenu;
    miAc: TMenuItem;
    miBagimliliklar: TMenuItem;
    miYetkiler: TMenuItem;
    miScriptUret: TMenuItem;
    miProsedurCagri: TMenuItem;
    miTabloScript: TMenuItem;
    miTsCreate: TMenuItem;
    miTsSelect: TMenuItem;
    miTsInsert: TMenuItem;
    miTsUpdate: TMenuItem;
    miTsDelete: TMenuItem;
    miNesneDuzenle: TMenuItem;
    miTetikDurum: TMenuItem;
    miYeniTabloTasarim: TMenuItem;
    miYeniNesne: TMenuItem;
    miDomVarsayilan: TMenuItem;
    miDomKontrol: TMenuItem;
    miDomAd: TMenuItem;
    miGenDeger: TMenuItem;
    miTabloKopyala: TMenuItem;
    miTabloBosalt: TMenuItem;
    miAciklama: TMenuItem;
    miAdlariKopyala: TMenuItem;
    miAdiSorguya: TMenuItem;
    miDigerleriniKapat: TMenuItem;
    miSagdakileriKapat: TMenuItem;
    miScriptKopyala: TMenuItem;
    miDbKlasoru: TMenuItem;
    miMesajKopyala: TMenuItem;
    miMesajHepsi: TMenuItem;
    miMesajTemizle: TMenuItem;
    miMesajKaydet: TMenuItem;
    miSonDosyalar: TMenuItem;
    pmMesaj: TPopupMenu;
    miBagDisaAktar: TMenuItem;
    miBagIceAktar: TMenuItem;
    miSekmeSola: TMenuItem;
    miSekmeSaga: TMenuItem;
    miTablosunuAc: TMenuItem;
    miSekmeKlasor: TMenuItem;
    miNesneSil: TMenuItem;
    miBaglan: TMenuItem;
    miKes: TMenuItem;
    miYenile: TMenuItem;
    miDuzenle: TMenuItem;
    miKaldir: TMenuItem;
    miMetadataCikar: TMenuItem;
    miYedek: TMenuItem;
    miKlonla: TMenuItem;
    miVeritabaniKopyala: TMenuItem;
    miKlasorAdi: TMenuItem;
    miKlasorKaldir: TMenuItem;
    miYeniKlasor: TMenuItem;
    pmSekme: TPopupMenu;
    miSekmeKapat: TMenuItem;
    miSekmeYenile: TMenuItem;
    miTumSekmeleriKapat: TMenuItem;
    miSekmeCogalt: TMenuItem;
    miSekmeGeriAc: TMenuItem;
    miSekmeAdlandir: TMenuItem;
    miYolKopyala: TMenuItem;
    procedure FormCreate(Sender: TObject);
    procedure FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
    procedure pcCalismaChange(Sender: TObject);
    procedure FormDestroy(Sender: TObject);
    procedure btnYeniBaglantiClick(Sender: TObject);
    procedure btnKlonlaClick(Sender: TObject);
    procedure btnBaglanClick(Sender: TObject);
    procedure btnTumKesClick(Sender: TObject);
    procedure btnYeniSorguClick(Sender: TObject);
    procedure btnCokluSorguClick(Sender: TObject);
    procedure btnTopluGuncelleClick(Sender: TObject);
    procedure btnSemaFarkiClick(Sender: TObject);
    procedure btnCalistirClick(Sender: TObject);
    procedure btnPlanClick(Sender: TObject);
    procedure btnIslemBaslatClick(Sender: TObject);
    procedure btnCommitClick(Sender: TObject);
    procedure btnRollbackClick(Sender: TObject);
    procedure btnIndeksOnerClick(Sender: TObject);
    procedure btnGecmisClick(Sender: TObject);
    procedure btnBicimleClick(Sender: TObject);
    procedure btnBulClick(Sender: TObject);
    procedure btnSqlAcClick(Sender: TObject);
    procedure btnSqlKaydetClick(Sender: TObject);
    procedure btnSqlFarkliKaydetClick(Sender: TObject);
    procedure btnMetadataClick(Sender: TObject);
    procedure btnYedekClick(Sender: TObject);
    procedure btnYedekPlanClick(Sender: TObject);
    procedure btnKullanicilarClick(Sender: TObject);
    procedure btnAktifBaglantiClick(Sender: TObject);
    procedure btnBakimClick(Sender: TObject);
    procedure btnOzellikClick(Sender: TObject);
    procedure btnAraClick(Sender: TObject);
    procedure btnDokumanClick(Sender: TObject);
    procedure btnVeriFarkiClick(Sender: TObject);
    procedure btnBoyutClick(Sender: TObject);
    procedure btnYenileClick(Sender: TObject);
    procedure cmbDilChange(Sender: TObject);
    procedure btnYoneticiClick(Sender: TObject);
    procedure tvNesnelerChange(Sender: TObject; Node: TTreeNode);
    procedure tvNesnelerCustomDrawItem(Sender: TCustomTreeView; Node: TTreeNode; State: TCustomDrawState;
      var DefaultDraw: Boolean);
    procedure tvNesnelerDblClick(Sender: TObject);
    procedure tvNesnelerMouseDown(Sender: TObject; Button: TMouseButton;
      Shift: TShiftState; X, Y: Integer);
    procedure tvNesnelerDragOver(Sender, Source: TObject; X, Y: Integer;
      State: TDragState; var Accept: Boolean);
    procedure tvNesnelerDragDrop(Sender, Source: TObject; X, Y: Integer);
    procedure pmNesnePopup(Sender: TObject);
    procedure miAcClick(Sender: TObject);
    procedure miBagimliliklarClick(Sender: TObject);
    procedure miYetkilerClick(Sender: TObject);
    procedure miScriptUretClick(Sender: TObject);
    procedure miProsedurCagriClick(Sender: TObject);
    procedure miTabloScriptClick(Sender: TObject);
    procedure miNesneDuzenleClick(Sender: TObject);
    procedure miTetikDurumClick(Sender: TObject);
    procedure miYeniNesneClick(Sender: TObject);
    procedure miYeniTabloTasarimClick(Sender: TObject);
    procedure miDomVarsayilanClick(Sender: TObject);
    procedure miDomKontrolClick(Sender: TObject);
    procedure miDomAdClick(Sender: TObject);
    procedure miGenDegerClick(Sender: TObject);
    procedure miNesneSilClick(Sender: TObject);
    procedure miTabloBosaltClick(Sender: TObject);
    procedure miAciklamaClick(Sender: TObject);
    procedure miTabloKopyalaClick(Sender: TObject);
    procedure miBaglanClick(Sender: TObject);
    procedure miKesClick(Sender: TObject);
    procedure miYenileClick(Sender: TObject);
    procedure miDuzenleClick(Sender: TObject);
    procedure miKaldirClick(Sender: TObject);
    procedure miMetadataCikarClick(Sender: TObject);
    procedure miYedekClick(Sender: TObject);
    procedure miVeritabaniKopyalaClick(Sender: TObject);
    procedure miKlasorAdiClick(Sender: TObject);
    procedure miKlasorKaldirClick(Sender: TObject);
    procedure miYeniKlasorClick(Sender: TObject);
    procedure miSekmeKapatClick(Sender: TObject);
    procedure miSekmeYenileClick(Sender: TObject);
    procedure miTumSekmeleriKapatClick(Sender: TObject);
    procedure miSekmeCogaltClick(Sender: TObject);
    procedure miSekmeGeriAcClick(Sender: TObject);
    procedure miSekmeAdlandirClick(Sender: TObject);
    procedure miAdlariKopyalaClick(Sender: TObject);
    procedure miAdiSorguyaClick(Sender: TObject);
    procedure miDigerleriniKapatClick(Sender: TObject);
    procedure miSagdakileriKapatClick(Sender: TObject);
    procedure miScriptKopyalaClick(Sender: TObject);
    procedure miDbKlasoruClick(Sender: TObject);
    procedure miMesajKopyalaClick(Sender: TObject);
    procedure miMesajHepsiClick(Sender: TObject);
    procedure miMesajTemizleClick(Sender: TObject);
    procedure miMesajKaydetClick(Sender: TObject);
    procedure pmMesajPopup(Sender: TObject);
    procedure miSonDosyaClick(Sender: TObject);
    procedure miBagDisaAktarClick(Sender: TObject);
    procedure miBagIceAktarClick(Sender: TObject);
    procedure miSekmeSolaClick(Sender: TObject);
    procedure miSekmeSagaClick(Sender: TObject);
    procedure miTablosunuAcClick(Sender: TObject);
    procedure miSekmeKlasorClick(Sender: TObject);
    procedure miYolKopyalaClick(Sender: TObject);
    procedure btnAgacDaraltClick(Sender: TObject);
    procedure btnKisayollarClick(Sender: TObject);
    procedure btnHizliAcClick(Sender: TObject);
    procedure DugumuAc(Dugme: TTreeNode);
    procedure pmSekmePopup(Sender: TObject);
    procedure tvNesnelerMouseMove(Sender: TObject; Shift: TShiftState; X, Y: Integer);
    procedure tvNesnelerKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
    procedure tvNesnelerExpanding(Sender: TObject; Node: TTreeNode; var AllowExpansion: Boolean);
    procedure edtSuzgecChange(Sender: TObject);
    procedure edtSuzgecKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
    procedure pcCalismaMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
    procedure btnAyrintiClick(Sender: TObject);
    procedure btnTumKapatClick(Sender: TObject);
  protected
    { Pencereye dosya surukleyip birakilabilsin (.sql dosyalari yeni sorgu sekmesinde acilir). }
    procedure CreateWnd; override;
    procedure DosyaBirakildi(var Mesaj: TWMDropFiles); message WM_DROPFILES;
  private
    icSerit: TImageCollection;
    FSerit: TSerit;
    btnYeniBaglanti: TSeritDugmesi;
    btnKlonla: TSeritDugmesi;
    btnBaglan: TSeritDugmesi;
    btnTumKes: TSeritDugmesi;
    btnYenile: TSeritDugmesi;
    btnYeniSorgu: TSeritDugmesi;
    btnCokluSorgu: TSeritDugmesi;
    btnTopluGuncelle: TSeritDugmesi;
    btnSemaFarki: TSeritDugmesi;
    btnAyrinti: TSeritDugmesi;
    btnTumKapat: TSeritDugmesi;
    btnAgacDaralt: TSeritDugmesi;
    btnKisayollar: TSeritDugmesi;
    btnHizliAc: TSeritDugmesi;
    FRenkSeridi: TPanel;
    FMiSekmeSabitle: TMenuItem;
    btnCalistir: TSeritDugmesi;
    btnIslemBaslat: TSeritDugmesi;
    btnCommit: TSeritDugmesi;
    btnRollback: TSeritDugmesi;
    btnPlan: TSeritDugmesi;
    btnIndeksOner: TSeritDugmesi;
    btnGecmis: TSeritDugmesi;
    btnBicimle: TSeritDugmesi;
    btnBul: TSeritDugmesi;
    btnSqlAc: TSeritDugmesi;
    btnSqlKaydet: TSeritDugmesi;
    btnSqlFarkliKaydet: TSeritDugmesi;
    btnMetadata: TSeritDugmesi;
    btnYedek: TSeritDugmesi;
    btnYedekPlan: TSeritDugmesi;
    btnOzellik: TSeritDugmesi;
    btnKullanicilar: TSeritDugmesi;
    btnAktifBaglanti: TSeritDugmesi;
    btnBakim: TSeritDugmesi;
    btnAra: TSeritDugmesi;
    btnDokuman: TSeritDugmesi;
    btnVeriFarki: TSeritDugmesi;
    btnBoyut: TSeritDugmesi;
    FDilKodlari: TArray<string>;
    FOgeler: TObjectList<TAgacOgesi>;
    FSurukleNode: TTreeNode;
    { Fare hangi agac dugumunun ustunde (yol ipucu yalniz dugum degisince guncellenir). }
    FHintDugum: TTreeNode;
    { Gorunum sekmesi: tablo listesi sekmelerinde alan ayrintisi acik mi (yeni sekmeler de buna gore acilir). }
    FAyrintiAcik: Boolean;
    FSorguNo: Integer;
    { Olusturma isi biten "Yeni" sekmesi: sekmenin kendi olayinin icinde silinmez, kuyruktan kapatilir. }
    FKapatilacakSayfa: TTabSheet;
    { Son oturum sorusu yalniz ilk gosteriliste sorulur. }
    FOturumSoruldu: Boolean;
    { Acik sekmeler dakikada bir oturum dosyasina yazilir (program cokse de yazilan sorgular kalsin). }
    FOturumZamani: TTimer;
    procedure SeritKur;
    procedure FormGosterildi(Sender: TObject);
    procedure AcilistaSurumDenetle;
    procedure AcilistaYedekDenetle;
    procedure AcilistaOturumuSor;
    procedure OturumuGeriGetir(const Oturum: TOturum);
    procedure OturumuKaydet;
    procedure OturumZamani(Sender: TObject);
    procedure YazilariYenile;
    procedure DilListesiniDoldur;
    procedure DurumuGuncelle;
    procedure MesajYaz(const Metin: string);
    procedure SqlMesajiYaz(const Komutlar: TArray<string>);
    procedure HataYaz(const Mesaj: string; const HamMesaj: string);
    procedure KayitHatasiGoster(Hata: Exception);
    { agac }
    procedure OgeBagla(Dugme: TTreeNode; Ikon: Integer; Tur: TAgacTuru;
      const BaglantiAd, Ad: string; DalNo: Integer);
    function OgeAl(Dugme: TTreeNode): TAgacOgesi;
    function KlasorDugmesiEkle(const Ad: string; Ust: TTreeNode): TTreeNode;
    procedure DugumuTasi(Dugme, Ust: TTreeNode);
    function DugumAltindaMi(Dugme, Ata: TTreeNode): Boolean;
    function BaglantiDugmesiEkle(Ust: TTreeNode; const Ad: string): TTreeNode;
    procedure CanliIsaretiniOku(Dugme: TTreeNode);
    function KlasorDugmesiBul(const Ad: string): TTreeNode;
    function BaglantiDugmesiBul(const Ad: string): TTreeNode;
    function BaglantiDugmesineCik(Dugme: TTreeNode): TTreeNode;
    function SeciliBaglantiDugmesi: TTreeNode;
    procedure AgaciKur;
    function NesneScripti(Dugme: TTreeNode; out Metin: string): Boolean;
    function SurukleMetni(Kaynak: TObject): string;
    function SekmeBaglantisi(Sayfa: TTabSheet): string;
    procedure RenkSeridiniGuncelle;
    procedure IgneleriYaz;
    procedure miSekmeSabitleClick(Sender: TObject);
    procedure SekmeSabitle(Sayfa: TTabSheet);
    procedure EditordenNesneAc(const Ad: string);
    procedure PanelBoyutlariniYukle;
    procedure PanelBoyutlariniKaydet;
    procedure DalIciniDoldur(Dal: TTreeNode; Bag: TAcikBaglanti);
    procedure DallariDoldur(Dugme: TTreeNode; Bag: TAcikBaglanti);
    procedure DalDoldur(Dal: TTreeNode; Ikon: Integer; Liste: TStrings);
    procedure TetikleyiciDaliDoldur(Dal: TTreeNode; const Liste: TArray<TTetikleyiciBilgisi>);
    procedure DalGoster(Dal: TTreeNode);
    procedure AgaciSuz;
    procedure AgacYazilariniYenile;
    { baglanti islemleri }
    procedure BaglantiyiAc(Dugme: TTreeNode);
    procedure BaglantiyiKapat(Dugme: TTreeNode);
    procedure AgaciYenile(Dugme: TTreeNode);
    procedure TabloyuBosalt(Dugme: TTreeNode);
    procedure TetikleyiciDurumunuDegistir(Dugme: TTreeNode);
    procedure NesneAciklamasiniDuzenle(Dugme: TTreeNode);
    procedure TabloyuTasarla(Dal: TTreeNode);
    procedure TabloyuKopyala(Dugme: TTreeNode);
    procedure BaglantiAgaciniYenile(const BaglantiAd: string);
    procedure YeniBaglanti(const KlonAd: string);
    procedure BaglantiyiDuzenle(Dugme: TTreeNode);
    procedure KayittanKaldir(Dugme: TTreeNode);
    { klasor islemleri }
    procedure YeniKlasor;
    procedure KlasoruYenidenAdlandir(Dugme: TTreeNode);
    procedure KlasoruKaldir(Dugme: TTreeNode);
    { sekmeler }
    function SekmeAl(Sayfa: TTabSheet): TTabloSekme;
    procedure BaglantiSekmeleriniKapat(const BaglantiAd: string);
    procedure TabloAc(Dugme: TTreeNode);
    function KullanicilarAl(Sayfa: TTabSheet): TKullanicilar;
    procedure KullanicilarAc(Dugme: TTreeNode);
    function SorguSekmeAl(Sayfa: TTabSheet): TSorguSekme;
    function AktifSorguSekmesi: TSorguSekme;
    function CokluSekmeAl(Sayfa: TTabSheet): TCokluSorguSekme;
    function AktifCokluSekme: TCokluSorguSekme;
    function TopluSekmeAl(Sayfa: TTabSheet): TTopluGuncelleSekme;
    function AktifTopluSekme: TTopluGuncelleSekme;
    procedure TopluGuncelleAc;
    function FarkSekmeAl(Sayfa: TTabSheet): TSemaFarkSekme;
    procedure SemaFarkiAc;
    function ListeSekmeAl(Sayfa: TTabSheet): TTabloListeSekme;
    procedure TabloListesiAc(Dugme: TTreeNode);
    procedure TabloSekmesiAc(const BaglantiAd, Tablo: string; const Filtre: string = '');
    procedure TumSekmeleriKapat;
    procedure AyrintiDugmesiniYaz;
    procedure CokluSorguAc;
    procedure SorguDurumuYaz(Sender: TObject);
    procedure IslemDurumunuYaz;
    function IslemiBitirSor(Sayfa: TTabSheet): Boolean;
    procedure SorguYapisiDegisti(Sender: TObject);
    procedure YeniSorgu(const Metin: string = ''; const Dosya: string = ''; const BaglantiAdi: string = '');
    procedure ScriptiSekmedeAc(const BaglantiAdi, Metin: string);
    procedure SqlKaydet(Farkli: Boolean);
    function SekmeyiKaydetSor(Sayfa: TTabSheet): Boolean;
    procedure SekmeKapat(Sayfa: TTabSheet);
    procedure SekmeyiHatirla(Sayfa: TTabSheet);
    procedure SorguyuAcCalistir(const BaglantiAdi, Metin: string);
    function KaydedilmemisleriSor(const BaglantiAd: string): Boolean;
    procedure FormKapanirken(Sender: TObject; var CanClose: Boolean);
    procedure ScriptAc(Dugme: TTreeNode);
    procedure TabloKomutAc(Dugme: TTreeNode; Tur: TTabloKomutTuru);
    procedure ProsedurCagriAc(Dugme: TTreeNode);
    procedure ViewVerisiAc(Dugme: TTreeNode);
    procedure ViewVerisiniAc(const BaglantiAd, Ad: string);
    { Adi ve dali bilinen nesneyi acar: tablo sekmede, view verisiyle, digerleri duzenleme sekmesinde. }
    procedure NesneAc(const BaglantiAd, Ad: string; DalNo: Integer);
    function AcilabilirNesneler: TArray<THizliOge>;
    procedure NesneAdiniKopyala(Dugme: TTreeNode);
    function ProsedurSekmeAl(Sayfa: TTabSheet): TProsedurSekme;
    function AktifProsedurSekmesi: TProsedurSekme;
    procedure NesneDuzenleAc(Dugme: TTreeNode);
    procedure NesneDuzenleSekmesiAc(const BaglantiAd, Ad: string; Tur: TNesneTuru);
    procedure AramaSonucunuAc(const BaglantiAd: string; const Sonuc: TAramaSonucu);
    function DalTuru(DalNo: Integer): TNesneTuru;
    function DalDugmesiBul(const BaglantiAd: string; DalNo: Integer): TTreeNode;
    procedure DalYenile(Dal: TTreeNode);
    procedure YeniNesneAc(Dal: TTreeNode);
    procedure YeniNesneOlusturuldu(Sender: TObject);
    procedure SayfayiKapat;
    procedure NesneSekmeleriniKapat(const BaglantiAd: string; Tur: TNesneTuru; const Ad: string);
    procedure NesneyiSil(Dugme: TTreeNode);
    procedure DomainDegistirAc(Dugme: TTreeNode; Islem: TDomainIslemi);
    procedure GeneratorDegeriAc(Dugme: TTreeNode);
    procedure YeniGeneratorAc(Dal: TTreeNode);
    procedure MetadataCikarAc(Dugme: TTreeNode);
    procedure YedekPenceresiAc(Dugme: TTreeNode);
    procedure VeritabaniKopyala(Dugme: TTreeNode);
    procedure SorguyuCalistir;
    procedure PlaniGoster;
  public
     { Verilen sayfa disindaki (YalnizSag ise yalniz sagindaki) sekmeleri kapatir; her biri SekmeKapat ile. }
    procedure SqlDosyalariniAc(const Yollar: TArray<string>);
    procedure DigerSekmeleriKapat(Kalan: TTabSheet; YalnizSag: Boolean);
  end;

var
  frmAna: TfrmAna;

implementation

{$R *.dfm}


const
  DAL_TABLO = 0;
  DAL_VIEW = 1;
  DAL_PROSEDUR = 2;
  DAL_TETIKLEYICI = 3;
  DAL_DOMAIN = 4;
  DAL_ISTISNA = 5;
  DAL_GENERATOR = 6;
  DAL_SAYISI = 7;
  { Sabitlenmis sekme basliginin onundeki isaret. }
  IGNE = #$25CF' ';

procedure TfrmAna.FormCreate(Sender: TObject);
var
  Uyari: string;
begin
  FOgeler := TObjectList<TAgacOgesi>.Create(True);
  { Editorde Ctrl+F / Ctrl+H bu pencereyi acar (editor formu bilmez). }
  uEditor.BulDegistirGoster := fBulDegistir.BulDegistirGoster;
  uSorgu.SorguBekleyici := fBekle.BekleyerekCalistir;
  uEditor.SurukleMetni := SurukleMetni;
  uEditor.NesneyiAc := EditordenNesneAc;
  { Baglanti rengi seridi ve sekme menusunde "Sabitle". }
  FRenkSeridi := TPanel.Create(Self);
  FRenkSeridi.Parent := pnlSag;
  FRenkSeridi.Visible := False;
  FRenkSeridi.Height := 4;
  FRenkSeridi.Align := alTop;
  FRenkSeridi.BevelOuter := bvNone;
  FRenkSeridi.ParentBackground := False;
  FRenkSeridi.StyleElements := [];
  FMiSekmeSabitle := TMenuItem.Create(Self);
  FMiSekmeSabitle.OnClick := miSekmeSabitleClick;
  pmSekme.Items.Add(FMiSekmeSabitle);
  FAyrintiAcik := True;
  OnCloseQuery := FormKapanirken;
  DilYukle(SonKullanilanDil);
  IkonlariYukle(icIkonlar, vilIkonlar);
  SeritKur;
  DilListesiniDoldur;
  AgaciKur;
  YazilariYenile;
  PanelBoyutlariniYukle;
  { Kayitli baglanti dosyasi bozuksa silinmeden yanina tasinmistir, kullanici bilgilendirilir. }
  Uyari := BozukDosyaUyarisiAl;
  if Uyari <> '' then
    UyariGoster(Uyari);
  AcilistaSurumDenetle;
  AcilistaYedekDenetle;
  OnShow := FormGosterildi;
end;

{ Ilk gosteriliste son oturum sorulur. Kuyruktan cagrilir: pencere ekranda olmadan sekmelere odak verilemez. }
procedure TfrmAna.FormGosterildi(Sender: TObject);
begin
  if FOturumSoruldu then
    Exit;
  FOturumSoruldu := True;
  TThread.ForceQueue(nil,
    procedure
    begin
      AcilistaOturumuSor;
      if csDestroying in ComponentState then
        Exit;
      { Zamanlayici soru cevaplandiktan sonra baslar: once kurulursa eski oturumun ustune yazardi. }
      FOturumZamani := TTimer.Create(Self);
      FOturumZamani.Interval := 60000;
      FOturumZamani.OnTimer := OturumZamani;
    end);
end;

procedure TfrmAna.OturumZamani(Sender: TObject);
begin
  { Pencere acikken (soru, baglanti vb.) yarim durum yazilmasin. }
  if Application.ModalLevel = 0 then
    OturumuKaydet;
end;

{ Program acilirken son oturum (acik baglantilar ve sekmeler) varsa sorar; evet denirse geri getirir.
  Hicbir sorgu calistirilmaz. }
procedure TfrmAna.AcilistaOturumuSor;
var
  Oturum: TOturum;
begin
  if csDestroying in ComponentState then
    Exit;
  try
    if not OturumuOku(Oturum) then
      Exit;
  except
    on E: Exception do
    begin
      MesajYaz(T('ERR_OTURUM_OKUNAMADI') + ' ' + E.Message);
      Exit;
    end;
  end;
  if OnayIste(TF('OTURUM_SOR', [Length(Oturum.Baglantilar), Length(Oturum.Sekmeler)])) then
    OturumuGeriGetir(Oturum);
end;

{ Baglantilar sirayla acilir (sifre kayitli degilse sorulur), sonra sekmeler acilir. Baglantisi acilamayan,
  tablosu ya da dosyasi bulunamayan sekme atlanir ve mesaj alanina yazilir. }
procedure TfrmAna.OturumuGeriGetir(const Oturum: TOturum);
var
  Ad, Metin: string;
  Dugme: TTreeNode;
  Sekme: TOturumSekmesi;
  AktifSayfa: TTabSheet;
  Sayi, Atlanan, OncekiSayfa: Integer;
begin
  for Ad in Oturum.Baglantilar do
  begin
    Dugme := BaglantiDugmesiBul(Ad);
    if Dugme = nil then
      MesajYaz(TF('MSG_OTURUM_BAGLANTI_YOK', [Ad]))
    else
      BaglantiyiAc(Dugme);
  end;
  Sayi := 0;
  Atlanan := 0;
  AktifSayfa := nil;
  for Sekme in Oturum.Sekmeler do
  begin
    if FbAcikBaglanti(Sekme.Baglanti) = nil then
    begin
      Inc(Atlanan);
      Continue;
    end;
    OncekiSayfa := pcCalisma.PageCount;
    if Sekme.Tur = OTURUM_TABLO then
      TabloSekmesiAc(Sekme.Baglanti, Sekme.Tablo, '')
    else if Sekme.Dosya <> '' then
    begin
      try
        Metin := SqlDosyasiniOku(Sekme.Dosya);
      except
        on E: Exception do
        begin
          MesajYaz(TF('MSG_OTURUM_DOSYA_YOK', [Sekme.Dosya]) + ' ' + E.Message);
          Continue;
        end;
      end;
      YeniSorgu(Metin, Sekme.Dosya, Sekme.Baglanti);
    end
    else
      YeniSorgu(Sekme.Metin, '', Sekme.Baglanti);
    if pcCalisma.PageCount > OncekiSayfa then
    begin
      Inc(Sayi);
      if Sekme.Aktif then
        AktifSayfa := pcCalisma.Pages[pcCalisma.PageCount - 1];
    end;
  end;
  if AktifSayfa <> nil then
    pcCalisma.ActivePage := AktifSayfa;
  if Atlanan > 0 then
    MesajYaz(TF('MSG_OTURUM_SEKME_ATLANDI', [Atlanan]));
  MesajYaz(TF('MSG_OTURUM_GETIRILDI', [Length(FbAcikBaglantiAdlari), Sayi]));
  DurumuGuncelle;
end;

{ Program kapanirken acik baglantilar ve sorgu/tablo sekmeleri oturum.json'a yazilir. Yazilamazsa kapanma
  engellenmez. }
procedure TfrmAna.OturumuKaydet;
var
  Oturum: TOturum;
  Sekme: TOturumSekmesi;
  Tablo: TTabloSekme;
  Sorgu: TSorguSekme;
  i: Integer;
begin
  Oturum.Baglantilar := FbAcikBaglantiAdlari;
  Oturum.Sekmeler := nil;
  for i := 0 to pcCalisma.PageCount - 1 do
  begin
    Sekme := Default(TOturumSekmesi);
    Tablo := SekmeAl(pcCalisma.Pages[i]);
    Sorgu := SorguSekmeAl(pcCalisma.Pages[i]);
    if Tablo <> nil then
    begin
      Sekme.Tur := OTURUM_TABLO;
      Sekme.Baglanti := Tablo.BaglantiAd;
      Sekme.Tablo := Tablo.TabloAdi;
    end
    else if Sorgu <> nil then
    begin
      Sekme.Tur := OTURUM_SORGU;
      Sekme.Baglanti := Sorgu.BaglantiAd;
      Sekme.Dosya := Sorgu.Dosya;
      if Sorgu.Dosya = '' then
        Sekme.Metin := Sorgu.TumMetin;
      if not SorguSekmesiYazilir(Sekme.Dosya, Sekme.Metin) then
        Continue;
    end
    else
      Continue;
    Sekme.Aktif := pcCalisma.Pages[i] = pcCalisma.ActivePage;
    Oturum.Sekmeler := Oturum.Sekmeler + [Sekme];
  end;
  try
    OturumuYaz(Oturum);
  except
    { Oturum yazilamadi: program yine kapanir. }
  end;
end;

{ Program acilirken zamanlanmis yedek planlarina bakar: son yedek basarisizsa, 2 gunden eskiyse ya da Windows gorevi silinmisse
  mesaj alanina yazar. Plan yoksa hicbir sey yazmaz. }
procedure TfrmAna.AcilistaYedekDenetle;
var
  Satir: string;
begin
  for Satir in YedekPlanlariniDenetle do
    MesajYaz(Satir);
end;

{ Program acilirken arka planda GitHub'a sorar (ekran donmaz). Hata ya da ag yoksa sessiz kalir; yeni surum varsa
  mesaj alanina yazar ve indirmek isteyip istemedigini sorar. Calisan exe degismez. }
procedure TfrmAna.AcilistaSurumDenetle;
begin
  TThread.CreateAnonymousThread(
    procedure
    var
      Bilgi: TSurumBilgisi;
    begin
      Bilgi := SonSurumuDenetle(UYGULAMA_SURUMU);
      if not (Bilgi.Basarili and Bilgi.Yeni) then
        Exit;
      TThread.Queue(nil,
        procedure
        var
          Mesaj: string;
        begin
          if csDestroying in ComponentState then
            Exit;
          MesajYaz(TF('MSG_YENI_SURUM', [Bilgi.Surum]));
          Mesaj := YeniSurumuSorVeIndir(Bilgi);
          if Mesaj <> '' then
            MesajYaz(Mesaj);
        end);
    end).Start;
end;

procedure TfrmAna.FormDestroy(Sender: TObject);
begin
  PanelBoyutlariniKaydet;
  FSerit.Free;
  FOgeler.Free;
end;

{ Ustteki serit: gruplar ve dugmeler soldan saga bu siraya gore dizilir. Dugmenin
  yazisi ve ikonu uSerit'te, isi asagidaki btn...Click yordamlarindadir. }
procedure TfrmAna.SeritKur;
begin
  { Serit kendi ikon koleksiyonunu kullanir (agacinkine dokunmaz). }
  icSerit := TImageCollection.Create(Self);
  IkonlariKoleksiyonaYukle(icSerit);
  FSerit := TSerit.Create(pnlUst, icSerit, CurrentPPI);
  btnYeniBaglanti := FSerit.Ekle('GRUP_BAGLANTI', 'BTN_YENI_BAGLANTI', IKON_VERITABANI, btnYeniBaglantiClick);
  btnKlonla := FSerit.Ekle('GRUP_BAGLANTI', 'BTN_KLONLA', IKON_KLONLA, btnKlonlaClick);
  btnBaglan := FSerit.Ekle('GRUP_BAGLANTI', 'BTN_BAGLAN', IKON_BAGLAN, btnBaglanClick);
  btnTumKes := FSerit.Ekle('GRUP_BAGLANTI', 'BTN_TUM_KES', IKON_KES, btnTumKesClick);
  btnYenile := FSerit.Ekle('GRUP_BAGLANTI', 'BTN_YENILE', IKON_YENILE, btnYenileClick);
  btnYeniSorgu := FSerit.Ekle('GRUP_SORGU', 'BTN_YENI_SORGU', IKON_SORGU, btnYeniSorguClick);
  btnCokluSorgu := FSerit.Ekle('GRUP_SORGU', 'BTN_COKLU_SORGU', IKON_VERITABANI, btnCokluSorguClick);
  btnTopluGuncelle := FSerit.Ekle('GRUP_SORGU', 'BTN_TOPLU_GUNCELLE', IKON_VERITABANI, btnTopluGuncelleClick);
  btnCalistir := FSerit.Ekle('GRUP_SORGU', 'BTN_CALISTIR', IKON_CALISTIR, btnCalistirClick);
  btnIslemBaslat := FSerit.Ekle('GRUP_SORGU', 'BTN_ISLEM_BASLAT', IKON_BAGLAN, btnIslemBaslatClick);
  btnCommit := FSerit.Ekle('GRUP_SORGU', 'BTN_COMMIT', IKON_METADATA, btnCommitClick);
  btnRollback := FSerit.Ekle('GRUP_SORGU', 'BTN_ROLLBACK', IKON_YENILE, btnRollbackClick);
  btnPlan := FSerit.Ekle('GRUP_SORGU', 'BTN_PLAN', IKON_PLAN, btnPlanClick);
  btnIndeksOner := FSerit.Ekle('GRUP_SORGU', 'BTN_INDEKS_ONER', IKON_PLAN, btnIndeksOnerClick);
  btnGecmis := FSerit.Ekle('GRUP_SORGU', 'BTN_GECMIS', IKON_SORGU, btnGecmisClick);
  btnBicimle := FSerit.Ekle('GRUP_SORGU', 'BTN_BICIMLE', IKON_SORGU, btnBicimleClick);
  btnBul := FSerit.Ekle('GRUP_SORGU', 'BTN_BUL_DEGISTIR', IKON_SORGU, btnBulClick);
  btnSqlAc := FSerit.Ekle('GRUP_SORGU', 'BTN_SQL_AC', IKON_SORGU, btnSqlAcClick);
  btnSqlKaydet := FSerit.Ekle('GRUP_SORGU', 'BTN_SQL_KAYDET', IKON_SORGU, btnSqlKaydetClick);
  btnSqlFarkliKaydet := FSerit.Ekle('GRUP_SORGU', 'BTN_SQL_FARKLI_KAYDET', IKON_SORGU, btnSqlFarkliKaydetClick);
  btnMetadata := FSerit.Ekle('GRUP_YONETIM', 'MENU_METADATA_CIKAR', IKON_METADATA, btnMetadataClick);
  btnYedek := FSerit.Ekle('GRUP_YONETIM', 'MENU_YEDEK', IKON_YEDEK, btnYedekClick);
  btnYedekPlan := FSerit.Ekle('GRUP_YONETIM', 'BTN_YEDEK_PLAN', IKON_YEDEK, btnYedekPlanClick);
  btnKullanicilar := FSerit.Ekle('GRUP_YONETIM', 'BTN_KULLANICILAR', IKON_KULLANICI, btnKullanicilarClick);
  btnSemaFarki := FSerit.Ekle('GRUP_YONETIM', 'BTN_SEMA_FARKI', IKON_PLAN, btnSemaFarkiClick);
  btnAktifBaglanti := FSerit.Ekle('GRUP_YONETIM', 'BTN_AKTIF_BAGLANTI', IKON_VERITABANI, btnAktifBaglantiClick);
  btnBakim := FSerit.Ekle('GRUP_YONETIM', 'BTN_BAKIM', IKON_VERITABANI, btnBakimClick);
  btnOzellik := FSerit.Ekle('GRUP_YONETIM', 'BTN_OZELLIK', IKON_VERITABANI, btnOzellikClick);
  btnAra := FSerit.Ekle('GRUP_YONETIM', 'BTN_ARA', IKON_PLAN, btnAraClick);
  btnDokuman := FSerit.Ekle('GRUP_YONETIM', 'BTN_DOKUMAN', IKON_METADATA, btnDokumanClick);
  btnVeriFarki := FSerit.Ekle('GRUP_YONETIM', 'BTN_VERI_FARKI', IKON_PLAN, btnVeriFarkiClick);
  btnBoyut := FSerit.Ekle('GRUP_YONETIM', 'BTN_BOYUT', IKON_VERITABANI, btnBoyutClick);
  btnKullanicilar.ShowHint := True;
  btnAyrinti := FSerit.Ekle('GRUP_GORUNUM', 'BTN_AYRINTI_KAPAT', IKON_VIEW, btnAyrintiClick);
  btnHizliAc := FSerit.Ekle('GRUP_GORUNUM', 'BTN_HIZLI_AC', IKON_TABLO, btnHizliAcClick);
  btnAgacDaralt := FSerit.Ekle('GRUP_GORUNUM', 'BTN_AGAC_DARALT', IKON_KLASOR, btnAgacDaraltClick);
  btnKisayollar := FSerit.Ekle('GRUP_GORUNUM', 'BTN_KISAYOLLAR', IKON_PLAN, btnKisayollarClick);
  btnTumKapat := FSerit.Ekle('GRUP_GORUNUM', 'BTN_TUM_KAPAT', IKON_KAPAT, btnTumKapatClick);
end;

procedure TfrmAna.DilListesiniDoldur;
var
  Dil: TDilBilgisi;
begin
  cmbDil.Items.Clear;
  SetLength(FDilKodlari, 0);
  for Dil in DilListesi do
  begin
    cmbDil.Items.Add(Dil.Ad);
    SetLength(FDilKodlari, Length(FDilKodlari) + 1);
    FDilKodlari[High(FDilKodlari)] := Dil.Kod;
    if Dil.Kod = SecilenDil then
      cmbDil.ItemIndex := cmbDil.Items.Count - 1;
  end;
end;

{ Ekrandaki butun yazilari secili dilden yeniden yazar. }
procedure TfrmAna.YazilariYenile;
var
  i: Integer;
  Sekme: TTabloSekme;
  SorguSekme: TSorguSekme;
  KullaniciSekme: TKullanicilar;
  ProsedurSekme: TProsedurSekme;
  CokluSekme: TCokluSorguSekme;
  FarkSekme: TSemaFarkSekme;
  TopluSekme: TTopluGuncelleSekme;
  ListeSekme: TTabloListeSekme;
begin
  Caption := T('APP_BASLIK');
  FSerit.YazilariYenile;
  pnlUst.Height := FSerit.Yukseklik;
  miAc.Caption := T('MENU_AC');
  miBagimliliklar.Caption := T('MENU_BAGIMLILIKLAR');
  miYetkiler.Caption := T('MENU_YETKILER');
  miScriptUret.Caption := T('MENU_SCRIPT_URET');
  miProsedurCagri.Caption := T('MENU_PROSEDUR_CAGRI');
  miTabloScript.Caption := T('MENU_SCRIPT_URET');
  miTsCreate.Caption := T('SCRIPT_CREATE');
  miTsSelect.Caption := T('SCRIPT_SELECT');
  miTsInsert.Caption := T('SCRIPT_INSERT');
  miTsUpdate.Caption := T('SCRIPT_UPDATE');
  miTsDelete.Caption := T('SCRIPT_DELETE');
  miNesneDuzenle.Caption := T('MENU_PROSEDUR_DUZENLE');
  miDomVarsayilan.Caption := T('MENU_DOM_VARSAYILAN');
  miDomKontrol.Caption := T('MENU_DOM_KONTROL');
  miDomAd.Caption := T('MENU_DOM_AD');
  miGenDeger.Caption := T('MENU_GEN_DEGER');
  miNesneSil.Caption := T('MENU_SIL');
  miTabloBosalt.Caption := T('MENU_TABLO_BOSALT');
  miAciklama.Caption := T('MENU_ACIKLAMA');
  miAdlariKopyala.Caption := T('MENU_ADLARI_KOPYALA');
  miAdiSorguya.Caption := T('MENU_ADI_SORGUYA');
  miScriptKopyala.Caption := T('MENU_SCRIPT_KOPYALA');
  miDbKlasoru.Caption := T('MENU_DB_KLASORU');
  miDigerleriniKapat.Caption := T('MENU_DIGERLERINI_KAPAT');
  miSagdakileriKapat.Caption := T('MENU_SAGDAKILERI_KAPAT');
  miSonDosyalar.Caption := T('MENU_SON_DOSYALAR');
  miBagDisaAktar.Caption := T('MENU_BAG_DISA_AKTAR');
  miBagIceAktar.Caption := T('MENU_BAG_ICE_AKTAR');
  miSekmeSola.Caption := T('MENU_SEKME_SOLA');
  miSekmeSaga.Caption := T('MENU_SEKME_SAGA');
  miTablosunuAc.Caption := T('MENU_TABLOSUNU_AC');
  miSekmeKlasor.Caption := T('MENU_KLASORU_AC');
  miTabloKopyala.Caption := T('MENU_TABLO_KOPYALA');
  miYeniTabloTasarim.Caption := T('MENU_YENI_TABLO_TASARIM');
  miBaglan.Caption := T('BTN_BAGLAN');
  miKes.Caption := T('BTN_KES');
  miYenile.Caption := T('MENU_YENILE');
  miDuzenle.Caption := T('MENU_DUZENLE');
  miKaldir.Caption := T('MENU_KAYITTAN_KALDIR');
  miMetadataCikar.Caption := T('MENU_METADATA_CIKAR');
  miYedek.Caption := T('MENU_YEDEK');
  miKlonla.Caption := T('MENU_KLONLA');
  miVeritabaniKopyala.Caption := T('MENU_VERITABANI_KOPYALA');
  miKlasorAdi.Caption := T('MENU_KLASOR_ADLANDIR');
  miKlasorKaldir.Caption := T('MENU_KLASOR_KALDIR');
  miYeniKlasor.Caption := T('BTN_YENI_KLASOR');
  miSekmeKapat.Caption := T('MENU_SEKME_KAPAT');
  miSekmeYenile.Caption := T('MENU_SEKME_YENILE');
  miTumSekmeleriKapat.Caption := T('MENU_TUM_SEKMELERI_KAPAT');
  miSekmeCogalt.Caption := T('MENU_SEKME_COGALT');
  miSekmeGeriAc.Caption := T('MENU_SEKME_GERI_AC') + #9 + 'Ctrl+Shift+T';
  miSekmeAdlandir.Caption := T('MENU_SEKME_ADLANDIR');
  miYolKopyala.Caption := T('MENU_YOL_KOPYALA');
  AyrintiDugmesiniYaz;
  cmbDil.Hint := T('LBL_DIL');
  edtSuzgec.TextHint := T('AGAC_SUZGEC_IPUCU');
  edtSuzgec.Hint := T('AGAC_SUZGEC_ACIKLAMA');
  edtSuzgec.ShowHint := True;
  if YoneticiMi then
    btnYonetici.Caption := T('YONETICI_ROZET')
  else
    btnYonetici.Caption := T('YONETICI_YUKSELT');
  btnYonetici.Hint := T('YONETICI_IPUCU');
  AgacYazilariniYenile;
  for i := 0 to pcCalisma.PageCount - 1 do
  begin
    Sekme := SekmeAl(pcCalisma.Pages[i]);
    if Sekme <> nil then
    begin
      pcCalisma.Pages[i].Caption := Sekme.Baslik;
      Sekme.YazilariYenile;
    end;
    KullaniciSekme := KullanicilarAl(pcCalisma.Pages[i]);
    if KullaniciSekme <> nil then
    begin
      pcCalisma.Pages[i].Caption := TF('KUL_SEKME', [KullaniciSekme.BaglantiAd]);
      KullaniciSekme.YazilariYenile;
    end;
    SorguSekme := SorguSekmeAl(pcCalisma.Pages[i]);
    if SorguSekme <> nil then
    begin
      pcCalisma.Pages[i].Caption := SorguSekme.Baslik;
      SorguSekme.YazilariYenile;
    end;
    ProsedurSekme := ProsedurSekmeAl(pcCalisma.Pages[i]);
    if ProsedurSekme <> nil then
    begin
      pcCalisma.Pages[i].Caption := ProsedurSekme.Baslik;
      ProsedurSekme.YazilariYenile;
    end;
    CokluSekme := CokluSekmeAl(pcCalisma.Pages[i]);
    if CokluSekme <> nil then
    begin
      pcCalisma.Pages[i].Caption := T('COKLU_SEKME');
      CokluSekme.YazilariYenile;
    end;
    TopluSekme := TopluSekmeAl(pcCalisma.Pages[i]);
    if TopluSekme <> nil then
    begin
      pcCalisma.Pages[i].Caption := T('TOPLU_SEKME');
      TopluSekme.YazilariYenile;
    end;
    ListeSekme := ListeSekmeAl(pcCalisma.Pages[i]);
    if ListeSekme <> nil then
    begin
      pcCalisma.Pages[i].Caption := TF('LISTE_SEKME', [ListeSekme.BaglantiAd]);
      ListeSekme.YazilariYenile;
    end;
    FarkSekme := FarkSekmeAl(pcCalisma.Pages[i]);
    if FarkSekme <> nil then
    begin
      pcCalisma.Pages[i].Caption := T('FARK_SEKME');
      FarkSekme.YazilariYenile;
    end;
  end;
  DurumuGuncelle;
end;

{ Sorgu sekmesi sonuc yazinca: son sorgunun suresi ve satir sayisi durum cubugunun sag panellerine. }
procedure TfrmAna.SorguDurumuYaz(Sender: TObject);
begin
  stbDurum.Panels[3].Text := TSorguSekme(Sender).SonSure;
  stbDurum.Panels[4].Text := TSorguSekme(Sender).SonSatir;
  IslemDurumunuYaz;
end;

{ Elle islem: Islem baslat / Commit / Rollback dugmeleri etkin sekmeye gore; islemi acik sorgu sekmelerinin basliginda
  "(islem acik)" yazar; etkin sekmede islem aciksa durum cubugunun islem bolumu bunu soyler. }
procedure TfrmAna.IslemDurumunuYaz;
var
  Sekme: TSorguSekme;
  i: Integer;
begin
  Sekme := AktifSorguSekmesi;
  btnIslemBaslat.Enabled := (Sekme <> nil) and not Sekme.IslemAcik;
  btnCommit.Enabled := (Sekme <> nil) and Sekme.IslemAcik;
  btnRollback.Enabled := btnCommit.Enabled;
  if (Sekme <> nil) and Sekme.IslemAcik then
    stbDurum.Panels[2].Text := T('DURUM_ISLEM_ELLE')
  else if stbDurum.Panels[2].Text = T('DURUM_ISLEM_ELLE') then
    { Islem bitti (ya da islemsiz sekmeye gecildi): eski "acik" yazisi kalmasin. }
    stbDurum.Panels[2].Text := T('DURUM_ISLEM_KAPALI');
  for i := 0 to pcCalisma.PageCount - 1 do
  begin
    Sekme := SorguSekmeAl(pcCalisma.Pages[i]);
    if (Sekme <> nil) and (pcCalisma.Pages[i].Caption <> Sekme.Baslik) then
      pcCalisma.Pages[i].Caption := Sekme.Baslik;
  end;
end;

{ Sekme kapanirken acik islem varsa sorar (sekme once one getirilir): Commit, Rollback ya da Iptal.
  Commit basarisiz olursa (islem acik kalir) ya da Iptal: False, kapatma yapilmaz. }
function TfrmAna.IslemiBitirSor(Sayfa: TTabSheet): Boolean;
var
  Sekme: TSorguSekme;
begin
  Result := True;
  Sekme := SorguSekmeAl(Sayfa);
  if (Sekme = nil) or not Sekme.IslemAcik then
    Exit;
  pcCalisma.ActivePage := Sayfa;
  DurumuGuncelle;
  case IslemSor(TF('ISLEM_KAPAT_SOR', [StringReplace(Sekme.Baslik, T('SEKME_ISLEM_EKI'), '', [])])) of
    mrYes:
      Sekme.IslemiBitir(True);
    mrNo:
      Sekme.IslemiBitir(False);
  else
    Exit(False);
  end;
  Result := not Sekme.IslemAcik;
  IslemDurumunuYaz;
end;

procedure TfrmAna.btnIslemBaslatClick(Sender: TObject);
begin
  if AktifSorguSekmesi <> nil then
    AktifSorguSekmesi.IslemBaslat;
  IslemDurumunuYaz;
end;

procedure TfrmAna.btnCommitClick(Sender: TObject);
begin
  if AktifSorguSekmesi <> nil then
    AktifSorguSekmesi.IslemiBitir(True);
  DurumuGuncelle;
end;

procedure TfrmAna.btnRollbackClick(Sender: TObject);
begin
  if AktifSorguSekmesi <> nil then
    AktifSorguSekmesi.IslemiBitir(False);
  DurumuGuncelle;
end;

{ Sorgu sekmesinde CREATE/ALTER/DROP calisinca: o baglantinin agaci (Tablolar, View'lar vb.) kendiliginden yenilenir. }
procedure TfrmAna.SorguYapisiDegisti(Sender: TObject);
begin
  BaglantiAgaciniYenile(TSorguSekme(Sender).BaglantiAd);
end;

{ Adi verilen baglantinin agaci (Tablolar, View'lar vb.) sunucudan yeniden okunur. }
procedure TfrmAna.BaglantiAgaciniYenile(const BaglantiAd: string);
var
  i: Integer;
begin
  for i := 0 to tvNesneler.Items.Count - 1 do
    if (OgeAl(tvNesneler.Items[i]) <> nil) and (OgeAl(tvNesneler.Items[i]).Tur = atBaglanti) and
      SameText(OgeAl(tvNesneler.Items[i]).BaglantiAd, BaglantiAd) then
    begin
      AgaciYenile(tvNesneler.Items[i]);
      Exit;
    end;
end;

{ Tablolar dalina sag tik "Yeni tablo (tasarimla)": kolonlar gridde duzenlenir, olusacak SQL altta gorunur; tablo olusunca dal yenilenir. }
procedure TfrmAna.TabloyuTasarla(Dal: TTreeNode);
var
  Bag: TAcikBaglanti;
  YeniTablo: string;
begin
  Bag := FbAcikBaglanti(OgeAl(Dal).BaglantiAd);
  if Bag = nil then
    Exit;
  if TabloTasarimPenceresiniGoster(Bag, SqlMesajiYaz, memSonuc.Lines, YeniTablo) then
    DalYenile(Dal);
  DurumuGuncelle;
end;

{ Sag tik "Baska veritabanina kopyala": pencere (hedef veritabani ve ad, net onay, tek islem); sonra hedef baglantinin agaci yenilenir. }
procedure TfrmAna.TabloyuKopyala(Dugme: TTreeNode);
var
  Oge: TAgacOgesi;
  Bag: TAcikBaglanti;
  HedefAd: string;
begin
  Oge := OgeAl(Dugme);
  Bag := FbAcikBaglanti(Oge.BaglantiAd);
  if Bag = nil then
    Exit;
  if TabloKopyaPenceresiniGoster(Bag, Oge.Ad, SqlMesajiYaz, memSonuc.Lines, HedefAd) then
    BaglantiAgaciniYenile(HedefAd);
  DurumuGuncelle;
end;

{ Durum cubugu ve dugmeler: agacta secili baglantiya gore. }
procedure TfrmAna.DurumuGuncelle;
var
  Dugme: TTreeNode;
  Ad: string;
  Bag: TAcikBaglanti;
  Tanim: TBaglantiTanimi;
  Yol, Canli: string;
begin
  Dugme := SeciliBaglantiDugmesi;
  Bag := nil;
  Ad := '';
  if Dugme <> nil then
  begin
    Ad := OgeAl(Dugme).BaglantiAd;
    Bag := FbAcikBaglanti(Ad);
  end;
  { Secili baglantinin yolu (sunucu ve dosya) durum cubugunda ad ile birlikte yazilir. }
  Yol := '';
  Canli := '';
  if (Dugme <> nil) and KayitliBaglantiBul(Ad, Tanim) then
  begin
    Yol := '  -  ' + BaglantiYolu(Tanim);
    { En basa yazilir: uzun yolun sonunda kesilip gorunmez kalmasin. }
    if Tanim.Canli then
      Canli := T('DURUM_CANLI') + '  -  ';
  end;
  if Dugme = nil then
  begin
    stbDurum.Panels[0].Text := T('DURUM_SECIM_YOK');
    stbDurum.Panels[1].Text := '';
    stbDurum.Panels[2].Text := '';
  end
  else if Bag = nil then
  begin
    stbDurum.Panels[0].Text := Canli + Ad + Yol;
    stbDurum.Panels[1].Text := '';
    stbDurum.Panels[2].Text := T('DURUM_BAGLI_DEGIL');
  end
  else
  begin
    stbDurum.Panels[0].Text := Canli + TF('DURUM_BAGLI', [Ad]) + Yol;
    stbDurum.Panels[1].Text := TF('DURUM_SURUM', [Bag.Surum]);
    if FbIslemAcikMi(Bag) then
      stbDurum.Panels[2].Text := T('DURUM_ISLEM_ACIK')
    else
      stbDurum.Panels[2].Text := T('DURUM_ISLEM_KAPALI');
  end;
  { Bagla/Kes tek dugme: yazisi ve ikonu secili baglantinin durumuna gore degisir. }
  if Bag = nil then
    btnBaglan.Ayarla('BTN_BAGLAN', IKON_BAGLAN)
  else
    btnBaglan.Ayarla('BTN_KES', IKON_KES);
  btnBaglan.Enabled := Dugme <> nil;
  btnTumKes.Enabled := Length(FbAcikBaglantiAdlari) > 0;
  { Klonla: yalniz dogrudan bir baglanti dugumu secili iken (klasor, tablo vb. degil). }
  btnKlonla.Enabled := (tvNesneler.Selected <> nil) and (OgeAl(tvNesneler.Selected).Tur = atBaglanti);
  btnYenile.Enabled := Bag <> nil;
  btnYeniSorgu.Enabled := Bag <> nil;
  btnHizliAc.Enabled := Length(FbAcikBaglantiAdlari) > 0;
  btnCalistir.Enabled := AktifSorguSekmesi <> nil;
  IgneleriYaz;
  RenkSeridiniGuncelle;
  { Pencere basligi: uygulama adi + acik sekmenin basligi. }
  if pcCalisma.ActivePage <> nil then
    Caption := T('APP_BASLIK') + ' - ' + pcCalisma.ActivePage.Caption
  else
    Caption := T('APP_BASLIK');
  IslemDurumunuYaz;
  btnPlan.Enabled := AktifSorguSekmesi <> nil;
  btnIndeksOner.Enabled := AktifSorguSekmesi <> nil;
  btnGecmis.Enabled := AktifSorguSekmesi <> nil;
  btnBicimle.Enabled := AktifSorguSekmesi <> nil;
  btnBul.Enabled := AktifSorguSekmesi <> nil;
  btnSqlAc.Enabled := Bag <> nil;
  btnSqlKaydet.Enabled := AktifSorguSekmesi <> nil;
  btnSqlFarkliKaydet.Enabled := AktifSorguSekmesi <> nil;
  btnMetadata.Enabled := Bag <> nil;
  btnYedek.Enabled := Dugme <> nil;
  btnYedekPlan.Enabled := Dugme <> nil;
  btnAktifBaglanti.Enabled := Bag <> nil;
  btnBakim.Enabled := Bag <> nil;
  btnOzellik.Enabled := Bag <> nil;
  btnAra.Enabled := Bag <> nil;
  btnDokuman.Enabled := Bag <> nil;
  btnVeriFarki.Enabled := Bag <> nil;
  btnBoyut.Enabled := Bag <> nil;
  { Kullanicilar: yalniz acik ve sunucu kipindeki baglantida; gomulu baglantida gerekce arac ipucunda. }
  btnKullanicilar.Enabled := (Bag <> nil) and KullaniciYetenekleri(Bag).YonetimVar;
  if (Bag <> nil) and not KullaniciYetenekleri(Bag).YonetimVar then
    btnKullanicilar.Hint := T('ERR_KULLANICI_GOMULU')
  else
    btnKullanicilar.Hint := '';
end;

procedure TfrmAna.MesajYaz(const Metin: string);
begin
  memSonuc.Lines.Add(Metin);
end;

{ Yonetim islemlerinin calistirdigi SQL'i mesaj alanina yazar (sifre zaten *** gelir). Sekmeler bunu cagirir. }
procedure TfrmAna.SqlMesajiYaz(const Komutlar: TArray<string>);
var
  Komut: string;
begin
  for Komut in Komutlar do
    MesajYaz(T('SQL_ETIKET') + ' ' + Komut);
end;

procedure TfrmAna.HataYaz(const Mesaj: string; const HamMesaj: string);
begin
  memSonuc.Lines.Add(Mesaj);
  if HamMesaj <> '' then
    memSonuc.Lines.Add(T('AYRINTI') + ': ' + HamMesaj);
end;

{ Kayit dosyasi islemlerinde hata: kural hatasi (ayni ad vb.) oldugu gibi, digerleri ayrintili. }
procedure TfrmAna.KayitHatasiGoster(Hata: Exception);
begin
  if Hata is EKayitKurali then
    UyariGoster(Hata.Message)
  else
    HataYaz(T('ERR_KAYDEDILEMEDI'), Hata.Message);
end;

{ ---------- Agac: dugum yardimcilari ---------- }

procedure TfrmAna.OgeBagla(Dugme: TTreeNode; Ikon: Integer; Tur: TAgacTuru;
  const BaglantiAd, Ad: string; DalNo: Integer);
var
  Oge: TAgacOgesi;
begin
  Oge := TAgacOgesi.Create;
  Oge.Tur := Tur;
  Oge.BaglantiAd := BaglantiAd;
  Oge.Ad := Ad;
  Oge.DalNo := DalNo;
  FOgeler.Add(Oge);
  Dugme.Data := Oge;
  Dugme.ImageIndex := Ikon;
  Dugme.SelectedIndex := Ikon;
end;

function TfrmAna.OgeAl(Dugme: TTreeNode): TAgacOgesi;
begin
  if Dugme = nil then
    Result := nil
  else
    Result := TAgacOgesi(Dugme.Data);
end;

{ Yeni klasor, Ust'un (nil = kok) icinde, oradaki ilk baglantinin onune konur (klasorler ustte durur). }
function TfrmAna.KlasorDugmesiEkle(const Ad: string; Ust: TTreeNode): TTreeNode;
begin
  Result := tvNesneler.Items.AddChild(Ust, Ad);
  OgeBagla(Result, IKON_KLASOR, atKlasor, '', Ad, 0);
  DugumuTasi(Result, Ust);
end;

{ Dugumu Ust'un (nil = kok) altina tasir. Klasor, oradaki ilk baglantinin onune girer; baglanti en sona. }
procedure TfrmAna.DugumuTasi(Dugme, Ust: TTreeNode);
var
  Kardes: TTreeNode;
begin
  Kardes := nil;
  if OgeAl(Dugme).Tur = atKlasor then
  begin
    if Ust = nil then
      Kardes := tvNesneler.Items.GetFirstNode
    else
      Kardes := Ust.GetFirstChild;
    while (Kardes <> nil) and (OgeAl(Kardes).Tur <> atBaglanti) do
      Kardes := Kardes.GetNextSibling;
  end;
  if Kardes <> nil then
    Dugme.MoveTo(Kardes, naInsert)
  else if Ust = nil then
    Dugme.MoveTo(nil, naAdd)
  else
    Dugme.MoveTo(Ust, naAddChild);
end;

{ Dugum, Ata'nin kendisi ya da altindaki bir dugum mu (klasoru kendi icine tasimayi engellemek icin). }
function TfrmAna.DugumAltindaMi(Dugme, Ata: TTreeNode): Boolean;
begin
  Result := False;
  while Dugme <> nil do
  begin
    if Dugme = Ata then
      Exit(True);
    Dugme := Dugme.Parent;
  end;
end;

{ Ust nil ise baglanti kok duzeye eklenir. Kapali baglanti "fisi cekilmis" ikonuyla gorunur. }
function TfrmAna.BaglantiDugmesiEkle(Ust: TTreeNode; const Ad: string): TTreeNode;
begin
  Result := tvNesneler.Items.AddChild(Ust, Ad);
  OgeBagla(Result, IKON_KES, atBaglanti, Ad, '', 0);
  CanliIsaretiniOku(Result);
end;

procedure TfrmAna.CanliIsaretiniOku(Dugme: TTreeNode);
var
  Tanim: TBaglantiTanimi;
begin
  OgeAl(Dugme).Canli := False;
  OgeAl(Dugme).RenkNo := 0;
  if KayitliBaglantiBul(OgeAl(Dugme).BaglantiAd, Tanim) then
  begin
    OgeAl(Dugme).Canli := Tanim.Canli;
    OgeAl(Dugme).RenkNo := Tanim.Renk;
  end;
end;

{ Sekmenin bagli oldugu kayitli baglantinin adi; birden fazla veritabanli sekmelerde bos. }
function TfrmAna.SekmeBaglantisi(Sayfa: TTabSheet): string;
begin
  Result := '';
  if Sayfa = nil then
    Exit;
  if SekmeAl(Sayfa) <> nil then
    Result := SekmeAl(Sayfa).BaglantiAd
  else if SorguSekmeAl(Sayfa) <> nil then
    Result := SorguSekmeAl(Sayfa).BaglantiAd
  else if ProsedurSekmeAl(Sayfa) <> nil then
    Result := ProsedurSekmeAl(Sayfa).BaglantiAd
  else if ListeSekmeAl(Sayfa) <> nil then
    Result := ListeSekmeAl(Sayfa).BaglantiAd
  else if KullanicilarAl(Sayfa) <> nil then
    Result := KullanicilarAl(Sayfa).BaglantiAd;
end;

{ Sekmelerin ustundeki ince serit: acik sekmenin baglantisina renk verilmisse o renkte gorunur. }
procedure TfrmAna.RenkSeridiniGuncelle;
var
  Tanim: TBaglantiTanimi;
  Ad: string;
  Renk: Integer;
begin
  if FRenkSeridi = nil then
    Exit;
  Renk := 0;
  Ad := SekmeBaglantisi(pcCalisma.ActivePage);
  if (Ad <> '') and KayitliBaglantiBul(Ad, Tanim) then
    Renk := BaglantiRengi(Tanim.Renk);
  FRenkSeridi.Visible := Renk <> 0;
  if Renk <> 0 then
    FRenkSeridi.Color := TColor(Renk);
end;

{ Sabitlenmis sekmelerin (Tag = 1) basliginda nokta isareti durur; baslik yeniden yazilinca geri konur. }
procedure TfrmAna.IgneleriYaz;
var
  i: Integer;
  Sayfa: TTabSheet;
  Yazi: string;
begin
  for i := 0 to pcCalisma.PageCount - 1 do
  begin
    Sayfa := pcCalisma.Pages[i];
    Yazi := Sayfa.Caption;
    if Yazi.StartsWith(IGNE) then
      Delete(Yazi, 1, Length(IGNE));
    if Sayfa.Tag = 1 then
      Yazi := IGNE + Yazi;
    if Yazi <> Sayfa.Caption then
      Sayfa.Caption := Yazi;
  end;
end;

procedure TfrmAna.miSekmeSabitleClick(Sender: TObject);
begin
  SekmeSabitle(pcCalisma.ActivePage);
end;

procedure TfrmAna.SekmeSabitle(Sayfa: TTabSheet);
begin
  if Sayfa = nil then
    Exit;
  Sayfa.Tag := 1 - Sayfa.Tag;
  IgneleriYaz;
end;

{ Klasor adlari butun agacta tektir; klasor kokte de bir klasorun icinde de olabilir. }
function TfrmAna.KlasorDugmesiBul(const Ad: string): TTreeNode;
var
  i: Integer;
begin
  for i := 0 to tvNesneler.Items.Count - 1 do
  begin
    Result := tvNesneler.Items[i];
    if (OgeAl(Result) <> nil) and (OgeAl(Result).Tur = atKlasor) and SameText(OgeAl(Result).Ad, Ad) then
      Exit;
  end;
  Result := nil;
end;

{ Adi verilen baglantinin agactaki dugumu (klasorun icinde de olabilir); yoksa nil. }
function TfrmAna.BaglantiDugmesiBul(const Ad: string): TTreeNode;
var
  i: Integer;
begin
  for i := 0 to tvNesneler.Items.Count - 1 do
  begin
    Result := tvNesneler.Items[i];
    if (OgeAl(Result) <> nil) and (OgeAl(Result).Tur = atBaglanti) and SameText(OgeAl(Result).BaglantiAd, Ad) then
      Exit;
  end;
  Result := nil;
end;

{ Dugum bir baglantinin parcasi ise (kendisi, dali, nesnesi) baglanti dugumunu verir. }
function TfrmAna.BaglantiDugmesineCik(Dugme: TTreeNode): TTreeNode;
begin
  Result := Dugme;
  while Result <> nil do
  begin
    { Dugum olusturulurken (Data henuz bagli degilken) agac OnChange tetikleyebilir. }
    if OgeAl(Result) = nil then
      Exit(nil);
    if OgeAl(Result).Tur = atBaglanti then
      Exit;
    if OgeAl(Result).Tur = atKlasor then
      Exit(nil);
    Result := Result.Parent;
  end;
end;

function TfrmAna.SeciliBaglantiDugmesi: TTreeNode;
begin
  Result := BaglantiDugmesineCik(tvNesneler.Selected);
end;

{ ---------- Agac: doldurma ---------- }

{ Programi acarken: kayitli klasorler ve baglantilar. Hicbir baglanti bagli degildir. }
procedure TfrmAna.AgaciKur;
var
  Klasor: TKlasorKaydi;
  Tanim: TBaglantiTanimi;
  Ust: TTreeNode;
begin
  tvNesneler.Items.BeginUpdate;
  try
    tvNesneler.Items.Clear;
    FOgeler.Clear;
    FSurukleNode := nil;
    for Klasor in KayitliKlasorAgaci do
      KlasorDugmesiEkle(Klasor.Ad, KlasorDugmesiBul(Klasor.Ust));
    for Tanim in KayitliBaglantilar do
    begin
      Ust := nil;
      if Tanim.Klasor <> '' then
        Ust := KlasorDugmesiBul(Tanim.Klasor);
      BaglantiDugmesiEkle(Ust, Tanim.Ad);
    end;
    tvNesneler.FullExpand;
  finally
    tvNesneler.Items.EndUpdate;
  end;
end;

{ Sunucudan gelen adlar dalin nesne listesine (Tumu) yazilir; dugumleri DalGoster kurar. }
procedure TfrmAna.DalDoldur(Dal: TTreeNode; Ikon: Integer; Liste: TStrings);
var
  i: Integer;
  Tumu: TArray<TDalNesnesi>;
begin
  SetLength(Tumu, Liste.Count);
  for i := 0 to Liste.Count - 1 do
  begin
    Tumu[i] := Default(TDalNesnesi);
    Tumu[i].Metin := Liste[i];
    Tumu[i].Ad := Liste[i];
    Tumu[i].Ikon := Ikon;
  end;
  OgeAl(Dal).Tumu := Tumu;
end;

{ Tetikleyiciler: adin yaninda bagli oldugu tablo; veritabani ve DDL tetikleyicisinde tablo yerine tur (ON CONNECT, DDL).
  Pasif olanlar agacta soluk cizilir (tvNesnelerCustomDrawItem). }
procedure TfrmAna.TetikleyiciDaliDoldur(Dal: TTreeNode; const Liste: TArray<TTetikleyiciBilgisi>);
var
  i: Integer;
  Yer: string;
  Tumu: TArray<TDalNesnesi>;
begin
  SetLength(Tumu, Length(Liste));
  for i := 0 to High(Liste) do
  begin
    Yer := Liste[i].Tablo;
    if Yer = '' then
      Yer := Liste[i].Olaylar;
    Tumu[i] := Default(TDalNesnesi);
    Tumu[i].Metin := Liste[i].Ad + ' (' + Yer + ')';
    Tumu[i].Ad := Liste[i].Ad;
    Tumu[i].Ikon := IKON_TETIKLEYICI;
    Tumu[i].Pasif := not Liste[i].Aktif;
    Tumu[i].Duzenlenemez := Liste[i].Desteklenmiyor;
  end;
  OgeAl(Dal).Tumu := Tumu;
end;

{ Dalin dugumlerini nesne listesinden (Tumu) kurar: agac suzgeci doluysa yalniz yazisi uyanlar.
  Tetikleyicide yazi tablo adini da icerir, yani "STOK" yazinca STOK tablosunun tetikleyicileri de gorunur. }
procedure TfrmAna.DalGoster(Dal: TTreeNode);
var
  Nesne: TDalNesnesi;
  Dugme: TTreeNode;
  Suzgec: string;
begin
  Suzgec := edtSuzgec.Text;
  Dal.DeleteChildren;
  for Nesne in OgeAl(Dal).Tumu do
    if AgacAdiUyar(Nesne.Metin, Suzgec) then
    begin
      Dugme := tvNesneler.Items.AddChild(Dal, Nesne.Metin);
      OgeBagla(Dugme, Nesne.Ikon, atNesne, OgeAl(Dal).BaglantiAd, Nesne.Ad, OgeAl(Dal).DalNo);
      OgeAl(Dugme).Pasif := Nesne.Pasif;
      OgeAl(Dugme).Duzenlenemez := Nesne.Duzenlenemez;
      { Tablo ve view acilabilir: kolonlar ilk acilista okunur (tvNesnelerExpanding). }
      if OgeAl(Dal).DalNo in [DAL_TABLO, DAL_VIEW] then
        Dugme.HasChildren := True;
    end;
end;

{ Agac suzgeci degisince: acik baglantilarin butun dallari bellekteki listeden yeniden kurulur (sunucuya gidilmez).
  Suzgec doluysa eslesen dallar acilir. }
procedure TfrmAna.AgaciSuz;
var
  i: Integer;
  Dugme: TTreeNode;
  Dallar: TList<TTreeNode>;
  Acikti: Boolean;
begin
  Dallar := TList<TTreeNode>.Create;
  tvNesneler.Items.BeginUpdate;
  try
    for i := 0 to tvNesneler.Items.Count - 1 do
    begin
      Dugme := tvNesneler.Items[i];
      if (OgeAl(Dugme) <> nil) and (OgeAl(Dugme).Tur = atDal) then
        Dallar.Add(Dugme);
    end;
    for Dugme in Dallar do
    begin
      { Dugumler silinip kurulunca dal kapanir: once acik miydi, ona gore geri acilir. }
      Acikti := Dugme.Expanded;
      DalGoster(Dugme);
      if Dugme.HasChildren and ((Trim(edtSuzgec.Text) <> '') or Acikti) then
        Dugme.Expand(False);
    end;
  finally
    tvNesneler.Items.EndUpdate;
    Dallar.Free;
  end;
  AgacYazilariniYenile;
end;

{ Tablo ya da view ilk acilirken kolonlari sunucudan okunur ve altina yazilir: ad, tip (ya da domain), PK, NOT NULL. }
procedure TfrmAna.tvNesnelerExpanding(Sender: TObject; Node: TTreeNode; var AllowExpansion: Boolean);
var
  Oge: TAgacOgesi;
  Bag: TAcikBaglanti;
  Kolon: TKolonBilgisi;
  Kisit: TKisitBilgisi;
  Dugme: TTreeNode;
  Anahtarlar: TStringList;
  Yazi, Ek, Ad: string;
begin
  Oge := OgeAl(Node);
  if (Oge = nil) or (Oge.Tur <> atNesne) or not (Oge.DalNo in [DAL_TABLO, DAL_VIEW]) or (Node.Count > 0) then
    Exit;
  Bag := FbAcikBaglanti(Oge.BaglantiAd);
  if Bag = nil then
  begin
    AllowExpansion := False;
    Exit;
  end;
  Anahtarlar := TStringList.Create;
  try
    try
      if Oge.DalNo = DAL_TABLO then
        for Kisit in KisitlariOku(Bag, Oge.Ad) do
          if Kisit.Tur = ktBirincil then
            for Ad in Kisit.Kolonlar do
              Anahtarlar.Add(Ad);
      for Kolon in KolonlariOku(Bag, Oge.Ad) do
      begin
        if Kolon.Hesaplanan <> '' then
          Yazi := T('AGAC_HESAPLANAN')
        else if Kolon.Domain <> '' then
          Yazi := Kolon.Domain
        else
          Yazi := Kolon.Tip;
        Ek := '';
        if Anahtarlar.IndexOf(Kolon.Ad) >= 0 then
          Ek := Ek + ', PK';
        if Kolon.BosOlmaz then
          Ek := Ek + ', NOT NULL';
        Dugme := tvNesneler.Items.AddChild(Node, Kolon.Ad + '  (' + Yazi + Ek + ')');
        OgeBagla(Dugme, IKON_GENERATOR, atKolon, Oge.BaglantiAd, Kolon.Ad, Oge.DalNo);
      end;
    except
      on E: Exception do
      begin
        HataYaz(T('ERR_METADATA'), E.Message);
        AllowExpansion := False;
      end;
    end;
    { Kolonu olmayan (ya da okunamayan) nesnede arti isareti kalkar. }
    if Node.Count = 0 then
      Node.HasChildren := False;
  finally
    Anahtarlar.Free;
  end;
end;

procedure TfrmAna.edtSuzgecChange(Sender: TObject);
begin
  AgaciSuz;
end;

{ Esc suzgeci temizler; asagi ok agaca gecer. }
procedure TfrmAna.edtSuzgecKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
begin
  if Key = VK_ESCAPE then
  begin
    edtSuzgec.Clear;
    Key := 0;
  end
  else if Key = VK_DOWN then
  begin
    tvNesneler.SetFocus;
    Key := 0;
  end;
end;

{ Tek dalin icini sunucudan okuyup doldurur (dal dugumu zaten vardir). }
procedure TfrmAna.DalIciniDoldur(Dal: TTreeNode; Bag: TAcikBaglanti);
var
  Liste: TStringList;
begin
  Liste := TStringList.Create;
  try
    Dal.DeleteChildren;
    case OgeAl(Dal).DalNo of
      DAL_TABLO:
        begin
          TablolariGetir(Bag, Liste);
          DalDoldur(Dal, IKON_TABLO, Liste);
        end;
      DAL_VIEW:
        begin
          ViewlariGetir(Bag, Liste);
          DalDoldur(Dal, IKON_VIEW, Liste);
        end;
      DAL_PROSEDUR:
        begin
          ProsedurleriGetir(Bag, Liste);
          DalDoldur(Dal, IKON_PROSEDUR, Liste);
        end;
      DAL_TETIKLEYICI:
        TetikleyiciDaliDoldur(Dal, TetikleyicileriListele(Bag));
      DAL_DOMAIN:
        begin
          DomainleriGetir(Bag, Liste);
          DalDoldur(Dal, IKON_DOMAIN, Liste);
        end;
      DAL_ISTISNA:
        begin
          IstisnalariGetir(Bag, Liste);
          DalDoldur(Dal, IKON_ISTISNA, Liste);
        end;
    else
      GeneratorleriGetir(Bag, Liste);
      DalDoldur(Dal, IKON_GENERATOR, Liste);
    end;
    DalGoster(Dal);
  finally
    Liste.Free;
  end;
end;

{ Baglantinin altindaki yedi dali sunucudan okuyup yeniden doldurur. }
procedure TfrmAna.DallariDoldur(Dugme: TTreeNode; Bag: TAcikBaglanti);
var
  Dallar: array[0..DAL_SAYISI - 1] of TTreeNode;
  i: Integer;
begin
  tvNesneler.Items.BeginUpdate;
  try
    Dugme.DeleteChildren;
    for i := 0 to DAL_SAYISI - 1 do
    begin
      Dallar[i] := tvNesneler.Items.AddChild(Dugme, '');
      OgeBagla(Dallar[i], IKON_KLASOR, atDal, Bag.Tanim.Ad, '', i);
    end;
    for i := 0 to DAL_SAYISI - 1 do
      DalIciniDoldur(Dallar[i], Bag);
    Dugme.Expand(False);
    Dallar[DAL_TABLO].Expand(False);
  finally
    tvNesneler.Items.EndUpdate;
  end;
  AgacYazilariniYenile;
end;

{ Dal basliklarini secili dille yazar (sayilariyla birlikte). }
procedure TfrmAna.AgacYazilariniYenile;
const
  ANAHTARLAR: array[0..DAL_SAYISI - 1] of string = (
    'AGAC_TABLOLAR', 'AGAC_VIEWLAR', 'AGAC_PROSEDURLER', 'AGAC_TETIKLEYICILER', 'AGAC_DOMAINLER',
    'AGAC_ISTISNALAR', 'AGAC_GENERATORLER');
var
  i: Integer;
  Dugme: TTreeNode;
begin
  for i := 0 to tvNesneler.Items.Count - 1 do
  begin
    Dugme := tvNesneler.Items[i];
    if (OgeAl(Dugme) <> nil) and (OgeAl(Dugme).Tur = atDal) then
    begin
      { Suzgec varken "gorunen / toplam": Tablolar (3/120). }
      if Dugme.Count <> Length(OgeAl(Dugme).Tumu) then
        Dugme.Text := T(ANAHTARLAR[OgeAl(Dugme).DalNo]) + ' (' + IntToStr(Dugme.Count) + '/' +
          IntToStr(Length(OgeAl(Dugme).Tumu)) + ')'
      else
        Dugme.Text := T(ANAHTARLAR[OgeAl(Dugme).DalNo]) + ' (' + IntToStr(Dugme.Count) + ')';
    end;
  end;
end;

{ ---------- Baglanti islemleri ---------- }

{ Kayitli baglantiya baglanir. Sifre kayitli degilse sorar (sifre kaydedilmez). }
procedure TfrmAna.BaglantiyiAc(Dugme: TTreeNode);
var
  Ad, Sifre: string;
  Tanim: TBaglantiTanimi;
  Bag: TAcikBaglanti;
begin
  Ad := OgeAl(Dugme).BaglantiAd;
  if FbAcikBaglanti(Ad) <> nil then
    Exit;
  if not KayitliBaglantiBul(Ad, Tanim) then
  begin
    HataYaz(TF('ERR_KAYIT_YOK', [Ad]), '');
    Exit;
  end;
  if Tanim.Sifre = '' then
  begin
    Sifre := '';
    if not MetinSor(T('SIFRE_BASLIK'), TF('SIFRE_ISTEK', [Ad]), Sifre, True) then
      Exit;
    Tanim.Sifre := Sifre;
  end;
  { Baglanirken durum cubugunda ne yapildigi gorunur (yavas aglarda pencere donmus sanilmasin). }
  stbDurum.Panels[0].Text := TF('MSG_BAGLANIYOR', [Ad]);
  stbDurum.Update;
  Screen.Cursor := crHourGlass;
  try
    try
      Bag := FbBaglan(Tanim);
    except
      on E: Exception do
      begin
        HataYaz(TF('ERR_BAGLANTI_ACILAMADI', [Ad]) + ' ' + HataMetniniCevir(E), E.Message);
        DurumuGuncelle;
        Exit;
      end;
    end;
    stbDurum.Panels[0].Text := TF('MSG_AGAC_OKUNUYOR', [Ad]);
    stbDurum.Update;
    Dugme.ImageIndex := IKON_VERITABANI;
    Dugme.SelectedIndex := IKON_VERITABANI;
    try
      DallariDoldur(Dugme, Bag);
    except
      on E: Exception do
        HataYaz(HataMetniniCevir(E), E.Message);
    end;
  finally
    Screen.Cursor := crDefault;
  end;
  MesajYaz(TF('MSG_BAGLANDI', [Ad, Bag.Surum]));
  DurumuGuncelle;
end;

{ Once baglantiya ait sekmeler kapanir, sonra baglanti kesilir. }
procedure TfrmAna.BaglantiyiKapat(Dugme: TTreeNode);
var
  Ad: string;
begin
  Ad := OgeAl(Dugme).BaglantiAd;
  BaglantiSekmeleriniKapat(Ad);
  FbBaglantiyiKes(FbAcikBaglanti(Ad));
  Dugme.DeleteChildren;
  Dugme.ImageIndex := IKON_KES;
  Dugme.SelectedIndex := IKON_KES;
end;

procedure TfrmAna.AgaciYenile(Dugme: TTreeNode);
var
  Bag: TAcikBaglanti;
begin
  Bag := FbAcikBaglanti(OgeAl(Dugme).BaglantiAd);
  if Bag = nil then
    Exit;
  try
    DallariDoldur(Dugme, Bag);
    MesajYaz(TF('MSG_AGAC_YENILENDI', [Bag.Tanim.Ad]));
  except
    on E: Exception do
      HataYaz(HataMetniniCevir(E), E.Message);
  end;
  DurumuGuncelle;
end;

{ KlonAd doluysa o baglantinin bilgileriyle dolu pencere acilir; yeni kayit
  kaynagin klasorune konur. }
procedure TfrmAna.YeniBaglanti(const KlonAd: string);
var
  Ad: string;
  Dugme, Ust: TTreeNode;
  Kaynak: TBaglantiTanimi;
  Sonuc: TBaglantiSonucu;
begin
  Sonuc := BaglantiPenceresiniGoster('', KlonAd, Ad);
  if Sonuc = bsIptal then
    Exit;
  Ust := nil;
  if (KlonAd <> '') and KayitliBaglantiBul(KlonAd, Kaynak) and (Kaynak.Klasor <> '') then
  begin
    try
      BaglantiKlasoruAyarla(Ad, Kaynak.Klasor);
      Ust := KlasorDugmesiBul(Kaynak.Klasor);
    except
      on E: Exception do
        KayitHatasiGoster(E);
    end;
  end;
  case Sonuc of
    bsKaydedildi:
      Dugme := BaglantiDugmesiEkle(Ust, Ad);
    bsBaglandi:
      begin
        Dugme := BaglantiDugmesiEkle(Ust, Ad);
        Dugme.ImageIndex := IKON_VERITABANI;
        Dugme.SelectedIndex := IKON_VERITABANI;
        try
          DallariDoldur(Dugme, FbAcikBaglanti(Ad));
        except
          on E: Exception do
            HataYaz(HataMetniniCevir(E), E.Message);
        end;
        MesajYaz(TF('MSG_BAGLANDI', [Ad, FbAcikBaglanti(Ad).Surum]));
      end;
  else
    Exit;
  end;
  tvNesneler.Selected := Dugme;
  DurumuGuncelle;
end;

{ Acik baglanti duzenlenemez: once kesilecegi yazilir ve onay istenir. }
procedure TfrmAna.BaglantiyiDuzenle(Dugme: TTreeNode);
var
  Ad, YeniAd: string;
begin
  Ad := OgeAl(Dugme).BaglantiAd;
  if FbAcikBaglanti(Ad) <> nil then
  begin
    if not OnayIste(TF('ONAY_DUZENLE_KES', [Ad])) then
      Exit;
    if not KaydedilmemisleriSor(Ad) then
      Exit;
    BaglantiyiKapat(Dugme);
    MesajYaz(TF('MSG_KESILDI', [Ad]));
  end;
  if BaglantiPenceresiniGoster(Ad, '', YeniAd) = bsIptal then
  begin
    DurumuGuncelle;
    Exit;
  end;
  OgeAl(Dugme).BaglantiAd := YeniAd;
  Dugme.Text := YeniAd;
  CanliIsaretiniOku(Dugme);
  tvNesneler.Invalidate;
  if FbAcikBaglanti(YeniAd) <> nil then
  begin
    Dugme.ImageIndex := IKON_VERITABANI;
    Dugme.SelectedIndex := IKON_VERITABANI;
    try
      DallariDoldur(Dugme, FbAcikBaglanti(YeniAd));
    except
      on E: Exception do
        HataYaz(HataMetniniCevir(E), E.Message);
    end;
    MesajYaz(TF('MSG_BAGLANDI', [YeniAd, FbAcikBaglanti(YeniAd).Surum]));
  end;
  DurumuGuncelle;
end;

{ Baglantiyi agactan ve baglantilar.json'dan cikarir. Veritabanina dokunmaz. }
procedure TfrmAna.KayittanKaldir(Dugme: TTreeNode);
var
  Ad: string;
  Acik: Boolean;
begin
  Ad := OgeAl(Dugme).BaglantiAd;
  Acik := FbAcikBaglanti(Ad) <> nil;
  if Acik then
  begin
    if not OnayIste(TF('ONAY_KAYIT_KALDIR_ACIK', [Ad])) then
      Exit;
    if not KaydedilmemisleriSor(Ad) then
      Exit;
  end
  else if not OnayIste(TF('ONAY_KAYIT_KALDIR', [Ad])) then
    Exit;
  try
    BaglantiListedenKaldir(Ad);
  except
    on E: Exception do
    begin
      KayitHatasiGoster(E);
      Exit;
    end;
  end;
  if Acik then
    BaglantiyiKapat(Dugme);
  Dugme.Delete;
  MesajYaz(TF('MSG_KAYIT_KALDIRILDI', [Ad]));
  DurumuGuncelle;
end;

{ ---------- Klasor islemleri ---------- }

{ Secili dugum bir klasorse yeni klasor onun icine girer; degilse (bos alana sag tik secimi kaldirir) kok duzeye. }
procedure TfrmAna.YeniKlasor;
var
  Ad, UstAdi: string;
  Ust: TTreeNode;
begin
  Ust := nil;
  UstAdi := '';
  if (tvNesneler.Selected <> nil) and (OgeAl(tvNesneler.Selected).Tur = atKlasor) then
  begin
    Ust := tvNesneler.Selected;
    UstAdi := OgeAl(Ust).Ad;
  end;
  Ad := '';
  if not MetinSor(T('KLASOR_YENI_BASLIK'), T('LBL_KLASOR_AD'), Ad, False) then
    Exit;
  try
    KlasorEkle(Ad, UstAdi);
  except
    on E: Exception do
    begin
      KayitHatasiGoster(E);
      Exit;
    end;
  end;
  if Ust <> nil then
    Ust.Expand(False);
  tvNesneler.Selected := KlasorDugmesiEkle(Trim(Ad), Ust);
  DurumuGuncelle;
end;

procedure TfrmAna.KlasoruYenidenAdlandir(Dugme: TTreeNode);
var
  Ad: string;
begin
  Ad := OgeAl(Dugme).Ad;
  if not MetinSor(T('KLASOR_ADLANDIR_BASLIK'), T('LBL_KLASOR_AD'), Ad, False) then
    Exit;
  try
    KlasorYenidenAdlandir(OgeAl(Dugme).Ad, Ad);
  except
    on E: Exception do
    begin
      KayitHatasiGoster(E);
      Exit;
    end;
  end;
  OgeAl(Dugme).Ad := Trim(Ad);
  Dugme.Text := Trim(Ad);
end;

{ Klasor kalkar; icindeki baglantilar ve alt klasorler silinmez, klasorun ustune (ustu yoksa kok duzeye) cikar. }
procedure TfrmAna.KlasoruKaldir(Dugme: TTreeNode);
var
  Ad: string;
  Ust: TTreeNode;
begin
  Ad := OgeAl(Dugme).Ad;
  if not OnayIste(TF('ONAY_KLASOR_KALDIR', [Ad])) then
    Exit;
  try
    KlasorKaldir(Ad);
  except
    on E: Exception do
    begin
      KayitHatasiGoster(E);
      Exit;
    end;
  end;
  Ust := Dugme.Parent;
  while Dugme.Count > 0 do
    DugumuTasi(Dugme.GetFirstChild, Ust);
  Dugme.Delete;
  MesajYaz(TF('MSG_KLASOR_KALDIRILDI', [Ad]));
  DurumuGuncelle;
end;

{ ---------- Sekmeler ---------- }

function TfrmAna.SekmeAl(Sayfa: TTabSheet): TTabloSekme;
begin
  Result := nil;
  if (Sayfa.ControlCount > 0) and (Sayfa.Controls[0] is TTabloSekme) then
    Result := TTabloSekme(Sayfa.Controls[0]);
end;

function TfrmAna.SorguSekmeAl(Sayfa: TTabSheet): TSorguSekme;
begin
  Result := nil;
  if (Sayfa.ControlCount > 0) and (Sayfa.Controls[0] is TSorguSekme) then
    Result := TSorguSekme(Sayfa.Controls[0]);
end;

function TfrmAna.ProsedurSekmeAl(Sayfa: TTabSheet): TProsedurSekme;
begin
  Result := nil;
  if (Sayfa.ControlCount > 0) and (Sayfa.Controls[0] is TProsedurSekme) then
    Result := TProsedurSekme(Sayfa.Controls[0]);
end;

function TfrmAna.AktifProsedurSekmesi: TProsedurSekme;
begin
  Result := nil;
  if pcCalisma.ActivePage <> nil then
    Result := ProsedurSekmeAl(pcCalisma.ActivePage);
end;

function TfrmAna.KullanicilarAl(Sayfa: TTabSheet): TKullanicilar;
begin
  Result := nil;
  if (Sayfa.ControlCount > 0) and (Sayfa.Controls[0] is TKullanicilar) then
    Result := TKullanicilar(Sayfa.Controls[0]);
end;

{ Her baglanti icin tek "Kullanicilar" sekmesi: ikinci tiklamada mevcut sekme one gelir. }
procedure TfrmAna.KullanicilarAc(Dugme: TTreeNode);
var
  Ad: string;
  Bag: TAcikBaglanti;
  Sayfa: TTabSheet;
  Sekme: TKullanicilar;
  i: Integer;
begin
  Ad := OgeAl(Dugme).BaglantiAd;
  Bag := FbAcikBaglanti(Ad);
  if Bag = nil then
    Exit;
  for i := 0 to pcCalisma.PageCount - 1 do
  begin
    Sekme := KullanicilarAl(pcCalisma.Pages[i]);
    if (Sekme <> nil) and SameText(Sekme.BaglantiAd, Ad) then
    begin
      pcCalisma.ActivePage := pcCalisma.Pages[i];
      Exit;
    end;
  end;
  Sayfa := TTabSheet.Create(pcCalisma);
  Sayfa.PageControl := pcCalisma;
  Sayfa.Caption := TF('KUL_SEKME', [Ad]);
  Sayfa.ImageIndex := IKON_KULLANICI;
  Sekme := TKullanicilar.Create(Sayfa);
  Sekme.Parent := Sayfa;
  Sekme.Align := alClient;
  Sekme.AnaSonuc := memSonuc.Lines;
  Sekme.SqlYaz := SqlMesajiYaz;
  try
    Sekme.Yukle(Bag);
  except
    on E: Exception do
    begin
      Sayfa.Free;
      HataYaz(T('ERR_KULLANICI_LISTE') + ' ' + HataMetniniCevir(E), E.Message);
      Exit;
    end;
  end;
  pcCalisma.ActivePage := Sayfa;
  MesajYaz(TF('KUL_MSG_ACILDI', [Ad]));
  DurumuGuncelle;
end;

function TfrmAna.AktifSorguSekmesi: TSorguSekme;
begin
  Result := nil;
  if pcCalisma.ActivePage <> nil then
    Result := SorguSekmeAl(pcCalisma.ActivePage);
end;

{ Secili (acik) baglanti icin yeni bir sorgu sekmesi acar. Metin doluysa editore yazilir (calistirilmaz). }
procedure TfrmAna.YeniSorgu(const Metin: string; const Dosya: string; const BaglantiAdi: string);
var
  Dugme: TTreeNode;
  Bag: TAcikBaglanti;
  Sayfa: TTabSheet;
  Sekme: TSorguSekme;
begin
  { BaglantiAdi verilmisse (disa aktarma gibi) o baglanti, yoksa agactaki secili baglanti kullanilir. }
  Dugme := SeciliBaglantiDugmesi;
  Bag := nil;
  if BaglantiAdi <> '' then
    Bag := FbAcikBaglanti(BaglantiAdi)
  else if Dugme <> nil then
    Bag := FbAcikBaglanti(OgeAl(Dugme).BaglantiAd);
  if Bag = nil then
  begin
    UyariGoster(T('ERR_SORGU_BAGLANTI_SEC'));
    Exit;
  end;
  Inc(FSorguNo);
  Sayfa := TTabSheet.Create(pcCalisma);
  Sayfa.PageControl := pcCalisma;
  Sayfa.ImageIndex := IKON_SORGU;
  Sekme := TSorguSekme.Create(Sayfa);
  Sekme.Parent := Sayfa;
  Sekme.Align := alClient;
  Sekme.AnaSonuc := memSonuc.Lines;
  Sekme.OnDurum := SorguDurumuYaz;
  Sekme.OnYapiDegisti := SorguYapisiDegisti;
  Sekme.ScriptAc := ScriptiSekmedeAc;
  Sekme.SorguAc := SorguyuAcCalistir;
  Sekme.Hazirla(FSorguNo, Bag.Tanim.Ad);
  if Metin <> '' then
    Sekme.MetinYaz(Metin);
  Sekme.Dosya := Dosya;
  if Dosya <> '' then
    Sekme.DegisimiSifirla;
  Sayfa.Caption := Sekme.Baslik;
  pcCalisma.ActivePage := Sayfa;
  Sekme.EditoreOdaklan;
  DurumuGuncelle;
end;

{ Disa aktarmanin INSERT script'i: verilen baglanti icin yeni sorgu sekmesinde acilir (calistirilmaz). }
procedure TfrmAna.ScriptiSekmedeAc(const BaglantiAdi, Metin: string);
begin
  YeniSorgu(Metin, '', BaglantiAdi);
end;

{ "Deger dagilimi": verilen baglanti icin yeni sorgu sekmesi acar ve hemen calistirir (yalniz okuyan SELECT icin). }
procedure TfrmAna.SorguyuAcCalistir(const BaglantiAdi, Metin: string);
var
  Sekme: TSorguSekme;
begin
  if FbAcikBaglanti(BaglantiAdi) = nil then
    Exit;
  YeniSorgu(Metin, '', BaglantiAdi);
  Sekme := AktifSorguSekmesi;
  if Sekme <> nil then
    Sekme.Calistir;
end;

{ Verilen .sql dosyalarini, secili baglanti icin her biri ayri sorgu sekmesinde acar (calistirmaz).
  Okunamayan dosya icin uyari verilir, digerleri acilmaya devam eder. }
procedure TfrmAna.SqlDosyalariniAc(const Yollar: TArray<string>);
var
  Yol, Metin: string;
begin
  for Yol in Yollar do
  begin
    try
      Metin := SqlDosyasiniOku(Yol);
    except
      on E: Exception do
      begin
        UyariGoster(TF('ERR_SQL_OKUNAMADI', [Yol]) + sLineBreak + T('AYRINTI') + ': ' + E.Message);
        Continue;
      end;
    end;
    YeniSorgu(Metin, Yol);
    SonDosyaEkle(Yol);
  end;
end;

{ Sorgu > Kaydet / Farkli kaydet: aktif sorgu sekmesinin yazisini .sql dosyasina yazar. }
procedure TfrmAna.SqlKaydet(Farkli: Boolean);
var
  Sekme: TSorguSekme;
begin
  Sekme := AktifSorguSekmesi;
  if Sekme = nil then
    Exit;
  if Sekme.SqlKaydet(Farkli) then
  begin
    pcCalisma.ActivePage.Caption := Sekme.Baslik;
    SonDosyaEkle(Sekme.Dosya);
  end;
end;

{ Tek sekme icin: kaydedilmemis degisiklik varsa Kaydet/Kaydetme/Iptal sorar (sekme once one getirilir).
  Evet: dosyaya yazar, Hayir: degisiklik atilir. Iptal ya da kaydedememe: False (kapatma yapilmaz). }
function TfrmAna.SekmeyiKaydetSor(Sayfa: TTabSheet): Boolean;
var
  Sekme: TSorguSekme;
begin
  { Once acik islem (Commit / Rollback / Iptal), sonra kaydedilmemis dosya sorulur. }
  Result := IslemiBitirSor(Sayfa);
  if not Result then
    Exit;
  Sekme := SorguSekmeAl(Sayfa);
  if (Sekme = nil) or not Sekme.KaydedilmemisMi then
    Exit;
  pcCalisma.ActivePage := Sayfa;
  case KaydetSor(TF('SQL_KAYDET_SOR', [ExtractFileName(Sekme.Dosya)])) of
    mrYes:
      begin
        Result := Sekme.SqlKaydet(False);
        if Result then
          Sayfa.Caption := Sekme.Baslik;
      end;
    mrNo:
      ;
  else
    Result := False;
  end;
end;
{ Dosyasi olan ve kaydedilmemis degisikligi bulunan sorgu sekmeleri icin tek tek sorar (BaglantiAd bos ise
  butun sekmeler, doluysa yalniz o baglantinin sekmeleri). Evet: dosyaya yazar, Hayir: degisiklik atilir,
  Iptal ya da kaydedememe: False doner ve kapatma yapilmaz. Sorulan sekme once one getirilir. }
function TfrmAna.KaydedilmemisleriSor(const BaglantiAd: string): Boolean;
var
  i: Integer;
  Sekme: TSorguSekme;
begin
  Result := True;
  for i := 0 to pcCalisma.PageCount - 1 do
  begin
    Sekme := SorguSekmeAl(pcCalisma.Pages[i]);
    if (Sekme = nil) or not (Sekme.KaydedilmemisMi or Sekme.IslemAcik) then
      Continue;
    if (BaglantiAd <> '') and not SameText(Sekme.BaglantiAd, BaglantiAd) then
      Continue;
    if not SekmeyiKaydetSor(pcCalisma.Pages[i]) then
      Exit(False);
  end;
end;

{ Program kapanirken kaydedilmemis SQL dosyalari sorulur; Iptal kapanmayi durdurur. }
procedure TfrmAna.FormKapanirken(Sender: TObject; var CanClose: Boolean);
begin
  CanClose := KaydedilmemisleriSor('');
  if CanClose then
  begin
    { Kapanirken zamanlayici, baglantilar kesildikten sonra bos oturum yazmasin. }
    FreeAndNil(FOturumZamani);
    OturumuKaydet;
  end;
end;

{ Sorgu > SQL ac: secilen .sql dosyalari yeni sorgu sekmelerinde acilir. }
procedure TfrmAna.btnSqlAcClick(Sender: TObject);
var
  Pencere: TOpenDialog;
begin
  if SeciliBaglantiDugmesi = nil then
  begin
    UyariGoster(T('ERR_SORGU_BAGLANTI_SEC'));
    Exit;
  end;
  Pencere := TOpenDialog.Create(nil);
  try
    Pencere.Title := T('SQL_AC_BASLIK');
    Pencere.Filter := T('SQL_FILTRE_SQL') + '|*.sql|' + T('SQL_FILTRE_HEPSI') + '|*.*';
    Pencere.Options := Pencere.Options + [ofAllowMultiSelect, ofFileMustExist];
    if Pencere.Execute then
      SqlDosyalariniAc(Pencere.Files.ToStringArray);
  finally
    Pencere.Free;
  end;
end;

procedure TfrmAna.btnSqlKaydetClick(Sender: TObject);
begin
  SqlKaydet(False);
end;

procedure TfrmAna.btnSqlFarkliKaydetClick(Sender: TObject);
begin
  SqlKaydet(True);
end;

function ChangeWindowMessageFilterEx(Pencere: HWND; Mesaj: UINT; Islem: DWORD; Yapi: Pointer): BOOL; stdcall;
  external user32 name 'ChangeWindowMessageFilterEx';

{ Pencere olusurken (ve tutacagi yeniden olusunca) surukle-birak acilir. Program yonetici olarak
  calisiyorsa Gezgin'in biraktigi dosya mesajlari da gecsin diye izin verilir. }
procedure TfrmAna.CreateWnd;
const
  MSGFLT_ALLOW = 1;
  WM_COPYGLOBALDATA = $0049;
begin
  inherited;
  DragAcceptFiles(Handle, True);
  ChangeWindowMessageFilterEx(Handle, WM_DROPFILES, MSGFLT_ALLOW, nil);
  ChangeWindowMessageFilterEx(Handle, WM_COPYGLOBALDATA, MSGFLT_ALLOW, nil);
end;

{ Birakilan dosyalardan yalniz .sql olanlar acilir; baska uzantili dosya sessizce atlanir. }
procedure TfrmAna.DosyaBirakildi(var Mesaj: TWMDropFiles);
var
  Sayi, i: Integer;
  Tampon: array[0..MAX_PATH] of Char;
  Yollar: TArray<string>;
begin
  try
    Sayi := DragQueryFile(Mesaj.Drop, $FFFFFFFF, nil, 0);
    for i := 0 to Sayi - 1 do
    begin
      DragQueryFile(Mesaj.Drop, i, Tampon, Length(Tampon));
      if SqlDosyasiMi(Tampon) then
        Yollar := Yollar + [string(Tampon)];
    end;
  finally
    DragFinish(Mesaj.Drop);
  end;
  if Length(Yollar) = 0 then
    Exit;
  if SeciliBaglantiDugmesi = nil then
  begin
    UyariGoster(T('ERR_SORGU_BAGLANTI_SEC'));
    Exit;
  end;
  SqlDosyalariniAc(Yollar);
end;

{ Secili nesnenin CREATE script'ini yeni bir sorgu sekmesinde acar (calistirmaz). }
function TfrmAna.NesneScripti(Dugme: TTreeNode; out Metin: string): Boolean;
var
  Oge: TAgacOgesi;
  Bag: TAcikBaglanti;
begin
  Result := False;
  Metin := '';
  Oge := OgeAl(Dugme);
  Bag := FbAcikBaglanti(Oge.BaglantiAd);
  if Bag = nil then
    Exit;
  try
    Metin := ScriptUret(Bag, DalTuru(Oge.DalNo), Oge.Ad);
    Result := True;
  except
    on E: EMetadataHatasi do
      HataYaz(E.Message, '');
    on E: Exception do
      HataYaz(T('ERR_DDL_ALINAMADI') + ' ' + HataMetniniCevir(E), E.Message);
  end;
end;

procedure TfrmAna.ScriptAc(Dugme: TTreeNode);
var
  Script: string;
begin
  if not NesneScripti(Dugme, Script) then
    Exit;
  YeniSorgu(Script);
  MesajYaz(TF('MSG_SCRIPT_URETILDI', [OgeAl(Dugme).Ad]));
end;

{ Tablonun ornek SELECT / INSERT / UPDATE / DELETE komutunu yeni sorgu sekmesinde acar (calistirmaz). }
procedure TfrmAna.TabloKomutAc(Dugme: TTreeNode; Tur: TTabloKomutTuru);
var
  Oge: TAgacOgesi;
  Bag: TAcikBaglanti;
  Script: string;
begin
  Oge := OgeAl(Dugme);
  Bag := FbAcikBaglanti(Oge.BaglantiAd);
  if Bag = nil then
    Exit;
  try
    Script := TabloKomutScripti(Bag, Oge.Ad, Tur);
  except
    on E: EMetadataHatasi do
    begin
      HataYaz(E.Message, '');
      Exit;
    end;
    on E: Exception do
    begin
      HataYaz(T('ERR_DDL_ALINAMADI') + ' ' + HataMetniniCevir(E), E.Message);
      Exit;
    end;
  end;
  YeniSorgu(Script);
  MesajYaz(TF('MSG_KOMUT_SCRIPT_URETILDI', [Oge.Ad]));
end;

{ Prosedure sag tik > Calistirma komutu: SELECT * FROM P(...) ya da EXECUTE PROCEDURE P(...) yeni sorgu sekmesinde acilir,
  calistirilmaz; girdi parametreleri NULL yer tutucusudur, kullanici doldurur. }
procedure TfrmAna.ProsedurCagriAc(Dugme: TTreeNode);
var
  Oge: TAgacOgesi;
  Bag: TAcikBaglanti;
  Script: string;
begin
  Oge := OgeAl(Dugme);
  Bag := FbAcikBaglanti(Oge.BaglantiAd);
  if Bag = nil then
    Exit;
  try
    Script := ProsedurCagriScripti(Bag, Oge.Ad);
  except
    on E: EMetadataHatasi do
    begin
      HataYaz(E.Message, '');
      Exit;
    end;
    on E: Exception do
    begin
      HataYaz(T('ERR_DDL_ALINAMADI') + ' ' + HataMetniniCevir(E), E.Message);
      Exit;
    end;
  end;
  YeniSorgu(Script);
  MesajYaz(TF('MSG_PROSEDUR_CAGRI_ACILDI', [Oge.Ad]));
end;

{ View'a cift tik: ilk 100 satir yeni sorgu sekmesinde calisir (yalniz okuyan SELECT; filtre satiri ve Disa aktar hazir).
  Tablo sekmesi acilmaz, cunku oradaki Duzenle/Sil/kolon dugmeleri view'da anlamsiz. }
procedure TfrmAna.ViewVerisiAc(Dugme: TTreeNode);
begin
  ViewVerisiniAc(OgeAl(Dugme).BaglantiAd, OgeAl(Dugme).Ad);
end;

procedure TfrmAna.ViewVerisiniAc(const BaglantiAd, Ad: string);
var
  Bag: TAcikBaglanti;
  Sekme: TSorguSekme;
begin
  Bag := FbAcikBaglanti(BaglantiAd);
  if Bag = nil then
    Exit;
  YeniSorgu(ViewVeriSql(Bag, Ad), '', BaglantiAd);
  Sekme := SorguSekmeAl(pcCalisma.ActivePage);
  if Sekme = nil then
    Exit;
  MesajYaz(TF('MSG_VIEW_ACILDI', [Ad]));
  Sekme.Calistir;
end;

procedure TfrmAna.NesneAc(const BaglantiAd, Ad: string; DalNo: Integer);
begin
  if DalNo = DAL_TABLO then
    TabloSekmesiAc(BaglantiAd, Ad)
  else if DalNo = DAL_VIEW then
    ViewVerisiniAc(BaglantiAd, Ad)
  else
    NesneDuzenleSekmesiAc(BaglantiAd, Ad, DalTuru(DalNo));
end;

{ Acik baglantilarin agacta okunmus tablo, view, prosedur, tetikleyici ve exception'lari (agac suzgecinden bagimsiz). }
function TfrmAna.AcilabilirNesneler: TArray<THizliOge>;
const
  DAL_ADLARI: array[0..DAL_SAYISI - 1] of string = (
    'AGAC_TABLOLAR', 'AGAC_VIEWLAR', 'AGAC_PROSEDURLER', 'AGAC_TETIKLEYICILER', 'AGAC_DOMAINLER',
    'AGAC_ISTISNALAR', 'AGAC_GENERATORLER');
var
  Liste: TList<THizliOge>;
  Oge: THizliOge;
  Dal: TAgacOgesi;
  Nesne: TDalNesnesi;
  i: Integer;
begin
  Liste := TList<THizliOge>.Create;
  try
    for i := 0 to tvNesneler.Items.Count - 1 do
    begin
      Dal := OgeAl(tvNesneler.Items[i]);
      if (Dal = nil) or (Dal.Tur <> atDal) or not (Dal.DalNo in [DAL_TABLO, DAL_VIEW, DAL_PROSEDUR, DAL_TETIKLEYICI,
        DAL_ISTISNA]) then
        Continue;
      for Nesne in Dal.Tumu do
      begin
        if Nesne.Duzenlenemez then
          Continue;
        Oge.BaglantiAd := Dal.BaglantiAd;
        Oge.Ad := Nesne.Ad;
        Oge.DalNo := Dal.DalNo;
        Oge.Yazi := Nesne.Ad + '  -  ' + T(DAL_ADLARI[Dal.DalNo]) + '  [' + Dal.BaglantiAd + ']';
        Liste.Add(Oge);
      end;
    end;
    Result := Liste.ToArray;
  finally
    Liste.Free;
  end;
end;

{ Editorde F12: imlecteki ad, sekmenin baglantisindaki nesneler icinde aranir (once tablo ve view). Tirnaksiz ad
  buyuk kucuk harf ayirmaz. }
procedure TfrmAna.EditordenNesneAc(const Ad: string);
var
  Baglanti, Aranan: string;
  Oge: THizliOge;
begin
  if AktifSorguSekmesi <> nil then
    Baglanti := AktifSorguSekmesi.BaglantiAd
  else if AktifProsedurSekmesi <> nil then
    Baglanti := AktifProsedurSekmesi.BaglantiAd
  else
    Exit;
  if (Length(Ad) > 1) and (Ad[1] = '"') then
    Aranan := Copy(Ad, 2, Length(Ad) - 2)
  else
    Aranan := UpperCase(Ad);
  { Liste dal sirasiyla (once tablolar) gelir: ilk eslesme dogru olandir. }
  for Oge in AcilabilirNesneler do
    if SameText(Oge.BaglantiAd, Baglanti) and (Oge.Ad = Aranan) then
    begin
      NesneAc(Baglanti, Oge.Ad, Oge.DalNo);
      Exit;
    end;
  MesajYaz(TF('MSG_NESNE_YOK', [Ad]));
end;

procedure TfrmAna.btnHizliAcClick(Sender: TObject);
var
  Secim: THizliOge;
begin
  if HizliAcSec(AcilabilirNesneler, Secim) then
    NesneAc(Secim.BaglantiAd, Secim.Ad, Secim.DalNo);
end;

{ Agacta Ctrl+C: secili nesnenin adi panoya (SQL'de gerekiyorsa tirnakli). Baglanti, klasor ve dalda bir sey yapmaz. }
procedure TfrmAna.NesneAdiniKopyala(Dugme: TTreeNode);
var
  Oge: TAgacOgesi;
  Bag: TAcikBaglanti;
  Ad: string;
begin
  Oge := OgeAl(Dugme);
  if (Oge = nil) or not (Oge.Tur in [atNesne, atKolon]) then
    Exit;
  Bag := FbAcikBaglanti(Oge.BaglantiAd);
  if Bag = nil then
    Exit;
  Ad := AdiYaz(Bag, Oge.Ad);
  Clipboard.AsText := Ad;
  MesajYaz(TF('MSG_AD_KOPYALANDI', [Ad]));
end;

{ Prosedurun, tetikleyicinin veya view'in CREATE OR ALTER metnini duzenleme sekmesinde acar (hangisi oldugu agactaki
  dalindan gelir). Ayni baglantida ayni nesne zaten aciksa o sekmeye gecilir (yazilmis ama kaydedilmemis metin kaybolmasin). }
procedure TfrmAna.NesneDuzenleAc(Dugme: TTreeNode);
begin
  NesneDuzenleSekmesiAc(OgeAl(Dugme).BaglantiAd, OgeAl(Dugme).Ad, DalTuru(OgeAl(Dugme).DalNo));
end;

{ Arama sonucu: tablo kendi sekmesinde, view / prosedur / trigger / exception duzenleme sekmesinde acilir. }
procedure TfrmAna.AramaSonucunuAc(const BaglantiAd: string; const Sonuc: TAramaSonucu);
begin
  if Sonuc.Tur = ntTablo then
    TabloSekmesiAc(BaglantiAd, Sonuc.Ad)
  else
    NesneDuzenleSekmesiAc(BaglantiAd, Sonuc.Ad, Sonuc.Tur);
end;

{ Yonetim > Ara: secili (acik) baglantida ad ve kaynak aramasi; secilen nesne sekmede acilir. }
procedure TfrmAna.btnAraClick(Sender: TObject);
var
  Bag: TAcikBaglanti;
  Secim: TAramaSonucu;
begin
  if SeciliBaglantiDugmesi = nil then
    Exit;
  Bag := FbAcikBaglanti(OgeAl(SeciliBaglantiDugmesi).BaglantiAd);
  if (Bag <> nil) and AraPenceresiniGoster(Bag, Secim) then
    AramaSonucunuAc(Bag.Tanim.Ad, Secim);
end;

{ Veri farki penceresi: secili baglanti (ve secili tablo) kaynak olarak gelir (bkz. fVeriFark). }
procedure TfrmAna.btnVeriFarkiClick(Sender: TObject);
var
  Tablo: string;
begin
  if SeciliBaglantiDugmesi = nil then
    Exit;
  Tablo := '';
  if (tvNesneler.Selected <> nil) and (OgeAl(tvNesneler.Selected).Tur = atNesne) and
    (OgeAl(tvNesneler.Selected).DalNo = DAL_TABLO) then
    Tablo := OgeAl(tvNesneler.Selected).Ad;
  VeriFarkPenceresiniGoster(OgeAl(SeciliBaglantiDugmesi).BaglantiAd, Tablo, memSonuc.Lines, ScriptiSekmedeAc);
end;

{ Veritabani dokumani: dosya adi sorulur (var olan dosya icin Windows onay sorar), tum yapi HTML'e yazilir (bkz. uDokuman). }
procedure TfrmAna.btnDokumanClick(Sender: TObject);
var
  Bag: TAcikBaglanti;
  Pencere: TSaveDialog;
  Ozet: TDokumanOzeti;
  Ilerleme: TfrmIlerleme;
begin
  if SeciliBaglantiDugmesi = nil then
    Exit;
  Bag := FbAcikBaglanti(OgeAl(SeciliBaglantiDugmesi).BaglantiAd);
  if Bag = nil then
    Exit;
  Pencere := TSaveDialog.Create(Self);
  try
    Pencere.Filter := T('DOK_DOSYA_FILTRE');
    Pencere.DefaultExt := 'html';
    Pencere.Options := Pencere.Options + [ofOverwritePrompt];
    Pencere.FileName := VarsayilanDokumanAdi(Bag);
    if not Pencere.Execute then
      Exit;
    { Ilerleme penceresi: hangi tablo yazildigi gorunur, Iptal dugmesi dokumani eksik birakir (dosya silinmez). }
    Ilerleme := IlerlemeAc(T('DOK_ILERLEME_BASLIK'));
    try
      try
        Ozet := DokumanDosyasiYaz(Bag, Pencere.FileName,
          procedure(const Adim: string; var Iptal: Boolean)
          begin
            Ilerleme.AdimBildir(Adim, '');
            Ilerleme.Cikti('', Iptal);
          end);
      except
        on E: Exception do
        begin
          HataYaz(T('ERR_DOKUMAN_YAPILAMADI') + ' ' + HataMetniniCevir(E), E.Message);
          Exit;
        end;
      end;
    finally
      Ilerleme.Bitir;
    end;
    if Ozet.Iptal then
      MesajYaz(TF('MSG_DOKUMAN_IPTAL', [Pencere.FileName]))
    else
      MesajYaz(TF('MSG_DOKUMAN_YAZILDI', [Pencere.FileName, Ozet.Tablo, Ozet.View, Ozet.Prosedur, Ozet.Tetikleyici]));
  finally
    Pencere.Free;
  end;
end;

procedure TfrmAna.NesneDuzenleSekmesiAc(const BaglantiAd, Ad: string; Tur: TNesneTuru);
var
  Bag: TAcikBaglanti;
  Sayfa: TTabSheet;
  Sekme: TProsedurSekme;
  i: Integer;
begin
  Bag := FbAcikBaglanti(BaglantiAd);
  if Bag = nil then
    Exit;
  for i := 0 to pcCalisma.PageCount - 1 do
  begin
    Sekme := ProsedurSekmeAl(pcCalisma.Pages[i]);
    if (Sekme <> nil) and not Sekme.Yeni and SameText(Sekme.BaglantiAd, BaglantiAd) and (Sekme.NesneAdi = Ad) and
      (TurOnEki(Sekme.Tur) = TurOnEki(Tur)) then
    begin
      pcCalisma.ActivePage := pcCalisma.Pages[i];
      Exit;
    end;
  end;
  Sayfa := TTabSheet.Create(pcCalisma);
  Sayfa.PageControl := pcCalisma;
  case Tur of
    ntTetikleyici: Sayfa.ImageIndex := IKON_TETIKLEYICI;
    ntView: Sayfa.ImageIndex := IKON_VIEW;
    ntIstisna: Sayfa.ImageIndex := IKON_ISTISNA;
  else
    Sayfa.ImageIndex := IKON_PROSEDUR;
  end;
  Sekme := TProsedurSekme.Create(Sayfa);
  Sekme.Parent := Sayfa;
  Sekme.Align := alClient;
  Sekme.Tur := Tur;
  Sekme.AnaSonuc := memSonuc.Lines;
  Sekme.SqlYaz := SqlMesajiYaz;
  try
    Sekme.Yukle(Bag, Ad);
  except
    on E: EMetadataHatasi do
    begin
      Sayfa.Free;
      HataYaz(E.Message, '');
      Exit;
    end;
    on E: Exception do
    begin
      Sayfa.Free;
      HataYaz(T('ERR_DDL_ALINAMADI') + ' ' + HataMetniniCevir(E), E.Message);
      Exit;
    end;
  end;
  Sayfa.Caption := Sekme.Baslik;
  pcCalisma.ActivePage := Sayfa;
  Sekme.EditoreOdaklan;
  MesajYaz(TF('MSG_' + TurOnEki(Tur) + '_ACILDI', [Ad]));
  DurumuGuncelle;
end;

{ Dal numarasindan nesne turu (prosedur dahil her dal icin). }
function TfrmAna.DalTuru(DalNo: Integer): TNesneTuru;
begin
  case DalNo of
    DAL_TABLO: Result := ntTablo;
    DAL_VIEW: Result := ntView;
    DAL_PROSEDUR: Result := ntProsedur;
    DAL_TETIKLEYICI: Result := ntTetikleyici;
    DAL_DOMAIN: Result := ntDomain;
    DAL_ISTISNA: Result := ntIstisna;
  else
    Result := ntGenerator;
  end;
end;

{ Baglantinin altindaki dal dugumu (agacta yoksa nil). }
function TfrmAna.DalDugmesiBul(const BaglantiAd: string; DalNo: Integer): TTreeNode;
var
  i: Integer;
begin
  for i := 0 to tvNesneler.Items.Count - 1 do
  begin
    Result := tvNesneler.Items[i];
    if (OgeAl(Result) <> nil) and (OgeAl(Result).Tur = atDal) and (OgeAl(Result).DalNo = DalNo) and
      SameText(OgeAl(Result).BaglantiAd, BaglantiAd) then
      Exit;
  end;
  Result := nil;
end;

{ Yalniz bu dalin icini sunucudan yeniden okur (olusturma, silme, ad degisikligi sonrasi); dal acik/kapali durumu korunur. }
procedure TfrmAna.DalYenile(Dal: TTreeNode);
var
  Bag: TAcikBaglanti;
  Acikti: Boolean;
begin
  if Dal = nil then
    Exit;
  Bag := FbAcikBaglanti(OgeAl(Dal).BaglantiAd);
  if Bag = nil then
    Exit;
  Acikti := Dal.Expanded;
  tvNesneler.Items.BeginUpdate;
  try
    DalIciniDoldur(Dal, Bag);
    Dal.Expanded := Acikti;
  finally
    tvNesneler.Items.EndUpdate;
  end;
  AgacYazilariniYenile;
end;

{ Dala sag tik "Yeni": exception ve domain icin bos sablonlu duzenleme sekmesi acar (Kaydet = olusturur). Ayni baglanti
  ve turde "Yeni" sekmesi zaten aciksa ona gecilir. }
procedure TfrmAna.YeniNesneAc(Dal: TTreeNode);
var
  Oge: TAgacOgesi;
  Bag: TAcikBaglanti;
  Sayfa: TTabSheet;
  Sekme: TProsedurSekme;
  Tur: TNesneTuru;
  i: Integer;
begin
  Oge := OgeAl(Dal);
  Bag := FbAcikBaglanti(Oge.BaglantiAd);
  if Bag = nil then
    Exit;
  Tur := DalTuru(Oge.DalNo);
  for i := 0 to pcCalisma.PageCount - 1 do
  begin
    Sekme := ProsedurSekmeAl(pcCalisma.Pages[i]);
    if (Sekme <> nil) and Sekme.Yeni and SameText(Sekme.BaglantiAd, Oge.BaglantiAd) and
      (TurOnEki(Sekme.Tur) = TurOnEki(Tur)) then
    begin
      pcCalisma.ActivePage := pcCalisma.Pages[i];
      Exit;
    end;
  end;
  Sayfa := TTabSheet.Create(pcCalisma);
  Sayfa.PageControl := pcCalisma;
  if Tur = ntTablo then
    Sayfa.ImageIndex := IKON_TABLO
  else if Tur = ntDomain then
    Sayfa.ImageIndex := IKON_DOMAIN
  else
    Sayfa.ImageIndex := IKON_ISTISNA;
  Sekme := TProsedurSekme.Create(Sayfa);
  Sekme.Parent := Sayfa;
  Sekme.Align := alClient;
  Sekme.Tur := Tur;
  Sekme.AnaSonuc := memSonuc.Lines;
  Sekme.SqlYaz := SqlMesajiYaz;
  Sekme.OnOlusturuldu := YeniNesneOlusturuldu;
  try
    Sekme.YeniHazirla(Bag);
  except
    on E: Exception do
    begin
      Sayfa.Free;
      HataYaz(T('ERR_DDL_ALINAMADI') + ' ' + HataMetniniCevir(E), E.Message);
      Exit;
    end;
  end;
  Sayfa.Caption := Sekme.Baslik;
  pcCalisma.ActivePage := Sayfa;
  Sekme.EditoreOdaklan;
  MesajYaz(T('MSG_' + TurOnEki(Tur) + '_YENI_ACILDI'));
  DurumuGuncelle;
end;

{ "Yeni" sekmesi nesneyi olusturdu: dal yenilenir, is bitti sayilip sekme kapatilir (kuyruktan: sekmenin kendi olayi
  bitmeden silinmesin). Exception'i duzenlemek icin agactan Duzenle'ye basilir. }
procedure TfrmAna.YeniNesneOlusturuldu(Sender: TObject);
var
  Sekme: TProsedurSekme;
  DalNo: Integer;
begin
  Sekme := TProsedurSekme(Sender);
  if Sekme.Tur = ntTablo then
    DalNo := DAL_TABLO
  else if Sekme.Tur = ntDomain then
    DalNo := DAL_DOMAIN
  else
    DalNo := DAL_ISTISNA;
  DalYenile(DalDugmesiBul(Sekme.BaglantiAd, DalNo));
  FKapatilacakSayfa := TTabSheet(Sekme.Parent);
  TThread.ForceQueue(nil, SayfayiKapat);
end;

procedure TfrmAna.SayfayiKapat;
begin
  if FKapatilacakSayfa <> nil then
  begin
    FKapatilacakSayfa.Free;
    FKapatilacakSayfa := nil;
  end;
  DurumuGuncelle;
end;

{ Silinen nesnenin acik duzenleme sekmeleri kapatilir (kaydedilirse nesne yeniden olusurdu). }
procedure TfrmAna.NesneSekmeleriniKapat(const BaglantiAd: string; Tur: TNesneTuru; const Ad: string);
var
  i: Integer;
  Sekme: TProsedurSekme;
  TabloSekmesi: TTabloSekme;
begin
  for i := pcCalisma.PageCount - 1 downto 0 do
  begin
    { Silinen tablonun acik tablo sekmeleri (kolon/veri) de kapanir. }
    TabloSekmesi := SekmeAl(pcCalisma.Pages[i]);
    if (Tur = ntTablo) and (TabloSekmesi <> nil) and SameText(TabloSekmesi.BaglantiAd, BaglantiAd) and
      (TabloSekmesi.TabloAdi = Ad) then
    begin
      pcCalisma.Pages[i].Free;
      Continue;
    end;
    Sekme := ProsedurSekmeAl(pcCalisma.Pages[i]);
    if (Sekme <> nil) and not Sekme.Yeni and SameText(Sekme.BaglantiAd, BaglantiAd) and (Sekme.NesneAdi = Ad) and
      (TurOnEki(Sekme.Tur) = TurOnEki(Tur)) then
      pcCalisma.Pages[i].Free;
  end;
end;

{ Sag tik "Tum kayitlari sil": net onay (satir sayisi, DELETE komutu, geri alinamaz) + tablo adini yazdirma; sonra tek islemde
  DELETE FROM. Hata olursa hicbir satir silinmez. Acik tablo sekmeleri yeniden okunur. }
procedure TfrmAna.TabloyuBosalt(Dugme: TTreeNode);
var
  Oge: TAgacOgesi;
  Bag: TAcikBaglanti;
  Onay, Yazilan: string;
  Sayi: Int64;
  Sonuc: TProsedurSonucu;
  i: Integer;
  TabloSekmesi: TTabloSekme;
begin
  Oge := OgeAl(Dugme);
  Bag := FbAcikBaglanti(Oge.BaglantiAd);
  if Bag = nil then
    Exit;
  try
    Sayi := TabloSatirSayisi(Bag, Oge.Ad);
    Onay := BosaltmaOnayMetni(Bag, Oge.Ad);
  except
    on E: Exception do
    begin
      HataYaz(HataMetniniCevir(E), E.Message);
      Exit;
    end;
  end;
  if Sayi = 0 then
  begin
    MesajYaz(TF('MSG_BOSALT_ZATEN_BOS', [Oge.Ad]));
    Exit;
  end;
  if not OnayIste(CanliUyarisi(Oge.BaglantiAd) + Onay) then
  begin
    MesajYaz(T('MSG_BOSALT_VAZGECILDI'));
    Exit;
  end;
  { Yanlislikla bosaltilmasin diye tablonun adi yazdirilir (tablo silmedeki gibi). }
  Yazilan := '';
  if not MetinSor(T('BOSALT_AD_BASLIK'), TF('BOSALT_AD_ETIKET', [Oge.Ad]), Yazilan, False) then
  begin
    MesajYaz(T('MSG_BOSALT_VAZGECILDI'));
    Exit;
  end;
  if not SameText(Trim(Yazilan), Oge.Ad) then
  begin
    UyariGoster(T('ERR_BOSALT_AD_UYMADI'));
    MesajYaz(T('MSG_BOSALT_VAZGECILDI'));
    Exit;
  end;
  Sonuc := TabloBosalt(Bag, Oge.Ad);
  if Sonuc.Basarili then
  begin
    MesajYaz(TF('MSG_BOSALT_YAPILDI', [Oge.Ad, Sayi]));
    { Acik tablo sekmeleri bos tabloyu gostersin. }
    for i := 0 to pcCalisma.PageCount - 1 do
    begin
      TabloSekmesi := SekmeAl(pcCalisma.Pages[i]);
      if (TabloSekmesi <> nil) and SameText(TabloSekmesi.BaglantiAd, Oge.BaglantiAd) and (TabloSekmesi.TabloAdi = Oge.Ad) then
        TabloSekmesi.Yenile;
    end;
  end
  else
  begin
    HataYaz(TF('ERR_BOSALT_YAPILAMADI', [Oge.Ad]) + ' ' + Sonuc.Cumle, Sonuc.Ayrinti);
    MesajYaz(T('MSG_BOSALT_GERI_ALINDI'));
  end;
  SqlMesajiYaz(Sonuc.Komutlar);
  DurumuGuncelle;
end;

{ Sag tik "Pasif yap" / "Aktif yap" (tetikleyici): net onay, sonra ALTER TRIGGER ... ACTIVE|INACTIVE tek islemde; calisan SQL
  alt alanda, dal yenilenir (pasif tetikleyici agacta soluk gorunur). Menudeki yazi agactaki duruma gore secilir. }
procedure TfrmAna.TetikleyiciDurumunuDegistir(Dugme: TTreeNode);
var
  Oge: TAgacOgesi;
  Bag: TAcikBaglanti;
  Aktif: Boolean;
  Sonuc: TProsedurSonucu;
begin
  Oge := OgeAl(Dugme);
  Bag := FbAcikBaglanti(Oge.BaglantiAd);
  if Bag = nil then
    Exit;
  { Pasifse aktif yapilacak, aktifse pasif. }
  Aktif := Oge.Pasif;
  if not OnayIste(TetikleyiciDurumOnayMetni(Bag, Oge.Ad, Aktif)) then
  begin
    MesajYaz(T('TETIK_MSG_VAZGECILDI'));
    Exit;
  end;
  Sonuc := TetikleyiciDurumAyarla(Bag, Oge.Ad, Aktif);
  if Sonuc.Basarili then
  begin
    if Aktif then
      MesajYaz(TF('TETIK_MSG_AKTIF', [Oge.Ad]))
    else
      MesajYaz(TF('TETIK_MSG_PASIF', [Oge.Ad]));
    DalYenile(Dugme.Parent);
  end
  else
  begin
    HataYaz(TF('TETIK_ERR_YAPILAMADI', [Oge.Ad]) + ' ' + Sonuc.Cumle, Sonuc.Ayrinti);
    if Length(Sonuc.Komutlar) > 0 then
      MesajYaz(T('TETIK_MSG_GERI_ALINDI'));
  end;
  SqlMesajiYaz(Sonuc.Komutlar);
  DurumuGuncelle;
end;

{ Sag tik "Aciklama": mevcut metin pencerede gelir, bos birakilirsa aciklama kaldirilir. COMMENT ON tek islemde calisir,
  yalniz aciklama degisir; calisan SQL alt alanda gorunur. }
procedure TfrmAna.NesneAciklamasiniDuzenle(Dugme: TTreeNode);
var
  Oge: TAgacOgesi;
  Bag: TAcikBaglanti;
  Tur: TNesneTuru;
  Metin: string;
  Sonuc: TProsedurSonucu;
begin
  Oge := OgeAl(Dugme);
  Bag := FbAcikBaglanti(Oge.BaglantiAd);
  if Bag = nil then
    Exit;
  Tur := DalTuru(Oge.DalNo);
  try
    Metin := NesneAciklamasiOku(Bag, Tur, Oge.Ad);
  except
    on E: Exception do
    begin
      HataYaz(TF('ERR_ACIKLAMA_YAZILAMADI', [Oge.Ad]) + ' ' + HataMetniniCevir(E), E.Message);
      Exit;
    end;
  end;
  if not MetinSor(T('ACIKLAMA_BASLIK'), TF('ACIKLAMA_NESNE_ETIKET', [Oge.Ad]), Metin, False) then
    Exit;
  Sonuc := NesneAciklamaYaz(Bag, Tur, Oge.Ad, Trim(Metin));
  if Sonuc.Basarili then
    MesajYaz(TF('MSG_ACIKLAMA_TAMAM', [Oge.Ad]))
  else
    HataYaz(TF('ERR_ACIKLAMA_YAZILAMADI', [Oge.Ad]) + ' ' + Sonuc.Cumle, Sonuc.Ayrinti);
  SqlMesajiYaz(Sonuc.Komutlar);
  DurumuGuncelle;
end;

{ Sag tik "Sil": net onay (nesne, geri alinamaz, yedek, kullananlar), yedek + DROP, sonuc ve SQL mesaj alaninda. }
procedure TfrmAna.NesneyiSil(Dugme: TTreeNode);
var
  Oge: TAgacOgesi;
  Bag: TAcikBaglanti;
  Tur: TNesneTuru;
  Dal: TTreeNode;
  Onay, Yazilan: string;
  Sonuc: TProsedurSonucu;
begin
  Oge := OgeAl(Dugme);
  Bag := FbAcikBaglanti(Oge.BaglantiAd);
  if Bag = nil then
    Exit;
  Tur := DalTuru(Oge.DalNo);
  try
    Onay := SilmeOnayMetni(Bag, Tur, Oge.Ad);
  except
    on E: Exception do
    begin
      HataYaz(T('ERR_DDL_ALINAMADI') + ' ' + HataMetniniCevir(E), E.Message);
      Exit;
    end;
  end;
  if not OnayIste(Onay) then
  begin
    MesajYaz(T('MSG_SIL_VAZGECILDI'));
    Exit;
  end;
  { Tablo: yanlislikla silinmesin diye adi yazdirilir (veriler yedeklenmez). }
  if Tur = ntTablo then
  begin
    Yazilan := '';
    if not MetinSor(T('SIL_TABLO_AD_BASLIK'), TF('SIL_TABLO_AD_ETIKET', [Oge.Ad]), Yazilan, False) then
    begin
      MesajYaz(T('MSG_SIL_VAZGECILDI'));
      Exit;
    end;
    if not SameText(Trim(Yazilan), Oge.Ad) then
    begin
      UyariGoster(T('ERR_SIL_TABLO_AD_UYMADI'));
      MesajYaz(T('MSG_SIL_VAZGECILDI'));
      Exit;
    end;
  end;
  Dal := Dugme.Parent;
  Sonuc := NesneSil(Bag, Tur, Oge.Ad);
  if Sonuc.Basarili then
  begin
    MesajYaz(TF('MSG_SIL_YAPILDI', [Oge.Ad]));
    MesajYaz(TF('MSG_PRS_YEDEKLENDI', [Sonuc.YedekDosyasi]));
    NesneSekmeleriniKapat(Oge.BaglantiAd, Tur, Oge.Ad);
    DalYenile(Dal);
  end
  else
  begin
    HataYaz(TF('ERR_SIL_YAPILAMADI', [Oge.Ad]) + ' ' + Sonuc.Cumle, Sonuc.Ayrinti);
    if Length(Sonuc.Komutlar) = 0 then
      MesajYaz(T('MSG_PRS_DOKUNULMADI'))
    else
      MesajYaz(T('MSG_SIL_GERI_ALINDI'));
  end;
  SqlMesajiYaz(Sonuc.Komutlar);
  DurumuGuncelle;
end;

{ Generator sag tik "Degeri goster/ayarla": kucuk pencerede simdiki deger, yeni deger ve generator'i kullananlar; sonra
  SQL'in gorundugu net onay (yeni deger kucukse ek uyari); yedek + komut. }
procedure TfrmAna.GeneratorDegeriAc(Dugme: TTreeNode);
var
  Oge: TAgacOgesi;
  Bag: TAcikBaglanti;
  Mevcut, Yeni: Int64;
  Kullananlar: string;
  Sonuc: TProsedurSonucu;
begin
  Oge := OgeAl(Dugme);
  Bag := FbAcikBaglanti(Oge.BaglantiAd);
  if Bag = nil then
    Exit;
  try
    Mevcut := GeneratorDeger(Bag, Oge.Ad);
    Kullananlar := GeneratorKullananlarMetni(Bag, Oge.Ad);
  except
    on E: Exception do
    begin
      HataYaz(T('ERR_DDL_ALINAMADI') + ' ' + HataMetniniCevir(E), E.Message);
      Exit;
    end;
  end;
  if not GeneratorDegerPenceresi(Oge.Ad, Mevcut, Kullananlar, Yeni) then
    Exit;
  if Yeni = Mevcut then
  begin
    MesajYaz(TF('MSG_GEN_DEGISMEDI', [Oge.Ad, Mevcut]));
    Exit;
  end;
  if not OnayIste(GeneratorDegerOnayMetni(Bag, Oge.Ad, Mevcut, Yeni)) then
  begin
    MesajYaz(T('MSG_GEN_VAZGECILDI'));
    Exit;
  end;
  Sonuc := GeneratorDegerAyarla(Bag, Oge.Ad, Yeni);
  if Sonuc.Basarili then
  begin
    MesajYaz(TF('MSG_GEN_AYARLANDI', [Oge.Ad, Mevcut, Yeni]));
    MesajYaz(TF('MSG_PRS_YEDEKLENDI', [Sonuc.YedekDosyasi]));
  end
  else
  begin
    HataYaz(TF('ERR_GEN_AYARLANAMADI', [Oge.Ad]) + ' ' + Sonuc.Cumle, Sonuc.Ayrinti);
    if Length(Sonuc.Komutlar) = 0 then
      MesajYaz(T('MSG_PRS_DOKUNULMADI'))
    else
      MesajYaz(T('MSG_GEN_GERI_ALINDI'));
  end;
  SqlMesajiYaz(Sonuc.Komutlar);
  DurumuGuncelle;
end;

{ Generator dalina sag tik "Yeni generator": ad sorulur, net onay, CREATE SEQUENCE; dal yenilenir. }
procedure TfrmAna.YeniGeneratorAc(Dal: TTreeNode);
var
  Oge: TAgacOgesi;
  Bag: TAcikBaglanti;
  Ad: string;
  Sonuc: TProsedurSonucu;
begin
  Oge := OgeAl(Dal);
  Bag := FbAcikBaglanti(Oge.BaglantiAd);
  if Bag = nil then
    Exit;
  Ad := '';
  if not MetinSor(T('GEN_YENI_BASLIK'), T('GEN_YENI_ETIKET'), Ad, False) then
    Exit;
  Ad := AdHazirla(Ad);
  if Ad = '' then
  begin
    UyariGoster(T('ERR_GEN_AD_BOS'));
    Exit;
  end;
  if not OnayIste(TF('ONAY_GEN_YENI', [Ad])) then
  begin
    MesajYaz(T('MSG_GEN_VAZGECILDI'));
    Exit;
  end;
  Sonuc := GeneratorOlustur(Bag, Ad);
  if Sonuc.Basarili then
  begin
    MesajYaz(TF('MSG_GEN_OLUSTURULDU', [Ad]));
    DalYenile(Dal);
  end
  else
  begin
    HataYaz(TF('ERR_GEN_OLUSTURULAMADI', [Ad]) + ' ' + Sonuc.Cumle, Sonuc.Ayrinti);
    MesajYaz(T('MSG_YENI_GERI_ALINDI'));
  end;
  SqlMesajiYaz(Sonuc.Komutlar);
  DurumuGuncelle;
end;

{ Domain sag tik: varsayilan degeri, CHECK'i veya adi degistirir. Her is kucuk bir yazi penceresi (mevcut deger yazili,
  bos birakmak varsayilani/CHECK'i kaldirir) + SQL'in gorundugu net onay penceresi. }
procedure TfrmAna.DomainDegistirAc(Dugme: TTreeNode; Islem: TDomainIslemi);
const
  ONEKLER: array[TDomainIslemi] of string = ('DOM_VARSAYILAN', 'DOM_KONTROL', 'DOM_AD');
var
  Oge: TAgacOgesi;
  Bag: TAcikBaglanti;
  Deger, Komutlar: string;
  Dal: TTreeNode;
  Sonuc: TProsedurSonucu;
begin
  Oge := OgeAl(Dugme);
  Bag := FbAcikBaglanti(Oge.BaglantiAd);
  if Bag = nil then
    Exit;
  try
    Deger := DomainMevcutDeger(Bag, Oge.Ad, Islem);
  except
    on E: Exception do
    begin
      HataYaz(T('ERR_DDL_ALINAMADI') + ' ' + HataMetniniCevir(E), E.Message);
      Exit;
    end;
  end;
  if not MetinSor(TF(ONEKLER[Islem] + '_BASLIK', [Oge.Ad]), T(ONEKLER[Islem] + '_ETIKET'), Deger, False) then
    Exit;
  if (Islem = diAd) and (Trim(Deger) = '') then
  begin
    UyariGoster(T('ERR_DOM_AD_BOS'));
    Exit;
  end;
  Komutlar := DomainKomutlari(Bag, Oge.Ad, Islem, Deger);
  if not OnayIste(DomainOnayMetni(Bag, Oge.Ad, Komutlar)) then
  begin
    MesajYaz(T('MSG_DOM_VAZGECILDI'));
    Exit;
  end;
  Dal := Dugme.Parent;
  Sonuc := DomainDegistir(Bag, Oge.Ad, Islem, Deger);
  if Sonuc.Basarili then
  begin
    MesajYaz(TF('MSG_DOM_DEGISTI', [Oge.Ad]));
    MesajYaz(TF('MSG_PRS_YEDEKLENDI', [Sonuc.YedekDosyasi]));
    DalYenile(Dal);
  end
  else
  begin
    HataYaz(TF('ERR_DOM_DEGISTIRILEMEDI', [Oge.Ad]) + ' ' + Sonuc.Cumle, Sonuc.Ayrinti);
    if Length(Sonuc.Komutlar) = 0 then
      MesajYaz(T('MSG_PRS_DOKUNULMADI'))
    else
      MesajYaz(T('MSG_DOM_GERI_ALINDI'));
  end;
  SqlMesajiYaz(Sonuc.Komutlar);
  DurumuGuncelle;
end;

{ Bagli veritabaninin tum yapisini dosyaya/panoya cikaran pencereyi acar; sonucu sonuc alanina yazar. }
procedure TfrmAna.MetadataCikarAc(Dugme: TTreeNode);
var
  Bag: TAcikBaglanti;
  Sonuc: TStringList;
  Satir: string;
begin
  Bag := FbAcikBaglanti(OgeAl(Dugme).BaglantiAd);
  if Bag = nil then
    Exit;
  Sonuc := TStringList.Create;
  try
    MetadataPenceresiniGoster(Bag, Sonuc);
    for Satir in Sonuc do
      MesajYaz(Satir);
  finally
    Sonuc.Free;
  end;
end;

{ Yedek/geri yukleme penceresini acar; baglanti acik olmak zorunda degil. Sifre kayitli degilse sorulur (kaydedilmez). }
{ Sag tik > Veritabanini kopyala: yeni dosya yolu sorulur, net onay alinir, yedekle + yeni dosyaya geri yukle; istenirse yeni baglanti eklenir. }
procedure TfrmAna.VeritabaniKopyala(Dugme: TTreeNode);
var
  Ad, Sifre, YeniYol, YeniAd: string;
  Tanim: TBaglantiTanimi;
  Bag: TAcikBaglanti;
  Sonuc: TKlonSonucu;
  Ust: TTreeNode;
  Ilerleme: TfrmIlerleme;
begin
  Ad := OgeAl(Dugme).BaglantiAd;
  Bag := FbAcikBaglanti(Ad);
  if Bag <> nil then
    Tanim := Bag.Tanim
  else if not KayitliBaglantiBul(Ad, Tanim) then
  begin
    HataYaz(TF('ERR_KAYIT_YOK', [Ad]), '');
    Exit;
  end;
  if Tanim.Sifre = '' then
  begin
    Sifre := '';
    if not MetinSor(T('SIFRE_BASLIK'), TF('SIFRE_ISTEK', [Ad]), Sifre, True) then
      Exit;
    Tanim.Sifre := Sifre;
  end;
  YeniYol := KlonYoluOner(Tanim.VeritabaniYolu);
  if not MetinSor(T('KLON_BASLIK'), T('KLON_ISTEK'), YeniYol, False) then
    Exit;
  YeniYol := Trim(YeniYol);
  if (YeniYol = '') or SameText(YeniYol, Tanim.VeritabaniYolu) then
  begin
    UyariGoster(T('ERR_KLON_AYNI_YOL'));
    Exit;
  end;
  if not OnayIste(KlonOnayMetni(Tanim, YeniYol, KlonYedekYolu(Tanim, YeniYol))) then
    Exit;
  MesajYaz(TF('MSG_KLON_BASLADI', [Ad, YeniYol]));
  Ilerleme := IlerlemeAc(T('KLON_ILERLEME_BASLIK'));
  try
    Sonuc := VeritabaniKlonla(Tanim, YeniYol, Ilerleme.Cikti, Ilerleme.AdimBildir);
  finally
    Ilerleme.Bitir;
  end;
  if Sonuc.Iptal then
  begin
    MesajYaz(T('MSG_KLON_IPTAL'));
    Exit;
  end;
  if not Sonuc.Basarili then
  begin
    HataYaz(Sonuc.Cumle, Sonuc.Ayrinti);
    UyariGoster(Sonuc.Cumle);
    Exit;
  end;
  MesajYaz(TF('MSG_KLON_TAMAM', [YeniYol]));
  MesajYaz(TF('MSG_KLON_YEDEK', [Sonuc.YedekDosya]));
  if not OnayIste(TF('KLON_BAGLANTI_SOR', [YeniYol])) then
    Exit;
  try
    YeniAd := KlonBaglantisiniEkle(Tanim, YeniYol);
    Ust := nil;
    if Tanim.Klasor <> '' then
    begin
      BaglantiKlasoruAyarla(YeniAd, Tanim.Klasor);
      Ust := KlasorDugmesiBul(Tanim.Klasor);
    end;
    tvNesneler.Selected := BaglantiDugmesiEkle(Ust, YeniAd);
    MesajYaz(TF('MSG_KLON_EKLENDI', [YeniAd]));
  except
    on E: Exception do
      KayitHatasiGoster(E);
  end;
end;

procedure TfrmAna.YedekPenceresiAc(Dugme: TTreeNode);
var
  Ad, Sifre, Satir: string;
  Tanim: TBaglantiTanimi;
  Bag: TAcikBaglanti;
  Sonuc: TStringList;
begin
  Ad := OgeAl(Dugme).BaglantiAd;
  Bag := FbAcikBaglanti(Ad);
  if Bag <> nil then
    Tanim := Bag.Tanim
  else if not KayitliBaglantiBul(Ad, Tanim) then
  begin
    HataYaz(TF('ERR_KAYIT_YOK', [Ad]), '');
    Exit;
  end;
  if Tanim.Sifre = '' then
  begin
    Sifre := '';
    if not MetinSor(T('SIFRE_BASLIK'), TF('SIFRE_ISTEK', [Ad]), Sifre, True) then
      Exit;
    Tanim.Sifre := Sifre;
  end;
  Sonuc := TStringList.Create;
  try
    YedekPenceresiniGoster(Tanim, Sonuc);
    for Satir in Sonuc do
      MesajYaz(Satir);
  finally
    Sonuc.Free;
  end;
end;

procedure TfrmAna.SorguyuCalistir;
begin
  if AktifTopluSekme <> nil then
    AktifTopluSekme.Onizle
  else if AktifCokluSekme <> nil then
    AktifCokluSekme.Calistir
  else if AktifSorguSekmesi <> nil then
    AktifSorguSekmesi.Calistir
  else if (pcCalisma.ActivePage <> nil) and ((SekmeAl(pcCalisma.ActivePage) <> nil) or
    (ListeSekmeAl(pcCalisma.ActivePage) <> nil) or (KullanicilarAl(pcCalisma.ActivePage) <> nil)) then
    miSekmeYenileClick(nil);
end;

function TfrmAna.CokluSekmeAl(Sayfa: TTabSheet): TCokluSorguSekme;
begin
  Result := nil;
  if (Sayfa.ControlCount > 0) and (Sayfa.Controls[0] is TCokluSorguSekme) then
    Result := TCokluSorguSekme(Sayfa.Controls[0]);
end;

function TfrmAna.AktifCokluSekme: TCokluSorguSekme;
begin
  Result := nil;
  if pcCalisma.ActivePage <> nil then
    Result := CokluSekmeAl(pcCalisma.ActivePage);
end;

{ Coklu sorgu sekmesi (bir tane); aciksa one gelir. Baglanti secmek gerekmez: veritabanlari sekmede secilir. }
procedure TfrmAna.CokluSorguAc;
var
  i: Integer;
  Sayfa: TTabSheet;
  Sekme: TCokluSorguSekme;
begin
  for i := 0 to pcCalisma.PageCount - 1 do
    if CokluSekmeAl(pcCalisma.Pages[i]) <> nil then
    begin
      pcCalisma.ActivePage := pcCalisma.Pages[i];
      Exit;
    end;
  Sayfa := TTabSheet.Create(pcCalisma);
  Sayfa.PageControl := pcCalisma;
  Sayfa.ImageIndex := IKON_VERITABANI;
  Sayfa.Caption := T('COKLU_SEKME');
  Sekme := TCokluSorguSekme.Create(Sayfa);
  Sekme.Parent := Sayfa;
  Sekme.Align := alClient;
  Sekme.AnaSonuc := memSonuc.Lines;
  Sekme.Hazirla;
  pcCalisma.ActivePage := Sayfa;
end;

procedure TfrmAna.btnCokluSorguClick(Sender: TObject);
begin
  CokluSorguAc;
end;

function TfrmAna.TopluSekmeAl(Sayfa: TTabSheet): TTopluGuncelleSekme;
begin
  Result := nil;
  if (Sayfa.ControlCount > 0) and (Sayfa.Controls[0] is TTopluGuncelleSekme) then
    Result := TTopluGuncelleSekme(Sayfa.Controls[0]);
end;

function TfrmAna.AktifTopluSekme: TTopluGuncelleSekme;
begin
  Result := nil;
  if pcCalisma.ActivePage <> nil then
    Result := TopluSekmeAl(pcCalisma.ActivePage);
end;

{ Toplu guncelleme sekmesi (bir tane); aciksa one gelir. Veritabanlari sekmede secilir. }
procedure TfrmAna.TopluGuncelleAc;
var
  i: Integer;
  Sayfa: TTabSheet;
  Sekme: TTopluGuncelleSekme;
begin
  for i := 0 to pcCalisma.PageCount - 1 do
    if TopluSekmeAl(pcCalisma.Pages[i]) <> nil then
    begin
      pcCalisma.ActivePage := pcCalisma.Pages[i];
      Exit;
    end;
  Sayfa := TTabSheet.Create(pcCalisma);
  Sayfa.PageControl := pcCalisma;
  Sayfa.ImageIndex := IKON_VERITABANI;
  Sayfa.Caption := T('TOPLU_SEKME');
  Sekme := TTopluGuncelleSekme.Create(Sayfa);
  Sekme.Parent := Sayfa;
  Sekme.Align := alClient;
  Sekme.AnaSonuc := memSonuc.Lines;
  Sekme.Hazirla;
  pcCalisma.ActivePage := Sayfa;
end;

procedure TfrmAna.btnTopluGuncelleClick(Sender: TObject);
begin
  TopluGuncelleAc;
end;

function TfrmAna.FarkSekmeAl(Sayfa: TTabSheet): TSemaFarkSekme;
begin
  Result := nil;
  if (Sayfa.ControlCount > 0) and (Sayfa.Controls[0] is TSemaFarkSekme) then
    Result := TSemaFarkSekme(Sayfa.Controls[0]);
end;

{ Sema farki sekmesi (bir tane); aciksa one gelir. Veritabanlari sekmede secilir. }
procedure TfrmAna.SemaFarkiAc;
var
  i: Integer;
  Sayfa: TTabSheet;
  Sekme: TSemaFarkSekme;
begin
  for i := 0 to pcCalisma.PageCount - 1 do
    if FarkSekmeAl(pcCalisma.Pages[i]) <> nil then
    begin
      pcCalisma.ActivePage := pcCalisma.Pages[i];
      Exit;
    end;
  Sayfa := TTabSheet.Create(pcCalisma);
  Sayfa.PageControl := pcCalisma;
  Sayfa.ImageIndex := IKON_PLAN;
  Sayfa.Caption := T('FARK_SEKME');
  Sekme := TSemaFarkSekme.Create(Sayfa);
  Sekme.Parent := Sayfa;
  Sekme.Align := alClient;
  Sekme.AnaSonuc := memSonuc.Lines;
  Sekme.Hazirla;
  pcCalisma.ActivePage := Sayfa;
end;

procedure TfrmAna.btnSemaFarkiClick(Sender: TObject);
begin
  SemaFarkiAc;
end;

procedure TfrmAna.PlaniGoster;
begin
  if AktifSorguSekmesi <> nil then
    AktifSorguSekmesi.PlanGoster;
end;

procedure TfrmAna.BaglantiSekmeleriniKapat(const BaglantiAd: string);
var
  i: Integer;
  Sekme: TTabloSekme;
  SorguSekme: TSorguSekme;
  KullaniciSekme: TKullanicilar;
  ProsedurSekme: TProsedurSekme;
begin
  for i := pcCalisma.PageCount - 1 downto 0 do
  begin
    Sekme := SekmeAl(pcCalisma.Pages[i]);
    if (Sekme <> nil) and SameText(Sekme.BaglantiAd, BaglantiAd) then
      pcCalisma.Pages[i].Free
    else
    begin
      SorguSekme := SorguSekmeAl(pcCalisma.Pages[i]);
      if (SorguSekme <> nil) and SameText(SorguSekme.BaglantiAd, BaglantiAd) then
        pcCalisma.Pages[i].Free
      else
      begin
        KullaniciSekme := KullanicilarAl(pcCalisma.Pages[i]);
        if (KullaniciSekme <> nil) and SameText(KullaniciSekme.BaglantiAd, BaglantiAd) then
          pcCalisma.Pages[i].Free
        else
        begin
          ProsedurSekme := ProsedurSekmeAl(pcCalisma.Pages[i]);
          if (ProsedurSekme <> nil) and SameText(ProsedurSekme.BaglantiAd, BaglantiAd) then
            pcCalisma.Pages[i].Free;
        end;
      end;
    end;
  end;
end;

{ Ayni tablo iki ayri baglantida ayri sekmelerde acilir; ayni baglantida tekrar acilirsa o sekmeye gecilir. }
procedure TfrmAna.TabloAc(Dugme: TTreeNode);
begin
  TabloSekmesiAc(OgeAl(Dugme).BaglantiAd, OgeAl(Dugme).Ad);
end;

procedure TfrmAna.TabloSekmesiAc(const BaglantiAd, Tablo: string; const Filtre: string);
var
  Bag: TAcikBaglanti;
  Sayfa: TTabSheet;
  Sekme: TTabloSekme;
  i: Integer;
begin
  Bag := FbAcikBaglanti(BaglantiAd);
  if Bag = nil then
    Exit;
  { Filtreli acilista (iliskili kayit) her seferinde yeni sekme acilir; acik duran sekmenin filtresi bozulmasin. }
  if Filtre = '' then
    for i := 0 to pcCalisma.PageCount - 1 do
    begin
      Sekme := SekmeAl(pcCalisma.Pages[i]);
      if (Sekme <> nil) and SameText(Sekme.BaglantiAd, BaglantiAd) and (Sekme.TabloAdi = Tablo) then
      begin
        pcCalisma.ActivePage := pcCalisma.Pages[i];
        Exit;
      end;
    end;
  Sayfa := TTabSheet.Create(pcCalisma);
  Sayfa.PageControl := pcCalisma;
  Sayfa.Caption := Tablo + ' [' + BaglantiAd + ']';
  Sayfa.ImageIndex := IKON_TABLO;
  Sekme := TTabloSekme.Create(Sayfa);
  Sekme.IliskiliAcildi := Filtre <> '';
  Sekme.Parent := Sayfa;
  Sekme.Align := alClient;
  Sekme.AnaSonuc := memSonuc.Lines;
  Sekme.SqlYaz := SqlMesajiYaz;
  Sekme.ScriptAc := ScriptiSekmedeAc;
  Sekme.SorguAc := SorguyuAcCalistir;
  Sekme.FiltreliAc :=
    procedure(const IliskiliTablo, IliskiliFiltre: string)
    begin
      TabloSekmesiAc(BaglantiAd, IliskiliTablo, IliskiliFiltre);
    end;
  try
    Sekme.Yukle(Bag, Tablo, Filtre);
  except
    on E: Exception do
    begin
      Sayfa.Free;
      HataYaz(TF('ERR_TABLO_ACILAMADI', [Tablo]) + ' ' + HataMetniniCevir(E), E.Message);
      Exit;
    end;
  end;
  Sayfa.Caption := Sekme.Baslik;
  pcCalisma.ActivePage := Sayfa;
  MesajYaz(TF('MSG_TABLO_ACILDI', [Tablo, BaglantiAd, ILK_SATIR_SAYISI]));
  DurumuGuncelle;
end;

{ ---------- Dugme ve menu olaylari ---------- }

procedure TfrmAna.btnKlonlaClick(Sender: TObject);
begin
  if SeciliBaglantiDugmesi <> nil then
    YeniBaglanti(OgeAl(SeciliBaglantiDugmesi).BaglantiAd);
end;

procedure TfrmAna.btnYeniBaglantiClick(Sender: TObject);
begin
  YeniBaglanti('');
end;

{ Tek dugme: secili baglanti kapaliysa baglanir, aciksa keser. }
procedure TfrmAna.btnBaglanClick(Sender: TObject);
var
  Dugme: TTreeNode;
begin
  Dugme := SeciliBaglantiDugmesi;
  if Dugme = nil then
    Exit;
  if FbAcikBaglanti(OgeAl(Dugme).BaglantiAd) = nil then
    BaglantiyiAc(Dugme)
  else
  begin
    { Acik islem ve kaydedilmemis SQL dosyasi once sorulur (sag tik Kes gibi). }
    if not KaydedilmemisleriSor(OgeAl(Dugme).BaglantiAd) then
      Exit;
    BaglantiyiKapat(Dugme);
    MesajYaz(TF('MSG_KESILDI', [OgeAl(Dugme).BaglantiAd]));
    DurumuGuncelle;
  end;
end;

{ Baglanti > Tum baglantilari kes: acik olan her baglanti kapanir ve sekmeleri kapanir. Tek net onay ister. }
procedure TfrmAna.btnTumKesClick(Sender: TObject);
var
  Adlar: TArray<string>;
  Ad: string;
  Dugme: TTreeNode;
begin
  Adlar := FbAcikBaglantiAdlari;
  if Length(Adlar) = 0 then
    Exit;
  if not OnayIste(TF('ONAY_TUM_KES', [Length(Adlar)])) then
    Exit;
  if not KaydedilmemisleriSor('') then
    Exit;
  for Ad in Adlar do
  begin
    Dugme := BaglantiDugmesiBul(Ad);
    if Dugme <> nil then
      BaglantiyiKapat(Dugme)
    else
    begin
      BaglantiSekmeleriniKapat(Ad);
      FbBaglantiyiKes(FbAcikBaglanti(Ad));
    end;
  end;
  MesajYaz(TF('MSG_TUM_KESILDI', [Length(Adlar)]));
  DurumuGuncelle;
end;

procedure TfrmAna.btnYeniSorguClick(Sender: TObject);
begin
  YeniSorgu;
end;

procedure TfrmAna.btnCalistirClick(Sender: TObject);
begin
  SorguyuCalistir;
end;

{ Sorgu > Index oner: aktif sorgu sekmesindeki komut icin index onerisi penceresi. }
procedure TfrmAna.btnIndeksOnerClick(Sender: TObject);
begin
  if AktifSorguSekmesi <> nil then
    AktifSorguSekmesi.IndeksOner(SqlMesajiYaz);
end;

{ Sorgu > Gecmis: SQL gecmisi ve sik kullanilan sorgular penceresi (aktif sorgu sekmesine ekler). }
procedure TfrmAna.btnGecmisClick(Sender: TObject);
begin
  if AktifSorguSekmesi <> nil then
    AktifSorguSekmesi.GecmisiAc;
end;

{ Sorgu > Bicimle: editordeki SQL'i duzenler (Ctrl+Shift+F ile ayni). }
procedure TfrmAna.btnBicimleClick(Sender: TObject);
begin
  if AktifSorguSekmesi <> nil then
    AktifSorguSekmesi.Bicimle;
end;

{ Sorgu > Bul / Degistir: aktif sorgu editoru icin pencere (Ctrl+F ve Ctrl+H ile ayni). }
procedure TfrmAna.btnBulClick(Sender: TObject);
begin
  if AktifSorguSekmesi <> nil then
    AktifSorguSekmesi.BulDegistir;
end;

procedure TfrmAna.btnPlanClick(Sender: TObject);
begin
  PlaniGoster;
end;

procedure TfrmAna.btnMetadataClick(Sender: TObject);
begin
  if SeciliBaglantiDugmesi <> nil then
    MetadataCikarAc(SeciliBaglantiDugmesi);
end;

procedure TfrmAna.btnYedekClick(Sender: TObject);
begin
  if SeciliBaglantiDugmesi <> nil then
    YedekPenceresiAc(SeciliBaglantiDugmesi);
end;

{ Yonetim > Yedek planla: secili baglanti icin zamanlanmis otomatik yedek (Windows Gorev Zamanlayici) }
procedure TfrmAna.btnYedekPlanClick(Sender: TObject);
var
  Satir: string;
  Sonuc: TStringList;
begin
  if SeciliBaglantiDugmesi = nil then
    Exit;
  Sonuc := TStringList.Create;
  try
    YedekPlanPenceresiniGoster(OgeAl(SeciliBaglantiDugmesi).BaglantiAd, Sonuc);
    for Satir in Sonuc do
      MesajYaz(Satir);
  finally
    Sonuc.Free;
  end;
end;

{ Yonetim > Aktif baglantilar: secili (acik) baglantida kim bagli, ne calisiyor; istenirse baglanti koparilir. }
procedure TfrmAna.btnAktifBaglantiClick(Sender: TObject);
var
  Bag: TAcikBaglanti;
begin
  if SeciliBaglantiDugmesi = nil then
    Exit;
  Bag := FbAcikBaglanti(OgeAl(SeciliBaglantiDugmesi).BaglantiAd);
  if Bag <> nil then
    AktifBaglantiPenceresiniGoster(Bag, SqlMesajiYaz, memSonuc.Lines);
end;

{ Yonetim > Veritabani bakimi: once rapor (veritabanina yazmaz), sonra onayla bakim. }
{ Yonetim > Veritabani ozellikleri: secili (acik) baglantinin ozellikleri; sweep araligi, forced writes, yer ayirma degistirilebilir }
procedure TfrmAna.btnOzellikClick(Sender: TObject);
var
  Bag: TAcikBaglanti;
begin
  if SeciliBaglantiDugmesi = nil then
    Exit;
  Bag := FbAcikBaglanti(OgeAl(SeciliBaglantiDugmesi).BaglantiAd);
  if Bag <> nil then
    VeritabaniOzellikPenceresiniGoster(Bag, SqlMesajiYaz, memSonuc.Lines);
end;

{ Yonetim > Boyut: dosya boyutu ve tablo basina kayit/kolon/index sayisi (yalniz okur) }
procedure TfrmAna.btnBoyutClick(Sender: TObject);
var
  Bag: TAcikBaglanti;
begin
  if SeciliBaglantiDugmesi = nil then
    Exit;
  Bag := FbAcikBaglanti(OgeAl(SeciliBaglantiDugmesi).BaglantiAd);
  if Bag <> nil then
    BoyutPenceresiniGoster(Bag);
end;

procedure TfrmAna.btnBakimClick(Sender: TObject);
var
  Bag: TAcikBaglanti;
begin
  if SeciliBaglantiDugmesi = nil then
    Exit;
  Bag := FbAcikBaglanti(OgeAl(SeciliBaglantiDugmesi).BaglantiAd);
  if (Bag <> nil) and BakimPenceresiniGoster(Bag, SqlMesajiYaz, memSonuc.Lines) then
    VeritabaniKopyala(SeciliBaglantiDugmesi);
end;

procedure TfrmAna.btnKullanicilarClick(Sender: TObject);
begin
  if SeciliBaglantiDugmesi <> nil then
    KullanicilarAc(SeciliBaglantiDugmesi);
end;

{ F5: aktif sekme bir sorgu sekmesiyse calistirir (prosedur sekmesinde yalniz ipucu yazar).
  Ctrl+L: komutun planini gosterir. Ctrl+S: aktif sekme prosedur duzenleme sekmesiyse kaydeder. }
procedure TfrmAna.FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
begin
  if Key = VK_F1 then
  begin
    Key := 0;
    KisayollariGoster;
  end
  else if (Key = VK_F5) and (ActiveControl = tvNesneler) then
  begin
    { Agac odaktayken F5: secili baglantinin agacini yeniler (Yenile dugmesi). }
    Key := 0;
    btnYenileClick(nil);
  end
  else if Key = VK_F5 then
  begin
    Key := 0;
    if AktifProsedurSekmesi <> nil then
      AktifProsedurSekmesi.F5Ipucu
    else
      SorguyuCalistir;
  end
  else if (Key = VK_RETURN) and (Shift = [ssCtrl]) and (AktifSorguSekmesi <> nil) then
  begin
    { Ctrl+Enter: imlecin bulundugu komutu (ya da secimi) calistirir. }
    Key := 0;
    AktifSorguSekmesi.GecerliKomutuCalistir;
  end
  else if (Key = Ord('S')) and (ssCtrl in Shift) and (AktifProsedurSekmesi <> nil) then
  begin
    Key := 0;
    AktifProsedurSekmesi.Kaydet;
  end
  else if (Key = Ord('S')) and (ssCtrl in Shift) and (AktifSorguSekmesi <> nil) then
  begin
    { Ctrl+S: sorgu sekmesinin yazisini .sql dosyasina kaydeder; Ctrl+Shift+S: farkli kaydet. }
    Key := 0;
    SqlKaydet(ssShift in Shift);
  end
  else if (Key = Ord('O')) and (ssCtrl in Shift) and (btnSqlAc.Enabled) then
  begin
    Key := 0;
    btnSqlAcClick(nil);
  end
  else if (Key = Ord('L')) and (ssCtrl in Shift) then
  begin
    Key := 0;
    PlaniGoster;
  end
  else if (Key = Ord('R')) and (Shift = [ssCtrl]) and (AktifSorguSekmesi <> nil) then
  begin
    { Ctrl+R: sorgu sekmesinde sonuc alanini gizler / gosterir. }
    Key := 0;
    AktifSorguSekmesi.SonucuGizleGoster;
  end
  else if (Key = Ord('P')) and (Shift = [ssCtrl]) and btnHizliAc.Enabled then
  begin
    { Ctrl+P: hizli nesne acma. }
    Key := 0;
    btnHizliAcClick(nil);
  end
  else if (Key = Ord('T')) and (Shift = [ssCtrl]) and btnYeniSorgu.Enabled then
  begin
    { Ctrl+T: yeni sorgu sekmesi. }
    Key := 0;
    YeniSorgu;
  end
  else if (Key = Ord('T')) and (Shift = [ssCtrl, ssShift]) then
  begin
    { Ctrl+Shift+T: son kapatilan sorgu sekmesini geri acar. }
    Key := 0;
    miSekmeGeriAcClick(nil);
  end
  else if (Key = Ord('F')) and (Shift = [ssCtrl]) and (pcCalisma.ActivePage <> nil) and
    (SekmeAl(pcCalisma.ActivePage) <> nil) then
  begin
    { Ctrl+F: tablo sekmesinde filtre kutusuna gecer (sorgu sekmesinde editorun Bul penceresi acilir). }
    Key := 0;
    SekmeAl(pcCalisma.ActivePage).FiltreyeOdaklan;
  end
  else if (Key = VK_TAB) and ((Shift = [ssCtrl]) or (Shift = [ssCtrl, ssShift])) and (pcCalisma.PageCount > 1) then
  begin
    { Ctrl+Tab / Ctrl+Shift+Tab: sonraki / onceki sekme (sondan sonra basa doner). }
    Key := 0;
    if ssShift in Shift then
      pcCalisma.ActivePageIndex := (pcCalisma.ActivePageIndex + pcCalisma.PageCount - 1) mod pcCalisma.PageCount
    else
      pcCalisma.ActivePageIndex := (pcCalisma.ActivePageIndex + 1) mod pcCalisma.PageCount;
    pcCalismaChange(nil);
  end
  else if (Shift = [ssAlt]) and (Key >= Ord('1')) and (Key <= Ord('9')) and (Key - Ord('1') < pcCalisma.PageCount) then
  begin
    { Alt+1 .. Alt+9: o siradaki sekmeye gecer. }
    pcCalisma.ActivePageIndex := Key - Ord('1');
    Key := 0;
    pcCalismaChange(nil);
  end
  else if (Key = Ord('W')) and (Shift = [ssCtrl]) then
  begin
    { Ctrl+W: aktif sekmeyi kapatir (sag tik "Sekmeyi kapat" ile ayni). }
    Key := 0;
    { Sekme, tusu isleyen editorle birlikte yok olur; tus islemi bitmeden kapatilirsa program hata verir
      (Access violation). Bu yuzden kapatma, tus isi bittikten sonraya birakilir. }
    TThread.ForceQueue(nil,
      procedure
      begin
        if not (csDestroying in ComponentState) then
          miSekmeKapatClick(nil);
      end);
  end;
end;

procedure TfrmAna.pcCalismaChange(Sender: TObject);
begin
  DurumuGuncelle;
end;

procedure TfrmAna.btnYenileClick(Sender: TObject);
begin
  if SeciliBaglantiDugmesi <> nil then
    AgaciYenile(SeciliBaglantiDugmesi);
end;

procedure TfrmAna.cmbDilChange(Sender: TObject);
begin
  if cmbDil.ItemIndex < 0 then
    Exit;
  DilYukle(FDilKodlari[cmbDil.ItemIndex]);
  SonKullanilanDiliKaydet;
  YazilariYenile;
end;

{ Yonetici degilse: once sorar, evet denirse yonetici olarak yeniden acar ve bu pencereyi kapatir.
  Acik baglantilar ve sekmeler kapanir, bu yuzden soru bunu yazar. }
procedure TfrmAna.btnYoneticiClick(Sender: TObject);
begin
  if YoneticiMi then
  begin
    HakkindaGoster(True);
    Exit;
  end;
  if not OnayIste(T('YONETICI_SOR')) then
    Exit;
  if YoneticiOlarakYenidenBaslat then
    Application.Terminate
  else
    UyariGoster(T('YONETICI_BASLATILAMADI'));
end;

{ Ctrl+C: secili nesnenin adini panoya kopyalar. }
procedure TfrmAna.tvNesnelerKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
begin
  if (Key = Ord('C')) and (Shift = [ssCtrl]) and (tvNesneler.Selected <> nil) then
  begin
    NesneAdiniKopyala(tvNesneler.Selected);
    Key := 0;
  end
  else if (Key = VK_RETURN) and (Shift = []) and (tvNesneler.Selected <> nil) then
  begin
    { Enter: cift tikla ayni is. }
    DugumuAc(tvNesneler.Selected);
    Key := 0;
  end;
end;

procedure TfrmAna.tvNesnelerChange(Sender: TObject; Node: TTreeNode);
begin
  DurumuGuncelle;
end;

{ Pasif tetikleyici adi agacta soluk (ve secili degilse) cizilir; baska dugume dokunulmaz. }
procedure TfrmAna.tvNesnelerCustomDrawItem(Sender: TCustomTreeView; Node: TTreeNode; State: TCustomDrawState;
  var DefaultDraw: Boolean);
begin
  if (OgeAl(Node) <> nil) and OgeAl(Node).Pasif and not (cdsSelected in State) then
    Sender.Canvas.Font.Color := clGrayText;
  if (OgeAl(Node) <> nil) and (BaglantiRengi(OgeAl(Node).RenkNo) <> 0) and not (cdsSelected in State) then
    Sender.Canvas.Font.Color := TColor(BaglantiRengi(OgeAl(Node).RenkNo));
  if (OgeAl(Node) <> nil) and OgeAl(Node).Canli and not (cdsSelected in State) then
    Sender.Canvas.Font.Color := clRed;
end;

{ Cift tik: kapali baglantiya baglanir, tabloyu acar. }
procedure TfrmAna.tvNesnelerDblClick(Sender: TObject);
var
  Nokta: TPoint;
begin
  Nokta := tvNesneler.ScreenToClient(Mouse.CursorPos);
  DugumuAc(tvNesneler.GetNodeAt(Nokta.X, Nokta.Y));
end;

{ Cift tik ve Enter: baglanti kapaliysa baglanir; tablo ve view verisini, Tablolar dali tablo listesini acar. }
procedure TfrmAna.DugumuAc(Dugme: TTreeNode);
begin
  if Dugme = nil then
    Exit;
  if (OgeAl(Dugme).Tur = atBaglanti) and (FbAcikBaglanti(OgeAl(Dugme).BaglantiAd) = nil) then
    BaglantiyiAc(Dugme)
  else if (OgeAl(Dugme).Tur = atNesne) and (OgeAl(Dugme).DalNo = DAL_TABLO) then
    TabloAc(Dugme)
  else if (OgeAl(Dugme).Tur = atNesne) and (OgeAl(Dugme).DalNo = DAL_VIEW) then
    ViewVerisiAc(Dugme)
  else if (OgeAl(Dugme).Tur = atDal) and (OgeAl(Dugme).DalNo = DAL_TABLO) then
    TabloListesiAc(Dugme);
end;

{ Sol dugmeyle bir baglantinin ustune basip surukleyince surukleme baslar. }
procedure TfrmAna.tvNesnelerMouseDown(Sender: TObject; Button: TMouseButton;
  Shift: TShiftState; X, Y: Integer);
var
  Dugme: TTreeNode;
begin
  if Button <> mbLeft then
    Exit;
  Dugme := tvNesneler.GetNodeAt(X, Y);
  { Nesne ve kolon adi editore suruklenir; baglanti ve klasor klasore tasinir. }
  if (Dugme <> nil) and (OgeAl(Dugme).Tur in [atBaglanti, atKlasor, atNesne, atKolon]) then
  begin
    FSurukleNode := Dugme;
    tvNesneler.BeginDrag(False, 5);
  end;
end;

{ Baglanti ya da klasor bir klasorun ustune birakilabilir. Bos alana birakilirsa kok duzeye cikar.
  Klasor kendi icine ya da altindaki bir klasorun icine birakilamaz. }
procedure TfrmAna.tvNesnelerDragOver(Sender, Source: TObject; X, Y: Integer;
  State: TDragState; var Accept: Boolean);
var
  Hedef: TTreeNode;
begin
  Accept := False;
  if (Source <> tvNesneler) or (FSurukleNode = nil) or not (OgeAl(FSurukleNode).Tur in [atBaglanti, atKlasor]) then
    Exit;
  Hedef := tvNesneler.GetNodeAt(X, Y);
  if Hedef = nil then
    Accept := FSurukleNode.Parent <> nil
  else
    Accept := (OgeAl(Hedef).Tur = atKlasor) and (FSurukleNode.Parent <> Hedef) and not DugumAltindaMi(Hedef, FSurukleNode);
end;

{ Editorun uzerine suruklenen agac dugumunun yazilacak adi (bkz. uEditor.SurukleMetni). Acik sorgu sekmesiyle
  ayni baglantinin nesnesi ve kolonu kabul edilir. }
function TfrmAna.SurukleMetni(Kaynak: TObject): string;
var
  Oge: TAgacOgesi;
  Bag: TAcikBaglanti;
begin
  Result := '';
  if (Kaynak <> tvNesneler) or (FSurukleNode = nil) then
    Exit;
  Oge := OgeAl(FSurukleNode);
  if not (Oge.Tur in [atNesne, atKolon]) then
    Exit;
  Bag := FbAcikBaglanti(Oge.BaglantiAd);
  if (Bag = nil) or ((AktifSorguSekmesi <> nil) and not SameText(AktifSorguSekmesi.BaglantiAd, Oge.BaglantiAd)) then
    Exit;
  Result := AdiYaz(Bag, Oge.Ad);
end;

procedure TfrmAna.tvNesnelerDragDrop(Sender, Source: TObject; X, Y: Integer);
var
  Hedef: TTreeNode;
  KlasorAdi: string;
begin
  if (FSurukleNode = nil) or not (OgeAl(FSurukleNode).Tur in [atBaglanti, atKlasor]) then
    Exit;
  Hedef := tvNesneler.GetNodeAt(X, Y);
  KlasorAdi := '';
  if Hedef <> nil then
    KlasorAdi := OgeAl(Hedef).Ad;
  try
    if OgeAl(FSurukleNode).Tur = atKlasor then
      KlasorUstuAyarla(OgeAl(FSurukleNode).Ad, KlasorAdi)
    else
      BaglantiKlasoruAyarla(OgeAl(FSurukleNode).BaglantiAd, KlasorAdi);
  except
    on E: Exception do
    begin
      KayitHatasiGoster(E);
      FSurukleNode := nil;
      Exit;
    end;
  end;
  DugumuTasi(FSurukleNode, Hedef);
  if Hedef <> nil then
    Hedef.Expand(False);
  FSurukleNode := nil;
end;

{ Sag tik menusu: tiklanan dugume gore sadece ilgili maddeler gorunur. }
procedure TfrmAna.pmNesnePopup(Sender: TObject);
var
  Nokta: TPoint;
  Dugme: TTreeNode;
  Tur: TAgacTuru;
  Bos, Acik, Uretilebilir: Boolean;
  Tanim: TBaglantiTanimi;
begin
  Nokta := tvNesneler.ScreenToClient(Mouse.CursorPos);
  if PtInRect(tvNesneler.ClientRect, Nokta) then
    Dugme := tvNesneler.GetNodeAt(Nokta.X, Nokta.Y)
  else
    Dugme := tvNesneler.Selected;
  Bos := Dugme = nil;
  Tur := atKlasor;
  Acik := False;
  { Bos alana sag tik secimi kaldirir: "Yeni klasor" kok duzeye eklesin, eski secili klasorun icine degil. }
  if Bos then
    tvNesneler.Selected := nil;
  if not Bos then
  begin
    tvNesneler.Selected := Dugme;
    Tur := OgeAl(Dugme).Tur;
    if Tur <> atKlasor then
      Acik := FbAcikBaglanti(OgeAl(Dugme).BaglantiAd) <> nil;
  end;
  { Bos alanda "Yeni klasor", klasore sag tikta "Alt klasor ekle" (klasorun icine). }
  miYeniKlasor.Visible := Bos or (Tur = atKlasor);
  if Bos then
    miYeniKlasor.Caption := T('BTN_YENI_KLASOR')
  else
    miYeniKlasor.Caption := T('MENU_ALT_KLASOR');
  miKlasorAdi.Visible := (not Bos) and (Tur = atKlasor);
  miKlasorKaldir.Visible := (not Bos) and (Tur = atKlasor);
  miBaglan.Visible := (not Bos) and (Tur = atBaglanti);
  miKes.Visible := (not Bos) and (Tur = atBaglanti);
  miDuzenle.Visible := (not Bos) and (Tur = atBaglanti);
  miKaldir.Visible := (not Bos) and (Tur = atBaglanti);
  miMetadataCikar.Visible := (not Bos) and (Tur = atBaglanti) and Acik;
  miYedek.Visible := (not Bos) and (Tur = atBaglanti);
  miKlonla.Visible := (not Bos) and (Tur = atBaglanti);
  miYolKopyala.Visible := (not Bos) and (Tur = atBaglanti);
  miVeritabaniKopyala.Visible := (not Bos) and (Tur = atBaglanti);
  miAc.Visible := (not Bos) and (Tur = atNesne) and (OgeAl(Dugme).DalNo = DAL_TABLO);
  miBagimliliklar.Visible := miAc.Visible;
  { DDL tetikleyicisinde (script uretilmeyen tur) Script uret ve Duzenle gizlenir; Yenile kalir. }
  Uretilebilir := (not Bos) and (Tur = atNesne) and not OgeAl(Dugme).Duzenlenemez;
  { Tablo: "Script uret" alt menu (CREATE, SELECT, INSERT, UPDATE, DELETE); diger nesneler: tek madde (CREATE). }
  miTabloScript.Visible := Uretilebilir and (OgeAl(Dugme).DalNo = DAL_TABLO);
  miScriptUret.Visible := Uretilebilir and not miTabloScript.Visible;
  miProsedurCagri.Visible := Uretilebilir and (OgeAl(Dugme).DalNo = DAL_PROSEDUR);
  { Yetkiler: tablo, view ve prosedur (kimde ne yetkisi var, ver / geri al). }
  miYetkiler.Visible := Uretilebilir and (OgeAl(Dugme).DalNo in [DAL_TABLO, DAL_VIEW, DAL_PROSEDUR]);
  miNesneDuzenle.Visible := Uretilebilir and (OgeAl(Dugme).DalNo in [DAL_VIEW, DAL_PROSEDUR, DAL_TETIKLEYICI, DAL_ISTISNA]);
  { Tetikleyici: tek madde, pasifse "Aktif yap", aktifse "Pasif yap" (DDL ve veritabani tetikleyicisinde de calisir). }
  miTetikDurum.Visible := (not Bos) and (Tur = atNesne) and (OgeAl(Dugme).DalNo = DAL_TETIKLEYICI);
  if miTetikDurum.Visible then
    if OgeAl(Dugme).Pasif then
      miTetikDurum.Caption := T('TETIK_MENU_AKTIF')
    else
      miTetikDurum.Caption := T('TETIK_MENU_PASIF');
  { Domain: CREATE OR ALTER yok; yalniz uc kucuk is (varsayilan, CHECK, ad). Sil: view, exception, domain, generator. }
  miDomVarsayilan.Visible := Uretilebilir and (OgeAl(Dugme).DalNo = DAL_DOMAIN);
  miDomKontrol.Visible := miDomVarsayilan.Visible;
  miDomAd.Visible := miDomVarsayilan.Visible;
  miNesneSil.Visible := Uretilebilir and (OgeAl(Dugme).DalNo in [DAL_TABLO, DAL_VIEW, DAL_DOMAIN, DAL_ISTISNA, DAL_GENERATOR]);
  miTabloBosalt.Visible := Uretilebilir and (OgeAl(Dugme).DalNo = DAL_TABLO);
  miTabloKopyala.Visible := miTabloBosalt.Visible;
  { Aciklama (COMMENT ON): her nesne turunde. }
  miAciklama.Visible := Uretilebilir;
  miBagDisaAktar.Visible := Bos;
  miBagIceAktar.Visible := Bos;
  miAdiSorguya.Visible := (not Bos) and (Tur in [atNesne, atKolon]) and (AktifSorguSekmesi <> nil) and
    SameText(AktifSorguSekmesi.BaglantiAd, OgeAl(Dugme).BaglantiAd);
  miScriptKopyala.Visible := Uretilebilir;
  miDbKlasoru.Visible := (not Bos) and (Tur = atBaglanti) and KayitliBaglantiBul(OgeAl(Dugme).BaglantiAd, Tanim) and
    (SameText(Tanim.Sunucu, 'localhost') or (Tanim.Sunucu = '127.0.0.1') or (Tanim.Sunucu = '')) and
    FileExists(Tanim.VeritabaniYolu);
  miAdlariKopyala.Visible := (not Bos) and (Tur = atDal) and Acik and (Dugme.Count > 0);
  miTablosunuAc.Visible := (not Bos) and (Tur = atNesne) and (OgeAl(Dugme).DalNo = DAL_TETIKLEYICI) and
    not OgeAl(Dugme).Duzenlenemez;
  { Dala sag tik: yeni exception / domain. }
  miYeniNesne.Visible := (not Bos) and (Tur = atDal) and Acik and (OgeAl(Dugme).DalNo in [DAL_TABLO, DAL_DOMAIN, DAL_ISTISNA, DAL_GENERATOR]);
  miYeniTabloTasarim.Visible := miYeniNesne.Visible and (OgeAl(Dugme).DalNo = DAL_TABLO);
  if miYeniNesne.Visible then
    case OgeAl(Dugme).DalNo of
      DAL_TABLO: miYeniNesne.Caption := T('MENU_YENI_TABLO');
      DAL_DOMAIN: miYeniNesne.Caption := T('MENU_YENI_DOMAIN');
      DAL_ISTISNA: miYeniNesne.Caption := T('MENU_YENI_ISTISNA');
    else
      miYeniNesne.Caption := T('MENU_YENI_GENERATOR');
    end;
  miGenDeger.Visible := Uretilebilir and (OgeAl(Dugme).DalNo = DAL_GENERATOR);
  miYenile.Visible := (not Bos) and not (Tur in [atKlasor, atKolon]) and Acik;
  miBaglan.Enabled := not Acik;
  miKes.Enabled := Acik;
end;

procedure TfrmAna.miAcClick(Sender: TObject);
begin
  if tvNesneler.Selected <> nil then
    TabloAc(tvNesneler.Selected);
end;

{ Secili tablo / view / prosedurun yetkiler penceresi. }
procedure TfrmAna.miYetkilerClick(Sender: TObject);
var
  Oge: TAgacOgesi;
  Bag: TAcikBaglanti;
  Tur: TYetkiNesnesi;
begin
  if tvNesneler.Selected = nil then
    Exit;
  Oge := OgeAl(tvNesneler.Selected);
  Bag := FbAcikBaglanti(Oge.BaglantiAd);
  if Bag = nil then
    Exit;
  if Oge.DalNo = DAL_PROSEDUR then
    Tur := ynProsedur
  else
    Tur := ynTablo;
  YetkiPenceresiniGoster(Bag, ykNesne, Oge.Ad, Tur, memSonuc.Lines, SqlMesajiYaz);
end;

{ Tabloyu acar ve "Bagimliliklar" alt sekmesini one getirir. }
procedure TfrmAna.miBagimliliklarClick(Sender: TObject);
var
  Sekme: TTabloSekme;
begin
  if tvNesneler.Selected = nil then
    Exit;
  TabloAc(tvNesneler.Selected);
  Sekme := SekmeAl(pcCalisma.ActivePage);
  if Sekme <> nil then
    Sekme.BagimliliklariGoster;
end;

procedure TfrmAna.miProsedurCagriClick(Sender: TObject);
begin
  if tvNesneler.Selected <> nil then
    ProsedurCagriAc(tvNesneler.Selected);
end;

procedure TfrmAna.miScriptUretClick(Sender: TObject);
begin
  if tvNesneler.Selected <> nil then
    ScriptAc(tvNesneler.Selected);
end;

{ Tabloya sag tik > Script uret > CREATE / SELECT / INSERT / UPDATE / DELETE (Tag 1..5). }
procedure TfrmAna.miTabloScriptClick(Sender: TObject);
begin
  if tvNesneler.Selected = nil then
    Exit;
  case (Sender as TMenuItem).Tag of
    1: ScriptAc(tvNesneler.Selected);
    2: TabloKomutAc(tvNesneler.Selected, tkSelect);
    3: TabloKomutAc(tvNesneler.Selected, tkInsert);
    4: TabloKomutAc(tvNesneler.Selected, tkUpdate);
    5: TabloKomutAc(tvNesneler.Selected, tkDelete);
  end;
end;

procedure TfrmAna.miNesneDuzenleClick(Sender: TObject);
begin
  if tvNesneler.Selected <> nil then
    NesneDuzenleAc(tvNesneler.Selected);
end;

procedure TfrmAna.miTetikDurumClick(Sender: TObject);
begin
  if tvNesneler.Selected <> nil then
    TetikleyiciDurumunuDegistir(tvNesneler.Selected);
end;

procedure TfrmAna.miYeniNesneClick(Sender: TObject);
begin
  if (tvNesneler.Selected <> nil) and (OgeAl(tvNesneler.Selected).Tur = atDal) then
  begin
    if OgeAl(tvNesneler.Selected).DalNo = DAL_GENERATOR then
      YeniGeneratorAc(tvNesneler.Selected)
    else
      YeniNesneAc(tvNesneler.Selected);
  end;
end;

procedure TfrmAna.miGenDegerClick(Sender: TObject);
begin
  if tvNesneler.Selected <> nil then
    GeneratorDegeriAc(tvNesneler.Selected);
end;

procedure TfrmAna.miDomVarsayilanClick(Sender: TObject);
begin
  if tvNesneler.Selected <> nil then
    DomainDegistirAc(tvNesneler.Selected, diVarsayilan);
end;

procedure TfrmAna.miDomKontrolClick(Sender: TObject);
begin
  if tvNesneler.Selected <> nil then
    DomainDegistirAc(tvNesneler.Selected, diKontrol);
end;

procedure TfrmAna.miDomAdClick(Sender: TObject);
begin
  if tvNesneler.Selected <> nil then
    DomainDegistirAc(tvNesneler.Selected, diAd);
end;

procedure TfrmAna.miNesneSilClick(Sender: TObject);
begin
  if tvNesneler.Selected <> nil then
    NesneyiSil(tvNesneler.Selected);
end;

procedure TfrmAna.miYeniTabloTasarimClick(Sender: TObject);
begin
  if tvNesneler.Selected <> nil then
    TabloyuTasarla(tvNesneler.Selected);
end;

procedure TfrmAna.miTabloKopyalaClick(Sender: TObject);
begin
  if tvNesneler.Selected <> nil then
    TabloyuKopyala(tvNesneler.Selected);
end;

procedure TfrmAna.miTabloBosaltClick(Sender: TObject);
begin
  if tvNesneler.Selected <> nil then
    TabloyuBosalt(tvNesneler.Selected);
end;

procedure TfrmAna.miAciklamaClick(Sender: TObject);
begin
  if tvNesneler.Selected <> nil then
    NesneAciklamasiniDuzenle(tvNesneler.Selected);
end;

procedure TfrmAna.miBaglanClick(Sender: TObject);
begin
  if SeciliBaglantiDugmesi <> nil then
    BaglantiyiAc(SeciliBaglantiDugmesi);
end;

procedure TfrmAna.miKesClick(Sender: TObject);
var
  Dugme: TTreeNode;
begin
  Dugme := SeciliBaglantiDugmesi;
  if Dugme = nil then
    Exit;
  if not KaydedilmemisleriSor(OgeAl(Dugme).BaglantiAd) then
    Exit;
  BaglantiyiKapat(Dugme);
  MesajYaz(TF('MSG_KESILDI', [OgeAl(Dugme).BaglantiAd]));
  DurumuGuncelle;
end;

procedure TfrmAna.miYenileClick(Sender: TObject);
begin
  if SeciliBaglantiDugmesi <> nil then
    AgaciYenile(SeciliBaglantiDugmesi);
end;

procedure TfrmAna.miDuzenleClick(Sender: TObject);
begin
  if SeciliBaglantiDugmesi <> nil then
    BaglantiyiDuzenle(SeciliBaglantiDugmesi);
end;

procedure TfrmAna.miKaldirClick(Sender: TObject);
begin
  if SeciliBaglantiDugmesi <> nil then
    KayittanKaldir(SeciliBaglantiDugmesi);
end;

procedure TfrmAna.miMetadataCikarClick(Sender: TObject);
begin
  if SeciliBaglantiDugmesi <> nil then
    MetadataCikarAc(SeciliBaglantiDugmesi);
end;

procedure TfrmAna.miVeritabaniKopyalaClick(Sender: TObject);
begin
  if SeciliBaglantiDugmesi <> nil then
    VeritabaniKopyala(SeciliBaglantiDugmesi);
end;

procedure TfrmAna.miYedekClick(Sender: TObject);
begin
  if SeciliBaglantiDugmesi <> nil then
    YedekPenceresiAc(SeciliBaglantiDugmesi);
end;

procedure TfrmAna.miKlasorAdiClick(Sender: TObject);
begin
  if (tvNesneler.Selected <> nil) and (OgeAl(tvNesneler.Selected).Tur = atKlasor) then
    KlasoruYenidenAdlandir(tvNesneler.Selected);
end;

procedure TfrmAna.miKlasorKaldirClick(Sender: TObject);
begin
  if (tvNesneler.Selected <> nil) and (OgeAl(tvNesneler.Selected).Tur = atKlasor) then
    KlasoruKaldir(tvNesneler.Selected);
end;

procedure TfrmAna.miYeniKlasorClick(Sender: TObject);
begin
  YeniKlasor;
end;

procedure TfrmAna.miSekmeKapatClick(Sender: TObject);
begin
  if pcCalisma.ActivePage <> nil then
    SekmeKapat(pcCalisma.ActivePage);
end;

procedure TfrmAna.SekmeKapat(Sayfa: TTabSheet);
begin
  { Acik islem ya da dosyasi olan sorgu sekmesinde kaydedilmemis degisiklik varsa once sorulur. }
  if not SekmeyiKaydetSor(Sayfa) then
    Exit;
  SekmeyiHatirla(Sayfa);
  Sayfa.Free;
  DurumuGuncelle;
end;

{ Kapatilmak uzere olan sorgu sekmesinin yazisini geri acilabilsin diye bellekte tutar. }
procedure TfrmAna.SekmeyiHatirla(Sayfa: TTabSheet);
var
  Sekme: TSorguSekme;
  Dosya: string;
begin
  Sekme := SorguSekmeAl(Sayfa);
  if Sekme = nil then
    Exit;
  Dosya := Sekme.Dosya;
  if Sekme.KaydedilmemisMi then
    Dosya := '';
  KapatilaniSakla(Sekme.BaglantiAd, Sekme.TumMetin, Dosya);
end;

{ Sag tik "Sekmeyi cogalt": ayni baglanti ve ayni yaziyla yeni sorgu sekmesi (calistirilmaz, dosyaya bagli degil). }
procedure TfrmAna.miSekmeCogaltClick(Sender: TObject);
var
  Sekme: TSorguSekme;
begin
  Sekme := AktifSorguSekmesi;
  if Sekme <> nil then
    YeniSorgu(Sekme.TumMetin, '', Sekme.BaglantiAd);
end;

{ "Kapatilan sekmeyi geri ac": sorgu calistirilmaz. Baglantisi kapaliysa liste bozulmadan uyari yazilir. }
procedure TfrmAna.miSekmeGeriAcClick(Sender: TObject);
var
  Kapatilan: TKapatilanSekme;
begin
  if not KapatilanSonuncu(Kapatilan) then
  begin
    MesajYaz(T('MSG_GERI_ACILACAK_YOK'));
    Exit;
  end;
  if FbAcikBaglanti(Kapatilan.BaglantiAd) = nil then
  begin
    MesajYaz(TF('MSG_GERI_AC_BAGLANTI_YOK', [Kapatilan.BaglantiAd]));
    Exit;
  end;
  KapatilanSonuncuyuCikar;
  YeniSorgu(Kapatilan.Metin, Kapatilan.Dosya, Kapatilan.BaglantiAd);
end;

{ Sag tik "Sekmeyi yeniden adlandir": yalniz sekmenin basligi degisir (dosya, sorgu ya da tabloya dokunulmaz). }
procedure TfrmAna.miSekmeAdlandirClick(Sender: TObject);
var
  Ad: string;
begin
  if pcCalisma.ActivePage = nil then
    Exit;
  Ad := pcCalisma.ActivePage.Caption;
  if not MetinSor(T('SEKME_ADLANDIR_BASLIK'), T('LBL_SEKME_AD'), Ad, False) then
    Exit;
  Ad := Trim(Ad);
  if Ad = '' then
    Exit;
  pcCalisma.ActivePage.Caption := Ad;
  DurumuGuncelle;
end;

{ Sag tik "Yolu kopyala": baglantinin sunucu ve veritabani yolu panoya (localhost/3050:C:\yol\veri.fdb gibi). }
procedure TfrmAna.miYolKopyalaClick(Sender: TObject);
var
  Dugme: TTreeNode;
  Tanim: TBaglantiTanimi;
begin
  Dugme := tvNesneler.Selected;
  if (Dugme = nil) or (OgeAl(Dugme).Tur <> atBaglanti) then
    Exit;
  if not KayitliBaglantiBul(OgeAl(Dugme).BaglantiAd, Tanim) then
    Exit;
  Clipboard.AsText := BaglantiYolu(Tanim);
  MesajYaz(TF('MSG_YOL_KOPYALANDI', [BaglantiYolu(Tanim)]));
end;

{ Gorunum > "Agaci daralt": butun baglantilarin dallari kapanir (baglantilar ve klasorler gorunur kalir). }
procedure TfrmAna.btnAgacDaraltClick(Sender: TObject);
var
  i: Integer;
begin
  tvNesneler.Items.BeginUpdate;
  try
    for i := 0 to tvNesneler.Items.Count - 1 do
      if (OgeAl(tvNesneler.Items[i]) <> nil) and (OgeAl(tvNesneler.Items[i]).Tur = atBaglanti) then
        tvNesneler.Items[i].Collapse(True);
  finally
    tvNesneler.Items.EndUpdate;
  end;
end;

{ Gorunum > "Kisayollar" (ve F1): tus listesi penceresi. }
procedure TfrmAna.btnKisayollarClick(Sender: TObject);
begin
  KisayollariGoster;
end;

procedure TfrmAna.miSekmeYenileClick(Sender: TObject);
var
  Sayfa: TTabSheet;
begin
  Sayfa := pcCalisma.ActivePage;
  if Sayfa = nil then
    Exit;
  if SekmeAl(Sayfa) <> nil then
    SekmeAl(Sayfa).Yenile
  else if ListeSekmeAl(Sayfa) <> nil then
    ListeSekmeAl(Sayfa).Yenile
  else if KullanicilarAl(Sayfa) <> nil then
    KullanicilarAl(Sayfa).Yenile;
  MesajYaz(T('MSG_SEKME_YENILENDI'));
end;

{ Dalda gorunen (suzgece uyan) nesnelerin adlari, satir satir panoya. }
procedure TfrmAna.miAdlariKopyalaClick(Sender: TObject);
var
  Dugme: TTreeNode;
  Adlar: TStringList;
begin
  if tvNesneler.Selected = nil then
    Exit;
  Adlar := TStringList.Create;
  try
    Dugme := tvNesneler.Selected.getFirstChild;
    while Dugme <> nil do
    begin
      Adlar.Add(AdiYaz(FbAcikBaglanti(OgeAl(Dugme).BaglantiAd), OgeAl(Dugme).Ad));
      Dugme := Dugme.getNextSibling;
    end;
    if Adlar.Count = 0 then
      Exit;
    Clipboard.AsText := Adlar.Text;
    memSonuc.Lines.Add(TF('MSG_ADLAR_KOPYALANDI', [Adlar.Count]));
  finally
    Adlar.Free;
  end;
end;

{ Tetikleyicinin bagli oldugu tabloyu (view ise hicbir sey yapmaz) kendi sekmesinde acar. }
procedure TfrmAna.miTablosunuAcClick(Sender: TObject);
var
  Oge: TAgacOgesi;
  Bag: TAcikBaglanti;
  Tablo: string;
  Tablolar: TStringList;
begin
  if tvNesneler.Selected = nil then
    Exit;
  Oge := OgeAl(tvNesneler.Selected);
  Bag := FbAcikBaglanti(Oge.BaglantiAd);
  if Bag = nil then
    Exit;
  Tablolar := TStringList.Create;
  try
    try
      Tablo := TetikleyiciTablosu(Bag, Oge.Ad);
      TablolariGetir(Bag, Tablolar);
    except
      on E: Exception do
      begin
        memSonuc.Lines.Add(HataMetniniCevir(E));
        Exit;
      end;
    end;
    if Tablolar.IndexOf(Tablo) >= 0 then
      TabloSekmesiAc(Oge.BaglantiAd, Tablo)
    else
      memSonuc.Lines.Add(T('MSG_TABLOSU_YOK'));
  finally
    Tablolar.Free;
  end;
end;

procedure TfrmAna.miSekmeKlasorClick(Sender: TObject);
var
  Sekme: TSorguSekme;
begin
  if pcCalisma.ActivePage = nil then
    Exit;
  Sekme := SorguSekmeAl(pcCalisma.ActivePage);
  if (Sekme <> nil) and (Sekme.Dosya <> '') then
    KlasordeGoster(Sekme.Dosya);
end;

procedure TfrmAna.miAdiSorguyaClick(Sender: TObject);
var
  Sekme: TSorguSekme;
  Oge: TAgacOgesi;
begin
  Sekme := AktifSorguSekmesi;
  if (Sekme = nil) or (tvNesneler.Selected = nil) then
    Exit;
  Oge := OgeAl(tvNesneler.Selected);
  Sekme.ImleceEkle(AdiYaz(FbAcikBaglanti(Oge.BaglantiAd), Oge.Ad));
end;

procedure TfrmAna.miSekmeSolaClick(Sender: TObject);
begin
  if (pcCalisma.ActivePage <> nil) and (pcCalisma.ActivePage.PageIndex > 0) then
    pcCalisma.ActivePage.PageIndex := pcCalisma.ActivePage.PageIndex - 1;
end;

procedure TfrmAna.miSekmeSagaClick(Sender: TObject);
begin
  if (pcCalisma.ActivePage <> nil) and (pcCalisma.ActivePage.PageIndex < pcCalisma.PageCount - 1) then
    pcCalisma.ActivePage.PageIndex := pcCalisma.ActivePage.PageIndex + 1;
end;

{ Kayitli baglantilari (sifresiz) bir dosyaya yazar: baska bilgisayara tasimak icin. }
procedure TfrmAna.miBagDisaAktarClick(Sender: TObject);
var
  Pencere: TSaveDialog;
begin
  Pencere := TSaveDialog.Create(nil);
  try
    Pencere.Title := T('MENU_BAG_DISA_AKTAR');
    Pencere.Filter := 'JSON|*.json';
    Pencere.DefaultExt := 'json';
    Pencere.FileName := 'baglantilar_disa.json';
    Pencere.Options := Pencere.Options + [ofOverwritePrompt];
    if not Pencere.Execute then
      Exit;
    try
      BaglantilariDisaAktar(Pencere.FileName);
      memSonuc.Lines.Add(TF('MSG_BAG_DISA_AKTARILDI', [Pencere.FileName]));
    except
      on E: Exception do
        UyariGoster(E.Message);
    end;
  finally
    Pencere.Free;
  end;
end;

{ Dosyadaki baglantilari ekler (ayni adli olana dokunulmaz); yalniz yeni dugumler eklenir, acik baglantilar kalir. }
procedure TfrmAna.miBagIceAktarClick(Sender: TObject);
var
  Pencere: TOpenDialog;
  Eklenen: TArray<TBaglantiTanimi>;
  Klasor: TKlasorKaydi;
  Tanim: TBaglantiTanimi;
  Ust: TTreeNode;
begin
  Pencere := TOpenDialog.Create(nil);
  try
    Pencere.Title := T('MENU_BAG_ICE_AKTAR');
    Pencere.Filter := 'JSON|*.json';
    Pencere.Options := Pencere.Options + [ofFileMustExist];
    if not Pencere.Execute then
      Exit;
    try
      Eklenen := BaglantilariIceAktar(Pencere.FileName);
    except
      on E: Exception do
      begin
        UyariGoster(E.Message);
        Exit;
      end;
    end;
  finally
    Pencere.Free;
  end;
  for Klasor in KayitliKlasorAgaci do
    if KlasorDugmesiBul(Klasor.Ad) = nil then
      KlasorDugmesiEkle(Klasor.Ad, KlasorDugmesiBul(Klasor.Ust));
  for Tanim in Eklenen do
  begin
    Ust := nil;
    if Tanim.Klasor <> '' then
      Ust := KlasorDugmesiBul(Tanim.Klasor);
    BaglantiDugmesiEkle(Ust, Tanim.Ad);
  end;
  memSonuc.Lines.Add(TF('MSG_BAG_ICE_AKTARILDI', [Length(Eklenen)]));
end;

procedure TfrmAna.DigerSekmeleriKapat(Kalan: TTabSheet; YalnizSag: Boolean);
var
  i: Integer;
begin
  if Kalan = nil then
    Exit;
  { Sondan basa: kapatilan sayfa oncekilerin sirasini degistirmez. Iptal edilen sekme acik kalir. }
  for i := pcCalisma.PageCount - 1 downto 0 do
    if (pcCalisma.Pages[i] <> Kalan) and (pcCalisma.Pages[i].Tag <> 1) and (not YalnizSag or (i > Kalan.PageIndex)) then
      SekmeKapat(pcCalisma.Pages[i]);
  pcCalisma.ActivePage := Kalan;
  DurumuGuncelle;
end;

procedure TfrmAna.miDigerleriniKapatClick(Sender: TObject);
begin
  if OnayIste(T('SEKME_DIGER_SOR')) then
    DigerSekmeleriKapat(pcCalisma.ActivePage, False);
end;

procedure TfrmAna.miSagdakileriKapatClick(Sender: TObject);
begin
  if OnayIste(T('SEKME_DIGER_SOR')) then
    DigerSekmeleriKapat(pcCalisma.ActivePage, True);
end;

procedure TfrmAna.miSonDosyaClick(Sender: TObject);
begin
  SqlDosyalariniAc([TMenuItem(Sender).Hint]);
end;

procedure TfrmAna.miScriptKopyalaClick(Sender: TObject);
var
  Metin: string;
begin
  if (tvNesneler.Selected = nil) or not NesneScripti(tvNesneler.Selected, Metin) then
    Exit;
  Clipboard.AsText := Metin;
  MesajYaz(TF('MSG_SCRIPT_KOPYALANDI', [OgeAl(tvNesneler.Selected).Ad]));
end;

procedure TfrmAna.miDbKlasoruClick(Sender: TObject);
var
  Tanim: TBaglantiTanimi;
begin
  if (tvNesneler.Selected <> nil) and KayitliBaglantiBul(OgeAl(tvNesneler.Selected).BaglantiAd, Tanim) then
    KlasordeGoster(Tanim.VeritabaniYolu);
end;

procedure TfrmAna.pmMesajPopup(Sender: TObject);
begin
  miMesajKopyala.Caption := T('MENU_KOPYALA');
  miMesajHepsi.Caption := T('MENU_TUMUNU_SEC');
  miMesajTemizle.Caption := T('MENU_MESAJ_TEMIZLE');
  miMesajKaydet.Caption := T('MENU_MESAJ_KAYDET');
  miMesajKopyala.Enabled := memSonuc.SelLength > 0;
  miMesajTemizle.Enabled := memSonuc.Lines.Count > 0;
  miMesajKaydet.Enabled := memSonuc.Lines.Count > 0;
end;

procedure TfrmAna.miMesajKopyalaClick(Sender: TObject);
begin
  memSonuc.CopyToClipboard;
end;

procedure TfrmAna.miMesajHepsiClick(Sender: TObject);
begin
  memSonuc.SelectAll;
end;

procedure TfrmAna.miMesajTemizleClick(Sender: TObject);
begin
  memSonuc.Clear;
end;

procedure TfrmAna.miMesajKaydetClick(Sender: TObject);
var
  Pencere: TSaveDialog;
begin
  Pencere := TSaveDialog.Create(nil);
  try
    Pencere.Title := T('MENU_MESAJ_KAYDET');
    Pencere.Filter := 'TXT|*.txt';
    Pencere.DefaultExt := 'txt';
    Pencere.FileName := 'mesajlar.txt';
    Pencere.Options := Pencere.Options + [ofOverwritePrompt];
    if Pencere.Execute then
      try
        memSonuc.Lines.SaveToFile(Pencere.FileName, TEncoding.UTF8);
      except
        on E: Exception do
          UyariGoster(E.Message);
      end;
  finally
    Pencere.Free;
  end;
end;

{ Sol agacin genisligi ve mesaj alaninin yuksekligi bir sonraki acilista ayni kalir (panel.txt: "270;150"). }
procedure TfrmAna.PanelBoyutlariniKaydet;
begin
  try
    TFile.WriteAllText(TPath.Combine(UygulamaVeriKlasoru, 'panel.txt'),
      Format('%d;%d', [pnlSol.Width, memSonuc.Height]));
  except
    { Saklanamazsa varsayilan boyutlarla acilir. }
  end;
end;

procedure TfrmAna.PanelBoyutlariniYukle;
var
  Parcalar: TArray<string>;
  Dosya: string;
begin
  try
    Dosya := TPath.Combine(UygulamaVeriKlasoru, 'panel.txt');
    if not TFile.Exists(Dosya) then
      Exit;
    Parcalar := Trim(TFile.ReadAllText(Dosya)).Split([';']);
    if Length(Parcalar) <> 2 then
      Exit;
    pnlSol.Width := EnsureRange(StrToIntDef(Parcalar[0], pnlSol.Width), 150, 900);
    memSonuc.Height := EnsureRange(StrToIntDef(Parcalar[1], memSonuc.Height), 60, 600);
  except
    { Bozuk dosya varsayilan boyutlarla gecilir. }
  end;
end;

procedure TfrmAna.miTumSekmeleriKapatClick(Sender: TObject);
begin
  TumSekmeleriKapat;
end;

{ Sag tik menusu: Yenile yalniz verisi olan sekmelerde (tablo, tablo listesi, kullanicilar) acik olur. }
procedure TfrmAna.pmSekmePopup(Sender: TObject);
var
  Sayfa: TTabSheet;
  Yol: string;
  Oge: TMenuItem;
begin
  Sayfa := pcCalisma.ActivePage;
  miSekmeKapat.Enabled := Sayfa <> nil;
  FMiSekmeSabitle.Caption := T('MENU_SEKME_SABITLE');
  FMiSekmeSabitle.Enabled := Sayfa <> nil;
  FMiSekmeSabitle.Checked := (Sayfa <> nil) and (Sayfa.Tag = 1);
  miSekmeCogalt.Enabled := (Sayfa <> nil) and (SorguSekmeAl(Sayfa) <> nil);
  miSekmeGeriAc.Enabled := KapatilanSayisi > 0;
  miSekmeAdlandir.Enabled := Sayfa <> nil;
  miSekmeSola.Enabled := (Sayfa <> nil) and (Sayfa.PageIndex > 0);
  miSekmeSaga.Enabled := (Sayfa <> nil) and (Sayfa.PageIndex < pcCalisma.PageCount - 1);
  miSekmeKlasor.Visible := (Sayfa <> nil) and (SorguSekmeAl(Sayfa) <> nil) and (SorguSekmeAl(Sayfa).Dosya <> '');
  miTumSekmeleriKapat.Enabled := pcCalisma.PageCount > 0;
  miDigerleriniKapat.Enabled := pcCalisma.PageCount > 1;
  miSagdakileriKapat.Enabled := (Sayfa <> nil) and (Sayfa.PageIndex < pcCalisma.PageCount - 1);
  { Son dosyalar alt menusu her acilista yeniden kurulur; dosya acmak icin baglanti secili olmali. }
  miSonDosyalar.Clear;
  if SeciliBaglantiDugmesi <> nil then
    for Yol in SonDosyalar do
    begin
      Oge := TMenuItem.Create(miSonDosyalar);
      Oge.Caption := StringReplace(Yol, '&', '&&', [rfReplaceAll]);
      Oge.Hint := Yol;
      Oge.AutoHotkeys := maManual;
      Oge.OnClick := miSonDosyaClick;
      miSonDosyalar.Add(Oge);
    end;
  miSonDosyalar.Enabled := miSonDosyalar.Count > 0;
  miSekmeYenile.Enabled := (Sayfa <> nil) and
    ((SekmeAl(Sayfa) <> nil) or (ListeSekmeAl(Sayfa) <> nil) or (KullanicilarAl(Sayfa) <> nil));
end;

{ Sag tikla basligina basilan sekme secilir; menu o sekme icin calisir. Orta tikla (tekerlek) sekme kapanir. }
procedure TfrmAna.pcCalismaMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
var
  Sira: Integer;
begin
  if not (Button in [mbRight, mbMiddle]) then
    Exit;
  Sira := pcCalisma.IndexOfTabAt(X, Y);
  if Sira < 0 then
    Exit;
  if Button = mbRight then
    pcCalisma.ActivePageIndex := Sira
  else
    SekmeKapat(pcCalisma.Pages[Sira]);
end;

{ Fare bir baglantinin ustune gelince veritabani yolu ipucu olarak gorunur. }
procedure TfrmAna.tvNesnelerMouseMove(Sender: TObject; Shift: TShiftState; X, Y: Integer);
var
  Dugme: TTreeNode;
  Tanim: TBaglantiTanimi;
  Yol: string;
begin
  Dugme := tvNesneler.GetNodeAt(X, Y);
  if Dugme = FHintDugum then
    Exit;
  FHintDugum := Dugme;
  Yol := '';
  if (Dugme <> nil) and (OgeAl(Dugme).Tur = atBaglanti) and KayitliBaglantiBul(OgeAl(Dugme).BaglantiAd, Tanim) then
    Yol := BaglantiYolu(Tanim);
  tvNesneler.Hint := Yol;
  Application.CancelHint;
end;

function TfrmAna.ListeSekmeAl(Sayfa: TTabSheet): TTabloListeSekme;
begin
  Result := nil;
  if (Sayfa.ControlCount > 0) and (Sayfa.Controls[0] is TTabloListeSekme) then
    Result := TTabloListeSekme(Sayfa.Controls[0]);
end;

{ "Tablolar" dalina cift tiklayinca: o baglantinin tum tablolari liste sekmesinde acilir (aciksa one gelir). }
procedure TfrmAna.TabloListesiAc(Dugme: TTreeNode);
var
  Ad: string;
  Bag: TAcikBaglanti;
  Sayfa: TTabSheet;
  Sekme: TTabloListeSekme;
  i: Integer;
begin
  Ad := OgeAl(Dugme).BaglantiAd;
  Bag := FbAcikBaglanti(Ad);
  if Bag = nil then
    Exit;
  for i := 0 to pcCalisma.PageCount - 1 do
  begin
    Sekme := ListeSekmeAl(pcCalisma.Pages[i]);
    if (Sekme <> nil) and SameText(Sekme.BaglantiAd, Ad) then
    begin
      pcCalisma.ActivePage := pcCalisma.Pages[i];
      Exit;
    end;
  end;
  Sayfa := TTabSheet.Create(pcCalisma);
  Sayfa.PageControl := pcCalisma;
  Sayfa.ImageIndex := IKON_TABLO;
  Sayfa.Caption := TF('LISTE_SEKME', [Ad]);
  Sekme := TTabloListeSekme.Create(Sayfa);
  Sekme.Parent := Sayfa;
  Sekme.Align := alClient;
  Sekme.AyrintiAyarla(FAyrintiAcik);
  Sekme.TabloAc :=
    procedure(Tablo: string)
    begin
      TabloSekmesiAc(Ad, Tablo);
    end;
  try
    Sekme.Yukle(Bag);
  except
    on E: Exception do
    begin
      Sayfa.Free;
      HataYaz(TF('ERR_LISTE_ACILAMADI', [Ad]) + ' ' + HataMetniniCevir(E), E.Message);
      Exit;
    end;
  end;
  Sekme.YazilariYenile;
  pcCalisma.ActivePage := Sayfa;
  DurumuGuncelle;
end;

{ Tum sekmeleri kapatir; acik sorgu metni ve duzenlemeler kaybolacagi icin once sorar. }
procedure TfrmAna.TumSekmeleriKapat;
var
  i: Integer;
  Soru: string;
begin
  if pcCalisma.PageCount = 0 then
    Exit;
  { Sabitlenmis sekme varsa soru bunu soyler. }
  Soru := 'SEKME_TUMU_SOR';
  for i := 0 to pcCalisma.PageCount - 1 do
    if pcCalisma.Pages[i].Tag = 1 then
      Soru := 'SEKME_TUMU_SOR_SABIT';
  if not OnayIste(T(Soru)) then
    Exit;
  if not KaydedilmemisleriSor('') then
    Exit;
  { Sabitlenmis sekmeler acik kalir. }
  for i := pcCalisma.PageCount - 1 downto 0 do
    if pcCalisma.Pages[i].Tag <> 1 then
    begin
      SekmeyiHatirla(pcCalisma.Pages[i]);
      pcCalisma.Pages[i].Free;
    end;
  DurumuGuncelle;
end;

{ Gorunum sekmesi tek dugme: ayrinti aciksa yazisi "kapat", kapaliysa "goster" olur. }
procedure TfrmAna.AyrintiDugmesiniYaz;
begin
  if FAyrintiAcik then
    btnAyrinti.Ayarla('BTN_AYRINTI_KAPAT', IKON_VIEW)
  else
    btnAyrinti.Ayarla('BTN_AYRINTI_GOSTER', IKON_VIEW);
end;

procedure TfrmAna.btnAyrintiClick(Sender: TObject);
var
  i: Integer;
  Sekme: TTabloListeSekme;
begin
  FAyrintiAcik := not FAyrintiAcik;
  for i := 0 to pcCalisma.PageCount - 1 do
  begin
    Sekme := ListeSekmeAl(pcCalisma.Pages[i]);
    if Sekme <> nil then
      Sekme.AyrintiAyarla(FAyrintiAcik);
  end;
  AyrintiDugmesiniYaz;
end;

procedure TfrmAna.btnTumKapatClick(Sender: TObject);
begin
  TumSekmeleriKapat;
end;

end.
