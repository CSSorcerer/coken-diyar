extends RefCounted
## Olay sahnesinin (stage.gd) isteği -> data/ses_olaylari.json'daki ses olayı.
## Burada yalnız sinyali olmayan küçük ayrıntılar durur: adım, vuruş, ölüm, ganimet, kapı ve iksiri
## sound_events.gd, sound_watch.gd ve creature_sounds.gd zaten kendi sesleriyle çalar.

const MAP := {
	"bosa": "isik_tasa", ## Boşa giden ışık taşa çarpar.
	"kabuk_catlar": "yonga", "plaka_duser": "cakil", "goz_soner": "alev_soner",
	"kanat": "karga",
	"can_son_ses": "can_son_ses", "kutuk_yarilir": "kutuk_yarilir", "sayfalar_birakilir": "sayfalar_birakilir", "sayfalar_iner": "sayfalar_iner", "kitap_kapandi": "kitap_kapandi",
	"paydos_dudugu": "paydos_dudugu", "balyoz_birakilir": "balyoz_birakilir", "lamba_kisilir": "lamba_kisilir", "vardiya_cikar": "vardiya_cikar", "plaka_isim": "plaka_isim", "sarki_biter": "sarki_biter", "tekerlek_doner": "tekerlek_doner", "buz_boydan": "buz_boydan", "ibre_gecer": "ibre_gecer",
	"cam_catlar": "cam_catlar", "son_tik": "son_tik", "altmis": "altmis", # 4. perdenin ölümleri.
}

## Sesi başka dosyanın çaldığı olaylar; yeni bir istek ya buraya ya MAP'e yazılır (test bakar).
const COVERED := ["adim_islak", "adim_ot", "adim_saman", "adim_tas", "adim_toslayan", "adim_tumsek", "ates", "atilma", "atilma_iner", "degerli_alinir", "degerli_duser", "fare", "gecit", "goz_atesi", "goz_atesi_carpar", "iz", "iz_soner", "kalp", "kapi", "koli", "merdiven", "olum", "olum_mezar", "patlama", "ruh", "seviye", "uyanis", "yaralanma"]
