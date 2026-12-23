// Draws every Black Tide sprite sheet and backdrop from code (original art, no
// external source) and renders it with Chromium: node scripts/build_black_tide_art.cjs
// Sheets hold six poses: idle, stride A, stride B, wind-up, strike, recoil.
const { chromium } = require("playwright");
const path = require("node:path");
const OUT = path.join(__dirname, "../assets/black_tide");
const W = 512, H = 512, CX = 192;
const rad = (d) => (d * Math.PI) / 180;
// Seeded so that rebuilding yields the same drawing.
let seed = 7;
const rnd = () => ((seed = (seed * 16807) % 2147483647) / 2147483647);
const POSES = [
  { bob: 0, lean: 0, l: 8, r: -8, al: 12, ar: -12, open: 0.3 },
  { bob: -6, lean: 3, l: 24, r: -16, al: 28, ar: -4, open: 0.4 },
  { bob: -6, lean: -3, l: -16, r: 24, al: 4, ar: -28, open: 0.4 },
  { bob: 8, lean: -7, l: 14, r: -14, al: 120, ar: -120, open: 0.8 },
  { bob: 14, lean: 9, l: 20, r: -20, al: 62, ar: -62, open: 1.0 },
  { bob: 4, lean: -14, l: 18, r: -4, al: 74, ar: -38, open: 0.7 },
];
const p = (d, fill, extra = "") => `<path d="${d}" fill="${fill}" ${extra}/>`;
const line = (d, stroke, w, extra = "") => `<path d="${d}" fill="none" stroke="${stroke}" stroke-width="${w}" stroke-linecap="round" stroke-linejoin="round" ${extra}/>`;
const dot = (x, y, r, fill, extra = "") => `<circle cx="${x}" cy="${y}" r="${r}" fill="${fill}" ${extra}/>`;
const glow = (x, y, r, c = "#ffb44a") => dot(x, y, r * 2.6, c, 'opacity=".22" filter="url(#blur)"') + dot(x, y, r, c) + dot(x - r * 0.2, y - r * 0.2, r * 0.45, "#fff3cf");
// Two-segment limb. Angle 0 hangs down; positive opens to screen left.
function limb(x, y, a, bend, l1, l2, w, c, hand = "") {
  const mx = x - Math.sin(rad(a)) * l1, my = y + Math.cos(rad(a)) * l1;
  const ex = mx - Math.sin(rad(a + bend)) * l2, ey = my + Math.cos(rad(a + bend)) * l2;
  return { x: ex, y: ey, svg: line(`M${x} ${y}L${mx} ${my}`, c, w) + line(`M${mx} ${my}L${ex} ${ey}`, c, w * 0.76) + (hand ? claws(ex, ey, a + bend, w * 0.7, hand) : "") };
}
function claws(x, y, a, s, c) {
  let out = dot(x, y, s * 0.62, c);
  for (const o of [-34, -12, 12, 34]) out += line(`M${x} ${y}l${-Math.sin(rad(a + o)) * s * 1.7} ${Math.cos(rad(a + o)) * s * 1.7}`, c, s * 0.3);
  return out;
}
const barnacles = (x, y, rx, ry, n) => Array.from({ length: n }, () => {
  const a = rnd() * 6.28, k = Math.sqrt(rnd()), bx = x + Math.cos(a) * rx * k, by = y + Math.sin(a) * ry * k, r = 3 + rnd() * 5;
  return dot(bx, by, r, "#9aa79a") + dot(bx, by, r * 0.45, "#26332f");
}).join("");
const kelp = (x, y, len, n, spread, c = "#24463a") => Array.from({ length: n }, (_, i) => {
  const o = (i / Math.max(1, n - 1) - 0.5) * spread, b = 10 + rnd() * 16;
  return line(`M${x + o} ${y}q${-b} ${len * 0.4} ${o * 0.12} ${len * 0.65}t${b * 0.4} ${len * (0.3 + rnd() * 0.25)}`, i % 2 ? c : "#35614c", 5 + rnd() * 4);
}).join("");
function face(x, y, s, open, skin, eye = "#ffc65c") {
  return p(`M${x - 30 * s} ${y - 16 * s}q${4 * s} ${-34 * s} ${32 * s} ${-34 * s}t${29 * s} ${36 * s}q0 ${22 * s} ${-13 * s} ${36 * s + open * 10 * s}q${-17 * s} ${11 * s} ${-33 * s} 0q${-15 * s} ${-16 * s} ${-15 * s} ${-38 * s}z`, skin)
    + p(`M${x - 22 * s} ${y - 9 * s}q${10 * s} ${-9 * s} ${18 * s} ${2 * s}q${-6 * s} ${12 * s} ${-16 * s} ${8 * s}zM${x + 22 * s} ${y - 9 * s}q${-10 * s} ${-9 * s} ${-18 * s} ${2 * s}q${6 * s} ${12 * s} ${16 * s} ${8 * s}z`, "#0b1213")
    + glow(x - 12 * s, y - 5 * s, 3.4 * s, eye) + glow(x + 12 * s, y - 5 * s, 3.4 * s, eye)
    + p(`M${x - 13 * s} ${y + 14 * s}q${13 * s} ${-5 * s} ${26 * s} 0q${-3 * s} ${8 * s + 20 * s * open} ${-13 * s} ${8 * s + 20 * s * open}t${-13 * s} ${-8 * s - 20 * s * open}z`, "#170b0c")
    + line(`M${x - 8 * s} ${y + 14 * s}v${5 * s}M${x} ${y + 13 * s}v${6 * s}M${x + 8 * s} ${y + 14 * s}v${5 * s}`, "#d8d2b4", 3 * s);
}
const legs = (q, y, w, c, l = 84) => limb(CX - 26, y, q.l * 0.6, -q.l * 0.5, l, l, w, c).svg + limb(CX + 26, y, q.r * 0.6, -q.r * 0.5, l, l, w, c).svg;
const lean = (q, s) => `<g transform="translate(0 ${q.bob}) rotate(${q.lean} ${CX} 480)">${s}</g>`;

