import ast, io, pathlib, re, sys, tokenize

raiz = pathlib.Path(__file__).resolve().parent.parent
AJENOS = {"links.py"}
LUA = re.compile(r"(?P<c>--\[(=*)\[.*?\]\2\]|--[^\n]*)|(?P<s>\[(=*)\[.*?\]\4\]|'(?:\\.|[^'\\\n])*'|\"(?:\\.|[^\"\\\n])*\")", re.S)
PS1 = re.compile(r"(?P<c><#.*?#>|(?:(?<=\s)|^)#[^\n]*)|(?P<s>'(?:''|[^'])*'|\"(?:`.|\"\"|[^\"`])*\")", re.S | re.M)
SIMPLE = {".yml": re.compile(r"(?P<c>^\s*#[^\n]*)", re.M), ".bat": re.compile(r"(?P<c>^\s*(?:rem\b|::)[^\n]*)", re.M | re.I)}


def comentarios(ruta):
    texto = ruta.read_text(encoding="utf-8-sig")
    if ruta.suffix == ".py":
        lineas = [t.start[0] for t in tokenize.generate_tokens(io.StringIO(texto).readline) if t.type == tokenize.COMMENT]
        for n in ast.walk(ast.parse(texto)):
            if isinstance(n, (ast.Module, ast.FunctionDef, ast.ClassDef)) and ast.get_docstring(n) is not None:
                lineas.append(n.body[0].lineno)
        return sorted(lineas)
    patron = {".lua": LUA, ".ps1": PS1}.get(ruta.suffix) or SIMPLE.get(ruta.suffix)
    return [texto.count("\n", 0, m.start("c")) + 1 for m in patron.finditer(texto) if m.group("c")] if patron else []


def revisar():
    fallas = []
    for carpeta in ("src", "_tools"):
        for ruta in sorted((raiz / carpeta).rglob("*")):
            if ruta.suffix in (".lua", ".ps1", ".py", ".bat") and ruta.name not in AJENOS:
                fallas += [f"{ruta.relative_to(raiz).as_posix()}:{n}" for n in comentarios(ruta)]
    for ruta in sorted(raiz.glob("*.bat")):
        fallas += [f"{ruta.name}:{n}" for n in comentarios(ruta)]
    return fallas


if __name__ == "__main__":
    fallas = revisar()
    print("\n".join(fallas) or "Sin comentarios en el código")
    sys.exit(bool(fallas))
