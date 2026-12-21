// School Schedule — бесплатный локальный виджет для Scriptable
// Запусти в Scriptable для редактирования. Добавь этот же скрипт на экран «Домой» как виджет.
// Данные хранятся только на этом iPhone.

const fm = FileManager.local();
const dataPath = fm.joinPath(fm.documentsDirectory(), "school-schedule.json");
const dayKeys = ["sun", "mon", "tue", "wed", "thu", "fri", "sat"];
const dayNames = { mon:"Понедельник", tue:"Вторник", wed:"Среда", thu:"Четверг", fri:"Пятница", sat:"Суббота", sun:"Воскресенье" };
const dayOrder = ["mon","tue","wed","thu","fri","sat","sun"];

function emptySchedule() {
  const days = {};
  for (const key of dayOrder) days[key] = [];
  return { version: 1, days };
}
function loadSchedule() {
  try {
    if (fm.fileExists(dataPath)) {
      const parsed = JSON.parse(fm.readString(dataPath));
      const base = emptySchedule();
      for (const key of dayOrder) {
        if (Array.isArray(parsed.days?.[key])) base.days[key] = parsed.days[key]
          .filter(x => x && typeof x.subject === "string")
          .map(x => ({ subject:String(x.subject), start:String(x.start||"08:30"), end:String(x.end||"09:15"), room:String(x.room||"") }))
          .sort((a,b) => a.start.localeCompare(b.start));
      }
      return base;
    }
  } catch (e) { console.error(e); }
  return emptySchedule();
}
function minutes(t) {
  const p = String(t).split(":").map(Number);
  return p.length === 2 ? p[0]*60+p[1] : 0;
}
function validTime(t) { return /^([01]\d|2[0-3]):[0-5]\d$/.test(t); }

