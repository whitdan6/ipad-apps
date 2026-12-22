// iPad performance: TypeScript lowers every for-of loop over an array to the
// __values iterator protocol (plus try/catch/finally), which is costly on the
// iPad mini 1's JavaScriptCore. Rewrite the simple array loops as indexed loops.
// Only loops whose iterable is a plain identifier or property are rewritten, and
// only when the iterator variables are not referenced in the body, so Map/Set
// iteration (which uses .values()/.keys() calls) is left alone.
function indexArrayLoops(js) {
  const start =
    /try\s*\{\s*for\s*\(var (\w+) = __values\((\w+(?:\.\w+)?)\), (\w+) = \1\.next\(\); !\3\.done; \3 = \1\.next\(\)\)\s*\{\s*var (\w+) = (?:\3\.value;|__read\(\3\.value, \d+\),)/g;
  let out = "",
    last = 0,
    uid = 0,
    count = 0,
    m;
  while ((m = start.exec(js))) {
    const head = m[0],
      it = m[1],
      arr = m[2],
      nx = m[3],
      val = m[4],
      // "const [a, b] of rows" goes on to read the pair in the same statement.
      close = head.endsWith(",") ? "," : ";";
    const bodyStart = m.index + head.length;
    let depth = 1,
      j = bodyStart;
    while (depth && j < js.length) {
      const c = js[j];
      if (c === "{") depth++;
      else if (c === "}") depth--;
      j++;
    }
    // j is just after the loop body's closing brace; the for statement's own
    // closing brace follows.
    const body = js.slice(bodyStart, j - 1);
    while (j < js.length && /\s/.test(js[j])) j++;
    if (js[j] !== "}") continue;
    const forClose = j;
    const tail = new RegExp(
      "\\s*catch \\((\\w+)\\) \\{\\s*(\\w+) = \\{ error: \\1 \\};\\s*\\}\\s*finally \\{\\s*try \\{\\s*if \\(" +
        nx +
        " && !" +
        nx +
        "\\.done && \\((\\w+) = " +
        it +
        "\\.return\\)\\) \\3\\.call\\(" +
        it +
        "\\);\\s*\\}\\s*finally \\{\\s*if \\((\\w+)\\) throw \\4\\.error;\\s*\\}\\s*\\}",
    ).exec(js.slice(forClose + 1));
    if (!tail || tail.index !== 0) continue;
    const word = new RegExp("\\b(" + it + "|" + nx + ")\\b");
    if (word.test(body)) continue;
    const end = forClose + 1 + tail[0].length;
    const idx = "__idx" + uid++;
    out += js.slice(last, m.index);
    // The name alone does not say whether this is an array. Copy anything else.
    out +=
      "{\nvar " + it + " = Array.isArray(" + arr + ") ? " + arr + " : Array.from(" + arr + ");\nfor (var " + idx + " = 0; " + idx + " < " + it + ".length; " + idx + "++) {\nvar " +
      val + " = " + it + "[" + idx + "]" + close + body + "\n}\n}";
    last = end;
    count++;
    start.lastIndex = end;
  }
  out += js.slice(last);
  return { code: out, count };
}
module.exports = { indexArrayLoops };
