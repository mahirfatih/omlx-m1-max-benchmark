# oMLX Model Hız Testi (token akışı)

- **Tarih:** 2026-12-19 20:00
- **Donanım:** Apple M1 Max, 64 GB RAM
- **Sunucu:** oMLX (`127.0.0.1:8000`)
- **Yöntem:** Her model tek tek yüklendi; İngilizce ve Türkçe prompt, her dil **3 kez** çalıştırıldı. Hız = `completion_tokens / geçen süre` (tok/s). Önce model boşaltıldı, sonra ısındırma + ölçüm.
- **Ayarlar:** ctx 65536, temp 0.2, max_tokens 220, thinking kapalı, KV 4-bit

## Sıralama (en hızlıdan en yavaşa)

| # | Model | Profil | EN tok/s | TR tok/s | Ortalama tok/s | Yükleme (s) |
|---|---|---|---|---|---|---|
| 1 | `Muse-Glimmer-1.5-30B-MLX-4bit` | `glimmer-high` | 18.8 | 18.8 | **18.8** | 0.6 |

## Notlar

- Yükleme süresi ilk isteğe dahildir (model RAM'e alınır); tok/s ölçümü ısınmış modelle yapılmıştır.
- Değerler bu makinede, bu promptlarla alınmıştır; farklı prompt/uzunlukta değişebilir.
- Profiller: `qwen3` (kod, max_tokens 4096), `qwen36-heretic` (2048), `gemma4-heretic` (2048).
