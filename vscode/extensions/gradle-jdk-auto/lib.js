'use strict';
const fs = require('fs');
const path = require('path');
const { spawnSync } = require('child_process');

// Java N 을 처음 지원하는 Gradle 버전. 필요하면 여기만 수정.
const JAVA_MAX_TABLE = [
  [9, '4.3'], [10, '4.7'], [11, '5.0'], [12, '5.4'], [13, '6.0'],
  [14, '6.3'], [15, '6.7'], [16, '7.0'], [17, '7.3'], [18, '7.5'],
  [19, '7.6'], [20, '8.3'], [21, '8.5'], [22, '8.8'], [23, '8.10'],
  [24, '8.14'], [25, '9.1'],
];
const MAX_BELOW_TABLE = 8; // Gradle 4.3 미만

function parseGradleVersion(text) {
  const m = /distributionUrl\s*[=:]\s*(.+)/.exec(text || '');
  if (!m) return null;
  const v = /gradle-(\d+(?:\.\d+)*(?:-[A-Za-z0-9]+(?:-\d+)?)*?)-(?:bin|all)\.zip/.exec(m[1].replace(/\\/g, ''));
  return v ? v[1] : null;
}

function toNums(version) {
  return String(version).split('-')[0].split('.').map((n) => parseInt(n, 10) || 0);
}

function cmp(a, b) {
  const x = toNums(a), y = toNums(b);
  for (let i = 0; i < Math.max(x.length, y.length); i++) {
    const d = (x[i] || 0) - (y[i] || 0);
    if (d) return d;
  }
  return 0;
}

function javaRangeForGradle(version) {
  const min = cmp(version, '5.0') < 0 ? 7 : cmp(version, '9.0') < 0 ? 8 : 17;
  let max = MAX_BELOW_TABLE;
  for (const [java, gradle] of JAVA_MAX_TABLE) {
    if (cmp(version, gradle) >= 0) max = java;
  }
  return { min, max };
}

function parseJavaMajor(releaseText) {
  const m = /^JAVA_VERSION\s*=\s*"?([^"\r\n]+)"?/m.exec(releaseText || '');
  if (!m) return null;
  const parts = m[1].split(/[._+-]/);
  let major = parseInt(parts[0], 10);
  if (major === 1) major = parseInt(parts[1], 10);
  return Number.isFinite(major) ? major : null;
}

// `java -version` 출력(stderr)에서 major 추출. 예: openjdk version "1.8.0_362" → 8
function parseJavaVersionOutput(text) {
  const m = /version\s+"([^"]+)"/.exec(text || '');
  return m ? parseJavaMajor(`JAVA_VERSION="${m[1]}"`) : null;
}

// release 파일 우선, 없으면(SDKMAN Corretto 8 등) bin/java -version 으로 확인
function readJdkMajor(jdkPath) {
  if (!jdkPath) return null;
  try {
    const major = parseJavaMajor(fs.readFileSync(path.join(jdkPath, 'release'), 'utf8'));
    if (major != null) return major;
  } catch (e) { /* fall through */ }
  const java = path.join(jdkPath, 'bin', 'java');
  if (!fs.existsSync(java)) return null;
  const r = spawnSync(java, ['-version'], { encoding: 'utf8', timeout: 5000 });
  return parseJavaVersionOutput(`${r.stderr || ''}${r.stdout || ''}`);
}

function isCompatible(major, range) {
  return typeof major === 'number' && major >= range.min && major <= range.max;
}

// jdks: [{name, path, major}] -> 범위 안에서 major 가 가장 높은 항목 또는 null
function pickJdk(jdks, range) {
  let best = null;
  for (const j of jdks) {
    if (isCompatible(j.major, range) && (!best || j.major > best.major)) best = j;
  }
  return best;
}

module.exports = { JAVA_MAX_TABLE, parseGradleVersion, parseJavaVersionOutput, javaRangeForGradle, parseJavaMajor, readJdkMajor, pickJdk, isCompatible };
