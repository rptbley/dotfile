# gradle-jdk-auto

워크스페이스를 열 때 `gradle/wrapper/gradle-wrapper.properties`의 Gradle 버전을 읽고, 실행 가능한 JDK 중 가장 높은 것을 프로젝트의 `java.import.gradle.java.home`에 자동으로 설정합니다.
JDK 목록은 사용자 설정 `java.configuration.runtimes`에서 가져오며, 값을 바꾸면 창을 다시 로드합니다. 로그는 출력 채널 "Gradle JDK Auto"에 남습니다.

설치: `npx --yes @vscode/vsce package --allow-missing-repository --skip-license` 후 `code --install-extension gradle-jdk-auto-0.0.1.vsix`
