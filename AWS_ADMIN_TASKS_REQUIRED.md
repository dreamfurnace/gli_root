# AWS GLI 관리자 작업 필수 목록

**생성일**: 2026-03-31
**AWS 계정**: 917891822317 (GLI)
**작업 목적**: 프로덕션 리소스 완전 제거 및 비용 최적화

---

## 🚨 관리자 권한 필요 작업

현재 IAM 사용자 `gli-secure`의 권한 부족으로 아래 작업은 **관리자 계정으로 AWS 콘솔에 로그인**하여 수행해야 합니다.

---

## 📋 작업 목록

### ✅ CLI로 완료된 작업 (확인용)

| 번호 | 작업 | 상태 | 비고 |
|------|------|------|------|
| 1 | 프로덕션 ECS 서비스 중단 | ✅ 완료 | Django API, WebSocket 서비스 |
| 2 | 프로덕션 ECS 클러스터 삭제 | ✅ 완료 | production-gli-cluster (INACTIVE) |
| 3 | 프로덕션 ALB 삭제 | ✅ 완료 | gli-production-alb |
| 4 | 프로덕션 Target Groups 삭제 | ✅ 완료 | gli-prod-api-tg, gli-prod-ws-tg |
| 5 | 프로덕션 ECR 리포지토리 삭제 | ✅ 완료 | gli-api-production, gli-websocket-production |
| 6 | 프로덕션 S3 버킷 비우기 | ✅ 완료 | gli-user/admin-frontend-production |

---

## ❌ 관리자 콘솔 작업 필요 (반드시 수행)

### 1. 프로덕션 S3 버킷 완전 삭제 (버전 관리)

**문제**: S3 버킷에 버전 관리가 활성화되어 있어 CLI로 삭제 불가

**작업 순서**:

1. AWS 콘솔 로그인 → S3 서비스 이동
2. **`gli-user-frontend-production`** 버킷 선택
   - "버전 표시" 활성화
   - 모든 버전 선택 → 영구 삭제
   - 버킷 삭제
3. **`gli-admin-frontend-production`** 버킷 선택
   - "버전 표시" 활성화
   - 모든 버전 선택 → 영구 삭제
   - 버킷 삭제

**예상 절감액**: $0.20/월 (미미하지만 정리 필요)

**스크린샷 경로** (참고):
- S3 → 버킷 선택 → "버전 표시" 토글 → 모든 항목 선택 → "영구 삭제"

---

### 2. 프로덕션 CloudFront 배포 비활성화 및 삭제

**CloudFront 배포 ID**:
- **EUY0BEWJK212R** (User Frontend - `d31cze49ndidb5.cloudfront.net`)
- **E31LKUK6NABDLS** (Admin Frontend - `dlpg7ekfx6ygm.cloudfront.net`)

**작업 순서** (각 배포마다 반복):

1. AWS 콘솔 로그인 → CloudFront 서비스 이동
2. 배포 ID **EUY0BEWJK212R** 선택
   - "비활성화(Disable)" 클릭
   - 비활성화 완료 대기 (5-10분 소요)
   - 상태가 "Disabled"로 변경되면 "삭제(Delete)" 클릭
3. 배포 ID **E31LKUK6NABDLS** 선택
   - 동일한 절차 반복

**예상 절감액**: $2/월

**주의사항**:
- 비활성화 중에는 삭제 불가
- 배포 상태가 "Deployed"가 될 때까지 대기 필요

---

### 3. 프로덕션 Secrets Manager 시크릿 삭제

**시크릿 이름** (추정):
- `gli/db/production` (프로덕션 RDS 자격증명)
- 기타 프로덕션 관련 시크릿

**작업 순서**:

1. AWS 콘솔 로그인 → Secrets Manager 서비스 이동
2. 시크릿 목록에서 "production" 검색
3. 프로덕션 관련 시크릿 선택 → "작업" → "시크릿 삭제"
   - 복구 기간: **7일** (기본값) 또는 즉시 삭제
   - 프로덕션 RDS를 유지할 경우 DB 시크릿은 삭제하지 말 것

**예상 절감액**: $0.40/월 (시크릿당 $0.40)

**주의사항**:
- 프로덕션 RDS를 계속 사용할 경우 `gli/db/production` 시크릿은 유지

---

### 4. 프로덕션 RDS 비용 최적화 (중요!)

