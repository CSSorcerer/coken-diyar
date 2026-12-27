extends RefCounted
## Olay -> ses. Yeni ses gelince yalnız bu tablo değişir: [SFX kimliği, en düşük perde, en yüksek perde].
## Sessiz bırakılanlar "" ile durur: olay hazır, sesi beklenir.

const MAP := {
	"adim_tas": ["", 1.0, 1.0], "adim_islak": ["", 1.0, 1.0], "adim_saman": ["", 1.0, 1.0], "adim_ot": ["", 1.0, 1.0],
	"adim_toslayan": ["SFX_005", 2.0, 2.4], "adim_tumsek": ["", 1.0, 1.0],
	"ates": ["SFX_003", 1.7, 2.1],
	"vurus_kabuk": ["SFX_001", 1.1, 1.35], "vurus_kefen": ["SFX_001", 0.6, 0.75], "vurus_plaka": ["SFX_001", 1.5, 1.8], "vurus_mezar": ["SFX_001", 0.45, 0.6],
	"bosa": ["", 1.0, 1.0],
	"olum_kabuk": ["SFX_010", 1.2, 1.5], "olum_kefen": ["SFX_010", 0.6, 0.75], "olum_plaka": ["SFX_005", 1.3, 1.6], "olum_mezar": ["SFX_005", 0.5, 0.6],
	"kabuk_catlar": ["SFX_001", 0.7, 0.9], "goz_soner": ["SFX_007", 0.4, 0.5], "plaka_duser": ["SFX_005", 1.6, 1.9], "ruh": ["SFX_006", 0.45, 0.6],
	"goz_atesi": ["SFX_003", 0.6, 0.75], "goz_atesi_carpar": ["SFX_010", 1.5, 1.8],
	"patlama": ["SFX_005", 1.1, 1.3], "koli": ["SFX_005", 1.4, 1.6], "iz": ["SFX_003", 0.8, 1.0], "iz_soner": ["", 1.0, 1.0],
	"atilma": ["SFX_003", 1.0, 1.15], "atilma_iner": ["SFX_010", 0.8, 1.0],
	"altin_duser": ["SFX_007", 1.2, 1.5], "iksir_duser": ["SFX_007", 0.8, 0.9], "kagit_duser": ["SFX_012", 1.4, 1.6], "esya_duser": ["SFX_012", 0.7, 0.85],
	"altin_alinir": ["SFX_007", 1.0, 1.3], "iksir_alinir": ["SFX_007", 0.75, 0.85], "kagit_alinir": ["SFX_012", 1.3, 1.5], "esya_alinir": ["SFX_012", 0.95, 1.05],
	"degerli_duser": ["SFX_008", 1.0, 1.0], "degerli_alinir": ["SFX_008", 1.25, 1.25],
	"seviye": ["SFX_006", 1.0, 1.0], "iksir_can": ["SFX_007", 0.5, 0.6], "iksir_mana": ["SFX_007", 0.65, 0.75],
	"yaralanma": ["SFX_002", 0.95, 1.1], "kalp": ["", 1.0, 1.0], "olum": ["SFX_002", 0.5, 0.5], "uyanis": ["SFX_006", 0.6, 0.6],
	"kapi": ["SFX_003", 0.5, 0.6], "gecit": ["SFX_006", 0.75, 0.8], "merdiven": ["SFX_005", 0.7, 0.8],
	"kanat": ["SFX_003", 1.8, 2.2], "fare": ["", 1.0, 1.0],
}
