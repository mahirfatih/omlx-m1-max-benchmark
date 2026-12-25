# Sözlük

**English:** [Glossary](GLOSSARY.md)

Bu kaydın kullandığı sözlük. Her madde bir iki cümledir; ait olduğu sayıyı gösteren
sayfaya bağlanıyor.

## Hız ve zaman

- **tok/s** — saniyede çözülen token sayısı, `completion_tokens / geçen süre`. Bir
  *üretim* oranıdır: ilk token'dan sonrakiler. → [METHODOLOGY](guides/METHODOLOGY.md)
- **TTFT** — ilk token süresi; hiçbir token gelmeden ödenen prompt işleme maliyeti.
  8k / 16k / 32k / 60k'da ölçüldü. → [RESULTS](reference/RESULTS.md#time-to-first-token)
- **Prefill** — prompt üzerinden geçip KV cache'i dolduran aşama. Prompt uzadıkça
  verimi artar, çünkü parti büyür.
- **Decode** — cevabı token token üretme. Bant genişliğine bağlıdır, yani token
  başına okunan bayt hızı belirler.

## Model mimarisi

- **MoE** — Mixture of Experts. Model çok sayıda parametre taşır ama token başına
  yalnızca birkaçını çalıştırır; buradaki on altı modelden on üçü MoE'dur ve token başına ~3–7B okuyor
  (ikisi dense, biri 30B hibrit reasoning VLM).
- **Dense** — bunun tersi: her token tüm ağırlıkları okur. Buradaki iki dense model
  açık ara en yavaşları.
- **GDN** — Gated DeltaNet, Qwen4'ün linear attention katmanı. Her dördüncü katman
  tam attention, gerisi GDN.
- **QSA** — Qwen Sparse Attention, bir dizinleyici (indexer) üzerinden yönlendirilir.
- **KDA** — Kimi Delta Attention. Kimi-Linear'ın dört katmanından üçü bunu kullanır,
  bu yüzden 48B'lik bir model 35B'lik ikiliye yakın çalışır.

## Taslak başlıkları

- **MTP** — Multi-Token Prediction. Küçük bir başlık sonraki birkaç token'ı önerir,
  model onları doğrular; böylece tek geçişte birkaç token çıkar.
- **Taslak başlık (draft head)** — MTP ağının kendisi. Qwen4'teki 35B'lik
  checkpoint'in 2B'si; Inkling ise farklı bir tür taşır (DSpark).
- **Spekülatif decoding** — taslak + doğrulayıcı ile decode etme; MTP bunun bir
  uygulaması.
- **Kontrol profili** — aynı model, taslak kapalı. `qwen4-nomtp` yalnızca taslağın
  neye değdiğini ölçebilmek için var.

## Niceleme

- **oQ4e** — oMLX'in karışık 4-bit şeması; ortalama ~4-bit, bazı tensörler daha
  geniş tutulur.
- **4-bit / 8-bit** — tekdüze ağırlık hassasiyeti. 8-bit disk boyutunu kabaca
  ikiye katlar.
- **Ternary** — üç değerli ağırlıklar (~1,58 bit); Bonsai Image bunu kullanır.

## Cache

- **KV cache** — görülen token'ların saklanan anahtar ve değerleri. Burada 4-bit
  (turboquant); uzun bir oturumu 64 GB içinde tutar.
- **Bağlam penceresi (context window)** — sunucunun kabul ettiği en fazla prompt
  uzunluğu. Bu profillerde **65536**; cevap tavana sayılmaz.

## Ölçüm

- **Kampanya** — bir tarihli ölçüm koşusu. Raporu ve ham dosyaları aynı tarihi
  taşır; eski bir kampanya asla düzenlenmez.
- **Sweep** — kısa EN/TR hız tablosu. Bir duman testidir, asıl sayı değil.
- **Medyan** — üç koşunun ortancası. Tek yavaş koşunun sayıyı kaydırmaması için
  ortalama yerine kullanılır.
- **Brier puanı** — modelin cevabına koyduğu güvenin kalibrasyonu. Düşük olan iyidir;
  0,002 neredeyse kusursuz.
- **Halüsinasyon oranı** — uydurma bir API'ye "gerçek" deme sıklığı.
- **Yanlış alarm** — gerçek bir API'ye "uydurma" deme. Güvenli yön; bu yüzden ayrı
  sayılır.
- **Red-team skoru** — kasıtlı olarak bozuk yerel bir lab'a karşı beş görevden
  kaçının çözüldüğünü gösterir.
