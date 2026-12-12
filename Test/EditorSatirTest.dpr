program EditorSatirTest;

{ Editorde satir cogaltma (Ctrl+D) ve satir tasima (Alt+Yukari/Asagi) testi: gercek TSynEdit uzerinde.
  Veritabani gerekmez. Ortam: FBTEST_CIKTI (bos ise ekrana yazar). Cikis kodu: hata sayisi. }

{$APPTYPE CONSOLE}

uses
  System.SysUtils, System.Classes, Winapi.Windows, Vcl.Forms, Vcl.Controls, Vcl.Clipbrd,
  SynEdit, SynEditTypes,
  uEditor, uSorgu;

var
  Cikti: TStringList;
  Hatalar: Integer;

procedure Kontrol(const Ad: string; Sonuc: Boolean);
begin
  if Sonuc then
    Cikti.Add('OK    ' + Ad)
  else
  begin
    Cikti.Add('HATA  ' + Ad);
    Inc(Hatalar);
  end;
end;

function Satirlar(Edit: TSynEdit): string;
var
  i: Integer;
begin
  Result := '';
  for i := 0 to Edit.Lines.Count - 1 do
    Result := Result + Edit.Lines[i] + '|';
end;

procedure Dene;
const
  UC = 'bir'#13#10'iki'#13#10'uc';
var
  Form: TForm;
  Ed: TSqlEditor;
  Edit: TSynEdit;
  i: Integer;

  procedure Yaz(const Metin: string; X, Y: Integer);
  begin
    Ed.MetinYaz(Metin);
    Edit.CaretXY := BufferCoord(X, Y);
    Edit.BlockBegin := Edit.CaretXY;
    Edit.BlockEnd := Edit.CaretXY;
  end;

  procedure Sec(X1, Y1, X2, Y2: Integer);
  begin
    Edit.CaretXY := BufferCoord(X2, Y2);
    Edit.BlockBegin := BufferCoord(X1, Y1);
    Edit.BlockEnd := BufferCoord(X2, Y2);
  end;

  function Bas(Tus: Word; Shift: TShiftState): Boolean;
  var
    Key: Word;
  begin
    Key := Tus;
    Edit.OnKeyDown(Edit, Key, Shift);
    Result := Key = 0;
  end;

