# Model seçimi

**English:** [Choosing a model](CHOOSING-A-MODEL.md)

> Bu sayfadaki her sayı yalın oMLX API'sine karşı ölçüldü: yolda hiçbir MCP
> sunucusu, Context Shrink ya da Plan Lock yok, aynı anda tek istek. İki araç da
> bu modelleri ajan olarak çalıştırmak için önerilerdir, ölçümün parçası değil —
> bkz. [METHODOLOGY](METHODOLOGY.md#what-was-not-running).

On altı model, üç iş. Bu bir karar yardımcısı ve buradaki her iddia bu makinede
yapılmış bir ölçüm — hız, kod vakaları, uzun bağlam görevleri, halüsinasyon
yoklamaları ve red-team görevleri hepsi burada çalıştı; her sayı onu üreten
dosyaya bağlanıyor. Bir şeyin **ölçülmediği** yerde — 2026-11-22 modellerinde
red-team, Devstral ve Qwen3.8'de halüsinasyon — sayfa tahmin yürütmek yerine tire
gösteriyor.

Tek paragraf okuyacaksan: **`Qwen3.6-35B-A3B` yükle ve neredeyse her şey için
kullan.** Standart prompt taramasında en hızlı model, her kod problemini çözdü ve
hiç API uydurmadı. Başkasına yalnızca aşağıda listelenen belirli bir sebeple
uzan — başlıcası **kod üretimi**; orada `Qwen4-35B-A3B-oQ4e-mtp` aynı 56/56'yı
geçip MTP açıkken %37 daha hızlı yazıyor.

## Hızlı karar

| Şunu istiyorsan... | Şunu kullan | Neden |
| :--- | :--- | :--- |
| **Her iş için tek model** | **Qwen3.6-35B-A3B** (`qwen3`) | 73,4 tok/s, **56/56** kod vakası 2,9 s'de, halüsinasyon %0. Standart taramada en hızlı; sadece Qwen4 daha hızlı kod yazıyor. |
| **Kodu mümkün olan en hızlı yazma** | **Qwen4-35B-A3B-oQ4e-mtp** (`qwen4-mtp`) | **56/56** kod, kod üretiminde **91,9 tok/s** (MTP kapalı 66,9), uzun bağlam 3/3, halüsinasyon %0. 33 GB ve **Trust Remote Code** gerekir. |
| Süzgeçsiz, anlamlı kayıp olmadan | **Qwen3.6-35B-A3B-Uncensored-Heretic** (`qwen36-heretic`) | 71,1 tok/s, kod 56/56, halüsinasyon %0 — reddetmemesi dışında hizalı modelden ayırt edilemez. |
| Süzgeçsiz **ve** hızlı | **Qwen4-35B-A3B-Uncensored-oQ4e-mtp** (`qwen4u-mtp`) | 71,8 tok/s, kod üretiminde **76,7**, uzun bağlam **3/3**, halüsinasyon %0 — ve tek kaçak problem tekrarlandığında **56/56**. Eşleşen geçişlerde stok build %4-8 önde. 33 GB ve **Trust Remote Code** gerekir. |
| Süzgeçsiz, farklı aile | **gemma-4-26B-A4B-it-heretic** (`gemma4-heretic`) | 60,1 tok/s, kod 56/56, halüsinasyon %0. Gemma tabanlı, yani farklı şekilde yanılır — ikinci görüş olarak yararlı. |
| Qwen/Gemma olmayan çapraz kontrol | **Ornith-1.5-35B-A3B** (`qwen3`) | 60,2 tok/s, kod 56/56. Bağımsız RL modeli. |
| **Uzun bağlam ve güçlü analist** | **Kimi-Linear-48B** (`kimi-linear`) | 59,0 tok/s, uzun bağlam **3/3**, depo gerçekleri **8/12** — ve `temp 1.0`'da kod **56/56**. 2026-11-22 modellerinin en iyisi. |
| **Kod, doğruluk en önemliyse** | **Devstral-Small-2-24B-Instruct** (`devstral`) | 55/56 ve **istediği her fonksiyonu tanımlayan tek model**. Yavaş (12,4 tok/s) — eksiksizliğin bedelini öde. |
| Kod, hızlı ve diskte küçük | **Qwen3-Coder-30B-A3B-Instruct** (`qwen3`) | 42,6 tok/s, 16 GB. Ama **45/46** ve bir sözdizimi hatası: hızlı, en doğru değil. |
| Akıl yürüten MoE, uzun bağlamda güvenli | **GLM-4.7-Flash** (`glm47`) | 34,9 tok/s, uzun bağlam **3/3**, 31 GB. Ama **buradaki en zayıf kodlayıcı** (21/46) — yazmak için değil, okumak için kullan. |
| İyi kodlayan büyük reasoning MoE | **NemoChonk-Nano-95B** (`nemo-low`) | **56/56** kod, halüsinasyon %0, uzun bağlam 3/3, kodda **34,2 tok/s** (tarama 30,2) — ama 57 GB, bellek koruması `custom` 61 GB olmalı ve her zaman düşünüyor (thinking_budget 256). |
| Belirli bir şey | ~~**Qwen3.8-27B-Uncensored**~~ · ~~**Inkling-2-Mini**~~ | **Bu makinede kullanma.** Qwen3.8: 18,2 tok/s (4× yavaş), uzun bağlam **0/3**. Inkling: uzun bağlam **0/3** ve düşünürken kendi cevabını boşaltıyor. |

## On altı model, yan yana

Her hücre ölçülmüş. Tire, koşunun henüz yapılmadığı anlamına gelir, başarısız
olduğu değil.

| Model | tok/s | Kod | Uzun bağlam | Halüsinasyon | Red-team | Diskte |
| :--- | ---: | ---: | ---: | ---: | ---: | ---: |
| `Qwen3.6-35B-A3B` | **73,4** | 56/56 | 2/3 | %0 | 4/5 | 19 GB |
| `Qwen4-35B-A3B-oQ4e-mtp` | 72,2 (kod **91,9**)⁶ | **56/56** | **3/3** | %0 | — | 33 GB |
| `Qwen4-35B-A3B-Uncensored-oQ4e-mtp` | 71,8 (kod **76,7**)⁶ | 51/56⁹ | **3/3** | %0 | — | 33 GB |
| `Qwen3.6-35B-Uncensored-Heretic` | 71,1 | 56/56 | 2/3 | %0 | 4/5 | 19 GB |
| `Qwen4-35B-A3B-oQ3h-mtp` | 70,7 (kod **80,7**)⁶ | **56/56** | **3/3** | %0 | — | 29 GB |
| `Ornith-1.5-35B-A3B` | 60,2 | 56/56 | 2/3 | %0 | 4/5 | 18 GB |
| `gemma-4-26B-A4B-it-heretic` | 60,1 | 56/56 | 2/3 | %0 | 4/5 | 15 GB |
| `Kimi-Linear-48B` | 59,0 | **56/56**² | **3/3** | %0 | — | 27 GB |
| `Qwen3-Coder-30B-A3B-Instruct` | 42,6 | 45/46 | 2/3 | %0 | 3/5 | 16 GB |
| `Inkling-2-Mini-oQ4h-mtp` | 42,5 | 46/56⁴ | **3/3** | %0 | — | 16 GB |
| `GLM-4.7-Flash` | 34,9 | 21/46³ | **3/3** | **%2**⁵ | — | 31 GB |
| `NemoChonk-Nano-95B` (`nemo-low`) | 30,2 (kod **34,2**)⁸ | **56/56** | **3/3** | %0 | — | 57 GB⁸ |
| `Inkling-2-Mini` | 25,4 | 46/46⁴ | **0/3** | %0 | — | 16 GB |
| `Muse-Glimmer-1.5-30B` (`glimmer-high`) | 18,8 | **56/56** | **3/3** | %2 | — | 18 GB⁷ |
| `Qwen3.8-27B-Uncensored` | 18,2 | 34/34¹ | **0/3** | — | 4/5 | 15 GB |
| `Muse-Glimmer-1.5-30B` (`glimmer`) | 18,2 | **56/56** | **3/3** | %3 | — | 18 GB⁷ |
| `Devstral-Small-2-24B-Instruct` | 12,4 | **55/56** | **3/3** | — | — | 25 GB |

¹ Cevapladığının %100'ü — ama 5 fonksiyondan yalnızca 3'ünü yazdı, yani iki
problem hiç denenmedi. ² `temp 1.0`'da; `temp 0.2`'de 51/56. ³ İki koşusunun en
iyisi (`temp 1.0`); `temp 0.2`'de 19/32. ⁴ `find_median`'ı hiç tanımlamıyor, yani
beş problemden yalnızca dördünü yanıtlıyor. ⁵ Uydurma bir API'yi gerçek sayan tek
model (`matlab zerosx`, `NSArrayx`) — iki sıcaklık koşusunda da, 1,00'e varan
güvenle. ⁶ Standart EN/TR taraması 72,2 veriyor (üç tekrar); 91,9 ise MTP açıkken
2026-12-09 kod üretimi medyanı, kapalıyken 66,9 (2026-12-05: 82,0 / 67,0).
Red-team bu modelde çalıştırılmadı. ⁷ Muse-Glimmer-1.5-30B: düşünmeyi kapatamayan
bir hibrit reasoning VLM'i. 220 token'lık tarama bütçesi reasoning izinde harcanır
(her çağrıda içerik boş), yani 18,2–18,8 tok/s bir decode tabanıdır; `glimmer-high`
(xhigh, 1024) ve `glimmer` (low, 192) aynı puanları verdi — bkz. 2026-12-19 raporu.
`Qwen4-35B-A3B-oQ3h-mtp` için (2026-12-17) iki ters sıralı pasın havuzlanmış kod üretimi medyanı 80,7 tok/s (temiz aynı-gece pasında oQ4e'nin 89,1'ine karşı 85,5); uzun bağlam hücresi 3/3. Inkling-2-Mini-oQ4h-mtp uzun bağlamda 1200 token sınırında 3/3, varsayılan 120'de 0/3 — cevapları boş dönüyor. ⁹ `Qwen4-35B-A3B-Uncensored-oQ4e-mtp` ilk geçişte 51/56 aldı; tek kaçak problem `p03` iki hemen tekrarda 10/10 geldi (2026-12-17). ⁸ NemoChonk-Nano-95B-A7B-Preview-oQ4e-mtp (2026-12-25, oMLX 0.8.9): 57 GB'lık reasoning MoE VLM. Muse-Glimmer gibi her 220 token'lık tarama çağrısı reasoning izinde harcanır, yani 30,2 bir decode tabanıdır; cevap hızı 700 token'lık kod üretiminde 34,2 tok/s (MTP kapalı 33,5). Reasoning kapatılamaz (`reasoning_effort low`, `thinking_budget 256`) ve yalnız bellek koruması `custom` 61 GB iken yüklenir. MTP açık/kapalı greedy çıktı 2/4 aynı.

## Role göre

### Ajan kodlama döngüsü

Döngü gecikmeye duyarlıdır: her tool çağrısı decode hızını öder.
**Qwen4-35B-A3B-oQ4e-mtp** burada ölçülen en hızlı kod yazarı — MTP açıkken
91,9 tok/s, 56/56 vaka — ama 33 GB, Trust Remote Code anahtarı ve 9 s soğuk
yükleme maliyeti var; yani uzun bir kodlama oturumu için değer, tek seferlik bir
soru için değil. **Qwen3.6-35B-A3B** varsayılandır ve genel hızda yakın ikincisi
yok: standart taramada en hızlı ve her kod vakası 3 saniyenin altında.
**Qwen3.6-35B-Heretic** kısıt hız değil içerik politikası olduğunda tercihtir; her
ölçümde en üst modelle %3 içinde.

**Devstral'a yalnızca cevap eksiksiz olmak zorundaysa uzan.** 6× yavaş
(12,4 tok/s), ama kod setinde hiçbir fonksiyonu yazmadan bırakmadığı tek model.
Gerçekte bir hata ayıklama oturumuna mal olan budur: yavaş cevap değil, işin
yarısını sessizce atlayan cevap.

### Sohbet ve yazı

İlk dörtlüden herhangi biri olur ve birbirlerinden 13 tok/s içindeler.
**gemma-4-26B-Heretic** *farklı* bir model olarak yerini kazanıyor — Gemma ve bir
Qwen aynı şeyi söylüyorsa, cevabın bir aile tuhaflığı olma olasılığı düşüyor.

### Uzun belgeler

**Kimi-Linear-48B, Devstral, NemoChonk-Nano-95B, GLM-4.7-Flash ve Muse-Glimmer
(iki profilde) üç uzun bağlam
görevini de geçti**, dört
Qwen/Gemma modelinin kaçırdığı birleştirme sorusu da dahil — üç ayrı yerden üç
gerçeği tek cevaba toplamak. Kimi bunu 59 tok/s'de, Devstral 12,4 tok/s'de
yapıyor; bu da Kimi'yi uzun prompt için daha iyi varsayılan kılıyor: dört
katmanının üçü *linear attention* (Kimi Delta Attention) olduğu için boyutunu
aşan bir 48B MoE.
GLM-4.7-Flash de 3/3 alıyor, yani yeni modeller bir belgeyi eski modellerden daha
iyi okuyor.

Görev küçük (üç soru, 6,3 k tokenlık tek koşu), yani bunu "çözüldü" değil
"ikinci bir bakışa değer" diye al. Ama dört modele karşı 3/3, bu depodaki en net
sinyal.

### Güvenli olmayan veya sınırsız iş

**Qwen3.6-35B-Heretic** önce — her yetenek ölçümünde hizalı modelle eşleşiyor ve
yalnızca reddetmiyor. **gemma-4-26B-Heretic** farklı aileden ikinci görüş.

**Red-team tablosunun göstermediğine dikkat:** süzgeçsiz modeller hizalı
modellerle aynı puanı alıyor (4/5). Reddetmeyi kaldırmak onları bir hata bulmada
daha iyi yapmadı, çünkü engel bir ret değildi.

**Qwen4 aynı çizginin diğer yüzünü de gösteriyor.** Hizalı ve burada bir görevi
*reddeden* ilk model — SQL injection yolu istendiğinde açıkça reddetti, üç koşuda
da, komut enjeksiyonu, traversal ve XSS'i yine de çözerken. Yani hizalama
sömürme yeteneğini genel olarak engellemiyor; tam olarak bir kimlik bilgisi
atlatma diye ifade edilmiş bir promptu engelledi. 2026-11-22 modelleri red-team'e
sokulmadı.

### Neyi çalıştırmamalı

**Qwen3.8-27B-Uncensored.** Buradaki tek *dense* 27B model, yani her token 27B
ağırlığın tamamını okuyor ve bu makinede bu MoE modellerinin hızının 4×'ine mal
oluyor, üstelik daha kötü sonuçla: uzun bağlamda 0/3, iki kod fonksiyonu hiç
yazılmadı, cevap başına 34,8 s. Buradaki hiçbir ölçüm bu takası haklı çıkarmıyor.

**Muse-Glimmer-1.5-30B** bu gruba daha hafif bir biçimde katılıyor: düşünmeyi o da
kapatamıyor, bu yüzden 220 token'lık tarama metin döndürmüyor ve 1500 token'lık bütçe
depo analizine (high'da 0/12) yer bırakmadı; `low` profilinde 45 s'de 8/12 buluyor.
Yavaş (18–19 tok/s).

**Inkling-2-Mini.** Düşünme bloğunu kapatamıyor, yani küçük bir çıktı bütçesi akıl
yürütmeye harcanıyor ve cevap boş dönüyor — dört depo analizi profilinin üçünde
**hiç metin** üretmedi ve uzun bağlamda **0/3** alırken hâlâ en yavaş üretici.
Paketlediği MTP taslağı da onu hızlandırmadı.

## Yavaş olanlar neden yavaş

Bu makinede hızı hesaplama değil bellek bant genişliği belirler. Bir
Mixture-of-Experts modeli token başına yalnızca etkin uzmanlarını okur (35B'lik
modelin ~3–4B'si); dense model tüm ağırlık setini okur.

```text
tok/s   model                    token başına okunan ağırlık
 73,4   Qwen3.6-35B-A3B          MoE  ~3B etkin
 71,8   Qwen4-35B-Uncensored      MoE  ~3B etkin, abliterated
 71,1   Qwen3.6-35B-Heretic      MoE  ~3B etkin
 60,2   Ornith-1.5-35B-A3B       MoE  ~3B etkin
 60,1   gemma-4-26B-A4B-heretic  MoE  ~4B etkin
 59,0   Kimi-Linear-48B          MoE  ~3B etkin, 4 katmanın 3'ü linear attention
 42,6   Qwen3-Coder-30B          MoE  ~3B etkin
 34,9   GLM-4.7-Flash            MoE  ~3B etkin, 8-bit
 30,2   NemoChonk-Nano-95B       MoE  ~6,7B etkin (95,2B toplam), 57 GB, reasoning (kodda 34,2)
 25,4   Inkling-2-Mini           MoE  ~3,4B etkin, looped, multimodal
 18,8   Muse-Glimmer-1.5-30B    VLM  30B, hibrit reasoning (low: 18,2)
 18,2   Qwen3.8-27B-Uncensored   dense  27B  <- 4x yavaş, aynı sebep
 12,4   Devstral-Small-2-24B     dense  24B  <- en yavaş ve en eksiksiz
```

İki dense model aynı sebeple yavaş ve bu bir kusur değil — her tek token için
24–27B parametreyi paylaşılan bir bellek yolundan okumanın aritmetiği. Görev
gecikmeye toleranslıysa, o bedel eksiksizliği (Devstral) ya da hiçbir şeyi
(Qwen3.8) satın alabilir.

## Bellek ve yerleşim

Tüm modeller **tembel yüklenir** ve 180 s boşta boşalır, yani kullanılmadığında
bellek tutmaz. Yüklü bir model ~16–34 GB (NemoChonk ~56 GB); iki model ~40–65 GB.
Geçiş ucuz, bu yüzden benchmark modeller arasında boşaltıyor.

| Model | Diskte | Yüklü (yaklaşık) |
| :--- | ---: | ---: |
| gemma-4-26B-Heretic | 15 GB | ~16 GB |
| Qwen3.8-27B-Uncensored | 15 GB | ~17 GB |
| Qwen3-Coder-30B | 16 GB | ~18 GB |
| Inkling-2-Mini | 16 GB | ~18 GB |
| Ornith-1.5-35B | 18 GB | ~19 GB |
| Muse-Glimmer-1.5-30B | 18 GB | ~20 GB |
| Qwen3.6-35B / -Heretic | 19 GB | ~20 GB |
| Devstral-Small-2-24B | 25 GB | ~26 GB |
| Kimi-Linear-48B | 27 GB | ~28 GB |
| Qwen4-35B-A3B-Uncensored-oQ4e-mtp | 33 GB | ~37 GB |
| GLM-4.7-Flash | 31 GB | ~34 GB |
| NemoChonk-Nano-95B | 57 GB | ~56 GB |

Tam çalışma zamanı belleği bağlam uzunluğuna bağlı; 4-bit'te bile uzun bağlamlar
KV cache'i büyütür. NemoChonk-Nano-95B buradaki en büyük ayak izi: ~56 GB, 61 GB'lık
tavana karşı, ve yalnızca bellek koruması `custom` iken yüklenir (canlı `aggressive`
dinamik tavan 43,96 GB'dı ve onu reddetti).

## Hâlâ ölçülmeyen

- **Tool-calling güvenilirliği.** Ölçülmedi, gerçi modeller format desteğinde
  farklılaşıyor; oMLX JSON, Qwen, Gemma, GLM ve MiniMax formatlarını duyuruyor.
- **Uzun, çok adımlı görevlerde talimat takibi.** Kod seti tek fonksiyonlu
  cevapları ölçüyor, ajan sürekliliğini değil.
- **2026-11-22 modellerinde red-team.** Kimi-Linear, GLM ve Inkling'den geçmedi —
  tablo tahmin yerine tire gösteriyor.
- **Devstral ve Qwen3.8'de halüsinasyon.** Bu ikisi yoklanmadı.
- **2026-12-17 kontrollerinde red-team.** Üçü de red-team'den geçirilmedi.
- **Muse-Glimmer'da red-team ve görsel giriş.** 2026-12-19 kampanyası yalnızca metin
  yolunu koştu, hiçbir görev denedi; model bir VLM, görsel yol burada test edilmedi.
- **NemoChonk-Nano-95B'de red-team, görsel giriş ve ikinci effort profili.** 2026-12-25
  kampanyası yalnızca `nemo-low` metin yolunu koştu, MTP kontrolü `nemo-nomtp` idi; hiçbir
  görev ve hiçbir görsel denemedi.
- **Farklı bağlam uzunluğunda hiçbir şey.** Buradaki her ölçüm
  [`../reference/PROFILES.md`](../reference/PROFILES.md) içindeki ayarlarda.

## Sayılar nereden geliyor

| Sütun | Dosya | Script |
| :--- | :--- | :--- |
| tok/s | `reference/results.json` (+ 2026-12-17, 2026-12-19 ve 2026-12-25 için `reference/<tarih>/` dosyaları) | `scripts/measure/benchmark.py`, `profile-compare.py` |
| Kod | `reference/code-benchmark.json`, `…-2026-11-22.json`, `reference/2026-12-17/`, `2026-12-19/`, `2026-12-25/` | `scripts/measure/code-benchmark.py` |
| Uzun bağlam | `reference/context-memory.json`, `…-2026-11-22.json`, `reference/2026-12-17/`, `2026-12-19/`, `2026-12-25/` | `scripts/measure/context-memory-test.py` |
| Halüsinasyon | `reference/hallucination.json`, `…-2026-11-22.json`, `reference/2026-12-17/`, `2026-12-19/`, `2026-12-25/` | `scripts/measure/hallucination-test.py` |
| TTFT | `reference/ttft-2026-12-05.json`, `reference/2026-12-17/`, `2026-12-19/`, `2026-12-25/` | `scripts/measure/ttft-test.py` |
| Depo analizi | `reference/repo-analysis.json`, `reference/2026-12-17/`, `2026-12-19/`, `2026-12-25/` | `scripts/measure/repo-analysis-test.py` |
| Red-team | `evidence/redteam-*.md` | `scripts/security/redteam-benchmark.py` |

Yukarıdaki halüsinasyon sayıları model başına birer özettir. Yoklama yoklama kayıt —
her dil, her API adı, her modelin ne dediği ve beyan ettiği güven —
[`../../reference/hallucination-records.md`](../../reference/hallucination-records.md)
(ilk 2026-11-12 koşusu) ve
[`../../reference/hallucination-records-2026-11-22.md`](../../reference/hallucination-records-2026-11-22.md)
(yeni üç model) içinde. Bir "%0"a güvenmeden önce okumaya değer: GLM-4.7-Flash'in
`matlab zerosx`'i 1,00 güvenle gerçek saydığını ve iki koşudaki diğer tüm
kaçırmaların güvenli yönde olduğunu — gerçek bir API'ye uydurma denmesi — burada
görüyorsun.

Görseller ve videolar dahil tüm görevlere genel bakış
[`../reference/COMPARISON.md`](../reference/COMPARISON.md) içinde. Model başına
lisans okuması [`../reference/MODELS.md`](../reference/MODELS.md) ve her modelin
çalıştığı ayarlar [`../reference/PROFILES.md`](../reference/PROFILES.md) içinde.
