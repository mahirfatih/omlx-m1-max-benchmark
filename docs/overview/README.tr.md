# `docs/overview/` — ne ölçüldü

Benchmark'ın tek sayfası ve sayıları okumak için gereken arka plan.

- [`README.md`](README.md) — makine, yöntem, asıl sonuç.
- [`BACKGROUND.md`](BACKGROUND.md) — oMLX nedir ve ölçümler neden böyle görünüyor?

## Tek paragraflık hâli

On altı yerel LLM — sekiz 4-bit MLX build'i, iki 8-bit ve altı oQ karışık
hassasiyette — [oMLX](https://omlx.ai) **0.8.5** (2026-11-22 kampanyası için 0.8.2,
2026-11-11 için 0.7.3) ile ve 2026-12-16'da **0.8.6rc2** üzerinde yeniden
denetlendi (2026-12-17 kampanyası da rc2 üzerinde koştu; 2026-12-19 Muse-Glimmer
kampanyası **0.8.7**, 2026-12-25 NemoChonk kampanyası **0.8.9** üzerinde). **Apple M1 Max**, **64 GB**
birleşik bellek ve **macOS 27.2.1** (2026-12-17 ve 2026-12-19 kampanyaları için 27.3) üzerinde
servis edildi. Her model boşaltıldı, istek üzerine yüklendi ve ısındırıldı;
sonra aynı İngilizce ve Türkçe prompt iki kez soruldu. Hız `completion_tokens /
geçen süre` olarak hesaplandı. Standart taramada en hızlı model **Qwen3.6-35B-A3B** idi (**73,4 tok/s** ortalama);
**Qwen4-35B-A3B-oQ4e-mtp** kodu daha da hızlı yazıyor (**91,9 tok/s**, MTP açık,
2026-12-09'da yeniden ölçüldü), en yavaşı **Devstral-Small-2**
(**12,4 tok/s**). Muse-Glimmer-1.5-30B (2026-12-19) aynı yavaş bantta: **18,2–18,8 tok/s**
ve 220 token'lık taraması cevap yerine reasoning izinde harcanıyor; NemoChonk-Nano-95B (2026-12-25) 57 GB'lık bir reasoning MoE ve **30,2 tok/s** (kodda 34,2) — yüklenmek için bellek korumasının yükseltilmesi gerekti. Tüm sayılar [`../reference/RESULTS.md`](../reference/RESULTS.md)
içinde.

## Bu neden var

Depoyu iki soru hareket ettiriyor:

1. **Tek bir Apple M1 Max, 35B sınıfı bir MoE modelde, ayarlı bir sunucuyla
   gerçekte ne kadar hızlı?** Asıl cevap — hızlı MoE modeller için ~60–73 tok/s —
   yerel ajan kodlamayı bu donanımda pratik kılan şey.
2. **Yerel kurulu modellerden hangileri süzgeçsiz, hangi yöntemle?**
   Birkaçı abliterated ("heretic") build. Depo bu sınıflandırmayı kaynak
   kanıtıyla [`../reference/MODELS.md`](../reference/MODELS.md) içinde belgeliyor.

## Bu ne değil

- **Model kalitesi sıralaması değil.** Hız, akıl yürütme, kodlama ya da talimat
  takibi kalitesi hakkında hiçbir şey söylemez.
- **Bulut API'leri ya da başka donanımlarla karşılaştırma değil.** Her sayı tek
  makine, tek sunucu sürümü, tek prompt çifti.
- **Başka Apple yongaları için ayar rehberi değil.** M1 Max ~400 GB/s bellek bant
  genişliğine sahip; M3 Ultra bunun katlarıdır, yani göreli sıralama korunabilir
  ama mutlak sayılar korunmaz.
