// BIST Editor in VS Code: a custom text editor. The page (media/bist-editor.html, built by build.mjs) shows the tree and the
// code; the text document stays the source of truth: the page sends the edited text ("edit"), VS Code saves it (undo, Git,
// dirty marker as for any file). Changes made outside the page (text editor, Git) are sent back to it ("load").
'use strict';
const vscode = require('vscode');
const crypto = require('crypto');
const path = require('path');

/** @param {vscode.ExtensionContext} context */
function activate(context) {
  const provider = new BistEditorProvider(context);
  const opts = { webviewOptions: { retainContextWhenHidden: true }, supportsMultipleEditorsPerDocument: false };
  context.subscriptions.push(
    vscode.window.registerCustomEditorProvider('flutterBist.editor', provider, opts),
    vscode.window.registerCustomEditorProvider('flutterBist.jsonEditor', provider, opts),
  );
}

class BistEditorProvider {
  constructor(context) { this.context = context; }

  /** @param {vscode.TextDocument} document @param {vscode.WebviewPanel} panel */
  async resolveCustomTextEditor(document, panel) {
    const media = vscode.Uri.joinPath(this.context.extensionUri, 'media');
    // Scripts must be allowed before the HTML is set
    panel.webview.options = { enableScripts: true, localResourceRoots: [media] };
    panel.webview.html = await this.html(panel.webview, media);

    let applying = 0;
    const fileName = path.basename(document.uri.path);
    const send = () => panel.webview.postMessage({ type: 'load', text: document.getText(), fileName, readOnly: document.uri.scheme === 'git' });
    const subs = [
      vscode.workspace.onDidChangeTextDocument((e) => { if (e.document.uri.toString() === document.uri.toString() && e.contentChanges.length && !applying) send(); }),
      panel.webview.onDidReceiveMessage(async (m) => {
        if (m.type === 'ready') send();
        else if (m.type === 'edit' && typeof m.text === 'string' && m.text !== document.getText()) {
          const edit = new vscode.WorkspaceEdit();
          edit.replace(document.uri, new vscode.Range(0, 0, document.lineCount, 0), m.text);
          applying++;
          try { await vscode.workspace.applyEdit(edit); } finally { applying--; }
        } else if (m.type === 'save') await document.save();
        else if (m.type === 'saveJson' && typeof m.text === 'string') {
          const dir = vscode.Uri.joinPath(document.uri, '..');
          const uri = await vscode.window.showSaveDialog({ defaultUri: vscode.Uri.joinPath(dir, m.fileName || 'script.json'), filters: { 'BIST script (JSON for the app)': ['json'] } });
          if (!uri) return;
          await vscode.workspace.fs.writeFile(uri, Buffer.from(m.text, 'utf8'));
          vscode.window.showInformationMessage(`Saved ${path.basename(uri.path)} for the app`);
        }
      }),
    ];
    panel.onDidDispose(() => subs.forEach((s) => s.dispose()));
  }

  /** The page with a Content Security Policy: only scripts of this page (nonce), nothing from the network */
  async html(webview, media) {
    const bytes = await vscode.workspace.fs.readFile(vscode.Uri.joinPath(media, 'bist-editor.html'));
    const nonce = crypto.randomBytes(16).toString('base64');
    const csp = `default-src 'none'; img-src ${webview.cspSource} data: blob:; font-src ${webview.cspSource}; style-src ${webview.cspSource} 'unsafe-inline'; script-src 'nonce-${nonce}';`;
    return Buffer.from(bytes).toString('utf8').replace(/\{\{csp\}\}/g, csp).replace(/\{\{nonce\}\}/g, nonce);
  }
}

function deactivate() {}
module.exports = { activate, deactivate };
