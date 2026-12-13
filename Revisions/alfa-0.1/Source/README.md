# ECS VideoLink ALFA 0.1 dla Amigi 3000 Desktop

Adapter wsuwa się w dwuczęściowy slot Video fabrycznej płyty córki A3000D. Pobiera cyfrowe RGB444, synchronizację poziomą i pionową oraz zegar odniesienia CDAC. Do karty ARTIX 68060 prowadzi jedna taśma FFC/FPC o 40 żyłach i rastrze 0,5 mm. Zasilanie pochodzi ze slotu Amigi. Płytka ma 110 × 75 mm, cztery warstwy i grubość nominalną 1,6 mm.

Otwórz projekt A3000_ECS_VideoLink.kicad_pro w KiCadzie 10. Projekt zawiera schemat w postaci edytowalnej i PDF, PCB, lokalne footprinty, poglądowy model STEP gniazda Hirose, BOM, mapę slotu i modele logiczne do powtórzenia testów. Folder Produkcja zawiera Gerbery i wiercenia. Pozostałe standardowe footprinty i modele pochodzą z bibliotek KiCada 10.

## Połączenie z ARTIX-em

Porównano każdą z 40 pozycji gniazda J3 na PCB z netlistą AGA VideoLink ALFA 0.2. Oba adaptery mogą korzystać zamiennie z jednego gniazda odbiorczego na bazie. Przy integracji należy zapewnić użytkownikowi wybór profilu AGA albo ECS w konfiguracji bazy.

| Piny J3 adaptera | Połączenie | Poziom | Kierunek |
|---|---|---|---|
| 1, 3, 5, 7 | D0–D3 = B0–B3 | 1,5 V | adapter → ARTIX |
| 9, 11, 13, 15 | D4–D7 = G0–G3 | 1,5 V | adapter → ARTIX |
| 17, 19, 21, 23 | D8–D11 = R0–R3 | 1,5 V | adapter → ARTIX |
| 25 | Zegar ×4 względem CDAC | 3,3 V | adapter → ARTIX |
| 27, 29 | HS, VS z ECS | 3,3 V | adapter → ARTIX |
| 31 | BL w profilu ECS, stan wysoki gdy HS lub VS jest niski | 3,3 V | adapter → ARTIX |
| 33 | LINK_EN, aktywny stan wysoki | 3,3 V | ARTIX → adapter |
| Wszystkie parzyste oraz 35, 37, 39 | Masa cyfrowa | 0 V | wspólna masa |

Łącznie jest 12 wejść 1,5 V, cztery wejścia 3,3 V i jedno wyjście 3,3 V. Zegar systemowy, regulacja fazy i ustawienia obrazu są sygnałami wewnętrznymi FPGA. Przypisania kul AC7200 są w ARTIX/FPC40_AC7200.csv. Pin 25 przewidziano na K18 (MRCC, bank 15). Propozycja dla bazy E43a wymaga sprawdzenia rezerwacji /EBCLR, kompletnego XDC, banku MIG i dostępności MMCM. Na produkcyjnym schemacie bazy należy potwierdzić VCCO wszystkich użytych banków i ciągłość taśmy 1→1 oraz 40→40.

J3 to poziome gniazdo Hirose FH34SRJ-40S-0.5SH(50), ZIF ze stykami górnymi i dolnymi. Szerokość zakończenia taśmy wynosi nominalnie 20,5 mm, grubość 0,30 ±0,03 mm. Ułożenie taśmy i stronę odsłoniętych przewodów dobiera się do montażu gniazda pod AC7200. Pin 1 zaznaczono na PCB. Na początek przewidziano taśmę około 10 cm. Długość użytkową i rezystory szeregowe należy potwierdzić pomiarem przebiegów.

## Wejścia i zegar

