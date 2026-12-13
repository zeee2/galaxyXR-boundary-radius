'use strict';

const MOD = '/data/adb/modules/gxr_boundary_radius';
const LANG_KEY = 'gxr_boundary_lang';
const VALID_MODES = ['system', 'ko', 'ja', 'en', 'zh'];

const I18N = {
  ko: {
    htmlLang: 'ko',
    title: 'GXR 경계 반경',
    heading: 'GXR 경계 반경',
    subtitle: '0.1.0-beta.1 · AZF3 전용',
    langLabel: '언어',
    langSystem: '시스템 (자동)',
    radiusLabel: '원형 경계의 반경',
    sliderAria: '반경 조절',
    diameterPrefix: '지름 ',
    diameterSuffix: 'm · 큰 경계에 적용',
    saveBtn: '저장',
    resetBtn: '기본값 2m 저장',
    applyHint: '모듈을 활성화하고 저장하면 바로 적용됩니다. GXR 안전 영역 설정에서 ‘크게’를 선택하세요. 작은 경계는 기존 1.5m입니다.',
    refreshBtn: '상태 새로고침',
    statusChecking: 'KernelSU 연결 확인 중…',
    restoreNote: '복원: 기본값 2m를 저장하거나 모듈을 비활성화하세요. 비활성화는 수 초 이내 복원되며, 전원을 완전히 껐다 켜도 기본값으로 돌아옵니다.',
    disclaimer: '실험 배포본입니다. 실제 경고·패스스루 전환 거리는 아직 실기 검증 전입니다.',
    msgSaved: '저장·적용했습니다. 현재 반경을 확인하세요. 작은 경계를 사용 중이면 크게 선택 시 적용됩니다.',
    errRange: '0.5~10m 사이의 값을 0.1m 단위로 입력하세요.',
    errNoKsu: 'KernelSU 모듈의 WebUI에서 열어주세요.',
    errTimeout: '응답 시간이 초과되었습니다. 상태를 새로고침해 결과를 확인하세요.',
    errExec: '실행 실패'
  },
  ja: {
    htmlLang: 'ja',
    title: 'GXR 境界半径',
    heading: 'GXR 境界半径',
    subtitle: '0.1.0-beta.1 · AZF3 専用',
    langLabel: '言語',
    langSystem: 'システム (自動)',
    radiusLabel: '円形境界の半径',
    sliderAria: '半径を調整',
    diameterPrefix: '直径 ',
    diameterSuffix: 'm · 大サイズ境界に適用',
    saveBtn: '保存',
    resetBtn: 'デフォルト 2m を保存',
    applyHint: 'モジュールを有効化して保存すると即座に適用されます。GXR の安全エリア設定で「大」を選択してください。小サイズの境界は既定の 1.5m のままです。',
    refreshBtn: '状態を更新',
    statusChecking: 'KernelSU 接続を確認中…',
    restoreNote: '復元: デフォルトの 2m を保存するか、モジュールを無効化してください。無効化すると数秒以内に復元され、電源を完全に切って再起動しても既定値に戻ります。',
    disclaimer: '実験的なベータ版です。実際の警告・パススルー切替距離は実機での目視検証前です。',
    msgSaved: '保存・適用しました。現在の半径を確認してください。小サイズの境界を使用中の場合、「大」を選択すると適用されます。',
    errRange: '0.5〜10m の範囲で 0.1m 単位の値を入力してください。',
    errNoKsu: 'KernelSU モジュールの WebUI から開いてください。',
    errTimeout: '応答がタイムアウトしました。状態を更新して結果を確認してください。',
    errExec: '実行に失敗しました'
  },
  en: {
    htmlLang: 'en',
    title: 'GXR Boundary Radius',
    heading: 'GXR Boundary Radius',
    subtitle: '0.1.0-beta.1 · AZF3 only',
    langLabel: 'Language',
    langSystem: 'System (Auto)',
    radiusLabel: 'Circular boundary radius',
    sliderAria: 'Adjust radius',
    diameterPrefix: 'Diameter ',
    diameterSuffix: 'm · Applied to Large boundary',
    saveBtn: 'Save',
    resetBtn: 'Reset to 2m',
    applyHint: 'Enable the module and tap Save to apply immediately. Select "Large" in Galaxy XR Safety Area settings. Small boundary stays at 1.5m.',
    refreshBtn: 'Refresh status',
    statusChecking: 'Checking KernelSU connection…',
    restoreNote: 'Restore: Save the 2m default or disable the module. Disabling restores within seconds, and a full power cycle also returns to the default.',
    disclaimer: 'Experimental beta release. Actual visual warning and passthrough trigger distances require on-device verification.',
    msgSaved: 'Saved and applied. Check the current radius below. If Small boundary is active, switch to Large to apply.',
    errRange: 'Enter a value between 0.5 and 10m in 0.1m steps.',
    errNoKsu: 'Open this page from the KernelSU module WebUI.',
    errTimeout: 'Request timed out. Refresh status to check the result.',
    errExec: 'Execution failed'
  },
  zh: {
    htmlLang: 'zh-CN',
    title: 'GXR 边界半径',
    heading: 'GXR 边界半径',
    subtitle: '0.1.0-beta.1 · 仅限 AZF3',
    langLabel: '语言',
    langSystem: '跟随系统 (自动)',
    radiusLabel: '圆形边界半径',
    sliderAria: '调节半径',
    diameterPrefix: '直径 ',
    diameterSuffix: 'm · 仅应用于大边界',
    saveBtn: '保存',
    resetBtn: '恢复默认 2m',
    applyHint: '启用模块并保存后即可立即生效。请在 Galaxy XR 安全区域设置中选择“大”。小边界保持默认的 1.5m。',
    refreshBtn: '刷新状态',
    statusChecking: '正在检查 KernelSU 连接…',
    restoreNote: '恢复：保存默认值 2m 或禁用模块即可。禁用后会在数秒内恢复，完全关机重启也会恢复默认值。',
    disclaimer: '实验性测试版本。实际警示与透视切换距离仍需真机实测验证。',
    msgSaved: '已保存并应用。请查看当前半径；若当前为小边界，切换为大边界后将生效。',
    errRange: '请输入 0.5~10m 之间、步进为 0.1m 的数值。',
    errNoKsu: '请从 KernelSU 模块的 WebUI 中打开此页面。',
    errTimeout: '响应超时。请刷新状态以确认结果。',
    errExec: '执行失败'
  }
};

