# SSS

**English:** [FAQ](FAQ.md)

Bu kaydın açtığı sorulara kısa cevaplar; her biri ayrıntıyı taşıyan sayfaya
bağlanıyor. Burada commit edilmiş bir koşu dosyasıyla yanıtlanamayan bir soru
yok — olsaydı bu sayfaya girmezdi.

## Başlık 91,9 tok/s verirken tablolar neden 72'yi gösteriyor?

Farklı şeyleri ölçüyorlar. **91,9**, `qwen4-mtp`'nin ürettiği 400 token kodun
üç koşunun medyanı. **72** ise EN/TR taraması: ~220 tokenlık iki cevap; orada
geçen sürenin çoğu yükleme ve zamanlama, decode değil. Qwen4'ün tarama satırı
Qwen3.6-35B'nin 1,2 tok/s gerisinde — koşunun çözebileceğinden küçük bir fark.
Alıntılanacak sayı kod üretimi olanıdır.
→ [RESULTS](reference/RESULTS.md#throughput)

## Modeller gerçekten MTP kullanıyor mu, kullandıklarını söylediği şeyi değiştiriyor mu?

Evet ve hayır. Qwen4 2B'lik bir MTP taslak başlığı taşıyor; açıkken kod üretimi
**91,9 tok/s**, kapalıyken **66,9**. Çıktı değişmiyor: greedy decoding'de dört
prompt bayt bayt aynı metni ve aynı token sayısını veriyor.
`scripts/measure/mtp-identity-test.py` bu kontrolü yeniden çalıştırır ve bir
prompt farklıysa sıfırdan farklı çıkış koduyla biter.
→ [METHODOLOGY](guides/METHODOLOGY.md), [2026-12-09 raporu](../benchmarks/2026-12-09-m1max.md)

## Yalnızca 0,51 GB değiştiyse checkpoint neden 14,95 GB yeniden indirildi?

Çünkü MTP tensörleri üç adet ~5 GB'lık shard'a dağılmış ve Hugging Face dosyaları
bütün olarak indiriyor. **76 MTP tensörünün tamamı** değişti; mimari, tensör
sayısı, boyutlar ve MTP dışı her bayt değişmedi; checkpoint iki revizyonda da
**35.220.304.949 bayt**.
→ [MODELS](reference/MODELS.md), [2026-12-09 raporu](../benchmarks/2026-12-09-m1max.md)

## Neden 100k tokenlık prompt gönderemiyorum?

`max_context_window` **65536**. Daha büyük prompt doğrudan reddediliyor
(`Prompt is too long: 67568 tokens > 65536 maximum context length`); 66 012
zaten sınırın üstünde. Tavana yalnızca prompt sayılıyor — cevap sayılmıyor.
→ [RESULTS](reference/RESULTS.md), [PROFILES](reference/PROFILES.md#long-prompts--context-shrink)

## On altı modelden onu neden diskte yok?

Altısı daha önceki kampanyalarda ölçüldü ve yer açmak için silindi; üçü
(Qwen4 oQ3h, Inkling oQ4h ve Qwen4-Uncensored) 2026-12-17 kampanyasının hemen
ardından, Muse-Glimmer ise 2026-12-19 kampanyasından sonra silindi.
Sayılar, koşu dosyaları, transkriptler ve hash'ler hâlâ commit'li — bir modelin
diskten ayrılması kaydı değiştirmez.
→ [MODELS](reference/MODELS.md)

## Qwen4 neden Trust Remote Code ister?

Tokenizer'ı ve sohbet biçimlendirmesi model deposunda Python olarak geliyor
(`tokenization_qwen4.py`, `encoding_qwen4.py`, `qwen4_detector.py`). Anahtar
yükleyicinin bu kodu sunucunun kendi yetkileriyle çalıştırmasını sağlar; bu
yüzden model bazlıdır ve diğer her yerde bilinçli olarak kapalıdır. Soğuk yükleme
iki durumda da aynı ölçüldü (9,0 s).
→ [PROFILES](reference/PROFILES.md#trust-remote-code--what-the-switch-actually-does)

## Sayılar Context Shrink veya Plan Lock açıkken mi alındı?

Hayır. Her ölçüm yalın oMLX API'sine karşı, aynı anda tek istek ile, yolda hiçbir
MCP sunucusu olmadan çalıştı. Hiçbir prompt kırpılmadı, hiçbir tool çağrısı
sıraya sokulmadı. İki araç da bu modelleri *kullanmak* için öneriler; hiçbir sayı
onlara bağlı değil.
→ [METHODOLOGY](guides/METHODOLOGY.md#what-was-not-running)

## Tablo 56/56 derken Qwen4 neden bir yerde 55/56 görünüyor?

2026-12-09'da MTP açık profil ilk geçişte 55/56 aldı (`p05` 11/12), hemen
ardından iki tekrarda 12/12; MTP kapalı kontrolü ise ilk geçişte 56/56'ydı.
Kaçırma tekrarlanmadığı için satır 56/56 kalıyor ve olay **kararsız (flaky)**
olarak kayıtlı.
→ [COMPARISON](reference/COMPARISON.md)

## Bir model neden diğerlerinden çok daha yavaş?

`Devstral-Small-2` (12,4 tok/s) ve `Qwen3.8-27B` (18,2) buradaki tek **dense**
modeller: her token tüm ağırlıklarını okuyor. Kalanlar Mixture-of-Experts ve token
başına ~3–7B okuyor, yani decode kabaca bant genişliği ÷ token başına okunan bayt.
`NemoChonk-Nano-95B` (30,2 tok/s) token başına ~6,7B okuyan 95B'lik bir MoE; iki
reasoning modeli de düşük duruyor, çünkü tarama bütçeleri düşünmede harcanıyor.
→ [analysis/README](analysis/README.md)

## Bu sayıları tekrar edebilir miyim?

Evet. Makine, profiller, promptlar ve komutlar hepsi commit'li; kapı
`./test/test.sh` model ve ağ olmadan 21 kontrol çalıştırıyor.
→ [REPRODUCING](guides/REPRODUCING.md)

## *Ölçülmeyen* ne?

Düz metindeki cevap kalitesi, tool-calling güvenilirliği ve gerçek bulmanın
ötesinde uzun bağlam akıl yürütmesi. İlk token süresi bu listedeydi, artık
değil.
→ [analysis/README](analysis/README.md#what-is-not-measured)
