/**
 * TuneTwin sign-ups → Google Sheet.
 * Paste into Extensions › Apps Script of your Google Sheet, then Deploy › New deployment › Web app
 * (Execute as: Me, Who has access: Anyone). Put the web-app URL in SIGNUP_URL in www/index.html.
 * Full steps: docs/SIGNUPS.md
 */
const SHEET_NAME = 'Signups';
const HEADERS = ['id', 'name', 'email', 'feedback_ok', 'platform', 'app_version', 'signed_up', 'updated', 'feedback_due'];
const FEEDBACK_AFTER_MONTHS = 3;

function doPost(e) {
  const lock = LockService.getScriptLock();
  lock.waitLock(10000);
  try {
    const d = JSON.parse(e.postData.contents || '{}');
    if (!d.id || String(d.id).length > 64) return out_('bad request');
    if (d.action === 'feedback') {   // feature ideas, questions and problems sent from Settings › Feedback
      const fb = SpreadsheetApp.getActiveSpreadsheet().getSheetByName('Feedback') || SpreadsheetApp.getActiveSpreadsheet().insertSheet('Feedback');
      if (fb.getLastRow() === 0) { fb.appendRow(['received', 'type', 'message', 'name', 'email', 'platform', 'app_version', 'device']); fb.setFrozenRows(1); }
      fb.appendRow([new Date(), clean_(d.type, 30), clean_(d.message, 4000), clean_(d.name, 80), clean_(d.email, 120), clean_(d.platform, 20), clean_(d.version, 30), clean_(d.device, 200)]);
      return out_('ok');
    }
    const sh = sheet_();
    const row = findRow_(sh, d.id);
    if (d.action === 'delete') {
      if (row) sh.deleteRow(row);
      return out_('deleted');
    }
    const email = clean_(d.email, 120);
    if (!/^[^@\s]+@[^@\s]+\.[^@\s]+$/.test(email)) return out_('bad email');
    const signedUp = new Date(d.signedUp || Date.now());
    const due = new Date(signedUp); due.setMonth(due.getMonth() + FEEDBACK_AFTER_MONTHS);
    const values = [clean_(d.id, 64), clean_(d.name, 80), email, d.consent ? 'yes' : 'no',
      clean_(d.platform, 20), clean_(d.version, 20), signedUp, new Date(), due];
    if (row) sh.getRange(row, 1, 1, values.length).setValues([values]);
    else sh.appendRow(values);
    return out_('ok');
  } finally {
    lock.releaseLock();
  }
}

/** Optional: run weekly (Triggers › Add trigger › time-driven) to email yourself who is due for feedback. */
function weeklyFeedbackDigest() {
  const sh = sheet_(), rows = sh.getDataRange().getValues().slice(1);
  const now = new Date(), weekAgo = new Date(now.getTime() - 7 * 864e5);
  const due = rows.filter(r => r[3] === 'yes' && r[8] instanceof Date && r[8] <= now && r[8] > weekAgo);
  if (!due.length) return;
  const body = due.map(r => `${r[1] || '(no name)'} <${r[2]}>  signed up ${r[6].toDateString()} on ${r[4]}`).join('\n');
  MailApp.sendEmail(Session.getEffectiveUser().getEmail(), `TuneTwin: ${due.length} people ready for a feedback email`, body);
}

function sheet_() {
  const ss = SpreadsheetApp.getActiveSpreadsheet();
  const sh = ss.getSheetByName(SHEET_NAME) || ss.insertSheet(SHEET_NAME);
  if (sh.getLastRow() === 0) { sh.appendRow(HEADERS); sh.setFrozenRows(1); }
  return sh;
}
function findRow_(sh, id) {
  const n = sh.getLastRow() - 1; if (n < 1) return 0;
  const ids = sh.getRange(2, 1, n, 1).getValues();
  for (let i = 0; i < ids.length; i++) if (ids[i][0] === id) return i + 2;
  return 0;
}
// Trim, cap length, and stop spreadsheet formula injection (values starting with = + - @).
function clean_(v, max) { let s = String(v == null ? '' : v).trim().slice(0, max); if (/^[=+\-@]/.test(s)) s = "'" + s; return s; }
function out_(msg) { return ContentService.createTextOutput(msg); }
