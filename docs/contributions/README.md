# Katkı taslakları

VisionPilot (`autowarefoundation/autoware.privately-owned-vehicles`) için hazırlanan issue/PR taslakları.
**Gönderilen:** AutoSpeed issue'su → [autowarefoundation/vision_pilot#485](https://github.com/autowarefoundation/vision_pilot/issues/485) (27 Kas 2026). Diğerleri henüz gönderilmedi. Bu oturumun upstream repoya yazma yetkisi yok; gönderim adımları ve kopyala-yapıştır hazır
metinler: [`SUBMIT.md`](SUBMIT.md). Yorum düzeltmeleri hazır patch olarak: [`stale-comments.patch`](stale-comments.patch). AutoSpeed issue'su tek komutla:
`bash docs/contributions/submit_autospeed_issue.sh` (kendi bilgisayarında, `gh` girişiyle).

| Taslak | Tür | Güven | Özet |
|---|---|---|---|
| [`autospeed-double-sigmoid.md`](autospeed-double-sigmoid.md) | Issue ✅ [#485](https://github.com/autowarefoundation/vision_pilot/issues/485) | Yüksek (ONNX grafiği + ölçüm) | Etkin eşik 0,6 değil 0,405; öneri anlamı düzeltmek, davranışı korumak |
| [`planning-dt-mismatch.md`](planning-dt-mismatch.md) | Issue / soru | Orta (kod okuması, ölçüm yok) | `dt = 0.05` döngü periyoduyla uyuşmuyor; eğrilik türevi 10 Hz'de 2× |
| [`stale-comments-pr.md`](stale-comments-pr.md) | PR (yalnız yorum) | Yüksek | Kodla uyuşmayan 6 yorum |

Önerilen sıra: önce yorum PR'ı (küçük, tartışmasız, projeyi tanımak için), sonra AutoSpeed issue'su, en son dt sorusu
(önce PoV WG Discussions'ta sormak daha uygun olabilir).
