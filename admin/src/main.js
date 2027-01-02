import Anthropic from '@anthropic-ai/sdk';
import { extractQuestions, checkKey, fileToBase64 } from './claude.js';
import { GitHub } from './github.js';
import { validate, buildFiles } from './exam.js';
import { StatsView } from './stats.js';
import { MissedView } from './missed.js';
import { ReportsView } from './reports.js';
import { ReviewersView } from './reviewers.js';
import { DeviceDataView } from './device_data.js';
import { SigningView } from './signing.js';
import { TelegramView } from './telegram.js';
import { TutorSwitchView } from './tutor_switch.js';

const $ = (id) => document.getElementById(id);
const SETTINGS_KEY = 'tawjihi-admin-settings';
const DRAFT_KEY = 'tawjihi-admin-draft';
const DEFAULT_REPO = 'yhejazi2016/tawjihi-exams';

let settings = JSON.parse(localStorage.getItem(SETTINGS_KEY) || '{}');
let index = null; // data/index.json from the repository
let files = []; // File objects waiting to be sent
let draft = JSON.parse(localStorage.getItem(DRAFT_KEY) || 'null');

// ---------- small helpers ----------
let toastTimer;
function toast(msg, kind = '') {
  const t = $('toast');
  t.textContent = msg;
  t.className = kind;
  t.hidden = false;
  clearTimeout(toastTimer);
  toastTimer = setTimeout(() => (t.hidden = true), kind === 'error' ? 9000 : 4000);
}

let shownStep = 'upload';
const STEPS = ['stats', 'missed', 'reports', 'reviewers', 'upload', 'review', 'settings'];
function show(step) {
  shownStep = step;
  for (const s of STEPS) $(`step-${s}`).hidden = s !== step;
  document.querySelectorAll('.tab').forEach((b) => b.classList.toggle('active', b.dataset.step === step));
  if (step === 'stats') openStats();
  if (step === 'missed') openServerView(MissedView, 'step-missed');
  if (step === 'reports') openServerView(ReportsView, 'step-reports');
  if (step === 'reviewers') openServerView(ReviewersView, 'step-reviewers');
  if (step === 'settings') {
    openServerView(TutorSwitchView, 'tutorSwitch');
    openServerView(TelegramView, 'telegram');
    openServerView(DeviceDataView, 'deviceData');
    new SigningView($('signing'), settings.repo || DEFAULT_REPO).load();
  }
}

// ---------- stats ----------
let stats = null;
function openStats() {
  const repo = settings.repo || DEFAULT_REPO;
  if (!stats || stats.repo !== repo) {
    stats = new StatsView($('step-stats'), {
      repo,
      readIndex: settings.githubToken ? async () => (await github().readJson('data/index.json')).json : null,
    });
    stats.load();
  }
}

// ---------- most missed, reports ----------
const views = {}; // element id -> {view, loaded: time in ms}
function openServerView(View, id) {
  const view = new View($(id), {
    server: __TUTOR_URL__,
    repo: settings.repo || DEFAULT_REPO,
    token: settings.githubToken,
    openSettings: () => show('settings'),
    toast,
    github,
    errorMessage,
    onRequests: showJoinCount,
  });
  views[id] = { view, loaded: Date.now() };
  view.load();
}

/** True while reloading a page would lose typing, a code shown once, or work under way. */
const inUse = (id) => Boolean($(id).querySelector('form, textarea, .invite, button:disabled'));

/**
 * The panel often stays open on a phone for hours. Coming back to it must show
 * what arrived meanwhile, and not the list as it was when it was opened.
 */
const STALE_MS = 30_000;
function refreshShown() {
  checkJoinRequests();
  const id = `step-${shownStep}`;
  if (!['reports', 'reviewers'].includes(shownStep) || !views[id]) return;
  if (Date.now() - views[id].loaded < STALE_MS || inUse(id)) return;
  views[id].loaded = Date.now();
  views[id].view.load();
}

/** Teachers' requests, questions and exams waiting for an answer, on the tab itself so they are not missed. */
function showJoinCount(n) {
  $('joinCount').textContent = n;
  $('joinCount').hidden = !n;
}

