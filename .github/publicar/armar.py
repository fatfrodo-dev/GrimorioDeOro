"""Comprueba el código del Grimorio y arma los dos archivos que lee WowUp. No publica nada.

Uso: python3 .github/publicar/armar.py <carpeta de salida>
Frena si un archivo falta, sobra o cambió respecto de huellas.txt, o si las versiones no coinciden.
"""
import hashlib, json, os, re, sys, zipfile
from pathlib import Path

C = "GrimorioDeOro"
RAIZ = Path(__file__).resolve().parents[2]
AQUI = Path(__file__).resolve().parent
SUELTOS = ("LICENSE", "DATOS-Y-LICENCIAS.md")

def huella(d): return hashlib.sha256(d).hexdigest()

errores = []
hay = {f.relative_to(RAIZ).as_posix(): f.read_bytes() for f in sorted((RAIZ / C).rglob("*")) if f.is_file()}
for n in SUELTOS: hay[n] = (RAIZ / n).read_bytes()
hay[".github/publicar/novedades.md"] = (AQUI / "novedades.md").read_bytes()
tiene = dict(reversed(l.split("  ", 1)) for l in (AQUI / "huellas.txt").read_text("utf-8").splitlines() if l)
errores += [f"falta {n}" for n in tiene if n not in hay]
errores += [f"sobra {n}" for n in hay if n not in tiene]
errores += [f"cambió {n}" for n in hay if n in tiene and huella(hay[n]) != tiene[n]]

toc = hay.get(f"{C}/{C}.toc", b"").decode("utf-8-sig")
v = re.search(r"^## Version:[ \t]*(\d+\.\d+\.\d+)[ \t]*\r?$", toc, re.M)
version = v.group(1) if v else ""
if not version: errores.append("el .toc no tiene una versión como 0.18.0")
i = re.search(r"^## Interface:(.*)$", toc, re.M)
interfaces = [int(x) for x in re.findall(r"\d+", i.group(1))] if i else []
if not interfaces or not all(16000 <= x < 17000 for x in interfaces): errores.append(f"Interface {interfaces} no es de WoW Forever")
for l in map(str.strip, toc.splitlines()):
    if l and not l.startswith("#") and f"{C}/" + l.replace("\\", "/") not in hay: errores.append("el .toc nombra un archivo que no está: " + l)
if version:
    if version not in hay.get(f"{C}/LEEME.txt", b"").decode("utf-8"): errores.append("LEEME.txt dice otra versión")
    if version not in hay[".github/publicar/novedades.md"].decode("utf-8"): errores.append("novedades.md no nombra esta versión")
if errores: sys.exit("NO se armó:\n- " + "\n- ".join(errores[:40]))

salida = Path(sys.argv[1]); salida.mkdir(parents=True, exist_ok=True)
nombre = f"{C}-{version}-forever.zip"
with zipfile.ZipFile(salida / nombre, "w") as z:
    for n, d in hay.items():
        if n.startswith(".github/"): continue
        info = zipfile.ZipInfo(n if n.startswith(C + "/") else f"{C}/{n}", (2026, 1, 1, 0, 0, 0))
        info.compress_type = zipfile.ZIP_DEFLATED; info.external_attr = 0o644 << 16
        z.writestr(info, d, zipfile.ZIP_DEFLATED, 9)
meta = {"releases": [{"name": C, "version": version, "filename": nombre, "nolib": False, "metadata": [{"flavor": "forever", "interface": x} for x in interfaces]}]}
(salida / "release.json").write_text(json.dumps(meta), encoding="utf-8")
peso = (salida / nombre).stat().st_size
print(f"{nombre}: {len(hay) - 1} archivos, {peso / 1e6:.1f} MB, SHA256 {huella((salida / nombre).read_bytes())}")
if os.environ.get("GITHUB_OUTPUT"):
    with open(os.environ["GITHUB_OUTPUT"], "a") as f: f.write(f"version={version}\nzip={nombre}\n")