const actors = {
  drowned_walker: (q) => legs(q, 312, 34, "#1d2a30") + lean(q,
    limb(CX - 58, 192, q.al, q.al > 50 ? 20 : -30, 62, 60, 30, "#a8842b", "#8fa79a").svg + limb(CX + 58, 192, q.ar, q.ar < -50 ? -20 : 30, 62, 60, 30, "#8b6b22", "#8fa79a").svg
    + p("M130 170q62-32 124 0l22 190q-22 22-38 4-18 20-44 2-28 20-46-2-20 16-40-6z", "#b8912f") + p("M192 160l52 14 24 184q-20 22-34 4-18 18-42 4z", "#7f621f")
    + line("M192 170v182M150 240h28M208 240h28", "#4c3a12", 5) + barnacles(154, 290, 26, 46, 12) + face(CX, 118, 1.2, q.open, "#7d978c") + p("M138 104q10-66 58-64t54 66q-54-28-112-2z", "#c39a34") + kelp(CX + 26, 92, 90, 4, 44)),
  net_runner: (q) => legs({ l: q.l * 1.7, r: q.r * 1.7 }, 330, 21, "#5c7a73", 78) + lean(q,
    limb(CX - 44, 226, q.al + 14, -46, 74, 78, 19, "#6b8a81", "#a9bdb0").svg + limb(CX + 44, 226, q.ar - 14, 46, 74, 78, 19, "#58756d", "#a9bdb0").svg
    + p("M142 212q50-30 100 0l-14 128q-36 20-72 0z", "#4d6962") + [0, 1, 2, 3].map((i) => line(`M${156 + i * 24} 212q-14 60 4 130`, "#27383a", 5)).join("")
    + line("M142 238q50 20 100 0M144 270q48 20 96 0M150 304q42 18 84 0", "#c2b48b", 5) + line("M132 214l-24 76M150 226l42 40 42-40M154 262l38 40 38-40", "#c2b48b", 4)
    + dot(148, 304, 13, "#b5532f") + dot(238, 270, 12, "#b5532f") + dot(196, 344, 12, "#b5532f") + face(CX, 172, 1.05, q.open, "#87a498", "#ffa03a")),
  harpooner: (q) => {
    const a = limb(CX + 60, 188, q.ar - 18, -34, 62, 58, 32, "#1f3850", "#87a093");
    return legs(q, 312, 38, "#3a3f2c") + lean(q,
      limb(CX - 60, 188, q.al, -34, 62, 58, 32, "#29496a", "#87a093").svg + p("M126 172q66-34 132 0l6 158q-72 22-144 0z", "#2b4b6b") + p("M192 158l66 14 6 158q-36 12-72 10z", "#1c354e")
      + [0, 1, 2, 3, 4].map((i) => line(`M126 ${196 + i * 28}q66 22 134 0`, "#16293d", 3)).join("") + p("M130 312h126l-6 58h-46l-12-22-12 22h-46z", "#565b3d") + face(CX, 118, 1.15, q.open, "#829b90")
      + p("M140 96q8-44 52-44t52 44q-52-18-104 0z", "#7c2f28") + line("M112 182l-34-40M104 172l-8-46M116 176l-10-62M88 156l-24-4", "#cf6a4f", 12)
      + a.svg + line(`M${a.x - 70} ${a.y + 60}L${a.x + 62} ${a.y - 62}`, "#8a7a5c", 10) + p(`M${a.x - 88} ${a.y + 78}l8-34 26 24z`, "#c3ccca"));
  },
  anchor_brute: (q) => legs(q, 346, 54, "#26343a", 66) + lean(q,
    p("M78 214q22-92 114-92t114 92q20 122-34 152-80 34-160 0-54-30-34-152z", "#5f7b74") + p("M192 122q92 0 114 92 20 122-34 152-34 16-80 18z", "#466059")
    + line("M84 206L286 352M300 206L98 352", "#8c4a2a", 18) + line("M84 206L286 352M300 206L98 352", "#d58a4c", 7, 'stroke-dasharray="4 17"') + barnacles(192, 310, 80, 44, 26)
    + face(CX, 142, 1.1, q.open, "#7f9b90")
    + limb(86, 214, q.al * 0.8, -40, 80, 74, 52, "#6b8980", "#93ab9f").svg + limb(298, 214, q.ar * 0.8, 40, 80, 74, 52, "#4d6860", "#93ab9f").svg
    + (() => { const up = q.al > 100 ? -150 : q.al > 60 ? 40 : 0; return `<g transform="translate(0 ${up})">` + line("M192 232v124M150 252h84", "#76594a", 20) + line("M118 312q10 62 74 62t74-62", "#76594a", 20) + p("M96 326l14-40 30 32zM288 326l-14-40-30 32z", "#8f6d58") + `<circle cx="192" cy="220" r="17" fill="none" stroke="#a07a60" stroke-width="10"/></g>`; })()),
  reef_crab: (q) => lean({ bob: q.bob, lean: q.lean * 0.6 },
    [-1, 1].map((s) => [0, 1, 2].map((i) => line(`M${CX + s * 60} ${420 + i * 6}l${s * (56 + i * 12)} ${-34 + i * 16 + (s > 0 ? q.l : q.r) * 0.6}l${s * 20} ${86 - i * 18}`, "#7f3b2b", 14 - i)).join("")).join("")
    + p("M88 420q10-86 104-86t104 86q-38 58-104 58t-104-58z", "#a94f36") + p("M192 334q94 0 104 86-38 58-104 58z", "#7d3627") + barnacles(192, 440, 80, 20, 16)
    + glow(CX, 372, 36) + line("M158 360q34 26 70 0M192 334v74", "#5b4a2e", 5)
    + [-1, 1].map((s) => { const up = q.al > 100 ? 90 : q.al > 60 ? 16 : 46; return line(`M${CX + s * 84} 408q${s * 46} -8 ${s * 58} ${-up}`, "#a94f36", 24) + p(`M${CX + s * 142} ${412 - up}q${s * 40} -30 ${s * 14} -84q${s * -4} 34 ${s * -20} 40q${s * -2} -26 ${s * -24} -36q${s * -22} 54 ${s * 30} 80z`, "#c8654a"); }).join("")
    + line("M168 420v-20M216 420v-20", "#7f3b2b", 7) + glow(168, 396, 7, "#ffd27a") + glow(216, 396, 7, "#ffd27a")),
  night_ray: (q) => { const f = [0, -46, 40, -70, 54, 20][POSES.indexOf(q)]; return `<g transform="translate(0 150)">`
    + p(`M192 134q-70-10-110 ${f * 0.4}t-72 ${f}q40 40 88 52t94 40q46-28 94-40t88-52q-32 ${-f * 0.6} -72 ${-f}t-110 ${-f * 0.4}z`, "#1f5560") + p(`M192 134q-40 30-34 74 18 40 34 58 16-18 34-58 6-44-34-74z`, "#2f7a80")
    + [0, 1, 2].map((i) => line(`M${166 - i * 4} ${184 + i * 14}l-22 8M${218 + i * 4} ${184 + i * 14}l22 8`, "#ffb44a", 6)).join("") + glow(174, 164, 7) + glow(210, 164, 7)
    + p(`M172 206q20 ${10 + q.open * 34} 40 0z`, "#0b1213") + line("M192 262q-14 46 10 84", "#1f5560", 9) + p("M196 338l22 2-8 28z", "#d9c79b") + `</g>`; },
  islander_keeper: (q) => human(q, "#1d3148", "#16263a", "#b43a34", "#d9d6cd", true),
  islander_radio: (q) => human(q, "#4d6b3c", "#3a5230", "#2c2f33", "#5a3622", false),
  boss_ferryman: (q) => lean({ bob: q.bob, lean: q.lean * 0.5 },
    Array.from({ length: 8 }, (_, i) => { const a = rad(i * 45 + 22); return line(`M192 176L${192 + Math.cos(a) * 168} ${176 + Math.sin(a) * 150}`, "#6a4526", 13); }).join("") + `<ellipse cx="192" cy="176" rx="128" ry="114" fill="none" stroke="#8b5c31" stroke-width="20"/>`
    + limb(130, 212, q.al, -24, 104, 92, 30, "#8f7a4f", "#a59061").svg + limb(254, 212, q.ar, 24, 104, 92, 30, "#75633f", "#a59061").svg
    + p("M122 190q70-34 140 0l40 292-30-20-22 32-26-28-32 34-30-34-28 28-20-32-32 20z", "#1d2c3b") + p("M192 176l70 14 40 292-30-20-22 32-26-28-32 34z", "#131f2b") + line("M156 192l30 60M228 192l-30 60", "#c79b45", 7)
    + glow(192, 282, 36) + line("M154 244h76v76h-76zM192 244v76", "#4b3a22", 8) + face(CX, 134, 1.05, q.open, "#7b958b") + p("M134 112l12-46h92l12 46q-58-22-116 0z", "#0f1a25") + line("M140 108q52-20 104 0", "#c79b45", 7) + kelp(CX, 172, 60, 7, 56)),
  boss_lampwidow: (q) => lean({ bob: q.bob, lean: q.lean * 0.6 },
    [0, 1].map((i) => limb(150, 218 + i * 44, q.al * (i ? 0.6 : 1) + 26 + i * 8, i ? 30 : -48, 96, 98, 13, "#5b6a70", "#8c9ba0").svg + limb(234, 218 + i * 44, q.ar * (i ? 0.6 : 1) - 26 - i * 8, i ? -30 : 48, 96, 98, 13, "#4a585e", "#8c9ba0").svg).join("")
    + p("M150 200q42-20 84 0l56 286q-98 26-196 0z", "#152f2b") + kelp(CX, 206, 270, 15, 78, "#1d4038") + line("M168 196v-28M216 196v-28", "#4a585e", 12)
    + glow(CX, 104, 40) + p("M136 40h112l16 64-16 64H136l-16-64z", "#ffce77", 'opacity=".42"') + line("M136 40h112l16 64-16 64H136l-16-64zM120 104h144M164 40l-10 64 10 64M220 40l10 64-10 64", "#cdd8d6", 6)
    + p("M128 40h128l-22-24h-84z", "#38464c") + line("M200 44l-18 38 22 24-14 40", "#12201f", 5) + p(`M168 206q24 ${q.open * 44} 48 0z`, "#090f10")),
  boss_tideheart: (q) => { const b = 1 + q.open * 0.12; return lean({ bob: q.bob * 0.5, lean: q.lean * 0.3 },
    [-3, -2, -1, 1, 2, 3].map((i) => line(`M${192 + i * 24} 366q${i * 40} ${20 - Math.abs(i) * 14 + q.al * 0.12} ${i * 30} ${70}t${i * 16 + q.lean} 44`, i % 2 ? "#235046" : "#2f6a58", 26 - Math.abs(i) * 3)).join("")
    + p("M74 250q4-140 118-146t118 146q-10 126-118 132t-118-132z", "#3b2530") + `<g transform="translate(192 262) scale(${b}) translate(-192 -262)">` + glow(192, 262, 54, "#ff8a3c") + line("M160 226q32 34 6 72M222 224q-26 36-4 76M192 208v108", "#a3341f", 7) + `</g>`
    + [-1, 1].map((s) => [0, 1, 2, 3].map((i) => line(`M${192 + s * 14} ${176 + i * 46}q${s * 104} -16 ${s * (96 - i * 8)} ${44}q${s * -8} 24 ${s * -46} 20`, "#d8cfae", 13)).join("")).join("")
    + [-4, -3, -2, -1, 0, 1, 2, 3, 4].map((i) => line(`M${192 + i * 20} ${118 + i * i * 3}q${i * 8} -44 ${i * 13 + q.lean} -78`, i % 2 ? "#c65b77" : "#e08a90", 13)).join("")
    + p("M150 134q42-40 84 0-42 38-84 0z", "#e7ecd9") + dot(192, 133, 14, "#2f7a80") + dot(192, 133, 6, "#050808") + barnacles(192, 350, 90, 20, 16)); },
};
function human(q, coat, dark, trim, hair, scarf) {
  return legs(q, 330, 32, "#23272c", 76) + lean({ bob: q.bob, lean: q.lean * 0.5 },
    limb(136, 206, 146 - q.al * 0.2, 24, 56, 54, 28, coat).svg + limb(248, 206, -146 - q.ar * 0.2, -24, 56, 54, 28, dark).svg + dot(74, 128, 14, "#d9a07c") + dot(310, 128, 14, "#d9a07c")
    + p("M136 194q56-26 112 0l12 168q-68 20-136 0z", coat) + p("M192 184l56 10 12 168q-34 10-68 10z", dark) + line("M192 196v168", "#0e151b", 4) + dot(192, 142, 38, "#e0ab87") + p("M192 104a38 38 0 0 1 0 76z", "#c18a68")
    + p(scarf ? "M150 146q-6-56 42-56t42 56q-8-34-42-32t-42 32z" : "M152 136q-2-46 42-46t40 44q-22-22-42-20t-40 22z", hair) + dot(179, 142, 4, "#20242a") + dot(205, 142, 4, "#20242a") + `<ellipse cx="192" cy="163" rx="7" ry="9" fill="#5a2622"/>`
    + (scarf ? p("M150 180q42 24 84 0l4 22q-46 20-92 0zM214 194l26 74-24 4-16-72z", trim) : line("M154 186q38 26 76 0", trim, 11) + dot(152, 184, 12, "#585f66") + dot(232, 184, 12, "#585f66")));
}