async function checkJoinRequests() {
  if (!__TUTOR_URL__ || !settings.githubToken) return;
  const res = await fetch(`${__TUTOR_URL__}admin/reviewers/requests`, {
    headers: { Authorization: `Bearer ${settings.githubToken}` },
  }).catch(() => null);
  if (!res?.ok) return;
  const { requests, questions, exams = 0 } = await res.json();
  showJoinCount(requests.length + questions + exams);
}

function github() {
  return new GitHub(settings.githubToken, settings.repo || DEFAULT_REPO);
}

function saveDraft() {
  if (!draft) return localStorage.removeItem(DRAFT_KEY);
  try {
    localStorage.setItem(DRAFT_KEY, JSON.stringify(draft));
  } catch {
    toast('المسودة كبيرة على ذاكرة المتصفح، فلن تُحفظ إن أغلقت الصفحة. انشرها قبل الإغلاق.', 'error');
  }
}

function errorMessage(e) {
  if (e instanceof Anthropic.AuthenticationError) return 'مفتاح Claude غير صحيح. راجعه في الإعدادات.';
  if (e instanceof Anthropic.PermissionDeniedError) return 'مفتاح Claude لا يملك صلاحية هذا النموذج.';
  if (e instanceof Anthropic.RateLimitError) return 'تجاوزت حد الاستخدام في Claude. انتظر دقيقة ثم أعد المحاولة.';
  if (e instanceof Anthropic.BadRequestError) return `رفض Claude الطلب: ${e.message}`;
  if (e instanceof Anthropic.APIUserAbortError) return 'أُلغي الاستخراج.';
  if (e instanceof Anthropic.APIConnectionError) return 'تعذر الاتصال بـ Claude. تحقق من الإنترنت.';
  if (e instanceof Anthropic.APIError) return `خطأ من Claude (${e.status ?? ''}): ${e.message}`;
  if (e.status === 401) return 'رمز GitHub غير صحيح أو منتهي. راجعه في الإعدادات.';
  if (e.status === 403 || e.status === 404) return 'رمز GitHub لا يملك صلاحية الكتابة على المستودع.';
  if (e.status === 409 || e.status === 422) return 'تغيّر المستودع أثناء النشر. اضغط نشر مرة أخرى.';
  return e.message || String(e);
}

// ---------- settings ----------
function fillSettings() {
  $('anthropicKey').value = settings.anthropicKey || '';
  $('githubToken').value = settings.githubToken || '';
  $('repo').value = settings.repo || DEFAULT_REPO;
}

$('saveSettings').onclick = async () => {
  settings = {
    anthropicKey: $('anthropicKey').value.trim(),
    githubToken: $('githubToken').value.trim(),
    repo: $('repo').value.trim() || DEFAULT_REPO,
  };
  localStorage.setItem(SETTINGS_KEY, JSON.stringify(settings));
  toast('حُفظت الإعدادات', 'ok');
  openServerView(TutorSwitchView, 'tutorSwitch');
  openServerView(TelegramView, 'telegram');
  await loadIndex();
};

$('testSettings').onclick = async () => {
  const out = [];
  try {
    await checkKey($('anthropicKey').value.trim());
    out.push('✓ مفتاح Claude يعمل');
  } catch (e) {
    out.push('✗ ' + errorMessage(e));
  }
  try {
    await new GitHub($('githubToken').value.trim(), $('repo').value.trim() || DEFAULT_REPO).checkWrite();
    out.push('✓ رمز GitHub يملك صلاحية الكتابة');
  } catch (e) {
    out.push('✗ ' + errorMessage(e));
  }
  toast(out.join('\n'), out.every((l) => l.startsWith('✓')) ? 'ok' : 'error');
};

$('clearSettings').onclick = () => {
  localStorage.removeItem(SETTINGS_KEY);
  settings = {};
  fillSettings();
  openServerView(TutorSwitchView, 'tutorSwitch');
  openServerView(TelegramView, 'telegram');
  toast('مُسحت المفاتيح من هذا المتصفح');
};

// ---------- upload ----------
async function loadIndex() {
  if (!settings.githubToken) return;
  try {
    index = (await github().readJson('data/index.json')).json;
    const sel = $('subject');
    const current = sel.value;
    sel.innerHTML = index.subjects.map((s) => `<option value="${s.id}">${s.name}</option>`).join('');
    if (current) sel.value = current;
  } catch (e) {
    toast('تعذر قراءة قائمة المواد: ' + errorMessage(e), 'error');
  }
}