U1 i U2 buforują 12 linii RGB z wyjść ECS przy zasilaniu 3,3 V. Wejścia SN74LVC244A akceptują logikę slotu 5 V. U8 i U9 przekształcają poziomy danych z 3,3 V do 1,5 V. U10 wystawia zegar i synchronizację przy 3,3 V. U12 i U13 wytwarzają lokalne napięcia. R1–R16, początkowo 33 Ω, tłumią odbicia na liniach wychodzących. Po odłączeniu taśmy R19 ściąga wejście LINK_EN do masy, a R18 podciąga OE_N. U8, U9 i wystawiająca sygnały sekcja U10 przechodzą wtedy w stan wysokiej impedancji.

Zegar pochodzi z J2.15 (CDAC), przechodzi przez U2 do U3. PLL onsemi NB3N3020DTR2G wytwarza częstotliwość czterokrotnie większą. Piny selekcji SEL2/SEL1/SEL0 mają stany M/H/M. W tej konfiguracji producent dopuszcza wejście zegarowe 2–52,5 MHz. Wyjście LVCMOS CLK1 trafia przez R20 do U10. Orientacyjne pary częstotliwości to 7,094 → 28,375 MHz (PAL) i 7,159 → 28,636 MHz (NTSC). R20 ma 33 Ω. TP1 to buforowany CDAC, TP2 to zegar po R20, TP3 to masa sondy.

J1.5 i J1.35 są pozycjami zarezerwowanymi. J1.28 przenosi w A3000 analogowy COMP SYNC i pozostaje wolny na adapterze. W ECS układ U4 wyznacza pomocniczy impuls BL na podstawie HS i VS. Impuls obejmuje synchronizację. Pełne okno obrazu wraz z odstępami przed i po synchronizacji wyznacza odbiornik w ARTIX-ie. Sygnały RGB biegną do FPGA bez rejestrowania na adapterze, dlatego można ustawić chwilę ich przechwytywania po podłączeniu docelowej taśmy.

## Integracja i uruchomienie

1. Na wyłączonej Amidze sprawdzić wydruk 1:1, kierunki FRONT/REAR i położenie zasilania oraz masy względem schematu. Zasilanie karty to wyłącznie +5 V z J1.6 i J1.8. Sprawdzić ciągłość pinów FPC, brak zwarć szyn i miejsce na zatrzask. Po pierwszym zasileniu sprawdzić napięcia 3,3 V i 1,5 V.
2. Do projektu odbiornika w Vivado dołączyć trzy pliki SV z folderu ARTIX i zainstancjonować ecs_videolink. Do portów link_* przyłączyć wspólny interfejs. Port sys_clk przyjmuje wolny od przerw zegar bazy, domyślnie 50 MHz. Parametr SYS_CLK_HZ musi odpowiadać rzeczywistej częstotliwości zegara, mieszczącej się w wymaganiach PSCLK układu. Ustawienia okna i polaryzacji podawać stabilne na czas odbioru. Przejściem ready do zera rozpocząć zmianę profilu. Wspólny bufor HDMI wybiera RGB z odbiornika ECS albo AGA.
3. Po konfiguracji FPGA i ustaleniu obu VCCO baza podnosi ready. Powoduje to podanie LINK_EN przed oczekiwaniem na zegar. Sterownik nadzoruje jego obecność z domeny sys_clk, odczekuje około 15 ms i zwalnia reset MMCM. MMCM pracuje z mnożnikiem 32 i dzielnikiem wyjściowym 32. Utrata aktywności wejścia na około 20 µs lub utrata LOCKED zeruje odbiór. Przy trwałym zaniku zegara sterownik ponownie czeka na stabilną referencję. W domenie odbiornika reset jest zwalniany synchronicznie.
4. Ustawić na Amidze wzorzec z naprzemiennymi pikselami i osobnymi składowymi R/G/B. Dla każdej fazy policzyć błędne próbki na kilku liniach. Przesuwać fazę portami phase_step i phase_increment, impuls przez jeden takt sys_clk, następny po phase_done. Wybrać środek wspólnego przedziału poprawnych wyników dla wszystkich 12 bitów i synchronizacji. Sprawdzić wynik po kilku zimnych startach oraz dla PAL i NTSC. Profil nie zawiera fabrycznie skalibrowanej wartości. Do czasu zakończenia strojenia zablokować zapis do bufora HDMI. Procedura ecs_input_delays w ARTIX/opoznienia_wejsc.tcl przyjmuje cztery pary min./maks. dla RGB, HS, VS i BL. W ograniczeniach czasowych uwzględnić zmierzone skrajne opóźnienia względem zegara łącza i wykonać analizę setup/hold dla docelowej bazy.
5. Odbiornik próbkuje cały RGB444 na jednym zboczu. Do RGB888 powiela cztery bity każdej składowej, przykładowo $3A7 daje $33AA77. Zakresy h_first ≤ x < h_end i v_first ≤ y < v_end określają obraz na wyjściu DE. Współrzędne liczone są od początku aktywnego impulsu synchronizacji. Pozycja pozioma wyrażona jest w próbkach około 28 MHz, pozycja pionowa w liniach pola. Okno ustawić po zmierzeniu obrazu dla danego trybu i overscanu. Rejestry timingów są wewnętrzne dla bazy. W trybach z dodatnimi impulsami ustawić odpowiednio h_positive i v_positive. Odbiornik wyznacza wtedy maskę z właściwej polaryzacji.
6. RGB, DE, line_start i field_start są w domenie capture_clk. Bufor linii/pól, przejście do domeny pikselowej HDMI, podwojenie linii i sposób wyświetlania przeplotu należą do projektu karty ARTIX 68060. Do zachowania przeplotu kontroler bazy powinien rozróżniać pola na podstawie położenia VS względem HS.