**현재 스펙**:
- **인스턴스 타입**: `db.t3.medium` (2 vCPU, 4GB RAM)
- **Multi-AZ**: 활성화 (고가용성)
- **스토리지**: 20GB
- **월 비용**: 약 **$100**

**권장 조치**:

#### 옵션 1: 인스턴스 다운그레이드 (권장)

**`t3.medium` → `t4g.micro` (ARM 기반)**
- **스펙**: 2 vCPU → 1 vCPU, 4GB RAM → 1GB RAM
- **Multi-AZ**: 비활성화 (Single-AZ)
- **예상 비용**: $15/월
- **절감액**: $85/월 ($1,020/년)

**작업 방법**:

```bash
# 관리자 계정으로 CLI 실행
aws rds modify-db-instance \
  --db-instance-identifier gli-db-production \
  --db-instance-class db.t4g.micro \
  --no-multi-az \
  --apply-immediately
```

또는 **AWS 콘솔**:
1. RDS → 데이터베이스 → `gli-db-production` 선택
2. "수정(Modify)" 클릭
3. "DB 인스턴스 클래스": `db.t4g.micro` 선택
4. "다중 AZ 배포": "아니요" 선택
5. "즉시 적용" 체크
6. "DB 인스턴스 수정" 클릭

**다운타임**: 5-10분 소요

**주의사항**:
- CPU/메모리 사용률이 높으면 성능 저하 가능
- 백업 설정 확인 (Multi-AZ 비활성화 시)

#### 옵션 2: 중간 단계 다운그레이드

**`t3.medium` → `t3.small`**
- **스펙**: 2 vCPU, 2GB RAM (메모리만 절반)
- **Multi-AZ**: 유지 또는 비활성화
- **예상 비용**: $50/월 (Single-AZ) 또는 $70/월 (Multi-AZ)
- **절감액**: $30-50/월

#### 옵션 3: 완전 삭제 (프로덕션 미사용 시)

**프로덕션 RDS를 사용하지 않는 경우**:

```bash
# 최종 스냅샷 생성 후 삭제
aws rds delete-db-instance \
  --db-instance-identifier gli-db-production \
  --final-db-snapshot-identifier gli-db-production-final-20260331 \
  --skip-final-snapshot  # 스냅샷 불필요 시
```

또는 **AWS 콘솔**:
1. RDS → 데이터베이스 → `gli-db-production` 선택
2. "작업" → "삭제" 클릭
3. 최종 스냅샷 생성 옵션 선택
4. "삭제" 확인

**예상 절감액**: $100/월 ($1,200/년)

---

### 5. VPC NAT Gateway 확인 및 최적화 (선택 사항)

**현재 VPC 비용**: 약 $33/월 (추정)

**작업 순서**:

1. AWS 콘솔 로그인 → VPC 서비스 이동
2. "NAT 게이트웨이" 메뉴 선택
3. 사용 중인 NAT Gateway 확인
   - 상태가 "available"이고 트래픽이 없으면 삭제 검토
4. "VPC 엔드포인트" 메뉴 선택
   - 미사용 엔드포인트 삭제

**CLI 명령어** (관리자 권한):

```bash
# NAT Gateway 확인
aws ec2 describe-nat-gateways --filter "Name=state,Values=available"

# NAT Gateway 삭제
aws ec2 delete-nat-gateway --nat-gateway-id nat-xxxxx

# VPC 엔드포인트 확인
aws ec2 describe-vpc-endpoints

# VPC 엔드포인트 삭제
aws ec2 delete-vpc-endpoints --vpc-endpoint-ids vpce-xxxxx
```

**예상 절감액**: $15-25/월

**주의사항**:
- NAT Gateway 삭제 시 Private Subnet의 인터넷 연결 불가
- 스테이징 환경에 영향 없는지 확인 필요

---

## 📊 예상 비용 절감 효과

### 시나리오 1: RDS 다운그레이드만 (t3.medium → t4g.micro)

| 항목 | 조치 전 | 조치 후 | 절감액 |
|------|---------|---------|--------|
| 프로덕션 RDS | $100 | $15 | **$85** |
| 프로덕션 S3 | $0.20 | $0 | $0.20 |
| 프로덕션 CloudFront | $2 | $0 | $2 |
| 프로덕션 Secrets Manager | $0.40 | $0 | $0.40 |
| **소계** | **$102.60** | **$15** | **$87.60/월** |
| **연간 절감** | - | - | **$1,051.20** |