function renderFiles() {
  $('fileList').innerHTML = '';
  files.forEach((f, i) => {
    const li = document.createElement('li');
    li.innerHTML = `<span></span><button>إزالة</button>`;
    li.firstChild.textContent = `${f.name} (${(f.size / 1024 / 1024).toFixed(1)} MB)`;
    li.lastChild.onclick = () => {
      files.splice(i, 1);
      renderFiles();
    };
    $('fileList').append(li);
  });
}

function addFiles(list) {
  const ok = ['application/pdf', 'image/png', 'image/jpeg', 'image/webp', 'image/gif'];
  for (const f of list) {
    if (ok.includes(f.type)) files.push(f);
    else toast(`نوع غير مدعوم: ${f.name}`, 'error');
  }
  const total = files.reduce((n, f) => n + f.size, 0);
  if (total > 24 * 1024 * 1024) toast('حجم الملفات كبير (الحد قرابة 24MB). قسّم النموذج أو صغّر الصور.', 'error');
  renderFiles();
}

$('files').onchange = (e) => {
  addFiles(e.target.files);
  e.target.value = '';
};
const drop = $('drop');
drop.ondragover = (e) => {
  e.preventDefault();
  drop.classList.add('over');
};
drop.ondragleave = () => drop.classList.remove('over');
drop.ondrop = (e) => {
  e.preventDefault();
  drop.classList.remove('over');
  addFiles(e.dataTransfer.files);
};

$('type').onchange = () => {
  if (!$('title').dataset.touched) $('title').value = $('type').value === 'final' ? 'الامتحان الوزاري' : 'النموذج التجريبي';
};
$('title').oninput = () => ($('title').dataset.touched = '1');

function readMeta() {
  return {
    subject: $('subject').value,
    type: $('type').value,
    year: Number($('year').value),
    session: $('session').value,
    title: $('title').value,
    duration: Number($('duration').value),
    source: $('source').value,
  };
}

let controller = null;
$('extract').onclick = async () => {
  if (controller) {
    controller.abort();
    return;
  }
  if (!settings.anthropicKey || !settings.githubToken) {
    show('settings');
    return toast('أدخل مفتاح Claude ورمز GitHub أولاً', 'error');
  }
  if (!files.length) return toast('اختر ملفات النموذج أولاً', 'error');
  const meta = readMeta();
  if (!meta.subject) return toast('اختر المادة', 'error');
  if (draft && !confirm('لديك مسودة لم تُنشر. استبدالها بالنموذج الجديد؟')) return;

  controller = new AbortController();
  $('extract').textContent = 'إلغاء';
  const started = Date.now();
  const tick = setInterval(() => {
    const s = Math.round((Date.now() - started) / 1000);
    if (!$('progress').dataset.chars) $('progress').textContent = `يقرأ Claude الملفات... ${s} ثانية`;
  }, 1000);
  delete $('progress').dataset.chars;
  try {
    const subjectName = index?.subjects.find((s) => s.id === meta.subject)?.name || meta.subject;
    const result = await extractQuestions({
      apiKey: settings.anthropicKey,
      files,
      meta,
      subjectName,
      notes: $('notes').value.trim(),
      signal: controller.signal,
      onProgress: (chars) => {
        $('progress').dataset.chars = chars;
        $('progress').textContent = `يكتب الأسئلة... ${Math.round((Date.now() - started) / 1000)} ثانية`;
      },
    });
    draft = {
      meta,
      notes: result.notes,
      questions: result.questions.map((q) => ({
        unit: q.unit,
        text: q.text,
        options: q.options,
        answer: q.answer,
        explanation: q.explanation,
        source: q.answer_source,
        confidence: q.confidence,
        figure: q.has_figure ? q.figure_description || 'يعتمد على شكل' : '',
        image: null,
      })),
    };
    saveDraft();
    files = [];
    renderFiles();
    $('progress').textContent = '';
    renderReview();
    show('review');
    toast(`استُخرج ${draft.questions.length} سؤالاً. راجعها قبل النشر.`, 'ok');
  } catch (e) {
    $('progress').textContent = '';
    toast(errorMessage(e), 'error');
  } finally {
    clearInterval(tick);
    controller = null;
    $('extract').textContent = 'استخراج الأسئلة';
  }
};

