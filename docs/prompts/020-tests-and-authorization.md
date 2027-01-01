# PDD-020 — Testler ve Yetki Senaryoları

## 1. Prompt kimliği

- Prompt ID: PDD-020
- Prompt sürümü: 1.0.0
- Modül: TEST, AUTHZ
- Ekranlar: —
- Önceki adımlar: PDD-006 – PDD-019 (modül testleri), PDD-007 (Security Rules)

## 2. Amaç ve kapsam

Modül adımlarında yazılan otomatik ve manuel testleri tek bir test raporunda topla. Rol bazlı
ekran erişimini tüm roller için otomatik teste bağla. Backend yetkilendirmesini Rules Playground
senaryolarıyla doğrula ve her iş kuralını (BR-01 – BR-15) backend kuralına ve testlere eşle.

## 3. Çıktılar

- `test/authorization_matrix_test.dart`: 6 rol için genel, yönetim ve hesap menülerinin tam listesi;
  her menü elemanının ekranı olduğu; menüdeki yetki kodlarının tanımlı olduğu.
- `docs/07-test-report.md`: yöntem, otomatik test envanteri, manuel test özeti, Security Rules
  senaryoları, iş kuralı izlenebilirliği, bilinen sınırlamalar.
- `docs/06-authentication-authorization.md` §6: test tablosu test raporuna taşındı (tek kaynak).

## 4. Kurallar

- Beklenen menü listeleri docs/06 §2'deki varsayılan matristen türetilir; matris değişirse test de güncellenir.
- Rules Playground senaryoları en az bir "izin verilir" durumu içerir (yanlış pozitifleri ayırt etmek için).
- Test raporundaki sayılar prompt dosyalarındaki test tablolarıyla tutarlı tutulur.

## 5. Test senaryoları

| No | Senaryo | Tür | Sonuç |
|---|---|---|---|
| T-RBAC-01 | Admin yalnızca yetkili olduğu ekranları görür | Birim testi | ✅ |
| T-RBAC-02 | Festival Direktörü yalnızca yetkili olduğu ekranları görür | Birim testi | ✅ |
| T-RBAC-03 | Ön Eleme Görevlisi yalnızca yetkili olduğu ekranları görür | Birim testi | ✅ |
| T-RBAC-04 | Jüri yalnızca yetkili olduğu ekranları görür | Birim testi | ✅ |
| T-RBAC-05 | Yapımcı yalnızca yetkili olduğu ekranları görür | Birim testi | ✅ |
| T-RBAC-06 | İzleyici yalnızca yetkili olduğu ekranları görür | Birim testi | ✅ |
| T-RBAC-07 | Menüdeki her ekran yazılmıştır | Birim testi | ✅ |
| T-RBAC-08 | Menüdeki her yetki tanımlı bir yetki kodudur | Birim testi | ✅ |
| T-AUTHZ-02 – 12 | Security Rules senaryoları | Rules Playground | Bkz. 07-test-report.md §4 |

## 6. Sonuç

- Durum: Tamamlandı
- `flutter analyze`: No issues found
- `flutter test`: 98 test geçti
- Commit: `PDD-020 - Test raporu ve yetki senaryoları`