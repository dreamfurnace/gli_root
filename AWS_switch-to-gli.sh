#!/bin/bash

if [[ ${ZSH_EVAL_CONTEXT:-} != *:file && ${BASH_SOURCE[0]:-$0} == "$0" ]]; then
    echo '현재 셸에서 source ./AWS_switch-to-gli.sh 로 실행하세요.' >&2
    exit 1
fi

_gli_apply_aws_profile() {
    unset AWS_ACCESS_KEY_ID AWS_SECRET_ACCESS_KEY AWS_SESSION_TOKEN AWS_SECURITY_TOKEN AWS_DEFAULT_PROFILE &&
        export AWS_PROFILE=gli-secure AWS_REGION=ap-northeast-2
}

# 같은 설정으로 AWS CLI를 먼저 검증하고, 성공한 경우에만 현재 셸에 적용한다.
if ! (
    _gli_apply_aws_profile || exit 1
    expected_account=917891822317
    account=$(command aws sts get-caller-identity --query Account --output text) || {
        echo 'GLI 전환 실패: gli-secure 프로필로 AWS 계정을 조회할 수 없습니다.' >&2
        exit 1
    }
    if [[ "$account" != "$expected_account" ]]; then
        echo "GLI 전환 실패: gli-secure의 계정은 ${account:-없음}입니다 (예상 계정 $expected_account)." >&2
        exit 1
    fi
); then
    unset -f _gli_apply_aws_profile
    return 1
fi

if ! _gli_apply_aws_profile; then
    unset -f _gli_apply_aws_profile
    return 1
fi
unset -f _gli_apply_aws_profile
echo "GLI 계정 전환 완료 (프로필 $AWS_PROFILE, 리전 $AWS_REGION)"
