# lazy-rabbit

[English](README.en.md)

Codex와 Claude Code를 사용하는 프로젝트의 시작점입니다. 에이전트 작업 지침, 재사용 가능한 스킬, 도구 설정을 포함합니다. 아직 애플리케이션 코드나 빌드 시스템은 없습니다.

## 프로젝트 목적

AI 에이전트로 코딩할 때 프로젝트 지침, 스킬, 도구 권한을 매번 처음부터 설정하지 않고 시작하기 위한 스캐폴드입니다. 새 프로젝트용으로 복제한 뒤 자신의 원격 저장소에 연결하고, 필요한 설정을 프로젝트에 맞게 조정해서 사용합니다.

이 README 문서들은 스캐폴드 자체를 설명합니다. 초기 설정을 마치면 삭제하거나 새 프로젝트의 문서로 교체하세요.

## 시작하기

1. 새 프로젝트용 디렉터리에 저장소를 복제합니다.

   ```sh
   git clone https://github.com/sehako/lazy-rabbit.git my-project
   cd my-project
   ```

2. 프로젝트용 빈 원격 저장소를 만든 뒤 `origin`을 변경합니다. 아래 예시 URL을 자신의 저장소 URL로 바꾸세요.

   ```sh
   git remote set-url origin https://github.com/YOUR_ACCOUNT/YOUR_REPOSITORY.git
   git remote -v
   ```

   원격 연결 대상만 변경하며 스캐폴드의 Git 이력은 유지됩니다. 이 명령으로 파일이 푸시되지는 않습니다.