const el = id => document.getElementById(id);

let busy = false;
let sequence = 0;
let langMode = loadLangMode();
let currentLang = resolveLang(langMode);
let hasStatusStdout = false;
let lastStatusStdout = '';
let statusKey = 'statusChecking';
let messageState = { key: null, detail: '' };

function loadLangMode() {
  try {
    const saved = window.localStorage && window.localStorage.getItem(LANG_KEY);
    return VALID_MODES.includes(saved) ? saved : 'system';
  } catch (_) {
    return 'system';
  }
}

function saveLangMode(mode) {
  try {
    if (window.localStorage) window.localStorage.setItem(LANG_KEY, mode);
  } catch (_) {
    // Ignore storage errors in restricted WebViews.
  }
}

function detectSystemLang() {
  const langs = Array.isArray(navigator.languages) && navigator.languages.length > 0
    ? navigator.languages
    : [navigator.language];
  for (const raw of langs) {
    if (typeof raw !== 'string') continue;
    const tag = raw.trim().toLowerCase();
    if (tag.startsWith('ko')) return 'ko';
    if (tag.startsWith('ja')) return 'ja';
    if (tag.startsWith('zh')) return 'zh';
    if (tag.startsWith('en')) return 'en';
  }
  return 'en';
}

function resolveLang(mode) {
  if (mode === 'system') return detectSystemLang();
  return I18N[mode] ? mode : 'en';
}

function t(key) {
  const dict = I18N[currentLang] || I18N.en;
  return dict[key] !== undefined ? dict[key] : (I18N.en[key] || '');
}

function makeError(key, detail) {
  const err = new Error(detail || t(key));
  err.i18nKey = key;
  err.detail = detail || '';
  return err;
}

function renderStatus() {
  el('status').textContent = hasStatusStdout ? lastStatusStdout : t(statusKey);
}

function renderMessage() {
  if (!messageState.key) {
    el('message').textContent = '';
    return;
  }
  if (messageState.key === 'raw') {
    el('message').textContent = messageState.detail;
    return;
  }
  el('message').textContent = t(messageState.key);
}

function setMessage(key, detail) {
  messageState = { key, detail: detail || '' };
  renderMessage();
}

