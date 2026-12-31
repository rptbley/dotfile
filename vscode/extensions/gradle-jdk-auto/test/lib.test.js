'use strict';
const test = require('node:test');
const assert = require('node:assert');
const os = require('node:os');
const path = require('node:path');
const lib = require('../lib');

const SDKMAN_JAVA = path.join(os.homedir(), '.sdkman/candidates/java');

test('parseGradleVersion', () => {
  const p = (u) => lib.parseGradleVersion(`distributionUrl=${u}\n`);
  assert.strictEqual(p('https\\://services.gradle.org/distributions/gradle-6.9.4-bin.zip'), '6.9.4');
  assert.strictEqual(p('https://services.gradle.org/distributions/gradle-8.5-all.zip'), '8.5');
  assert.strictEqual(p('https\\://services.gradle.org/distributions/gradle-9.0.0-rc-1-bin.zip'), '9.0.0-rc-1');
  assert.strictEqual(lib.parseGradleVersion('foo=bar'), null);
});

test('javaRangeForGradle', () => {
  const r = (v) => { const x = lib.javaRangeForGradle(v); return [x.min, x.max]; };
  assert.deepStrictEqual(r('4.10'), [7, 10]);
  assert.deepStrictEqual(r('4.0'), [7, 8]);
  assert.deepStrictEqual(r('6.9.4'), [8, 15]);
  assert.deepStrictEqual(r('7.3'), [8, 17]);
  assert.deepStrictEqual(r('8.4'), [8, 20]);
  assert.deepStrictEqual(r('8.5'), [8, 21]);
  assert.deepStrictEqual(r('9.1'), [17, 25]);
  assert.deepStrictEqual(r('9.0.0-rc-1'), [17, 24]);
});

test('pickJdk', () => {
  const jdks = [8, 11, 17, 21, 27].map((m) => ({ name: `j${m}`, path: `/j/${m}`, major: m }));
  const pick = (v) => lib.pickJdk(jdks, lib.javaRangeForGradle(v)).major;
  assert.strictEqual(pick('6.9.4'), 11);
  assert.strictEqual(pick('7.2'), 11);
  assert.strictEqual(pick('7.3'), 17);
  assert.strictEqual(pick('8.4'), 17);
  assert.strictEqual(pick('8.5'), 21);
  assert.strictEqual(pick('9.1'), 21);
  assert.strictEqual(pick('4.10'), 8);
  assert.strictEqual(lib.pickJdk([jdks[4]], { min: 8, max: 15 }), null);
});

test('parseJavaMajor / isCompatible', () => {
  assert.strictEqual(lib.parseJavaMajor('JAVA_VERSION="11.0.18"\n'), 11);
  assert.strictEqual(lib.parseJavaMajor('JAVA_VERSION="1.8.0_362"\n'), 8);
  assert.strictEqual(lib.parseJavaMajor('JAVA_VERSION="21"\n'), 21);
  assert.ok(lib.isCompatible(11, { min: 8, max: 15 }));
  assert.ok(!lib.isCompatible(null, { min: 8, max: 15 }));
});

test('readJdkMajor real files', () => {
  assert.strictEqual(lib.readJdkMajor(path.join(SDKMAN_JAVA, '11.0.18-ms')), 11);
  // 8.0.362-amzn 에는 release 파일이 없어 bin/java -version 으로 확인
  assert.strictEqual(lib.readJdkMajor(path.join(SDKMAN_JAVA, '8.0.362-amzn')), 8);
  assert.strictEqual(lib.readJdkMajor(path.join(SDKMAN_JAVA, '17.0.12-amzn')), 17);
  assert.strictEqual(lib.readJdkMajor('/nonexistent'), null);
});
