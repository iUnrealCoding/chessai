(function () {
  "use strict";
  if (window.__chessAiLabLoaded) return;
  window.__chessAiLabLoaded = true;
  const ext = (typeof browser !== "undefined" && browser.runtime) ? browser : (typeof chrome !== "undefined" ? chrome : null);
  let running = false, depth = 11, engine = null, pollTimer = null;
  let currentFen = "", sideToMove = "w", playerColor = "w", boardFlipped = false;
  const STYLES = `:root{--cai-bg:rgba(18,18,24,.96);--cai-panel:rgba(30,30,40,.95);--cai-accent:#d4a84b;--cai-text:#f0f0f5;--cai-muted:#9a9aaa;--cai-border:rgba(255,255,255,.08);--cai-ok:#4ade80;--cai-eval-w:#e8e8e8;--cai-eval-b:#2a2a35}.cai-panel{position:fixed;top:80px;right:16px;width:min(320px,calc(100vw - 32px));background:var(--cai-bg);border:1px solid var(--cai-border);border-radius:16px;z-index:2147483646;color:var(--cai-text);font-family:system-ui,-apple-system,sans-serif;box-shadow:0 20px 50px rgba(0,0,0,.5);backdrop-filter:blur(16px);-webkit-backdrop-filter:blur(16px);overflow:hidden}@media (max-width:768px){.cai-panel{top:auto;bottom:12px;left:12px;right:12px;width:auto}}.cai-header{display:flex;align-items:center;justify-content:space-between;gap:8px;padding:12px 14px;background:var(--cai-panel);border-bottom:1px solid var(--cai-border);cursor:move;touch-action:none;user-select:none}.cai-title{font-weight:700;font-size:14px}.cai-title span{color:var(--cai-accent)}.cai-badge{font-size:10px;font-weight:600;text-transform:uppercase;letter-spacing:.04em;padding:3px 8px;border-radius:999px;border:1px solid var(--cai-border);color:var(--cai-muted)}.cai-badge.on{color:var(--cai-ok);border-color:rgba(74,222,128,.4);background:rgba(74,222,128,.12)}.cai-body{padding:16px}.cai-btn{width:100%;border:0;border-radius:10px;padding:12px;font-weight:600;font-size:14px;cursor:pointer}.cai-btn.start{background:linear-gradient(135deg,var(--cai-accent),#b8942f);color:#1a1a1a}.cai-btn.stop{background:linear-gradient(135deg,#dc2626,#b91c1c);color:#fff}.cai-label{display:flex;justify-content:space-between;font-size:11px;color:var(--cai-muted);margin:14px 0 6px;text-transform:uppercase;letter-spacing:.04em}.cai-depth{color:var(--cai-accent);font-family:ui-monospace,monospace;font-weight:700}.cai-slider{width:100%;accent-color:var(--cai-accent)}.cai-move-box{margin-top:14px;padding:12px;border-radius:12px;background:var(--cai-panel);border:1px solid var(--cai-border)}.cai-move-label{font-size:11px;color:var(--cai-muted);text-transform:uppercase;margin-bottom:8px}.cai-best{font-family:ui-monospace,monospace;font-size:22px;text-align:center;min-height:48px;display:grid;place-items:center;border-radius:8px;background:rgba(255,255,255,.03)}.cai-best.busy{color:var(--cai-muted)}.cai-best.ready{color:var(--cai-accent)}.cai-eval{margin-top:12px;height:20px;border-radius:10px;background:var(--cai-eval-b);position:relative;overflow:hidden}.cai-eval>i{position:absolute;left:0;top:0;bottom:0;width:50%;background:linear-gradient(90deg,var(--cai-eval-w),#c0c0c0);transition:width .35s ease}.cai-eval>b{position:absolute;right:8px;top:50%;transform:translateY(-50%);font-size:11px;font-family:ui-monospace,monospace}.cai-meta{margin-top:10px;font-size:11px;color:var(--cai-muted);line-height:1.4}.cai-foot{padding:10px 14px;border-top:1px solid var(--cai-border);font-size:10px;color:var(--cai-muted);text-align:center}.cai-hl{position:absolute;border-radius:4px;pointer-events:none;z-index:100;box-shadow:inset 0 0 0 3px #3b82f6;background:rgba(59,130,246,.28)}.cai-disclaimer{margin-top:10px;font-size:10px;line-height:1.35;color:#b8a070;border:1px solid rgba(212,168,75,.25);background:rgba(212,168,75,.06);border-radius:8px;padding:8px}`;
  function injectStyles(){if(document.getElementById("cai-styles"))return;const el=document.createElement("style");el.id="cai-styles";el.textContent=STYLES;document.documentElement.appendChild(el);}
  function boardEl(){return document.querySelector("wc-chess-board")||document.querySelector("chess-board")||document.querySelector(".board");}
  function getPlacementFen(){
    const board=boardEl();if(!board)return"";
    const files="abcdefgh";const cells=Array.from({length:64},()=>"");
    for(const p of board.querySelectorAll(".piece")){
      const classes=Array.from(p.classList);
      const pieceClass=classes.find(c=>c.length===2&&(c[0]==="w"||c[0]==="b")&&"prnbqk".includes(c[1]));
      if(!pieceClass)continue;
      let file=-1,rank=-1;
      for(const c of classes){
        let m=c.match(/^square-([1-8])([1-8])$/);
        if(m){file=Number(m[1])-1;rank=Number(m[2]);break;}
        m=c.match(/^square-([a-h])([1-8])$/i);
        if(m){file=files.indexOf(m[1].toLowerCase());rank=Number(m[2]);break;}
      }
      if(file<0||rank<1)continue;
      cells[(8-rank)*8+file]=pieceClass[0]==="w"?pieceClass[1].toUpperCase():pieceClass[1];
    }
    if(cells.filter(Boolean).length<2)return"";
    const ranks=[];
    for(let r=0;r<8;r++){let row="",empty=0;for(let f=0;f<8;f++){const ch=cells[r*8+f];if(!ch)empty++;else{if(empty){row+=empty;empty=0;}row+=ch;}}if(empty)row+=empty;ranks.push(row);}
    return ranks.join("/");
  }
  function detectOrientation(){
    const board=boardEl();if(!board)return false;
    if(board.classList.contains("flipped"))return true;
    const orient=(board.getAttribute("orientation")||board.getAttribute("data-color")||"").toLowerCase();
    if(orient==="black")return true;if(orient==="white")return false;
    const cls=Array.from(board.classList).join(" ");
    if(/\bis-black\b/.test(cls))return true;if(/\bis-white\b/.test(cls))return false;
    return false;
  }
  function clearHighlights(){document.querySelectorAll(".cai-hl").forEach(n=>n.remove());}
  function applyHighlights(uci){
    clearHighlights();if(!uci||uci.length<4||uci==="(none)")return;
    const board=boardEl();if(!board)return;
    const files="abcdefgh";
    function place(sq){
      const file=files.indexOf(sq[0]),rank=Number(sq[1]);if(file<0||rank<1)return;
      const rect=board.getBoundingClientRect();const col=boardFlipped?7-file:file;const row=boardFlipped?rank-1:8-rank;const size=rect.width/8;
      const hl=document.createElement("div");hl.className="cai-hl";hl.style.left=col*size+"px";hl.style.top=row*size+"px";hl.style.width=size+"px";hl.style.height=size+"px";
      if(getComputedStyle(board).position==="static")board.style.position="relative";
      board.appendChild(hl);
    }
    place(uci.slice(0,2));place(uci.slice(2,4));
    const arrow=document.getElementById("cai-arrow");if(arrow){arrow.style.display="block";arrow.textContent=uci.slice(0,2)+" → "+uci.slice(2,4);}
  }
  function updateEval(cp,stm){
    const fill=document.getElementById("cai-eval-fill"),label=document.getElementById("cai-eval-label");if(!fill||!label)return;
    let whiteCp=stm==="w"?cp:-cp;const clamped=Math.max(-800,Math.min(800,whiteCp));fill.style.width=(50+(clamped/800)*50)+"%";label.textContent=(whiteCp/100).toFixed(1);
  }
  function createEngineWorker(){
    try{if(ext?.runtime?.getURL)return new Worker(ext.runtime.getURL("scripts/stockfish.js"));}catch(e){console.debug("[ChessAI] bundled worker unavailable",e);}
    for(const path of["/bundles/app/js/vendor/jschessengine/stockfish.asm.1abfa10c.js","/bundles/app/js/vendor/jschessengine/stockfish.js"]){try{return new Worker(path);}catch{}}
    throw new Error("No Stockfish worker available. Run npm install && npm run vendor:stockfish, then reload the extension.");
  }
  function stopAnalysis(){
    running=false;if(pollTimer){clearInterval(pollTimer);pollTimer=null;}if(engine){try{engine.terminate();}catch{}engine=null;}
    clearHighlights();
    const btn=document.getElementById("cai-toggle"),badge=document.getElementById("cai-badge"),best=document.getElementById("cai-best");
    if(btn){btn.className="cai-btn start";btn.textContent="Start Analysis";}
    if(badge){badge.classList.remove("on");badge.textContent="Ready";}
    if(best){best.textContent="Stopped";best.className="cai-best busy";}
  }
  function startAnalysis(){
    const board=boardEl();if(!board){alert("Chess board not found. Open a Chess.com board page first.");return false;}
    boardFlipped=detectOrientation();playerColor=boardFlipped?"b":"w";
    const placement=getPlacementFen();if(!placement){alert("Could not read the board pieces yet. Wait for the board to finish loading, then try again.");return false;}
    const startPlacement="rnbqkbnr/pppppppp/8/8/8/8/PPPPPPPP/RNBQKBNR";
    sideToMove=placement===startPlacement?"w":playerColor;currentFen=placement+" "+sideToMove;
    const colorEl=document.getElementById("cai-color");if(colorEl)colorEl.textContent=playerColor==="w"?"White orientation":"Black orientation";
    stopAnalysis();running=true;
    try{engine=createEngineWorker();}catch(err){alert(String(err.message||err));running=false;return false;}
    engine.onmessage=(event)=>{
      const data=String(event.data||"");
      if(data.startsWith("bestmove")){const mv=data.split(/\s+/)[1]||"";const best=document.getElementById("cai-best");if(best){best.textContent=mv.length>=4?mv.slice(0,2)+" → "+mv.slice(2,4):mv;best.className="cai-best ready";}applyHighlights(mv);}
      else if(data.startsWith("info")&&data.includes("score cp")){const m=data.match(/score cp (-?\d+)/);if(m)updateEval(Number(m[1]),sideToMove);}
    };
    function analyze(){const best=document.getElementById("cai-best");if(best){best.textContent="Analyzing…";best.className="cai-best busy";}engine.postMessage("position fen "+currentFen);engine.postMessage("go depth "+depth);}
    analyze();
    pollTimer=setInterval(()=>{
      if(!running||!engine)return;
      const nextPlacement=getPlacementFen();if(!nextPlacement)return;
      if(nextPlacement.split("/").length!==8)return;
      const nextFen=nextPlacement+" "+sideToMove;if(nextFen===currentFen)return;
      sideToMove=sideToMove==="w"?"b":"w";currentFen=nextPlacement+" "+sideToMove;clearHighlights();analyze();
    },250);
    const btn=document.getElementById("cai-toggle"),badge=document.getElementById("cai-badge");
    if(btn){btn.className="cai-btn stop";btn.textContent="Stop Analysis";}
    if(badge){badge.classList.add("on");badge.textContent="Live";}
    return true;
  }
  function setupDrag(panel){
    const header=panel.querySelector(".cai-header");if(!header)return;let drag=null;
    header.addEventListener("pointerdown",(e)=>{if(e.button!==0)return;e.preventDefault();const rect=panel.getBoundingClientRect();drag={x:e.clientX,y:e.clientY,l:rect.left,t:rect.top};panel.style.left=rect.left+"px";panel.style.top=rect.top+"px";panel.style.right="auto";header.setPointerCapture?.(e.pointerId);});
    header.addEventListener("pointermove",(e)=>{if(!drag)return;const l=Math.max(0,Math.min(window.innerWidth-panel.offsetWidth,drag.l+e.clientX-drag.x));const t=Math.max(0,Math.min(window.innerHeight-panel.offsetHeight,drag.t+e.clientY-drag.y));panel.style.left=l+"px";panel.style.top=t+"px";});
    const end=()=>{drag=null;};header.addEventListener("pointerup",end);header.addEventListener("pointercancel",end);
  }
  function mountPanel(){
    if(document.getElementById("cai-panel"))return;injectStyles();
    const panel=document.createElement("div");panel.id="cai-panel";panel.className="cai-panel";
    panel.innerHTML=`<div class="cai-header"><div class="cai-title">Chess<span>AI</span> Lab</div><div class="cai-badge" id="cai-badge">Ready</div></div><div class="cai-body"><button class="cai-btn start" id="cai-toggle">Start Analysis</button><div class="cai-label"><span>Depth</span><span class="cai-depth" id="cai-depth">${depth}</span></div><input class="cai-slider" id="cai-slider" type="range" min="1" max="25" value="${depth}"><div class="cai-move-box"><div class="cai-move-label">Engine suggestion</div><div class="cai-best busy" id="cai-best">Waiting…</div><div class="cai-eval"><i id="cai-eval-fill"></i><b id="cai-eval-label">0.0</b></div><div class="cai-meta" id="cai-arrow" style="display:none;text-align:center;margin-top:8px;color:var(--cai-accent)"></div><div class="cai-meta" id="cai-color">Orientation unknown</div></div><div class="cai-disclaimer">Learning / study tool only. Do not use in rated or competitive games. Respect Chess.com fair-play rules.</div></div><div class="cai-foot">Local analysis · educational use</div>`;
    document.documentElement.appendChild(panel);setupDrag(panel);
    document.getElementById("cai-toggle").addEventListener("click",()=>{if(running)stopAnalysis();else startAnalysis();});
    document.getElementById("cai-slider").addEventListener("input",(e)=>{depth=Number(e.target.value)||11;document.getElementById("cai-depth").textContent=String(depth);if(running&&engine){engine.postMessage("position fen "+currentFen);engine.postMessage("go depth "+depth);}});
  }
  function boot(){mountPanel();}
  if(document.readyState==="loading")document.addEventListener("DOMContentLoaded",boot);else boot();
})();
