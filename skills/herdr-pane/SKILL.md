---
name: herdr-pane
description: 현재 Herdr pane을 분할해 새 pane에서 자연어 작업이나 셸 명령을 실행합니다. 사용자가 직접 호출합니다.
disable-model-invocation: true
---

# Herdr pane

현재 에이전트는 새 공간을 만들고 지시만 전달한다. 문서 검토, 코드 수정, 테스트 등 요청한 작업은 준비 조사부터 새 pane에서만 수행한다. 실패해도 현재 pane에서 대신하지 않는다.

1. 작업이나 명령 자체가 없으면 생성 전에 묻는다. 자연어 요청에 셸 명령을 요구하지 않는다. `HERDR_ENV=1`인 Herdr 내부에서만 진행한다. `HERDR_PANE_ID`가 비어 있으면 중단한다. 기본은 오른쪽이며 아래로 분할해 달라는 요청에는 `right`를 `down`으로 바꾼다.
2. 아래 명령을 한 번 실행한다. 작업 경로를 지정받았다면 `$PWD` 대신 해당 절대 경로를 쓴다.

```sh
herdr pane split --current --direction right --cwd "$PWD" --focus
```

3. 응답의 `.result.pane.pane_id`를 `pane_id`로 사용한다. 생성 실패나 ID 누락 시 중단한다. 포커스나 기존 pane으로 대체하지 않는다.
4. 아래에서 사용자 의도에 맞는 한 경로만 실행한다. 전송할 텍스트는 따옴표, 줄바꿈, 변수와 명령 치환을 보존해 하나의 인자로 전달한다. 현재 셸에서 평가하지 않는다.

## 자연어 작업

- 사용자가 지정한 에이전트를 우선한다. 지정이 없으면 호출한 도구와 같은 종류를 쓴다(Codex는 `codex`, Claude Code는 `claude`). 종류를 정할 수 없으면 생성 전에 묻는다.
- 공간 생성과 에이전트 실행 지시만 빼고 목표, 제약, 파일 경로와 필요한 대화 맥락을 독립적인 `prompt`로 전달한다. 예를 들어 “코덱스 실행해서 README.md 검토해”는 `codex`에 “README.md 검토해”를 보낸다. 이 스킬 호출 자체를 다시 보내지 않는다.
- 고유한 이름(예: `task-<영문소문자와숫자8자>`)으로 새 에이전트를 시작한다. 준비 성공 후에만 해당 pane에 작업을 한 번 전송한다.

```sh
herdr agent start "$name" --kind "$kind" --pane "$pane_id" &&
  herdr agent prompt "$pane_id" "$prompt"
```

## 명시한 셸 명령

`npm test`처럼 명령 자체의 실행만 요청하면 `herdr pane run "$pane_id" "$command"`로 한 번 실행한다. 에이전트에게 명령의 결과 분석이나 후속 작업도 맡겼으면 자연어 작업으로 전달한다.

## 보고

새 pane ID와 실행 또는 전송 상태를 알린다. 전송만으로 작업 완료를 단정하지 않는다. 승인 대기나 오류가 발생하면 해당 위치와 원인을 알리고 자동 재전송하지 않는다.