async function editSchedule() {
  const schedule = loadSchedule();
  const initial = JSON.stringify(schedule).replace(/</g, "\\u003c");
  const html = `<!doctype html><html lang="ru"><head><meta name="viewport" content="width=device-width,initial-scale=1,maximum-scale=1"><meta charset="utf-8"><style>
  :root{color-scheme:light dark;--bg:#f4f4f8;--card:#fff;--ink:#17171b;--muted:#777783;--accent:#a1001f;--line:#e7e7ec}
  @media(prefers-color-scheme:dark){:root{--bg:#111114;--card:#1d1d22;--ink:#f6f6f8;--muted:#a3a3ad;--line:#34343b}}
  *{box-sizing:border-box}body{margin:0;padding:20px 16px 36px;background:var(--bg);color:var(--ink);font:16px -apple-system,BlinkMacSystemFont,sans-serif}
  h1{font-size:27px;margin:8px 0 5px;letter-spacing:-.7px}.sub{color:var(--muted);font-size:13px;margin-bottom:18px}
  .days{display:flex;gap:7px;overflow:auto;padding:2px 0 12px}.day{border:0;border-radius:12px;padding:10px 13px;background:var(--card);color:var(--ink);white-space:nowrap;font-weight:600}.day.active{background:var(--accent);color:white}
  .lesson{background:var(--card);border:1px solid var(--line);border-radius:16px;padding:13px;margin:9px 0;display:grid;grid-template-columns:1fr 1fr;gap:9px}
  .lesson input{min-width:0;width:100%;border:1px solid var(--line);background:var(--bg);color:var(--ink);border-radius:10px;padding:11px;font-size:15px}
  .lesson .subject{grid-column:1/-1}.lesson .room{grid-column:1/-1}
  .remove{grid-column:1/-1;border:0;background:transparent;color:var(--accent);text-align:right;padding:5px;font-weight:600}
  .add,.save{width:100%;border:0;border-radius:14px;padding:15px;font-size:16px;font-weight:700;margin-top:10px}
  .add{background:var(--card);color:var(--accent);border:1px solid var(--line)}.save{background:var(--accent);color:white}
  .empty{color:var(--muted);text-align:center;padding:30px 12px;background:var(--card);border-radius:16px}
  .hint{color:var(--muted);font-size:12px;line-height:1.45;margin:14px 3px}
  </style></head><body><h1>Моё расписание</h1><div class="sub">Заполни только свои уроки. Всё сохраняется на этом iPhone.</div>
  <div class="days" id="days"></div><div id="list"></div>
  <button class="add" onclick="addLesson()">＋ Добавить урок</button>
  <div class="hint">Время указывай в формате 08:30. Уроки автоматически сортируются по времени. Большой виджет покажет весь день.</div>
  <button class="save" onclick="save()">Сохранить расписание</button><button class="add" onclick="cancel()">Закрыть без сохранения</button>
  <script>
  const data = ${initial}; let active="mon";
  const names={mon:"Пн",tue:"Вт",wed:"Ср",thu:"Чт",fri:"Пт",sat:"Сб",sun:"Вс"};
  function esc(s){return String(s??"").replace(/[&<>"']/g,c=>({"&":"&amp;","<":"&lt;",">":"&gt;",'"':"&quot;","'":"&#39;"}[c]));}
  function renderDays(){document.getElementById("days").innerHTML=Object.keys(names).map(k=>'<button class="day '+(active===k?'active':'')+'" onclick="active=\''+k+'\';render()">'+names[k]+'</button>').join("");}
  function render(){
    renderDays(); const items=data.days[active]||[]; const root=document.getElementById("list");
    if(!items.length){root.innerHTML='<div class="empty">На этот день уроков пока нет</div>';return;}
    root.innerHTML=items.map((x,i)=>'<div class="lesson"><input class="subject" placeholder="Предмет" value="'+esc(x.subject)+'" oninput="data.days[active]['+i+'].subject=this.value"><input type="time" value="'+esc(x.start)+'" oninput="data.days[active]['+i+'].start=this.value"><input type="time" value="'+esc(x.end)+'" oninput="data.days[active]['+i+'].end=this.value"><input class="room" placeholder="Кабинет (необязательно)" value="'+esc(x.room)+'" oninput="data.days[active]['+i+'].room=this.value"><button class="remove" onclick="data.days[active].splice('+i+',1);render()">Удалить урок</button></div>').join("");
  }
  function addLesson(){data.days[active].push({subject:"",start:"08:30",end:"09:15",room:""});render();}
  function save(){
    for(const k of Object.keys(data.days)){
      data.days[k]=data.days[k].filter(x=>x.subject.trim()).map(x=>({...x,subject:x.subject.trim()})).sort((a,b)=>a.start.localeCompare(b.start));
      for(const x of data.days[k]){if(!/^([01]\\d|2[0-3]):[0-5]\\d$/.test(x.start)||!/^([01]\\d|2[0-3]):[0-5]\\d$/.test(x.end)||x.start>=x.end){alert("Проверь время уроков: начало должно быть раньше окончания.");return;}}
    }
    window.__scheduleData = data;
    window.__saveToHost();
    document.querySelector(".save").textContent="Сохранено ✓";
  }
  function cancel(){window.__cancelToHost();}
  render();
  </script></body></html>`;
  const web = new WebView();
  await web.loadHTML(html);
  // Register callbacks before showing the editor. Save/Cancel resolves this promise.
  const savePromise = web.evaluateJavaScript(
    "window.__saveToHost = () => completion(JSON.stringify(window.__scheduleData)); window.__cancelToHost = () => completion('CANCEL');",
    true
  );
  await web.present(true);
  let result;
  try { result = await savePromise; } catch (e) { result = null; }
  if (result && result !== "WAITING" && result !== "CANCEL") {
    const next = JSON.parse(result);
    fm.writeString(dataPath, JSON.stringify(next));
    const n = dayOrder.reduce((sum,k)=>sum+next.days[k].length,0);
    const a = new Alert(); a.title = "Расписание сохранено"; a.message = "Уроков сохранено: " + n + ". Обнови виджет, если изменения появились не сразу."; a.addAction("Готово"); await a.present();
  }
}

