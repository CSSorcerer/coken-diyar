extends RefCounted
## Aygıtın gücü tahmini (GDD 11): ilk karenin bile takılmaması için kalite oyun başlamadan seçilir.
## Yanlış çıkarsa fx/auto_quality.gd kare hızına bakıp indirir; oyuncunun ayarlardan seçtiği hep üstündür.

## Ekran kartı adında geçerse düşük kalite: yazılımla çizenler ve on yıldan eski işlemci içi kartlar.
const OLD := ["swiftshader", "llvmpipe", "software", "basic render", "gma", "hd graphics 2", "hd graphics 3", "hd graphics 4", "hd graphics 5", "hd graphics 6",
	"mali-4", "mali-t", "mali-g31", "mali-g5", "powervr", "adreno (tm) 3", "adreno (tm) 4", "adreno (tm) 5", "adreno (tm) 610", "tegra"]
const SHARED := ["intel", "radeon(tm) graphics", "vega"] ## İşlemci içi ama yeterli: orta.
const FEW_CORES := 4
const LITTLE_GB := 4.0

## 0 düşük, 1 orta, 2 yüksek. `cores`, `memory_gb`: bilinmiyorsa 0.
static func guess(card: String, cores: int, memory_gb: float, pc: bool) -> int:
	var name := card.to_lower()
	# "Intel(R) HD Graphics" adının sayısız hâli en eskilerdir.
	if OLD.any(func(part: String) -> bool: return name.contains(part)) or (name.ends_with("hd graphics") and not name.ends_with("uhd graphics")):
		return 0
	var weak := (cores > 0 and cores <= FEW_CORES) or (memory_gb > 0.0 and memory_gb <= LITTLE_GB)
	if not pc:
		return 0 if weak else 1
	if SHARED.any(func(part: String) -> bool: return name.contains(part)):
		return 0 if weak and cores < FEW_CORES else 1
	return 2

static func level() -> int:
	var card := RenderingServer.get_video_adapter_name()
	if OS.has_feature("web"): # Tarayıcı kartın adını ayrı bir eklentiyle söyler; söylemezse çekirdek ve bellek yeter.
		var told: Variant = JavaScriptBridge.eval("""(() => { let c = ''; try { const g = document.createElement('canvas').getContext('webgl2'); const e = g.getExtension('WEBGL_debug_renderer_info');
			c = String(g.getParameter(e ? e.UNMASKED_RENDERER_WEBGL : g.RENDERER)); const k = g.getExtension('WEBGL_lose_context'); if (k) k.loseContext(); } catch (h) {}
			return [c.replaceAll('|', ' '), navigator.hardwareConcurrency || 0, navigator.deviceMemory || 0].join('|'); })()""", true)
		var parts := str(told).split("|")
		if parts.size() == 3:
			return mini(guess(parts[0], int(parts[1]), float(parts[2]), false), 1)
	var memory := float(OS.get_memory_info().get("physical", 0)) / 1e9
	return guess(card, OS.get_processor_count(), memory, OS.has_feature("pc"))
