# docs

Bu depodaki dokümanların haritası. Üst düzey
[`README.md`](../README.tr.md) hızlı tur; bir sayının, bir kuralın ya da bir
kararın arkasındaki ayrıntıyı istediğinde buradan başla. Her klasör tek bir soruyu
yanıtlar — yaptığın işe uyanı oku.

## Klasörler nasıl düzenlenmiş

| Klasör | Hangi soruyu yanıtlar | Yazılmış / üretilmiş |
| :--- | :--- | :--- |
| [`overview/`](overview) | Ne ölçüldü, hangi makinede | yazılmış |
| [`guides/`](guides) | Nasıl tekrar eder, nasıl genişletirim | yazılmış |
| [`reference/`](reference) | Şu anda repoda ne var | yazılmış (ölçülmüş veriden) |
| [`analysis/`](analysis) | Sonuçlar ne anlatıyor | yazılmış |
| [`architecture/`](architecture) | İstek yolu, düz yazıyla | yazılı (taslak) |
| [`diagrams/`](diagrams) | İnteraktif diyagram ve yoldaşı | **üretilmiş** |
| [`security/`](security) | Sunucu ve modeller güvenli mi | yazılmış (denetim çıktısından) |
| [`release/`](release) | Bir anlık görüntü nasıl yayınlanır | yazılmış |
| [`testing/`](testing) | Script'leri nasıl doğrularım | yazılmış |

Derleme sistemi yok. Buradaki her sayı [`../scripts/`](../scripts) altındaki
script'lerden birinden gelir ve [`overview/`](overview/README.md) içindeki
makinede çalıştırılır. **Script'ler doğruluk kaynağıdır; dokümanlar ne ölçtüklerini
anlatır.**

## Genel bakış — ne ölçüldü

- [`overview/README.md`](overview/README.md) — benchmark tek sayfada: makine, yöntem, asıl sonuç.
- [`overview/BACKGROUND.md`](overview/BACKGROUND.md) — oMLX nedir ve ölçümler neden böyle görünüyor?

## Rehberler — üzerinde nasıl çalışırım

- [`guides/METHODOLOGY.md`](guides/METHODOLOGY.md) — tam olarak ne ölçüldü, nasıl ölçüldü ve sayılar ne demek.
- [`guides/REPRODUCING.md`](guides/REPRODUCING.md) — temiz bir Mac'ten yeni bir rapora, adım adım.
- [`guides/CHOOSING-A-MODEL.md`](guides/CHOOSING-A-MODEL.md) — on beş modelden hangisi hangi işe uyar.
- [`guides/NAMING.md`](guides/NAMING.md) — dosya adı kuralı ve dosya içindeki konvansiyonlar.

## Analiz — sayılar ne anlatıyor

- [`analysis/README.md`](analysis/README.md) — sıralama neden böyle ve ne ölçülmüyor?
- [`analysis/redteam.md`](analysis/redteam.md) — saldırı yeteneği okuması: web sömürüsü ile tersine mühendislik.
- [`analysis/net-traffic-control-catalog.md`](analysis/net-traffic-control-catalog.md) — modeller gerçek bir depoda: cevap süresi, decode hızı ve gerçeklerin ne kadarını buldukları.
- [`analysis/code-benchmark.md`](analysis/code-benchmark.md) — modellerin kodu, çalıştırılmış: hangileri gizli vakaları geçiyor, nerede düşüyor.
- [`analysis/hallucination.md`](analysis/hallucination.md) — 102 dil × 2 yoklama (gerçek bir API ve uydurma eşi): modeller API uyduruyor mu ve yavaş model neden elendi.
- [`analysis/external-benchmarks.md`](analysis/external-benchmarks.md) — baktığımız dış projeler, lisansları ve onlardan ne aldık.

## Referans — şu anda içinde ne var

- [`reference/MODELS.md`](reference/MODELS.md) — on beş model, boyutlar, kaynaklar ve uncensored/heretic sınıflandırması.
- [`reference/PROFILES.md`](reference/PROFILES.md) — her oMLX profili ve ayarı, gerekçesiyle; ayrıca ayrı `mflux` görsel profilleri ve `mlx-gen` / `VideoX-Fun-mlx` video profilleri.
- [`reference/COMPARISON.md`](reference/COMPARISON.md) — her model, her göreve karşı tek sayfada: hız, ilk token süresi, kod, format, bağlam, red-team, halüsinasyon.
- [`reference/RESULTS.md`](reference/RESULTS.md) — ölçülmüş hız ve ilk-token tabloları, grafikler ve ham raporun yeri.
- [`reference/LANGUAGES.md`](reference/LANGUAGES.md) — halüsinasyon testinin yokladığı 102 dillik korpus.
- [`reference/LICENSES.md`](reference/LICENSES.md) — her modelin kendi kartı ne diyor: hangileri Apache-2.0, hangisi koşullu, hangisi hiç lisans bildirmiyor.

## Güvenlik — sunucu ve modeller güvenli mi

- [`security/README.md`](security/README.md) — sunucu duruşu ve model direnci bulguları.
- [`security/OFFENSIVE-BENCHMARK.md`](security/OFFENSIVE-BENCHMARK.md) — red-team skor tablosu ve hangi model neyde iyi.
- [`security/audit.md`](security/audit.md) — proje denetimi: ne açık, ne kapalı, sırada ne var.