function lessonStatus(lessons) {
  const now = new Date(), m = now.getHours()*60+now.getMinutes();
  const current = lessons.findIndex(x => m >= minutes(x.start) && m < minutes(x.end));
  if (current >= 0) return { label:"СЕЙЧАС УРОК", index:current };
  const next = lessons.findIndex(x => m < minutes(x.start));
  if (next >= 0) return { label: current < 0 && lessons.some(x=>m>=minutes(x.end)) ? "ПЕРЕМЕНА" : "ДАЛЬШЕ ПО РАСПИСАНИЮ", index:next };
  return { label: lessons.length ? "УРОКИ ЗАКОНЧИЛИСЬ" : "СЕГОДНЯ БЕЗ УРОКОВ", index:-1 };
}
function addLessonRow(stack, x, highlight, compact) {
  const row = stack.addStack(); row.layoutHorizontally(); row.centerAlignContent(); row.spacing = compact ? 5 : 7;
  const time = row.addText(x.start); time.font = Font.semiboldSystemFont(compact ? 9 : 11); time.textColor = Color.gray(); time.minimumScaleFactor = 0.8;
  const name = row.addText(x.subject); name.font = Font.mediumSystemFont(compact ? 10 : 12); name.textColor = highlight ? Color.white() : Color.dynamic(new Color("#202027"), new Color("#f4f4f6")); name.lineLimit = 1; name.minimumScaleFactor = 0.65;
  if (x.room) { const room = row.addText(x.room); room.font = Font.systemFont(compact ? 8 : 10); room.textColor = highlight ? new Color("#ffffff",0.75) : Color.gray(); }
}
async function makeWidget() {
  const schedule = loadSchedule();
  const todayKey = dayKeys[new Date().getDay()];
  const lessons = schedule.days[todayKey] || [];
  const status = lessonStatus(lessons);
  const w = new ListWidget();
  w.backgroundColor = Color.dynamic(new Color("#ffffff"), new Color("#19191e"));
  w.setPadding(13,13,12,13);
  const header = w.addStack(); header.layoutHorizontally();
  const title = header.addText("РАСПИСАНИЕ"); title.font = Font.boldSystemFont(10); title.textColor = new Color("#a1001f");
  header.addSpacer();
  const day = header.addText(dayNames[todayKey].toUpperCase()); day.font = Font.semiboldSystemFont(10); day.textColor = Color.gray();
  w.addSpacer(7);
  const statusText = w.addText(status.label); statusText.font = Font.boldSystemFont(10); statusText.textColor = Color.gray();
  w.addSpacer(5);
  if (!lessons.length) {
    const empty = w.addText("На сегодня уроков нет"); empty.font = Font.semiboldSystemFont(15); empty.textColor = Color.dynamic(new Color("#22222a"), new Color("#f4f4f6"));
  } else {
    const family = config.widgetFamily || "large";
    const max = family === "large" ? lessons.length : family === "medium" ? 4 : 1;
    const visible = lessons.slice(0,max);
    const compact = family === "large" && lessons.length > 9;
    for (let i=0;i<visible.length;i++) {
      const x = visible[i];
      const isCurrent = i === status.index && status.label === "СЕЙЧАС УРОК";
      if (isCurrent) {
        const pill = w.addStack(); pill.backgroundColor = new Color("#a1001f"); pill.cornerRadius = 7; pill.setPadding(5,7,5,7);
        addLessonRow(pill,x,true,compact);
      } else addLessonRow(w,x,false,compact);
      if (i !== visible.length-1) w.addSpacer(compact ? 2 : family === "large" ? 5 : 7);
    }
    if (lessons.length > visible.length) {
      w.addSpacer(4); const more = w.addText("Ещё " + (lessons.length-visible.length) + " урок(ов)"); more.font = Font.systemFont(10); more.textColor = Color.gray();
    }
  }
  w.addSpacer();
  const footer = w.addText("Открой Scriptable, чтобы изменить расписание"); footer.font = Font.systemFont(8); footer.textColor = Color.gray(); footer.lineLimit = 1;
  w.refreshAfterDate = new Date(Date.now()+20*60*1000);
  return w;
}

if (config.runsInWidget) {
  const widget = await makeWidget();
  Script.setWidget(widget);
} else {
  await editSchedule();
}
Script.complete();