### 시나리오 2: RDS 완전 삭제

| 항목 | 조치 전 | 조치 후 | 절감액 |
|------|---------|---------|--------|
| 프로덕션 RDS | $100 | $0 | **$100** |
| 프로덕션 S3 | $0.20 | $0 | $0.20 |
| 프로덕션 CloudFront | $2 | $0 | $2 |
| 프로덕션 Secrets Manager | $0.40 | $0 | $0.40 |
| **소계** | **$102.60** | **$0** | **$102.60/월** |
| **연간 절감** | - | - | **$1,231.20** |

### 시나리오 3: RDS 다운그레이드 + VPC 최적화

| 항목 | 조치 전 | 조치 후 | 절감액 |
|------|---------|---------|--------|
| 프로덕션 RDS | $100 | $15 | $85 |
| 프로덕션 S3 | $0.20 | $0 | $0.20 |
| 프로덕션 CloudFront | $2 | $0 | $2 |
| 프로덕션 Secrets Manager | $0.40 | $0 | $0.40 |
| VPC (NAT Gateway) | $33 | $8 | **$25** |
| **소계** | **$135.60** | **$23** | **$112.60/월** |
| **연간 절감** | - | - | **$1,351.20** |

---

## 🎯 권장 실행 순서

### 우선순위 1: 즉시 실행 (5-10분 소요)

1. ✅ S3 버킷 완전 삭제 (2개)
2. ✅ CloudFront 배포 비활성화 (2개)
3. ✅ Secrets Manager 시크릿 삭제

**예상 절감액**: $2.60/월

### 우선순위 2: RDS 최적화 (10-15분 소요)

4. ⚠️ **프로덕션 RDS 사용 여부 확인**
   - 사용 안 함 → 삭제 ($100/월 절감)
   - 사용 중 → 다운그레이드 ($85/월 절감)

**예상 절감액**: $85-100/월

### 우선순위 3: VPC 최적화 (선택 사항)

5. 🟡 NAT Gateway 사용 여부 확인 및 삭제

**예상 절감액**: $15-25/월

---

## ✅ 작업 체크리스트

### 필수 작업

- [ ] S3 버킷 `gli-user-frontend-production` 모든 버전 삭제 및 버킷 삭제
- [ ] S3 버킷 `gli-admin-frontend-production` 모든 버전 삭제 및 버킷 삭제
- [ ] CloudFront 배포 `EUY0BEWJK212R` 비활성화 및 삭제
- [ ] CloudFront 배포 `E31LKUK6NABDLS` 비활성화 및 삭제
- [ ] Secrets Manager 프로덕션 시크릿 삭제 (RDS 시크릿 제외 가능)
- [ ] **프로덕션 RDS 다운그레이드** (`t3.medium` → `t4g.micro`)
  - 또는 완전 삭제 (미사용 시)

### 선택 작업

- [ ] NAT Gateway 확인 및 삭제
- [ ] VPC 엔드포인트 확인 및 정리
- [ ] CloudWatch Logs 보존 기간 단축 (90일 → 30일)

---

## 📞 지원 및 문의

- **AWS Support**: https://console.aws.amazon.com/support
- **긴급 연락처**: ahn+gli@dreamfurnace.im
- **프로젝트 관리**: GLI Biz Team

---

## ⚠️ 주의사항

### 데이터 백업 확인

- **RDS 스냅샷**: 프로덕션 RDS 수정/삭제 전 최신 스냅샷 확인
- **S3 데이터**: 필요한 파일이 있으면 로컬 다운로드 후 삭제

### 서비스 영향도 확인

- **프로덕션 환경 사용 여부**: 실제 사용 중인지 확인
- **DNS 레코드**: CloudFront 삭제 시 DNS 업데이트 필요 여부 확인
- **외부 참조**: 다른 서비스에서 프로덕션 리소스 참조 여부 확인

### 복구 가능성

- **RDS 스냅샷**: 최소 7일간 보관 (자동 백업)
- **S3 버전**: 영구 삭제 후 복구 불가
- **CloudFront**: 삭제 후 동일한 도메인 재생성 불가 (새 ID 생성됨)

---

**작성자**: Claude Code (Sonnet 4.5)
**마지막 업데이트**: 2026-03-31 03:30 KST
**문서 버전**: 1.0