const FILTERS = `<filter id="blur" x="-1" y="-1" width="3" height="3"><feGaussianBlur stdDeviation="9"/></filter>
<filter id="ink" x="-10%" y="-10%" width="120%" height="120%">
<feTurbulence type="fractalNoise" baseFrequency=".035" numOctaves="4" seed="4" result="n"/><feDisplacementMap in="SourceGraphic" in2="n" scale="9" result="d"/>
<feTurbulence type="fractalNoise" baseFrequency=".09" numOctaves="4" seed="9" result="g"/><feDiffuseLighting in="g" surfaceScale="5" lighting-color="#fff" result="lit"><feDistantLight azimuth="225" elevation="52"/></feDiffuseLighting>
<feBlend in="lit" in2="d" mode="multiply" result="tex"/><feComposite in="tex" in2="d" operator="in" result="body"/>
<feOffset in="d" dx="7" dy="6" result="o"/><feComposite in="d" in2="o" operator="out" result="rimA"/><feFlood flood-color="#8fe3dc" flood-opacity=".6"/><feComposite in2="rimA" operator="in" result="rim"/>
<feMorphology in="d" operator="dilate" radius="3" result="fat"/><feFlood flood-color="#04090b"/><feComposite in2="fat" operator="in" result="line"/>
<feMerge><feMergeNode in="line"/><feMergeNode in="body"/><feMergeNode in="rim"/></feMerge></filter>`;
const sheet = (draw) => `<svg xmlns="http://www.w3.org/2000/svg" width="${W * 6}" height="${H}"><defs>${FILTERS}</defs>${POSES.map((q, i) => { seed = 7; return `<svg x="${i * W}" width="${W}" height="${H}" viewBox="-64 0 ${W} ${H}"><g filter="url(#ink)" transform="translate(23 22) scale(.88 .94)">${draw(q)}</g></svg>`; }).join("")}</svg>`;