## Weryfikacja

KiCad 10.0.8 sprawdził schemat i połączenia PCB. Raporty oraz wyniki testów są w folderze Sprawdzenie. Test pinowy powstał z netlisty wyeksportowanej przez KiCad i niezależnej tabeli styków A3000. Obejmuje 4096 wartości RGB dla każdego z dwóch zegarów, mapowanie pinów, synchronizację, okno DE i wyłączenie wszystkich 16 wyjść. Test rastra sprawdził 2 090 496 próbek w czterech polach, w tym przesunięcie VS o pół linii. Osobny test ocenia kolejność włączenia łącza, zanik zegara i ponowne przechwycenie. Modele logiczne są idealne. Pomiar na fizycznej Amidze, sprawdzenie okna czasowego, implementacja w pełnym Vivado i obraz z HDMI pozostają etapami uruchomienia prototypu.

## Dokumentacja źródłowa

- Commodore, *Amiga 3000*, dodatek B, s. B-17 i B-18 (slot podstawowy i rozszerzony). https://amiga.resource.cx/manual/A3000.pdf
- Commodore, *A4000/A3000 Hardware Developer Notes*, rozdział 14 i rysunek *Amiga 3000 Video Board Form Factor*, s. 105. https://amiga.net.au/files/Tech_Amiga/Commodore_A4000-A3000_Hardware_Developer_Notes_v1.11_ocr.pdf
- onsemi, *NB3N3020/D*, piny, mnożniki, czasy i zasilanie. https://www.onsemi.com/pdf/datasheet/nb3n3020-d.pdf
- TI, wejścia i translatory. https://www.ti.com/product/SN74LVC244A · https://www.ti.com/product/SN74AVC8T245 · https://www.ti.com/product/SN74LVC1G00 · https://www.ti.com/product/TLV755P
- Hirose, FH34SRJ-40S-0.5SH(50). https://www.hirose.com/en/product/p/CL0580-1260-6-50
- AMD, *7 Series FPGAs Clocking Resources*, UG472, i *Artix-7 FPGAs Data Sheet*, DS181. https://docs.amd.com/v/u/en-US/ug472_7Series_Clocking · https://docs.amd.com/v/u/en-US/ds181_Artix_7_Data_Sheet
- Projekty odniesienia RetroZen: AGA VideoLink A4000D ALFA 0.2 FPC i ARTIX 68060 ALFA 0.1 E43a.