// ---------- review ----------
function renderReview() {
  const box = $('questions');
  box.innerHTML = '';
  if (!draft) {
    $('reviewTitle').textContent = 'لا توجد مسودة';
    $('reviewStats').textContent = 'ارفع نموذجاً من تبويب الرفع.';
    $('aiNotes').hidden = true;
    return;
  }
  const subjectName = index?.subjects.find((s) => s.id === draft.meta.subject)?.name || draft.meta.subject;
  $('reviewTitle').textContent = `${subjectName}: ${draft.meta.title} ${draft.meta.year}`;
  updateStats();
  $('aiNotes').hidden = !draft.notes;
  $('aiNotes').textContent = draft.notes ? 'ملاحظات Claude: ' + draft.notes : '';
  draft.questions.forEach((q, i) => box.append(questionCard(q, i)));
}

function updateStats() {
  const qs = draft.questions;
  const low = qs.filter((q) => q.confidence === 'low').length;
  const solved = qs.filter((q) => q.source === 'solved').length;
  const figs = qs.filter((q) => q.figure && !q.image).length;
  const parts = [`${qs.length} سؤال`];
  if (low) parts.push(`${low} تحتاج تدقيقاً`);
  if (solved) parts.push(`${solved} إجابتها من حل Claude`);
  if (figs) parts.push(`${figs} تحتاج صورة`);
  $('reviewStats').textContent = parts.join(' · ');
}

function questionCard(q, i) {
  const el = $('qTemplate').content.firstElementChild.cloneNode(true);
  const changed = () => {
    saveDraft();
    updateStats();
  };
  el.classList.toggle('low', q.confidence === 'low');
  el.querySelector('.qnum').textContent = `السؤال ${i + 1}`;
  const badge = el.querySelector('.badge');
  if (q.confidence === 'low') {
    badge.textContent = 'تحقق منه';
    badge.className = 'badge low';
  } else if (q.source === 'solved') {
    badge.textContent = 'إجابة من حل Claude';
    badge.className = 'badge solved';
  } else if (q.source === 'key') {
    badge.textContent = 'من مفتاح الإجابة';
  } else badge.hidden = true;

  const bind = (cls, key) => {
    const input = el.querySelector(cls);
    input.value = q[key] || '';
    input.oninput = () => {
      q[key] = input.value;
      changed();
    };
  };
  bind('.unit', 'unit');
  bind('.text', 'text');
  bind('.explanation', 'explanation');

  const fig = el.querySelector('.figure');
  fig.hidden = !q.figure;
  fig.textContent = q.figure ? 'شكل: ' + q.figure : '';

  // image
  const preview = el.querySelector('.preview');
  const unimage = el.querySelector('.unimage');
  const showImage = () => {
    preview.hidden = !q.image;
    unimage.hidden = !q.image;
    if (q.image) preview.src = `data:${q.image.mime};base64,${q.image.base64}`;
  };
  const setImage = async (blob) => {
    if (!blob?.type.startsWith('image/')) return toast('الملف ليس صورة', 'error');
    q.image = { mime: blob.type, base64: await fileToBase64(blob) };
    showImage();
    changed();
  };
  el.querySelector('.image').onchange = (e) => setImage(e.target.files[0]);
  el.querySelector('.paste').onclick = async () => {
    try {
      for (const item of await navigator.clipboard.read()) {
        const type = item.types.find((t) => t.startsWith('image/'));
        if (type) return setImage(await item.getType(type));
      }
      toast('لا توجد صورة في الحافظة. خذ لقطة للشكل أولاً.', 'error');
    } catch {
      toast('المتصفح لم يسمح بقراءة الحافظة. استخدم زر "صورة للسؤال".', 'error');
    }
  };
  unimage.onclick = () => {
    q.image = null;
    showImage();
    changed();
  };
  showImage();

  // options
  const opts = el.querySelector('.options');
  const renderOptions = () => {
    opts.innerHTML = '';
    q.options.forEach((o, j) => {
      const row = document.createElement('div');
      row.className = 'opt' + (q.answer === j ? ' correct' : '');
      row.innerHTML = `<input type="radio" title="الإجابة الصحيحة"><input type="text"><button title="حذف الخيار">✕</button>`;
      const [radio, text, del] = row.children;
      radio.name = `answer-${i}`;
      radio.checked = q.answer === j;
      radio.onchange = () => {
        q.answer = j;
        renderOptions();
        changed();
      };
      text.value = o;
      text.oninput = () => {
        q.options[j] = text.value;
        changed();
      };
      del.onclick = () => {
        q.options.splice(j, 1);
        if (q.answer === j) q.answer = -1;
        else if (q.answer > j) q.answer--;
        renderOptions();
        changed();
      };
      opts.append(row);
    });
  };
  renderOptions();
  el.querySelector('.addOption').onclick = () => {
    q.options.push('');
    renderOptions();
    changed();
  };

  el.querySelector('.remove').onclick = () => {
    if (!confirm(`حذف السؤال ${i + 1}؟`)) return;
    draft.questions.splice(i, 1);
    saveDraft();
    renderReview();
  };
  const move = (d) => {
    const j = i + d;
    if (j < 0 || j >= draft.questions.length) return;
    [draft.questions[i], draft.questions[j]] = [draft.questions[j], draft.questions[i]];
    saveDraft();
    renderReview();
  };
  el.querySelector('.up').onclick = () => move(-1);
  el.querySelector('.down').onclick = () => move(1);
  return el;
}

