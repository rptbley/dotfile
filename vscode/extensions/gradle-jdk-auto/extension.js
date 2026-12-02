'use strict';
const vscode = require('vscode');
const fs = require('fs');
const os = require('os');
const path = require('path');
const lib = require('./lib');

const KEY = 'java.import.gradle.java.home';
const RELOAD_GUARD_MS = 2 * 60 * 1000;
let out;

const log = (m) => out.appendLine(`[${new Date().toLocaleTimeString()}] ${m}`);
const expand = (p) => (p && p.startsWith('~') ? path.join(os.homedir(), p.slice(1)) : p);

function installedJdks() {
  const insp = vscode.workspace.getConfiguration('java.configuration').inspect('runtimes');
  const list = (insp && insp.globalValue) || [];
  const jdks = [];
  for (const r of list) {
    if (!r || !r.path) continue;
    const p = expand(r.path);
    const major = lib.readJdkMajor(p);
    if (major == null) { log(`건너뜀 (JDK 버전 확인 불가): ${r.path}`); continue; }
    jdks.push({ name: r.name, path: p, major });
  }
  return jdks;
}

// 처리 후 값을 새로 썼으면 설명 객체, 아니면 null
async function processFolder(context, folder) {
  const file = path.join(folder.uri.fsPath, 'gradle', 'wrapper', 'gradle-wrapper.properties');
  let text;
  try { text = fs.readFileSync(file, 'utf8'); } catch (e) { return null; }

  const label = folder.name;
  const version = lib.parseGradleVersion(text);
  if (!version) { log(`${label}: distributionUrl 에서 Gradle 버전을 읽지 못했어요.`); return null; }
  const range = lib.javaRangeForGradle(version);
  log(`${label}: Gradle ${version} → Java ${range.min}~${range.max}`);

  const jdks = installedJdks();
  log(`${label}: 설치된 JDK = ${jdks.map((j) => j.major).join(', ') || '없음'}`);
  const pick = lib.pickJdk(jdks, range);
  if (!pick) {
    log(`${label}: 범위에 맞는 JDK 없음. 변경하지 않아요.`);
    vscode.window.showWarningMessage(`${label}: Gradle ${version}을 실행할 수 있는 JDK(${range.min}~${range.max})가 설치되어 있지 않아요.`);
    return null;
  }

  const cfg = vscode.workspace.getConfiguration(undefined, folder.uri);
  const insp = cfg.inspect(KEY) || {};
  const current = insp.workspaceFolderValue ?? insp.workspaceValue;
  if (current) {
    const major = lib.readJdkMajor(expand(current));
    if (lib.isCompatible(major, range)) {
      log(`${label}: OK (현재 ${current}, JDK ${major})`);
      return null;
    }
    log(`${label}: 현재 값 ${current} 은(는) 사용할 수 없어요 (JDK ${major ?? '확인 불가'}).`);
  } else {
    log(`${label}: 프로젝트 값 없음.`);
  }

  const multiRoot = vscode.workspace.workspaceFile !== undefined;
  const target = multiRoot ? vscode.ConfigurationTarget.WorkspaceFolder : vscode.ConfigurationTarget.Workspace;
  try {
    await cfg.update(KEY, pick.path, target);
  } catch (e) {
    log(`${label}: 설정 쓰기 실패: ${e.message}`);
    vscode.window.showErrorMessage(`${label}: JDK 설정을 쓰지 못했어요. (${e.message})`);
    return null;
  }
  log(`${label}: ${KEY} = ${pick.path} (JDK ${pick.major}) 기록함`);
  return { label, version, major: pick.major, key: `${folder.uri.fsPath}|${pick.path}` };
}

async function runAll(context, folders) {
  const written = [];
  for (const f of folders || []) {
    const r = await processFolder(context, f);
    if (r) written.push(r);
  }
  if (!written.length) return;

  const guardKey = 'gradleJdkAuto.reloaded';
  const recent = context.workspaceState.get(guardKey, {});
  const now = Date.now();
  const fresh = written.filter((w) => !(recent[w.key] && now - recent[w.key] < RELOAD_GUARD_MS));
  if (!fresh.length) { log('최근에 같은 값으로 이미 다시 로드했어요. 재로드를 건너뜁니다.'); return; }
  for (const w of fresh) recent[w.key] = now;
  await context.workspaceState.update(guardKey, recent);

  const msg = fresh.map((w) => `${w.label}: Gradle ${w.version} → JDK ${w.major}`).join(', ');
  vscode.window.showInformationMessage(`${msg}로 설정했어요. 창을 다시 로드합니다.`);
  log('창을 다시 로드합니다.');
  setTimeout(() => vscode.commands.executeCommand('workbench.action.reloadWindow'), 1500);
}

function activate(context) {
  out = vscode.window.createOutputChannel('Gradle JDK Auto');
  context.subscriptions.push(out);
  log('활성화');

  const folders = () => vscode.workspace.workspaceFolders || [];
  runAll(context, folders());

  const watcher = vscode.workspace.createFileSystemWatcher('**/gradle/wrapper/gradle-wrapper.properties');
  const onFile = (uri) => {
    const f = vscode.workspace.getWorkspaceFolder(uri);
    if (f) { log(`변경 감지: ${uri.fsPath}`); runAll(context, [f]); }
  };
  watcher.onDidChange(onFile);
  watcher.onDidCreate(onFile);
  context.subscriptions.push(
    watcher,
    vscode.workspace.onDidChangeWorkspaceFolders((e) => runAll(context, e.added))
  );
}

function deactivate() {}

module.exports = { activate, deactivate };
