// Card in the settings that hides the AI tutor from the students, or brings it
// back. The worker keeps the switch (worker/src/tutor_switch.ts).
import { ServerView } from './server_view.js';

export class TutorSwitchView extends ServerView {
  async load() {
    if (!this.server || !this.token) {
      this.root.innerHTML = '<p class="muted">احفظ رمز GitHub أولاً ليظهر هنا زر الإخفاء.</p>';
      return;
    }
    this.root.innerHTML = '<p class="muted">جارٍ الفحص...</p>';
    try {
      this.render((await this.call('status')).tutor);
    } catch (e) {
      this.root.innerHTML = '<p></p><button>إعادة المحاولة</button>';
      this.root.querySelector('p').textContent = e.message;
      this.root.querySelector('button').onclick = () => this.load();
    }
  }

  render(on) {
    this.root.innerHTML = on
      ? '<p>✓ المعلم ظاهر للطلاب.</p><button class="danger-ghost">إخفاء المعلم</button>'
      : '<p><b>المعلم مخفي الآن عن الطلاب.</b></p><button class="primary">إظهار المعلم</button>';
    const b = this.root.querySelector('button');
    b.onclick = async () => {
      b.disabled = true;
      try {
        const { tutor } = await this.call('admin/tutor', { method: 'POST', body: JSON.stringify({ on: !on }) });
        this.toast(tutor ? 'عاد المعلم للطلاب' : 'أُخفي المعلم عن الطلاب', 'ok');
        this.render(tutor);
      } catch (e) {
        this.toast(e.message, 'error');
        b.disabled = false;
      }
    };
  }
}