$('addQuestion').onclick = () => {
  if (!draft) return;
  draft.questions.push({ unit: '', text: '', options: ['', '', '', ''], answer: -1, explanation: '', source: 'manual', confidence: 'high', figure: '', image: null });
  saveDraft();
  renderReview();
  $('questions').lastElementChild.scrollIntoView({ behavior: 'smooth' });
};

$('discard').onclick = () => {
  if (!draft || !confirm('حذف المسودة نهائياً؟')) return;
  draft = null;
  saveDraft();
  renderReview();
  show('upload');
};

$('publish').onclick = async () => {
  if (!draft) return;
  const errors = validate(draft);
  if (errors.length) return toast('صحّح قبل النشر:\n' + errors.slice(0, 6).join('\n'), 'error');
  const unchecked = draft.questions.filter((q) => q.confidence === 'low').length;
  if (unchecked && !confirm(`${unchecked} سؤال معلّم "تحقق منه". هل راجعتها؟`)) return;
  $('publish').disabled = true;
  try {
    const gh = github();
    const { sha, json } = await gh.readJson('data/index.json');
    index = json;
    const m = draft.meta;
    const same = index.subjects.find((s) => s.id === m.subject)?.exams.filter((e) => e.year === m.year && e.session === m.session && e.type === m.type) || [];
    if (same.length && !confirm(`يوجد في التطبيق نموذج لنفس المادة والسنة والدورة:\n${same.map((e) => e.title).join('\n')}\n\nهل تريد إضافة هذا كورقة إضافية؟`)) return;
    const { id, files: out } = buildFiles(draft, index, gh.repo);
    await gh.commit(sha, out, `إضافة نموذج: ${id}`);
    draft = null;
    saveDraft();
    renderReview();
    show('upload');
    toast(`نُشر النموذج ${id}. يظهر في التطبيق بعد اكتمال البناء (قرابة 10 دقائق).`, 'ok');
  } catch (e) {
    toast('فشل النشر: ' + errorMessage(e), 'error');
  } finally {
    $('publish').disabled = false;
  }
};

// ---------- start ----------
document.querySelectorAll('.tab').forEach((b) => (b.onclick = () => show(b.dataset.step)));
$('year').value = new Date().getFullYear();
$('title').value = 'النموذج التجريبي';
fillSettings();
renderReview();
// The button under a Telegram alert opens the tab it is about.
const linked = location.hash.slice(1);
// The same button when the panel is already open in this tab.
window.addEventListener('hashchange', () => {
  const step = location.hash.slice(1);
  if (!settings.githubToken || !STEPS.includes(step)) return;
  if (step === shownStep) refreshShown();
  else show(step);
});
document.addEventListener('visibilitychange', () => {
  if (document.visibilityState === 'visible') refreshShown();
});
if (settings.githubToken && STEPS.includes(linked)) show(linked);
else if (!settings.anthropicKey || !settings.githubToken) show('settings');
else if (draft) show('review');
loadIndex().then(() => draft && renderReview());
checkJoinRequests();
