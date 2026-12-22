// Deletes what one device sent, when a student asks for it by e-mail as the
// privacy policy (site/privacy.html) promises. See deleteDevice in worker/src/reports.ts.
import { ServerView } from './server_view.js';

export class DeviceDataView extends ServerView {
  load() {
    if (!this.server || !this.token) {
      this.root.innerHTML = '<p class="muted">احفظ رمز GitHub أولاً.</p>';
      return;
    }
    this.root.innerHTML = `
      <label>معرّف الجهاز <input dir="ltr" autocomplete="off" maxlength="64"></label>
      <button class="danger-ghost">حذف بيانات الجهاز</button>`;
    const input = this.root.querySelector('input');
    const b = this.root.querySelector('button');
    // A second press confirms: this cannot be undone.
    let sure = '';
    b.onclick = async () => {
      const device = input.value.trim();
      if (!device) return;
      if (sure !== device) {
        sure = device;
        b.textContent = 'اضغط مرة أخرى للحذف نهائياً';
        return;
      }
      b.disabled = true;
      try {
        const { deleted } = await this.call('admin/device/delete', { method: 'POST', body: JSON.stringify({ device }) });
        this.toast(deleted ? 'حُذفت بيانات الجهاز' : 'لا توجد بيانات لهذا المعرّف', 'ok');
        input.value = '';
      } catch (e) {
        this.toast(e.message, 'error');
      }
      sure = '';
      b.textContent = 'حذف بيانات الجهاز';
      b.disabled = false;
    };
  }
}
