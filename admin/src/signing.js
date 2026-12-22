// Creates the app's signing key in the browser, so that the key never passes
// through a server or a chat. The result is one line, "<password>:<base64 of a
// PKCS#12 keystore>": the owner saves it as a file and as the GitHub secret
// ANDROID_SIGNING_KEY, and .github/workflows/deploy.yml signs with it.
import forge from 'node-forge';
import { esc } from './stats.js';

export const ALIAS = 'murshid';
const SECRET = 'ANDROID_SIGNING_KEY';
const FILE = 'murshid-signing-key.txt';

const pem = (buffer) => {
  const b64 = btoa(Array.from(new Uint8Array(buffer), (b) => String.fromCharCode(b)).join(''));
  return `-----BEGIN PRIVATE KEY-----\n${b64.match(/.{1,64}/g).join('\n')}\n-----END PRIVATE KEY-----`;
};

export async function createSigningKey() {
  const { privateKey } = await crypto.subtle.generateKey(
    { name: 'RSASSA-PKCS1-v1_5', modulusLength: 4096, publicExponent: new Uint8Array([1, 0, 1]), hash: 'SHA-256' },
    true,
    ['sign', 'verify'],
  );
  const key = forge.pki.privateKeyFromPem(pem(await crypto.subtle.exportKey('pkcs8', privateKey)));

  const cert = forge.pki.createCertificate();
  cert.publicKey = forge.pki.setRsaPublicKey(key.n, key.e);
  cert.serialNumber = `01${forge.util.bytesToHex(forge.random.getBytesSync(8))}`;
  cert.validity.notBefore = new Date();
  cert.validity.notAfter = new Date();
  // Android never accepts an update after the certificate expires.
  cert.validity.notAfter.setFullYear(cert.validity.notBefore.getFullYear() + 50);
  const name = [{ name: 'commonName', value: 'Murshid' }];
  cert.setSubject(name);
  cert.setIssuer(name);
  cert.sign(key, forge.md.sha256.create());

  const password = forge.util.bytesToHex(forge.random.getBytesSync(24));
  const p12 = forge.pkcs12.toPkcs12Asn1(key, [cert], password, { algorithm: 'aes256', friendlyName: ALIAS });
  return `${password}:${forge.util.encode64(forge.asn1.toDer(p12).getBytes())}`;
}

export class SigningView {
  constructor(root, repo) {
    Object.assign(this, { root, repo });
  }

  async load() {
    // Written by the build once it signs with the owner's key.
    const active = await fetch('../signing-cert.txt', { cache: 'no-store' })
      .then((r) => (r.ok ? r.text() : ''))
      .catch(() => '');
    if (/^[0-9a-f]{64}\s*$/i.test(active)) {
      this.root.innerHTML = `
        <p>✓ المفتاح مفعّل، والتطبيق يُوقّع به.</p>
        <p class="hint">بصمته: <code dir="ltr">${esc(active.trim().slice(0, 16))}…</code> احتفظ بملف <b dir="ltr">${FILE}</b> في مكانين آمنين. لا تنشئ مفتاحاً آخر، فالتحديثات الموقّعة بمفتاح مختلف لا تُثبّت فوق التطبيق.</p>`;
      return;
    }
    this.root.innerHTML = `
      <p>إن سبق أن أنشأت مفتاحاً فلا تنشئ غيره، واستخدم الملف المحفوظ عندك.</p>
      <button class="create primary">إنشاء المفتاح</button>`;
    const b = this.root.querySelector('.create');
    b.onclick = async () => {
      b.disabled = true;
      b.textContent = 'جارٍ الإنشاء...';
      try {
        this.steps(await createSigningKey());
      } catch (e) {
        b.disabled = false;
        b.textContent = 'إعادة المحاولة';
        this.root.querySelector('p').textContent = `تعذر إنشاء المفتاح: ${e.message}`;
      }
    };
  }

  steps(value) {
    this.root.innerHTML = `
      <p><b>لا تغلق الصفحة قبل إكمال الخطوات.</b> المفتاح غير محفوظ في أي مكان بعد.</p>
      <ol>
        <li><button class="save primary">حفظ ملف المفتاح</button> ثم انسخ الملف إلى مكان ثانٍ آمن، مثل Google Drive الخاص بك أو ذاكرة USB.</li>
        <li><button class="copy" disabled>نسخ المفتاح</button></li>
        <li>افتح <a href="https://github.com/${esc(this.repo)}/settings/secrets/actions/new" target="_blank" rel="noopener">أسرار GitHub</a>. اكتب في <b dir="ltr">Name</b>: <code dir="ltr">${SECRET}</code> والصق المفتاح في <b dir="ltr">Secret</b>، ثم اضغط <b dir="ltr">Add secret</b>.</li>
        <li>افتح <a href="https://github.com/${esc(this.repo)}/actions/workflows/deploy.yml" target="_blank" rel="noopener">Build and deploy</a> واضغط <b dir="ltr">Run workflow</b>. بعد العلامة الخضراء حدّث هذه الصفحة لترى أن المفتاح مفعّل.</li>
      </ol>
      <p class="hint">لا ترسل الملف أو نصه إلى أحد، ولا تلصقه في أي محادثة.</p>`;
    const copy = this.root.querySelector('.copy');
    this.root.querySelector('.save').onclick = () => {
      const a = document.createElement('a');
      a.href = URL.createObjectURL(new Blob([value], { type: 'text/plain' }));
      a.download = FILE;
      a.click();
      setTimeout(() => URL.revokeObjectURL(a.href), 60000);
      copy.disabled = false;
    };
    copy.onclick = async () => {
      await navigator.clipboard.writeText(value);
      copy.textContent = 'تم النسخ ✓';
    };
  }
}