function clearMessage() {
  messageState = { key: null, detail: '' };
  renderMessage();
}

function applyTranslations() {
  currentLang = resolveLang(langMode);
  document.documentElement.lang = t('htmlLang');
  document.title = t('title');

  el('heading').textContent = t('heading');
  el('subtitle').textContent = t('subtitle');
  el('langLabel').textContent = t('langLabel');
  el('lang').setAttribute('aria-label', t('langLabel'));
  el('optSystem').textContent = t('langSystem');
  el('lang').value = langMode;
  el('radiusLabel').textContent = t('radiusLabel');
  el('slider').setAttribute('aria-label', t('sliderAria'));
  el('diameterPrefix').textContent = t('diameterPrefix');
  el('diameterSuffix').textContent = t('diameterSuffix');
  el('save').textContent = t('saveBtn');
  el('reset').textContent = t('resetBtn');
  el('applyHint').textContent = t('applyHint');
  el('refresh').textContent = t('refreshBtn');
  el('restoreNote').textContent = t('restoreNote');
  el('disclaimer').textContent = t('disclaimer');

  renderStatus();
  renderMessage();
}

function valueDm(value) {
  const n = Number(value);
  const dm = Math.round(n * 10);
  if (!String(value).trim() || !Number.isFinite(n) || dm < 5 || dm > 100 || Math.abs(n * 10 - dm) > 1e-6) {
    throw makeError('errRange');
  }
  return dm;
}

function execRoot(command) {
  return new Promise((resolve, reject) => {
    if (!window.ksu || typeof window.ksu.exec !== 'function') {
      return reject(makeError('errNoKsu'));
    }
    const name = '__gxrBoundary' + (++sequence);
    const timer = setTimeout(() => {
      delete window[name];
      reject(makeError('errTimeout'));
    }, 60000);
    window[name] = (code, stdout, stderr) => {
      clearTimeout(timer);
      delete window[name];
      if (Number(code) === 0) {
        resolve(stdout || '');
      } else {
        const detail = stderr || stdout || '';
        reject(detail ? makeError('raw', detail) : makeError('errExec'));
      }
    };
    try {
      window.ksu.exec(command, JSON.stringify({ cwd: MOD }), name);
    } catch (e) {
      clearTimeout(timer);
      delete window[name];
      reject(e);
    }
  });
}

function update(value) {
  el('radius').value = value;
  el('slider').value = value;
  el('diameter').textContent = (Number(value) * 2).toFixed(1);
}

async function run(job) {
  if (busy) return;
  busy = true;
  ['save', 'reset', 'refresh', 'radius', 'slider'].forEach(id => { el(id).disabled = true; });
  try {
    await job();
  } catch (e) {
    if (e && e.i18nKey) {
      setMessage(e.i18nKey, e.detail);
    } else {
      setMessage('raw', e && e.message ? e.message : String(e));
    }
  } finally {
    busy = false;
    ['save', 'reset', 'refresh', 'radius', 'slider'].forEach(id => { el(id).disabled = false; });
  }
}

async function refresh() {
  const result = await execRoot(`sh ${MOD}/control.sh status`);
  lastStatusStdout = result;
  hasStatusStdout = true;
  renderStatus();
  const match = result.match(/^saved_dm=(\d+)$/m);
  if (match) update(Number(match[1]) / 10);
}

async function save(value) {
  const dm = valueDm(value);
  await execRoot(`sh ${MOD}/control.sh save ${dm}`);
  setMessage('msgSaved');
  await refresh();
}

el('lang').addEventListener('change', () => {
  const next = el('lang').value;
  langMode = VALID_MODES.includes(next) ? next : 'system';
  saveLangMode(langMode);
  applyTranslations();
});

window.addEventListener('languagechange', () => {
  if (langMode === 'system') applyTranslations();
});

el('radius').addEventListener('input', () => {
  el('slider').value = el('radius').value;
  el('diameter').textContent = (Number(el('radius').value) * 2).toFixed(1);
});
el('slider').addEventListener('input', () => update(el('slider').value));
el('save').onclick = () => run(() => save(el('radius').value));
el('reset').onclick = () => run(() => save(2));
el('refresh').onclick = () => run(async () => { clearMessage(); await refresh(); });

applyTranslations();
run(refresh);