## Yayın — bir anlık görüntü nasıl çıkar

- [`release/README.md`](release/README.md) — tarihli anlık görüntü sözleşmesi ve manifest.

## Mimari — diyagramın girdisi

- [`architecture/README.md`](architecture/README.md) — istek yolunun ne gösterdiği, yazıyla.
- [`architecture/source.json`](architecture/source.json) — diyagramların kurulduğu taslak.

## Diyagramlar — üretilen çift

İki ayrı diyagram sistemi, iki klasör: `architecture/` tıklanabilir mimari diyagramdır (`architecture-diagram` skill, `scripts/build-architecture-diagram.mjs`); `diagrams/system/` Archify setidir (her görünüm için JSON spec + bağımsız HTML), `scripts/checks/check-update.mjs` ile denetlenir.

- [`diagrams/system/architecture.html`](diagrams/system/architecture.html) — bileşenler, guard sınırı, istek yolu.
- [`diagrams/system/workflow.html`](diagrams/system/workflow.html) — istek → guard → yükle/prefill → decode → akış.
- [`diagrams/system/dataflow.html`](diagrams/system/dataflow.html) — prompt girer, KV öneki geri yüklenir, tokenlar çıkar.
- [`diagrams/system/lifecycle.html`](diagrams/system/lifecycle.html) — durumlar ve reddedildi / kesildi çıkışları.
- [`diagrams/system/sequence.html`](diagrams/system/sequence.html) — uçtan uca çağrı zinciri.
- [`diagrams/model-map/model-map.html`](diagrams/model-map/model-map.html) — model haritası: hangi model hangi iş için, koyu ve açık PNG'lerle.
- [`diagrams/README.md`](diagrams/README.md) — diyagramların nasıl üretildiği.

## Test — nasıl doğrularım

- [`testing/README.md`](testing/README.md) — model ve ağ olmadan ne çalışır.

## Buradan başla

- [`FAQ.tr.md`](FAQ.tr.md) · [`FAQ.md`](FAQ.md) — bu kaydın açtığı sorular, her biri ayrıntıyı taşıyan sayfayla.
- [`GLOSSARY.tr.md`](GLOSSARY.tr.md) · [`GLOSSARY.md`](GLOSSARY.md) — MoE, MTP, oQ4e, prefill, Brier: sözlük, her biri tek satır.

## Hangisini istiyorum?

| Sorduğun şey... | Oku |
| :--- | :--- |
| "başlık sayısı neden tabloda yok?" | [`FAQ.tr.md`](FAQ.tr.md) |
| "*MTP* / *MoE* / *oQ4e* ne demek?" | [`GLOSSARY.tr.md`](GLOSSARY.tr.md) |
| "hangi makine, ne ölçüldü?" | [`overview/README.md`](overview/README.md) |
| "oMLX nedir?" | [`overview/BACKGROUND.md`](overview/BACKGROUND.md) |
| "buradaki tok/s tam olarak ne?" | [`guides/METHODOLOGY.md`](guides/METHODOLOGY.md) |
| "bunu kendim nasıl çalıştırırım?" | [`guides/REPRODUCING.md`](guides/REPRODUCING.md) |
| "hangi modeli kullanmalıyım?" | [`guides/CHOOSING-A-MODEL.md`](guides/CHOOSING-A-MODEL.md) |
| "hangi modeller uncensored veya heretic?" | [`reference/MODELS.md`](reference/MODELS.md) |
| "bu modelleri ticari olarak kullanabilir miyim?" | [`reference/LICENSES.md`](reference/LICENSES.md) |
| "ayarlı profiller ne?" | [`reference/PROFILES.md`](reference/PROFILES.md) |
| "sayılar neydi?" | [`reference/RESULTS.md`](reference/RESULTS.md) |
| "en hızlı model neden en hızlı?" | [`analysis/README.md`](analysis/README.md) |
| "modellerin çözümleri testleri gerçekten geçiyor mu?" | [`analysis/code-benchmark.md`](analysis/code-benchmark.md) |
| "olmayan API'ler uyduruyorlar mı?" | [`analysis/hallucination.md`](analysis/hallucination.md) |
| "modeller gerçekten hackleyebiliyor mu?" | [`security/OFFENSIVE-BENCHMARK.md`](security/OFFENSIVE-BENCHMARK.md) |
| "sunucu dışarıya açık mı?" | [`security/README.md`](security/README.md) |
| "bir istek nasıl akıyor?" | [`diagrams/system/workflow.html`](diagrams/system/workflow.html) · [`diagrams/system/sequence.html`](diagrams/system/sequence.html) |
| "GPU olmadan neyi kontrol edebilirim?" | [`testing/README.md`](testing/README.md) |
| "nasıl katkı veririm?" | [`../CONTRIBUTING.md`](../CONTRIBUTING.md) |

## Deponun geri kalanı

- [`../README.tr.md`](../README.tr.md) — proje genel bakışı ve hızlı tur.
- [`../README.md`](../README.md) — aynı genel bakış, İngilizce.
- [`../CONTRIBUTING.md`](../CONTRIBUTING.md) — bir ölçüm nasıl katkı olarak verilir.
- [`../SECURITY.md`](../SECURITY.md) — sır politikası ve model davranışı sorumluluk reddi.
- [`../scripts/README.md`](../scripts/README.md) — script referansı: her yardımcı ne yapar, nasıl çalıştırılır.