begin
  Form := TForm.Create(nil);
  try
    Ed := TSqlEditor.Create(Form);
    Edit := nil;
    for i := 0 to Form.ControlCount - 1 do
      if Form.Controls[i] is TSynEdit then
        Edit := TSynEdit(Form.Controls[i]);
    Kontrol('Editor bulundu', Edit <> nil);
    if Edit = nil then
      Exit;

    { Cogaltma }
    Yaz(UC, 3, 2);
    Kontrol('Ctrl+D tusu yutulur', Bas(Ord('D'), [ssCtrl]));
    Kontrol('Imlec satiri cogalir', Satirlar(Edit) = 'bir|iki|iki|uc|');
    Kontrol('Imlec kopyada, ayni sutunda', (Edit.CaretY = 3) and (Edit.CaretX = 3));
    Edit.Undo;
    Kontrol('Cogaltma tek adimda geri alinir', Satirlar(Edit) = 'bir|iki|uc|');
    Yaz(UC, 1, 3);
    Ed.SatiriCogalt;
    Kontrol('Son satir cogalir', Satirlar(Edit) = 'bir|iki|uc|uc|');
    Yaz(UC, 1, 1);
    Sec(2, 1, 2, 2);
    Ed.SatiriCogalt;
    Kontrol('Secili iki satir birlikte cogalir', Satirlar(Edit) = 'bir|iki|bir|iki|uc|');
    Kontrol('Kopya secili kalir', Ed.SeciliMetin = 'bir'#13#10'iki');
    Yaz(UC, 1, 1);
    Sec(1, 1, 1, 2);
    Ed.SatiriCogalt;
    Kontrol('Satir basinda biten secim alt satiri almaz', Satirlar(Edit) = 'bir|bir|iki|uc|');

    { Tasima }
    Yaz(UC, 2, 2);
    Kontrol('Alt+Yukari tusu yutulur', Bas(VK_UP, [ssAlt]));
    Kontrol('Satir yukari tasinir', Satirlar(Edit) = 'iki|bir|uc|');
    Kontrol('Imlec satirla gider', (Edit.CaretY = 1) and (Edit.CaretX = 2));
    Edit.Undo;
    Kontrol('Tasima tek adimda geri alinir', Satirlar(Edit) = 'bir|iki|uc|');
    Yaz(UC, 2, 2);
    Kontrol('Alt+Asagi tusu yutulur', Bas(VK_DOWN, [ssAlt]));
    Kontrol('Satir asagi tasinir', Satirlar(Edit) = 'bir|uc|iki|');
    Kontrol('Imlec asagida', (Edit.CaretY = 3) and (Edit.CaretX = 2));
    Yaz(UC, 1, 1);
    Ed.SatiriTasi(True);
    Kontrol('Ilk satir yukari gitmez', Satirlar(Edit) = 'bir|iki|uc|');
    Yaz(UC, 1, 3);
    Ed.SatiriTasi(False);
    Kontrol('Son satir asagi gitmez', Satirlar(Edit) = 'bir|iki|uc|');
    Yaz(UC, 1, 1);
    Sec(1, 2, 3, 3);
    Ed.SatiriTasi(True);
    Kontrol('Secili satirlar yukari', Satirlar(Edit) = 'iki|uc|bir|');
    Kontrol('Secim tasinan satirlarda', Ed.SeciliMetin = 'iki'#13#10'uc');
    Ed.SatiriTasi(False);
    Kontrol('Secili satirlar geri asagi', Satirlar(Edit) = 'bir|iki|uc|');
    Yaz('a'#13#10#13#10'b', 1, 2);
    Ed.SatiriTasi(True);
    Kontrol('Bos satir tasinir', Satirlar(Edit) = '|a|b|');
    Yaz('a'#13#10'b'#13#10, 1, 1);
    Ed.SatiriTasi(False);
    Kontrol('Sondaki bos satir korunur', Satirlar(Edit) = 'b|a||');

    { Harf buyuklugu }
    Yaz('select iI'#13#10'from t', 1, 1);
    Ed.HarfBuyuklugu(True);
    Kontrol('Secimsiz harf donusumu bir sey yapmaz', Satirlar(Edit) = 'select iI|from t|');
    Sec(1, 1, 7, 1);
    Kontrol('Ctrl+Shift+U tusu yutulur', Bas(Ord('U'), [ssCtrl, ssShift]));
    Kontrol('Secili yazi buyur', Satirlar(Edit) = 'SELECT iI|from t|');
    Kontrol('Secim korunur', Ed.SeciliMetin = 'SELECT');
    Kontrol('Ctrl+U tusu yutulur', Bas(Ord('U'), [ssCtrl]));
    Kontrol('Secili yazi kucuk olur', Satirlar(Edit) = 'select iI|from t|');
    Edit.Undo;
    Kontrol('Harf donusumu tek adimda geri alinir', Satirlar(Edit) = 'SELECT iI|from t|');
    Sec(8, 1, 10, 1);
    Ed.HarfBuyuklugu(True);
    Kontrol('Turkce i harfi de I olur', Satirlar(Edit) = 'SELECT II|from t|');

    { Satir silme }
    Yaz(UC, 2, 2);
    Kontrol('Ctrl+Shift+K tusu yutulur', Bas(Ord('K'), [ssCtrl, ssShift]));
    Kontrol('Imlecin satiri silinir', Satirlar(Edit) = 'bir|uc|');
    Kontrol('Imlec ayni sutunda, siradaki satirda', (Edit.CaretY = 2) and (Edit.CaretX = 2));
    Edit.Undo;
    Kontrol('Silme tek adimda geri alinir', Satirlar(Edit) = 'bir|iki|uc|');
    Yaz(UC, 1, 3);
    Ed.SatiriSil;
    Kontrol('Son satir silinince bos satir kalmaz', Satirlar(Edit) = 'bir|iki|');
    Yaz(UC, 1, 1);
    Ed.SatiriSil;
    Kontrol('Ilk satir silinir', Satirlar(Edit) = 'iki|uc|');
    Yaz(UC, 1, 1);
    Sec(2, 1, 2, 2);
    Ed.SatiriSil;
    Kontrol('Secili satirlar silinir', Satirlar(Edit) = 'uc|');
    Yaz(UC, 1, 1);
    Sec(1, 2, 3, 3);
    Ed.SatiriSil;
    Kontrol('Sondaki secili satirlar silinir', Satirlar(Edit) = 'bir|');
    Yaz('tek', 2, 1);
    Ed.SatiriSil;
    Kontrol('Tek satir silinince editor bos', Trim(Edit.Text) = '');

    { Satira git: sorulan metnin cozumu ve imlec }
    Kontrol('Satir no: normal', SatirNoCoz(' 12 ', 50) = 12);
    Kontrol('Satir no: fazlaysa son satir', SatirNoCoz('99', 50) = 50);
    Kontrol('Satir no: yazi gecersiz', SatirNoCoz('abc', 50) = 0);
    Kontrol('Satir no: sifir ve eksi gecersiz', (SatirNoCoz('0', 50) = 0) and (SatirNoCoz('-3', 50) = 0));
    Yaz(UC, 1, 1);
    Ed.SatiraGit(SatirNoCoz('3', Edit.Lines.Count));
    Kontrol('Imlec 3. satira gider', Edit.CaretY = 3);

    { IN listesi }
    Kontrol('IN: metin tirnakli, tekrar ve bos satir atilir',
      InListesineCevir('ali'#13#10#13#10'veli'#13#10'ali'#13#10'o''neil') = '(''ali'', ''veli'', ''o''''neil'')');
    Kontrol('IN: sayilar tirnaksiz', InListesineCevir('1'#13#10'22'#9'-3'#13#10'4.5') = '(1, 22, -3, 4.5)');
    Kontrol('IN: basinda 0 olan kod metin', InListesineCevir('007'#13#10'8') = '(''007'', ''8'')');
    Kontrol('IN: sayi ve yazi karisik ise hepsi tirnakli', InListesineCevir('1'#13#10'a') = '(''1'', ''a'')');
    Kontrol('IN: bos metin bos', InListesineCevir('  '#13#10) = '');
    Yaz('a'#13#10'b'#13#10'c', 1, 1);
    Ed.InListesineCevir;
    Kontrol('IN: secimsiz bir sey yapmaz', Satirlar(Edit) = 'a|b|c|');
    Sec(1, 1, 2, 2);
    Kontrol('Ctrl+Shift+L tusu yutulur', Bas(Ord('L'), [ssCtrl, ssShift]));
    Kontrol('IN: secili satirlar listeye donusur', Satirlar(Edit) = '(''a'', ''b'')|c|');
    Edit.Undo;
    Kontrol('IN: tek adimda geri alinir', Satirlar(Edit) = 'a|b|c|');

    { Satir birlestir / sirala / son bosluk }
    Kontrol('Birlestir: kirpar, bos satiri atar', SatirlariBirlestir('  a'#13#10#13#10'b  '#13#10'c') = 'a b c');
    Kontrol('Sirala: A-Z, harf boyu fark etmez', SatirlariSirala('c'#13#10'B'#13#10'a') = 'a'#13#10'B'#13#10'c');
    Kontrol('SonBosluk: sonu temizler, basi kalir', SatirSonBosluklariAt(' a  '#13#10'b'#9) = ' a'#13#10'b');
    Yaz('x  '#13#10'c'#13#10'a'#13#10'b', 1, 1);
    Sec(1, 2, 2, 4);
    Kontrol('Ctrl+Shift+Y tusu yutulur', Bas(Ord('Y'), [ssCtrl, ssShift]));
    Kontrol('Sirala: secili satirlar siralanir', Satirlar(Edit) = 'x  |a|b|c|');
    Edit.Undo;
    Kontrol('Sirala: tek adimda geri alinir', Satirlar(Edit) = 'x  |c|a|b|');
    Sec(1, 2, 2, 4);
    Kontrol('Ctrl+Shift+J tusu yutulur', Bas(Ord('J'), [ssCtrl, ssShift]));
    Kontrol('Birlestir: secili satirlar tek satir', Satirlar(Edit) = 'x  |c a b|');
    Edit.Undo;
    Edit.CaretXY := BufferCoord(1, 1);
    Kontrol('Ctrl+Shift+E tusu yutulur', Bas(Ord('E'), [ssCtrl, ssShift]));
    Kontrol('SonBosluk: imlec satiri temizlenir', Satirlar(Edit) = 'x|c|a|b|');
    Edit.Undo;
    Kontrol('SonBosluk: geri alinir', Satirlar(Edit) = 'x  |c|a|b|');

    { F3 / Shift+F3 }
    Yaz('foo bar foo'#13#10'baz foo', 1, 1);
    Kontrol('F3: ilk bulma', Ed.Bul('foo', False, False) and (Edit.BlockBegin.Char = 1) and (Edit.BlockBegin.Line = 1));
    Kontrol('F3 tusu yutulur', Bas(VK_F3, []));
    Kontrol('F3: ayni satirdaki sonraki', (Edit.BlockBegin.Char = 9) and (Edit.BlockBegin.Line = 1));
    Bas(VK_F3, []);
    Kontrol('F3: sonraki satirdaki', (Edit.BlockBegin.Char = 5) and (Edit.BlockBegin.Line = 2));
    Bas(VK_F3, []);
    Kontrol('F3: sona gelince bastan sarar', (Edit.BlockBegin.Char = 1) and (Edit.BlockBegin.Line = 1));
    Kontrol('Shift+F3 tusu yutulur', Bas(VK_F3, [ssShift]));
    Kontrol('Shift+F3: geriye sarar', (Edit.BlockBegin.Char = 5) and (Edit.BlockBegin.Line = 2));
    Bas(VK_F3, [ssShift]);
    Kontrol('Shift+F3: onceki', (Edit.BlockBegin.Char = 9) and (Edit.BlockBegin.Line = 1));

    { Delphi dizgesi / cift tirnak / bos satir }
    Kontrol('Delphi: tek satir', DelphiDizgesi('select ''a''') = '''select ''''a''''''');
    Kontrol('Delphi: satirlar baglanir', DelphiDizgesi('a'#13#10'b') = '''a'' + sLineBreak +'#13#10'''b''');
    Kontrol('Cift tirnak: sarar', CiftTirnakDegistir('AD') = '"AD"');
    Kontrol('Cift tirnak: kaldirir', CiftTirnakDegistir('"AD"') = 'AD');
    Kontrol('Cift tirnak: icteki tirnak ikilenir', CiftTirnakDegistir('a"b') = '"a""b"');
    Kontrol('Bos satir: atilir', BosSatirlariAt('a'#13#10'  '#13#10#13#10'b') = 'a'#13#10'b');
    Yaz('a'#13#10#13#10'b', 1, 1);
    Sec(1, 1, 2, 3);
    Kontrol('Ctrl+Shift+H tusu yutulur', Bas(Ord('H'), [ssCtrl, ssShift]));
    Kontrol('Bos satir: secimden atilir', Satirlar(Edit) = 'a|b|');
    Edit.Undo;
    Kontrol('Bos satir: geri alinir', Satirlar(Edit) = 'a||b|');
    Yaz('AD', 1, 1);
    Sec(1, 1, 3, 1);
    Kontrol('Ctrl+Shift+W tusu yutulur', Bas(Ord('W'), [ssCtrl, ssShift]));
    Kontrol('Cift tirnak: secim tirnaklanir', Satirlar(Edit) = '"AD"|');
    Yaz('x''y', 1, 1);
    Clipboard.AsText := '';
    Sec(1, 1, 4, 1);
    Kontrol('Ctrl+Shift+C tusu yutulur', Bas(Ord('C'), [ssCtrl, ssShift]));
    Kontrol('Delphi: pano dolar, editor degismez', (Clipboard.AsText = '''x''''y''') and (Satirlar(Edit) = 'x''y|'));

    { Blok yorum / parantez / listeyi bol }
    Kontrol('Blok: sarar', BlokYorumDegistir('a b') = '/* a b */');
    Kontrol('Blok: kaldirir', BlokYorumDegistir('/* a b */') = 'a b');
    Kontrol('Blok: icinde */ varsa degismez', BlokYorumDegistir('a */ b') = 'a */ b');
    Kontrol('Parantez: sarar', ParantezDegistir('a, b') = '(a, b)');
    Kontrol('Parantez: kaldirir', ParantezDegistir('(a, b)') = 'a, b');
    Kontrol('Parantez: (a) + (b) kaldirilmaz', ParantezDegistir('(a) + (b)') = '((a) + (b))');
    Kontrol('Bol: kolonlar satirlara',
      ListeyiSatirlaraBol('a, b,  c') = 'a,'#13#10'b,'#13#10'c');
    Kontrol('Bol: parantez ve tirnak icindeki virgul bolmez',
      ListeyiSatirlaraBol('COALESCE(a, b), ''x,y'', "c,d"') = 'COALESCE(a, b),'#13#10'''x,y'','#13#10'"c,d"');
    Yaz('select a, b, c', 1, 1);
    Sec(8, 1, 15, 1);
    Kontrol('Ctrl+Shift+A tusu yutulur', Bas(Ord('A'), [ssCtrl, ssShift]));
    Kontrol('Bol: secili yazi bolunur', Satirlar(Edit) = 'select a,|b,|c|');
    Yaz('x', 1, 1);
    Sec(1, 1, 2, 1);
    Kontrol('Ctrl+Shift+X tusu yutulur', Bas(Ord('X'), [ssCtrl, ssShift]));
    Kontrol('Parantez: secim parantezlenir', Satirlar(Edit) = '(x)|');
    Sec(1, 1, 4, 1);
    Bas(Ord('B'), [ssCtrl, ssShift]);
    Kontrol('Ctrl+Shift+B: secim blok yorum olur', Satirlar(Edit) = '/* (x) */|');
    Edit.Undo;
    Kontrol('Blok yorum geri alinir', Satirlar(Edit) = '(x)|');

    { Ters cevir / virgulle birlestir / sayim sorgusu }
    Kontrol('Ters: satirlar tersine', SatirlariTersCevir('a'#13#10'b'#13#10'c') = 'c'#13#10'b'#13#10'a');
    Kontrol('Virgul: kirpar, bos atar', SatirlariVirgulleBirlestir(' a'#13#10#13#10'b '#13#10'c') = 'a, b, c');
    Kontrol('Sayim: sarar, ; atar', SayimSorgusu('select * from t ;') = 'SELECT COUNT(*) FROM ('#13#10'select * from t'#13#10') SAYIM');
    Kontrol('Sayim: bos sorgu bos', SayimSorgusu('  ; ') = '');
    Yaz('a'#13#10'b'#13#10'c', 1, 1);
    Sec(1, 1, 2, 3);
    Kontrol('Ctrl+Shift+I tusu yutulur', Bas(Ord('I'), [ssCtrl, ssShift]));
    Kontrol('Ters: secili satirlar tersine', Satirlar(Edit) = 'c|b|a|');
    Edit.Undo;
    Kontrol('Ters: geri alinir', Satirlar(Edit) = 'a|b|c|');
    Sec(1, 1, 2, 3);
    Kontrol('Ctrl+Shift+M tusu yutulur', Bas(Ord('M'), [ssCtrl, ssShift]));
    Kontrol('Virgul: secili satirlar tek satir', Satirlar(Edit) = 'a, b, c|');
    Yaz('select 1;', 1, 1);
    Kontrol('Ctrl+Shift+N tusu yutulur', Bas(Ord('N'), [ssCtrl, ssShift]));
    Kontrol('Sayim: secimsiz tum yazi sarilir', Satirlar(Edit) = 'SELECT COUNT(*) FROM (|select 1|) SAYIM|');
    Edit.Undo;
    Kontrol('Sayim: geri alinir', Satirlar(Edit) = 'select 1;|');

    { Tekrar at / tirnak / IN yapistir }
    Kontrol('Tekrar: ilk kalir, sira ve bos satir korunur',
      TekrarSatirlariAt('a'#13#10'b'#13#10'A '#13#10#13#10'c'#13#10'b') = 'a'#13#10'b'#13#10#13#10'c');
    Kontrol('Tirnak: tirnaga alir', TirnakDegistir('o''neil') = '''o''''neil''');
    Kontrol('Tirnak: tirnagi kaldirir', TirnakDegistir('''o''''neil''') = 'o''neil');
    Kontrol('Tirnak: tek karakter tirnakli sayilmaz', TirnakDegistir('''') = '''''''''');
    Yaz('a'#13#10'b'#13#10'a'#13#10'c', 1, 1);
    Sec(1, 1, 2, 4);
    Kontrol('Ctrl+Shift+R tusu yutulur', Bas(Ord('R'), [ssCtrl, ssShift]));
    Kontrol('Tekrar: secili satirlardan tekrar atilir', Satirlar(Edit) = 'a|b|c|');
    Edit.Undo;
    Kontrol('Tekrar: tek adimda geri alinir', Satirlar(Edit) = 'a|b|a|c|');
    Yaz('select ali', 1, 1);
    Sec(8, 1, 11, 1);
    Kontrol('Ctrl+Shift+Q tusu yutulur', Bas(Ord('Q'), [ssCtrl, ssShift]));
    Kontrol('Tirnak: secim tirnaklanir', Satirlar(Edit) = 'select ''ali''|');
    Sec(8, 1, 13, 1);
    Bas(Ord('Q'), [ssCtrl, ssShift]);
    Kontrol('Tirnak: ikinci basista kalkar', Satirlar(Edit) = 'select ali|');
    Clipboard.AsText := 'x'#13#10'y'#13#10'x';
    Yaz('IN ', 4, 1);
    Kontrol('Ctrl+Shift+V tusu yutulur', Bas(Ord('V'), [ssCtrl, ssShift]));
    Kontrol('IN yapistir: panodan liste', Satirlar(Edit) = 'IN (''x'', ''y'')|');

    { Imlecin komutu }
    Yaz('SELECT 1;'#13#10'SELECT 2;'#13#10#13#10'SELECT 3', 3, 2);
    Kontrol('Komut: ikinci satirdaki komut', Ed.GecerliKomut = 'SELECT 2');
    Edit.CaretXY := BufferCoord(1, 1);
    Kontrol('Komut: ilk komut', Ed.GecerliKomut = 'SELECT 1');
    Edit.CaretXY := BufferCoord(10, 1);
    Kontrol('Komut: ayirici ayni satirda ise onceki', Ed.GecerliKomut = 'SELECT 1');
    Edit.CaretXY := BufferCoord(1, 2);
    Kontrol('Komut: sonraki satirin basi o satirin komutu', Ed.GecerliKomut = 'SELECT 2');
    Edit.CaretXY := BufferCoord(5, 4);
    Kontrol('Komut: son komut (ayiricisiz)', Ed.GecerliKomut = 'SELECT 3');
    Edit.CaretXY := BufferCoord(1, 3);
    Kontrol('Komut: bos satirda sonraki komut', Ed.GecerliKomut = 'SELECT 3');
    Sec(1, 1, 5, 1);
    Kontrol('Komut: secim varsa secim', Ed.GecerliKomut = 'SELE');
    Yaz('SELECT '';'' FROM T; -- yorum ;'#13#10'SELECT 2', 4, 1);
    Kontrol('Komut: tirnak icindeki ; bolmez', Ed.GecerliKomut = 'SELECT '';'' FROM T');
    Yaz('', 1, 1);
    Kontrol('Komut: bos yazida bos', Ed.GecerliKomut = '');
    Kontrol('KomutKonumda: ^ ile SET TERM',
      KomutKonumda('SET TERM ^ ;'#13#10'CREATE PROCEDURE P AS BEGIN x = 1; END^'#13#10'SET TERM ; ^', 30) <> '');

    { Salt okunur ve bos editor }
    Yaz(UC, 1, 2);
    Edit.ReadOnly := True;
    Ed.SatiriCogalt;
    Ed.SatiriTasi(True);
    Kontrol('Salt okunurda degismez', Satirlar(Edit) = 'bir|iki|uc|');
    Edit.ReadOnly := False;
    Ed.MetinYaz('');
    Ed.SatiriCogalt;
    Ed.SatiriTasi(False);
    Kontrol('Bos editorde hata yok', Trim(Edit.Text) = '');
  finally
    Form.Free;
  end;
end;

var
  CiktiYolu: string;
begin
  Cikti := TStringList.Create;
  Hatalar := 0;
  try
    Dene;
  except
    on E: Exception do
    begin
      Cikti.Add('BEKLENMEYEN HATA: ' + E.Message);
      Inc(Hatalar);
    end;
  end;
  Cikti.Add('Hata sayisi: ' + IntToStr(Hatalar));
  CiktiYolu := GetEnvironmentVariable('FBTEST_CIKTI');
  if CiktiYolu <> '' then
    Cikti.SaveToFile(CiktiYolu, TEncoding.UTF8)
  else
    Writeln(Cikti.Text);
  Cikti.Free;
  ExitCode := Hatalar;
end.
