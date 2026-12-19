// Reads data from the repository and publishes an exam as one commit on
// main, which triggers the existing build-and-deploy workflow.
const API = 'https://api.github.com';

export class GitHub {
  constructor(token, repo, branch = 'main') {
    this.token = token;
    this.repo = repo;
    this.branch = branch;
  }

  async request(path, options = {}) {
    const res = await fetch(`${API}/repos/${this.repo}${path}`, {
      ...options,
      headers: {
        Accept: 'application/vnd.github+json',
        Authorization: `Bearer ${this.token}`,
        'X-GitHub-Api-Version': '2022-11-28',
        ...(options.body ? { 'Content-Type': 'application/json' } : {}),
      },
      cache: 'no-store',
    });
    if (!res.ok) {
      const body = await res.json().catch(() => ({}));
      const err = new Error(body.message || `GitHub ${res.status}`);
      err.status = res.status;
      throw err;
    }
    return res.status === 204 ? null : res.json();
  }

  /** Latest commit on the branch plus the text of a file at that commit. */
  async readJson(path) {
    const ref = await this.request(`/git/ref/heads/${this.branch}`);
    const file = await this.request(`/contents/${path}?ref=${ref.object.sha}`);
    const bytes = Uint8Array.from(atob(file.content.replace(/\n/g, '')), (c) => c.charCodeAt(0));
    return { sha: ref.object.sha, json: JSON.parse(new TextDecoder().decode(bytes)) };
  }

  async checkWrite() {
    const info = await fetch(`${API}/repos/${this.repo}`, {
      headers: { Authorization: `Bearer ${this.token}`, Accept: 'application/vnd.github+json' },
    });
    if (!info.ok) throw new Error(info.status === 404 ? 'المستودع غير موجود أو الرمز لا يصل إليه' : `GitHub ${info.status}`);
    const repo = await info.json();
    if (repo.permissions && !repo.permissions.push) throw new Error('الرمز لا يملك صلاحية الكتابة على المستودع');
  }

  /**
   * Commits files in one go. files: [{ path, text } | { path, base64 }].
   * Fails with status 409/422 if main moved since baseSha, so nothing is overwritten.
   */
  async commit(baseSha, files, message) {
    const base = await this.request(`/git/commits/${baseSha}`);
    const tree = [];
    for (const f of files) {
      const blob = await this.request('/git/blobs', {
        method: 'POST',
        body: JSON.stringify(f.base64 != null ? { content: f.base64, encoding: 'base64' } : { content: f.text, encoding: 'utf-8' }),
      });
      tree.push({ path: f.path, mode: '100644', type: 'blob', sha: blob.sha });
    }
    const newTree = await this.request('/git/trees', {
      method: 'POST',
      body: JSON.stringify({ base_tree: base.tree.sha, tree }),
    });
    const commit = await this.request('/git/commits', {
      method: 'POST',
      body: JSON.stringify({ message, tree: newTree.sha, parents: [baseSha] }),
    });
    await this.request(`/git/refs/heads/${this.branch}`, {
      method: 'PATCH',
      body: JSON.stringify({ sha: commit.sha, force: false }),
    });
    return commit;
  }
}
