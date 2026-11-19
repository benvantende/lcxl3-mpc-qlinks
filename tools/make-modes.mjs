// Builds modes/*.syx with the mode code of lcxl3-mpc-editor.
// Usage: node tools/make-modes.mjs ../lcxl3-mpc-editor/src/editor.html
import fs from "node:fs";

const src = process.argv[2];
if (!src) { console.error("usage: node tools/make-modes.mjs <path to lcxl3-mpc-editor/src/editor.html>"); process.exit(1); }
const html = fs.readFileSync(src, "utf8");
const core = html.slice(html.indexOf("/*CORE-START*/"), html.indexOf("/*CORE-END*/"));
const blank = html.slice(html.indexOf("function blankPayload"), html.indexOf("async function swapSet"));
const X = new Function(core + ";" + blank + "; return { parseSyx, emitSyx, setLabel, findCtl, view, blankMode };")();

const CH = 14;          // Q-Links channel (must match src/lib.sh)
const FIRST = 13;       // Q-Link 1 = CC 13
const RELATIVE = true;  // Q-Link encoders send relative (must match CONTROL in src/lib.sh)
const IDLE = 102;       // CC for unused controls: "undefined" in the MIDI spec

// Q-Link numbers per encoder: [row 1 (8 encoders), row 2 (8 encoders)], left to right.
const MODES = [
  { name: "Q-Links Horiz", file: "Q-Links Horizontal.syx", colL: 9, colR: 13,   // orange | yellow
    rows: [[13, 14, 15, 16, 5, 6, 7, 8], [9, 10, 11, 12, 1, 2, 3, 4]] },
  { name: "Q-Links Vert", file: "Q-Links Vertical.syx", colL: 41, colR: 33,     // blue | cyan
    rows: [[16, 12, 8, 4, 14, 10, 6, 2], [15, 11, 7, 3, 13, 9, 5, 1]] },
];

for (const M of MODES) {
  const m = X.blankMode(1); m.name = M.name; const q = {};
  M.rows[0].forEach((n, i) => q[0x10 + i] = n);
  M.rows[1].forEach((n, i) => q[0x18 + i] = n);
  for (const f of m.frames) for (const t of f.toks) if (t.t === "ctl") {
    const p = t.p;
    if (q[t.id]) {                                   // Q-Link encoder: CC on channel 14
      p[3] = (p[3] & 0xf0) | (CH - 1);
      p[4] = (p[4] & ~64 & ~2) | (RELATIVE ? 2 : 0);
      p[6] = FIRST - 1 + q[t.id];
      p[1] = ((t.id - 0x10) & 7) < 4 ? M.colL : M.colR;
    } else {                                         // everything else: inactive
      p[1] = 0; p[2] = 0;                            // LEDs black (both states for buttons)
      p[3] &= 0xf0;
      p[4] |= 64;                                    // global channel
      p[6] = IDLE;                                   // unused CC
    }
  }
  for (const id in q) X.setLabel(m, +id, "Q-Link " + q[id]);
  const bytes = X.emitSyx(m);
  fs.writeFileSync("modes/" + M.file, bytes);

  const back = X.parseSyx(bytes);
  for (const row of [0x10, 0x18]) console.log(M.name.padEnd(14), row === 0x10 ? "row 1" : "row 2",
    Array.from({ length: 8 }, (_, i) => { const v = X.view(X.findCtl(back, row + i)); return "Q" + (v.num - FIRST + 1) + (v.rel ? "r" : ""); }).join(" "));
  const rest = [];
  for (let id = 0x20; id < 0x40; id++) { const v = X.view(X.findCtl(back, id)); if (!(v.glob && v.num === IDLE && v.col === 0 && v.on === 0)) rest.push(id); }
  console.log(M.name.padEnd(14), rest.length ? "NOT inactive: " + rest : "row 3, faders, buttons: black, global channel, CC " + IDLE);
}