const BW = 1536, BH = 864;
const ridge = (y, amp, c) => { let d = `M0 ${BH}V${y}`; for (let x = 0; x <= BW; x += 48) d += `L${x} ${y - rnd() * amp}`; return p(`${d}V${BH}z`, c); };
const sea = (y) => p(`M0 ${y}h${BW}V${BH}H0z`, "#0b2a31") + Array.from({ length: 90 }, () => { const yy = y + rnd() * (BH - y), w = 20 + rnd() * 120; return line(`M${rnd() * BW} ${yy}q${w / 2} -7 ${w} 0`, "#3f8586", 1 + (yy - y) / 90, 'opacity=".5"'); }).join("");
const tower = (x, y, s) => p(`M${x - 30 * s} ${y}l${12 * s} ${-230 * s}h${36 * s}l${12 * s} ${230 * s}z`, "#22363d") + p(`M${x - 24 * s} ${y - 100 * s}l${3 * s} ${-50 * s}h${42 * s}l${3 * s} ${50 * s}z`, "#6d2f2b") + p(`M${x - 26 * s} ${y - 230 * s}h${52 * s}v${-10 * s}h${-52 * s}zM${x - 20 * s} ${y - 276 * s}h${40 * s}l${-20 * s} ${-24 * s}z`, "#14232a") + p(`M${x} ${y - 258 * s}L${x - 620 * s} ${y - 370 * s}v${130 * s}z`, "#ffd58a", 'opacity=".2"') + glow(x, y - 258 * s, 14 * s);
const scenes = {
  backdrop_harbor: () => ridge(500, 120, "#10262d") + tower(1120, 430, 1) + p("M940 560l70-140 180-30 200 60 146 110v80H940z", "#0b1b20") + sea(560)
    + p("M170 600l40 84h380l70-128-90 26-20-88h-190l-14 82z", "#0a171b") + [0, 1, 2, 3].map((i) => glow(300 + i * 62, 540, 6)).join("")
    + p("M620 864l110-270h76l110 270z", "#33291f") + Array.from({ length: 9 }, (_, i) => line(`M${730 - i * i * 1.5} ${600 + i * 30}H${806 + i * i * 1.5}`, "#120e0a", 5)).join("") + [-1, 1].map((s) => [0, 1, 2].map((i) => line(`M${768 + s * (60 + i * 50)} ${660 + i * 70}v-${80 + i * 24}`, "#1b1510", 14 + i * 4) + glow(768 + s * (60 + i * 50), 570 + i * 44, 8 + i * 2)).join("")).join(""),
  backdrop_lighthouse: () => sea(520) + ridge(530, 26, "#0c1f25") + line("M1210 0l-34 130 44 40-60 150 30 20-44 150", "#cfeef0", 5) + p("M520 864V250h496v614z", "#182b32") + p("M480 250h576v-34H480zM560 60h416L768-60z", "#0d1a1f") + p("M572 216V60h392v156z", "#ffcf7e", 'opacity=".5"') + glow(768, 140, 58)
    + [0, 1, 2, 3, 4].map((i) => line(`M${572 + i * 98} 60v156`, "#0d1a1f", 9)).join("") + p("M768 140L0-60v360z", "#ffd58a", 'opacity=".15"') + p("M700 864V560q68-70 136 0v304z", "#090f12") + line(`M0 700H${BW}M0 640H${BW}`, "#24383f", 14) + Array.from({ length: 20 }, (_, i) => line(`M${i * 80} 640v224`, "#24383f", 10)).join(""),
  backdrop_reef: () => { let s = sea(600); for (let i = 0; i < 26; i++) { const x = i * 62, l = 90 + rnd() * 230; s += p(`M${x - 44} 0h100L${x + 6} ${l}z`, "#0a191d"); }
    s += glow(768, 560, 120, "#ff9a45"); for (let i = 0; i < 7; i++) { const w = 660 - i * 84, y = 780 - i * 34; s += line(`M${768 - w} ${y}Q${768 - w} ${130 + i * 42} 768 ${110 + i * 44}T${768 + w} ${y}`, i % 2 ? "#8f8a74" : "#b7b095", 26 - i * 3); }
    for (let i = 0; i < 34; i++) { const x = rnd() * BW, h = 40 + rnd() * 110; if (Math.abs(x - 768) > 170) s += line(`M${x} ${BH}v-${h}m0 ${h * 0.4}l-22-34m22 14l26-38`, ["#2fa39b", "#c65b77", "#d58a4c"][i % 3], 9); } return s; },
};
const projectiles = {
  harpoon: () => line("M128 236V70", "#8a7a5c", 14) + p("M128 14l30 66-30-14-30 14z", "#c3ccca") + line("M128 200q-46 14-26 48", "#c2b48b", 6),
  brine_orb: () => kelp(128, 150, 90, 6, 70) + dot(128, 118, 74, "#1f6b70") + dot(128, 118, 52, "#2f9a96") + glow(128, 118, 24) + barnacles(128, 118, 66, 66, 9),
};
const icon = (draw) => { seed = 7; return `<svg xmlns="http://www.w3.org/2000/svg" width="256" height="256"><defs>${FILTERS}</defs><g filter="url(#ink)">${draw()}</g></svg>`; };
const scene = (draw) => { seed = 11; return `<svg xmlns="http://www.w3.org/2000/svg" width="${BW}" height="${BH}"><defs>${FILTERS}<linearGradient id="sky" x2="0" y2="1"><stop stop-color="#061018"/><stop offset=".7" stop-color="#1d4a52"/><stop offset="1" stop-color="#0b2228"/></linearGradient>
<filter id="paint"><feTurbulence type="fractalNoise" baseFrequency=".02" numOctaves="4" seed="3" result="n"/><feDisplacementMap in="SourceGraphic" in2="n" scale="16"/></filter></defs><rect width="100%" height="100%" fill="url(#sky)"/><g filter="url(#paint)">${draw()}</g></svg>`; };

(async () => {
  const browser = await chromium.launch();
  const page = await browser.newPage();
  const shoot = async (name, svg, width, height, omitBackground) => {
    await page.setViewportSize({ width, height });
    await page.setContent(`<style>*{margin:0}svg{display:block}</style>${svg}`);
    await page.screenshot({ path: path.join(OUT, `${name}.png`), omitBackground });
  };
  for (const [name, draw] of Object.entries(actors)) await shoot(name, sheet(draw), W * 6, H, true);
  for (const [name, draw] of Object.entries(projectiles)) await shoot(name, icon(draw), 256, 256, true);
  for (const [name, draw] of Object.entries(scenes)) await shoot(name, scene(draw), BW, BH, false);
  await browser.close();
})();
