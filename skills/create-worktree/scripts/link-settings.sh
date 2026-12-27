#!/bin/sh
set -eu

fail() {
    printf '%s\n' "$1" >&2
    exit 1
}

common=$(git rev-parse --path-format=absolute --git-common-dir)
primary=$(dirname "$common")
root=$(git -C "${1:?코드 워크트리 경로가 필요합니다}" rev-parse --show-toplevel)
target_common=$(git -C "$root" rev-parse --path-format=absolute --git-common-dir)
[ "$common" -ef "$target_common" ] || fail "다른 저장소의 워크트리입니다: $root"
[ ! "$root" -ef "$primary" ] || fail "연결된 워크트리 경로를 지정하세요: $root"

docs=${2-docs}
case "$docs" in
    --internal) set -- .lazy-rabbit ;;
    ''|[![:alnum:]]*|*[![:alnum:]_.-]*) fail "문서 링크 이름을 확인하세요: $docs" ;;
    *) set -- .lazy-rabbit "$docs" ;;
esac
settings=$primary/.lazy-rabbit
[ -d "$settings" ] && [ ! -L "$settings" ] || fail "설정 디렉터리를 확인하세요: $settings"
if [ "$docs" != --internal ]; then
    [ -L "$primary/$docs" ] && [ -d "$primary/$docs" ] || fail "문서 링크를 확인하세요: $primary/$docs"
fi

# 연결할 경로를 모두 검사한 뒤에만 제외 규칙과 링크를 만든다.
for name do
    for dir in "$primary" "$root"; do
        tracked=$(git -C "$dir" ls-files -- "$name")
        [ -z "$tracked" ] || fail "Git에서 추적 중입니다: $dir/$name"
    done
    link=$root/$name
    if [ -L "$link" ]; then
        [ "$link" -ef "$primary/$name" ] || fail "링크 대상이 다릅니다: $link"
    elif [ -e "$link" ]; then
        fail "기존 경로를 덮어쓸 수 없습니다: $link"
    fi
done

exclude=$common/info/exclude
mkdir -p "$common/info"
for name do
    grep -qxF "/$name" "$exclude" 2>/dev/null || printf '\n/%s\n' "$name" >> "$exclude"
    for dir in "$primary" "$root"; do
        git -C "$dir" check-ignore -q "$name" || fail "Git 제외 규칙을 확인하세요: $dir/$name"
    done
done
for name do
    [ -L "$root/$name" ] || ln -s "$primary/$name" "$root/$name"
    [ "$root/$name" -ef "$primary/$name" ] || fail "링크를 확인하세요: $root/$name"
done