3. [AGENTS.md](AGENTS.md)의 프로젝트 지침과 [CLAUDE.md](CLAUDE.md)의 Claude 지침을 읽습니다.
4. 코드 작업은 `lazy-rabbit` 플러그인을 설치한 뒤 Claude Code에서 `/lazy-rabbit:butler`, Codex에서 `lazy-rabbit:butler` 스킬로 시작합니다. 처음에는 설치 승인을 받아 문서 저장 방식과 경로를 정합니다. 프로필이 없으면 승인 후 `write-profile`이 작성합니다. 자세한 흐름은 [코드 작업 워크플로](#코드-작업-워크플로)를 참고하세요.
5. 프로젝트에 맞게 지침과 권한을 조정합니다. `README.md`와 `README.en.md`는 삭제하거나 새 프로젝트의 문서로 교체하세요. 이후 애플리케이션 코드를 추가하고, 준비되면 새 저장소에 커밋하고 푸시합니다.

## 플러그인으로 설치하기

워크플로 스킬 13종, Herdr 스킬 3종, 설치 스킬 1종을 `lazy-rabbit` 플러그인으로 배포합니다. 스킬을 프로젝트에 복사하지 않고 도구에 설치합니다.

Claude Code:

```sh
/plugin marketplace add sehako/lazy-rabbit
/plugin install lazy-rabbit@lazy-rabbit-market
```

Codex:

```sh
codex plugin marketplace add sehako/lazy-rabbit
```

이후 `/plugin`(Claude Code) 또는 `/plugins`(Codex)에서 `lazy-rabbit`을 설치합니다. 설치한 스킬은 Claude Code와 Codex 모두 `lazy-rabbit:butler`처럼 플러그인 이름을 붙여 호출합니다. Claude Code에서는 `/lazy-rabbit:butler`입니다.

- 권한 규칙(`git switch`, `git config branch.*`, `git push`, `gh pr create` 등)은 플러그인으로 배포되지 않습니다. 사용할 프로젝트의 `.claude/settings.json`과 `.codex/rules/`에 `lazy-rabbit:setup-agent-environment`가 이 저장소의 설정을 항목별로 확인받아 병합합니다.
- Codex 자율 실행 설정은 같은 스킬이 `.codex/config.toml`에 설치합니다. 프로젝트 파일 작업과 네트워크 사용은 자동으로 진행하고, 프로젝트 밖 작업은 승인을 요청합니다. 이미 승인한 설치 범위는 다시 묻지 않습니다. 새 세션부터 적용되며 실행 옵션이나 관리자 정책이 우선할 수 있습니다.

## 저장소 구성

| 경로 | 용도 |
| --- | --- |
| `AGENTS.md` | 에이전트용 프로젝트 작업 지침과 소통 방식 |
| `CLAUDE.md` | Claude Code용 프로젝트 작업 지침 |
| `skills/` | 플러그인으로 배포하는 코드 작업 워크플로 스킬 13종, Herdr 스킬 3종, `setup-agent-environment` |
| `.claude-plugin/` | Claude Code용 플러그인 매니페스트와 마켓플레이스 |
| `plugin.json` | Codex용 플러그인 매니페스트 |
| `.agents/plugins/marketplace.json` | Codex용 마켓플레이스 |
| `.claude/settings.json` | Git·GitHub 명령 권한 |
| `.claude/output-styles/` | Claude 응답 스타일 지침 |
| `.codex/rules/project.rules` | 일부 Git·GitHub 명령에 대한 Codex 승인 규칙 |
| `.codex/config.toml` | Codex 프로젝트 파일 쓰기·네트워크 자율 실행 설정 |
| `skills-lock.json` | 설치 도구가 기록한 외부 스킬의 출처와 해시 정보. 현재 외부 스킬이 없어 비어 있습니다. |

## 포함된 워크플로

### 개인 설정과 문서

최초 설치 시 `setup-agent-environment`가 문서를 어디에서 관리할지 묻고 경로를 확인합니다. 기존 `docs/`가 Git에 등록돼 있으면 내부 관리를 추천합니다. 선택은 `.lazy-rabbit/config.json`에 저장하며 워크트리마다 다시 묻지 않습니다.

- **프로젝트 내부**는 `docsDir`에 프로젝트 기준 상대 경로를 저장합니다. 프로필은 현재 브랜치에, 승인된 스펙은 작업 브랜치에 커밋합니다. 코드와 문서를 같은 PR로 검토합니다.
- **프로젝트 외부**는 아래 예시에서 `docsDir` 대신 `docsLink`에 링크 이름을 저장합니다. 기존 `docsLink` 설정도 그대로 사용합니다. 이름이 겹치면 기존 경로를 보존하고 다른 이름을 묻습니다. 모든 워크트리가 코드 저장소 밖의 독립 Git 저장소를 공유합니다.

내부 설정 예시에서 프로필은 `docs/workflow.md`입니다.

```json
{
  "docsDir": "docs",
  "finishMode": "pr",
  "mergeMethod": "squash"
}
```

- `.lazy-rabbit` 설정은 모든 워크트리가 공유하며 Git에서 제외합니다. 외부 방식을 선택하면 코드 저장소의 `.git/info/exclude`에 선택한 링크 경로(기본 `/docs`)를 추가합니다. `create-worktree`는 두 경로를 주 코드 루트의 같은 이름의 경로에 각각 연결합니다. 기존 워크트리에서 링크가 없으면 해당 위치에서 `butler`를 호출해 연결하세요. 링크 대상에 접근하려면 별도 승인이 필요할 수 있습니다. 문서 저장소는 푸시하지 않으므로 백업은 직접 관리하세요.
- 이름 변경 전 플러그인은 새 이름으로 다시 설치하세요. 주 코드 루트의 `.git/info/exclude`에 `/.lazy-rabbit`을 추가하고 이전 개인 설정 디렉터리의 이름을 `.lazy-rabbit`으로 변경하세요. 기존 설정을 덮어쓰지 마세요. 외부 문서 저장소와 문서 링크는 그대로 두고 기존 워크트리마다 `butler`로 새 설정 링크를 연결하세요.
- 두 방식 모두 문서 간 참조는 문서 루트 기준입니다. 기본 위치는 `specs/`, `mockups/`, `data-structures/`입니다.
- 코드 브랜치의 `branch.<브랜치>.specCommit`에 승인 SHA를 기록하고 재승인 전까지 구현과 검토에 같은 버전을 사용합니다. 재승인 시 참조 문서의 변경도 함께 확인합니다. 외부 방식에서는 PR을 병합하거나 닫아도 문서 `main`에 승인본이 남습니다. 취소된 설계는 직접 정리하세요.

### 코드 작업 워크플로

코드 요청을 기능 구현(feat), 버그 수정(fix), 리팩토링(refactor)으로 나누고, 사람이 판단할 수 있는 지점(스펙 승인, 결정 질문, PR 검토)에서만 사용자가 개입하게 합니다. 구현 세부는 에이전트가 맡고, 스펙 이후에 사람이 읽는 문서를 더 만들지 않습니다.

```text
butler (설정 확인 → 프로필 확인 → 분류)
├─ feat      write-spec(승인) → create-worktree → [새 세션] do-feat
├─ fix       요청·목표 확인 → create-worktree → [새 세션] do-fix
└─ refactor  요청·목표 확인 → create-worktree → [새 세션] do-refactor
끝은 같습니다: write-comments → check-diff → 수정 커밋 → deliver-work
```

- feat은 기존 기능의 변경과 스펙 수정이 필요한 리팩토링도 맡습니다. 대상은 독립된 구현 단위 하나(백엔드 API 하나, 프런트엔드 화면 하나, 배치 Step 하나)이고, 여러 단위의 feat 요청은 `feat-ticket`이 채팅으로 나눠 안내합니다.
- `create-worktree`는 feat의 코드 브랜치와 워크트리를 만들고 선택한 방식으로 승인본을 커밋합니다. fix와 refactor는 코드 워크트리만 만듭니다. butler가 새 워크트리의 설치 상태를 확인한 뒤 합의한 내용을 담은 추천 프롬프트를 남기면, 사용자가 그 경로에서 새 세션을 시작해 `do-*` 스킬을 직접 호출하고 추천 프롬프트를 붙여 넣습니다.
- 설정 연결이나 기록에 실패했다면 실패 보고를 첨부해 butler에 복구를 요청하세요. 기존 워크트리와 승인본을 확인하고 누락된 설정만 기록합니다.
- 프로젝트마다 달라지는 정보(대상별 독립된 기능의 정의, 스펙 필수 항목, 읽을 문서, 검증 명령, 공통 원칙)는 `workflow.md`에 두고 스킬이 읽습니다.
- `.lazy-rabbit/config.json`의 `finishMode`에 따라 PR 생성, 로컬 병합, PR 생성 후 원격 병합을 수행합니다. 설치 기본값은 PR 생성까지입니다.

| 스킬 | 하는 일 | 호출 |
| --- | --- | --- |
| `butler` | 요청의 대상과 유형을 판단하고 다음 스킬로 안내합니다. | 사용자 |
| `write-profile` | `workflow.md`를 만들거나 갱신합니다. | butler(승인 후) 또는 사용자 |
| `write-spec` | 독립된 구현 단위의 스펙을 작성하거나 수정합니다. 구현 세부는 쓰지 않습니다. | butler 또는 사용자 |
| `write-mockup` | 화면 변화가 있을 때 스펙보다 먼저 묻지 않고 목업 HTML을 만들며, 가정한 행동·상태를 목록으로 보고합니다. | write-spec |
| `feat-ticket` | 큰 요청을 독립된 단위로 나눠 채팅으로 안내합니다. | butler |
| `create-worktree` | feat 승인본을 선택한 위치에 커밋하고 코드 워크트리를 만듭니다. | butler(스펙 승인 또는 목표 확인 후) |
| `do-feat`, `do-fix`, `do-refactor` | 구현합니다. | 사용자(워크트리 세션) |
| `write-comments` | 바뀐 함수의 주석을 함수가 책임지는 행위만 남기도록 정리합니다. 함수 내부 주석은 이번 브랜치가 추가한 것만 지우고 원래 있던 것은 남깁니다. | do-* |
| `check-diff` | 서브에이전트로 스펙 일치와 불필요한 변경을 검사합니다. | do-* |
| `deliver-work` | 프로젝트 설정에 따라 PR 생성이나 병합을 수행합니다. | do-* |
| `write-pr` | 푸시하고 PR을 만듭니다. | deliver-work 또는 사용자 |
| `setup-agent-environment` | 개인 설정과 문서 저장 위치를 정하고 AGENTS.md, CLAUDE.md, 출력 스타일(attention-kind), 권한 규칙(Claude Code, Codex)을 항목별로 확인받아 설치합니다. | butler(승인 후) 또는 사용자 |

사용자만 호출하는 스킬(`butler`, `do-*`, `herdr-*`)은 Claude Code의 `disable-model-invocation`과 Codex의 `allow_implicit_invocation: false`로 에이전트가 스스로 부르지 못하게 했습니다.

### Herdr

Herdr 안에서 스킬을 직접 호출합니다. 현재 에이전트는 새 공간을 만들고 지시만 전달합니다. 실제 작업은 새 pane에서 진행합니다. 기본 작업 경로는 현재 디렉터리이며 새 pane으로 포커스가 이동합니다.

- `$herdr-pane 코덱스 실행해서 README.md 검토해`는 새 pane에서 Codex를 시작해 검토를 맡깁니다.
- `$herdr-workspace 테스트 실패 원인을 찾아줘`처럼 에이전트를 생략하면 호출한 도구와 같은 종류의 에이전트를 새로 시작합니다.
- `/lazy-rabbit:herdr-tab npm test`는 새 탭에서 셸 명령을 바로 실행합니다.

| 스킬 | 작업을 실행하는 위치 |
| --- | --- |
| `herdr-workspace` | 새 workspace의 첫 pane |
| `herdr-tab` | 현재 workspace에 만든 새 탭의 첫 pane |
| `herdr-pane` | 현재 pane 오른쪽에 만든 새 pane. 요청하면 아래로 분할합니다. |

### 권한

Codex 규칙과 Claude 설정은 스테이징, 커밋, 브랜치 전환, worktree 생성, origin 푸시, PR 생성·조회를 사전 승인합니다. Claude 설정은 기준 브랜치와 feat 승인 SHA 기록용 `git config branch.*`도 사전 승인합니다. 강제 푸시, 삭제 푸시, `main`·`master`로의 푸시는 금지하며 기본 `pr` 모드에서는 PR 머지도 금지합니다. 병합 모드의 권한은 설치 때 조정합니다. Codex는 `git config --local`을 사전 승인하지 않습니다. 접두사 규칙으로는 `branch.*` 키만 골라 허용할 수 없고, 전체를 허용하면 `core.fsmonitor`나 alias로 임의 명령 실행을 설정할 수 있기 때문입니다. 그래서 워크트리에서 브랜치 설정을 기록할 때 승인을 요청할 수 있습니다. 접두사 규칙은 표준 명령 형태만 검사하므로 옵션 순서가 바뀌거나 `HEAD:main` 이외의 임의 refspec으로 기본 브랜치를 가리키는 경우까지 전부 차단하지는 않습니다. 스킬의 푸시 대상·인자 확인이 함께 필요하며, 이 규칙은 보안 경계가 아닙니다.

Codex는 `workspace-write`, `on-request`, `network_access = true`를 사용합니다. 네트워크를 사용하는 의존성 설치·테스트도 반복 승인 없이 실행할 수 있습니다. `.git`, `.agents`, `.codex` 보호 경로와 프로젝트 밖 파일은 별도 승인이 남을 수 있습니다. 워크트리에서는 해당 경로에서 새 세션을 시작하세요. [공식 권한 문서](https://learn.chatgpt.com/docs/agent-approvals-security)를 참고하세요.

## 작업 규칙

- 별도의 언어 요청이 없다면 사용자용 프로젝트 문서는 한글로 작성합니다. 기본 README는 한글이며, `README.en.md`에서 영문 안내를 제공합니다.
- 커밋 메시지는 `type(scope): description` 형식의 Conventional Commits를 따릅니다. 설명은 간결한 한글로 작성하며 본문 없이 한 줄만 사용합니다.
- 요청한 작업에 집중하고, 완료를 보고하기 전에 결과를 검증합니다.

커밋 메시지 예시:

```text
chore(scaffold): 에이전트 작업 지침과 스킬 및 개발 환경 설정 추가
```

## 역할별 모델

메인은 Codex `codex -m gpt-6.1-sol`, Claude Code `claude --model sonnet`으로 시작합니다. 설계와 독립 검토는 Astra 또는 Opus에 위임하고 구현·테스트·수정·PR은 메인이 수행합니다. 메인 모델은 자동 변경되지 않습니다.

Claude는 플러그인의 planner·reviewer를 사용합니다. Codex는 `setup-agent-environment`로 두 역할 템플릿을 프로젝트의 `.codex/agents/`에 설치한 뒤 새 세션을 시작합니다. 모델은 해당 역할 정의에서 변경합니다.

설계 스킬을 직접 호출해도 planner에 위임합니다. 질문과 승인은 메인이 전달합니다. check-diff는 reviewer 두 개로 스펙·슬롭을 각각 검사하며, 수정 후 다시 검사합니다. 역할 또는 지정 모델을 쓸 수 없으면 원인을 알리고 메인 모델로 대신 실행할지 세션당 한 번 묻습니다. 승인하면 메인 모델을 상속한 새 컨텍스트 에이전트가 같은 역할 지시로 실행하고, 결과 보고에 역할·원인·상속한 모델을 적고, PR을 만드는 세션(do-*)에서 일어난 대체는 PR 검증 절에도 적습니다. 거절하면 해당 단계를 멈추고 보고합니다. 실행 화면에서 실제 모델을 확인하세요.

작업 전달 설정은 `setup-agent-environment`가 생성합니다. `finishMode`는 `pr`, `local-merge`, `pr-merge`이며 `mergeMethod`는 `squash`(기본), `merge`입니다. 병합 모드의 권한은 설치 시 함께 확인하며, 기존 금지를 임의로 제거하지 않습니다. 자동 병합 예약은 병합 완료와 구분해 보고합니다.
