// Telegram alerts card in the settings: links the owner's chat to the bot.
// The worker does the talking (worker/src/telegram.ts).
import { ServerView } from './server_view.js';
import { esc } from './stats.js';

export class TelegramView extends ServerView {
  // Sent to the bot by the owner, so that nobody else can link their chat.
  code = Array.from(crypto.getRandomValues(new Uint8Array(8)), (b) => b.toString(16).padStart(2, '0')).join('');

  async load() {
    if (!this.server || !this.token) {
      this.root.innerHTML = '<p class="muted">احفظ رمز GitHub أولاً ليظهر هنا ربط تيليجرام.</p>';
      return;
    }
    this.root.innerHTML = '<p class="muted">جارٍ الفحص...</p>';
    try {
      this.render(await this.call('admin/telegram'));
    } catch (e) {
      this.root.innerHTML = '<p></p><button>إعادة المحاولة</button>';
      this.root.querySelector('p').textContent = e.message;
      this.root.querySelector('button').onclick = () => this.load();
    }
  }

  render({ configured, bot, linked }) {
    if (!configured) {
      this.root.innerHTML = `
        <ol>
          <li>في تيليجرام افتح <a href="https://t.me/BotFather" target="_blank" rel="noopener">BotFather</a>، وأرسل <b dir="ltr">/newbot</b>، ثم اختر اسماً للبوت واسم مستخدم ينتهي بـ <b dir="ltr">bot</b>.</li>
          <li>انسخ الرمز الذي يعطيك إياه، ولا ترسله إلى أحد.</li>
          <li>أضفه في <a href="https://github.com/${esc(this.repo)}/settings/secrets/actions/new" target="_blank" rel="noopener">أسرار GitHub</a> باسم <b dir="ltr">TELEGRAM_BOT_TOKEN</b>.</li>
          <li>افتح <a href="https://github.com/${esc(this.repo)}/actions/workflows/tutor.yml" target="_blank" rel="noopener">Deploy AI tutor</a>، واضغط <b dir="ltr">Run workflow</b>، وانتظر العلامة الخضراء.</li>
        </ol>
        <button class="again">تحقق الآن</button>`;
      this.root.querySelector('.again').onclick = () => this.load();
      return;
    }
    if (linked) {
      this.root.innerHTML = `
        <p>✓ الإشعارات مفعّلة، وتصلك من <a href="https://t.me/${esc(bot)}" target="_blank" rel="noopener" dir="ltr">@${esc(bot)}</a>.</p>
        <div class="row"><button class="test">إرسال رسالة تجريبية</button><button class="unlink danger-ghost">إيقاف الإشعارات</button></div>`;
      this.action('.test', 'test', {}, 'أُرسلت. افتح تيليجرام.');
      this.action('.unlink', 'unlink', {}, 'أُوقفت الإشعارات', true);
      return;
    }
    this.root.innerHTML = `
      <ol>
        <li><a href="https://t.me/${esc(bot)}?start=${this.code}" target="_blank" rel="noopener">افتح البوت</a> واضغط <b dir="ltr">Start</b>. إن كان تيليجرام على جهاز آخر، فأرسل إلى <b dir="ltr">@${esc(bot)}</b> هذا الرمز: <code>${this.code}</code></li>
        <li>عد إلى هنا واضغط «إتمام الربط».</li>
      </ol>
      <button class="link primary">إتمام الربط</button>`;
    this.action('.link', 'link', { code: this.code }, 'تم الربط، ووصلتك رسالة في تيليجرام', true);
  }

  action(selector, name, body, done, reload = false) {
    const b = this.root.querySelector(selector);
    b.onclick = async () => {
      b.disabled = true;
      try {
        await this.call(`admin/telegram/${name}`, { method: 'POST', body: JSON.stringify(body) });
        this.toast(done, 'ok');
        if (reload) return this.load();
      } catch (e) {
        this.toast(e.message, 'error');
      }
      b.disabled = false;
    };
  }
}
