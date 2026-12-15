# GLI 현황 — AWS 실조회 결과

확인 시각: **2026-10-08 00:14~00:16 KST**. 네트워크 접근 복구 후 AWS API에 직접 조회했다.

## 1. AWS 계정 및 IAM 사용자

- **계정 ID: `917891822317`**. STS 반환 ARN은 `arn:aws:iam::917891822317:user/gli-secure`.
- 계정 이메일: `ahn+gli@dreamfurnace.im` (사용자 제공 정보, 이메일 API 별도 조회는 아님).
- **`gli-secure`: 현재 존재하며 이번 실조회에 사용한 IAM 사용자**. 생성 시각 2026-03-06 03:56:56 KST.
- **`gli`: 현재 존재하지 않음**. IAM GetUser가 `NoSuchEntity: The user with name gli cannot be found` 반환. 삭제 일시는 조회하지 않았다.
- 검증계 ECS·ALB·CloudFront와 검증계/운영계 RDS의 실제 ARN에서 모두 계정 `917891822317` 확인.
- **운영계 앱은 현재 가동 구성이 아니다.** 운영계 ECS·ALB·기존 CloudFront·기존 프론트 S3는 없고 RDS가 남아 있다. 양쪽 서비스가 현재 배포되어 가동 중이라고 표현하면 부정확하다.
- 이번 인증 사용자와 GitHub Actions Secret의 인증 주체는 구분한다. GitHub Actions의 현재 인증 주체는 이번에 확인하지 않았다.

근거: [STS](identity.json), [gli 조회](iam_gli.json), [gli-secure 조회](iam_gli_secure.json), [RDS](rds.json), [CloudFront](cloudfront.json), [ALB](albs.json).

## 2. 도메인과 배포 브랜치

| 환경 | 배포 브랜치 | 사용자 | 관리자 | API | WebSocket |
|---|---|---|---|---|---|
| 개발검증계 | `stg` | `stg.glibiz.com` | `stg-admin.glibiz.com` | `stg-api.glibiz.com` | `stg-ws.glibiz.com` |
| 운영계 배포 설정 | `main` | `glibiz.com`, `www.glibiz.com` | `admin.glibiz.com` | `api.glibiz.com` | `ws.glibiz.com` |

브랜치는 각 서비스 저장소의 GitHub Actions YAML에서 확인했다. 사용자·관리자·API·WebSocket 각각 독립 저장소다. 확인한 워크플로에는 dev 자동 배포가 없다.

현재 Route 53에서 검증계 프론트 도메인은 실제 존재하는 CloudFront, 검증계 API·WebSocket 도메인은 실제 존재하는 `gli-staging-alb`를 가리킨다. **WebSocket DNS 존재가 서비스 가동을 의미하지 않는다.** ECS 서비스 목록에는 검증계 API만 있다.

운영계 DNS는 남아 있지만 기존 CloudFront와 운영계 ALB를 가리킨다. 기존 운영계 CloudFront 두 개는 `NoSuchDistribution`, ECS 클러스터는 `MISSING`으로 확인되었다.

GLI Gateway: `gligateway.com`, `www.gligateway.com`은 실제 CloudFront `E2BGSAPKUG20BY`의 Alias다. Origin은 `gligateway-user-frontend` S3다. Gateway 별도 저장소 브랜치는 확인하지 않았다.

근거: [DNS](dns_glibiz.json), [CloudFront 목록](cloudfront.json), [운영계 사용자 CloudFront](production_cf_user.json), [운영계 관리자 CloudFront](production_cf_admin.json).

## 3. 서버 및 DB 현재 상태

프론트엔드는 S3 + CloudFront, API는 ALB + ECS Fargate, DB는 RDS PostgreSQL 구성이다.

| 리소스 | 실제 조회 결과 |
|---|---|
| 검증계 클러스터 | `staging-gli-cluster`: ACTIVE |
| 검증계 API | `staging-django-api-service`: FARGATE, Desired=1, Running=1 |
| 검증계 WebSocket | 현재 ECS 서비스 목록에 없음 |
| 검증계 ALB | `gli-staging-alb`: active |
| 검증계 사용자 CloudFront | `E2M2F8O36YCDX`: Enabled=true, Deployed |
| 검증계 관리자 CloudFront | `E1UMP4GMPQCQ0G`: Enabled=true, Deployed |
| 운영계 클러스터 | `production-gli-cluster`: MISSING |
| 운영계 ALB | 서울 리전 ALB 목록에 없음 |
| 기존 운영계 CloudFront | `EUY0BEWJK212R`, `E31LKUK6NABDLS`: 모두 NoSuchDistribution |
| 기존 운영계 프론트 S3 | 계정 버킷 목록에 없음 |

### RDS 직접 조회

| 환경 | RDS 인스턴스 | DBName | MasterUsername | 클래스 | Multi-AZ | 상태 |
|---|---|---|---|---|---|---|
| 개발검증계 | `gli-db-staging` | `gli` | `glidbadmin` | `db.t3.small` | false | available |
| 운영계 잔존 DB | `gli-db-production` | `gli` | `glidbadmin` | `db.t4g.micro` | false | available |

두 인스턴스의 RDS ARN에서 **동일 계정 `917891822317`**을 직접 확인했다. RDS 인스턴스는 서로 다르다.

검증계 Secret `gli/db/staging`도 `dbname=gli`, `username=glidbadmin`, host=`gli-db-staging.cp4ems4wqez2.ap-northeast-2.rds.amazonaws.com`으로 RDS와 일치한다. **운영계 Secret `gli/db/production`은 현재 없다** (`ResourceNotFoundException`). 위 운영계 사용자명은 RDS의 마스터 사용자다. 실행 중 운영계 앱의 연결 사용자라는 주장은 하지 않는다.

비밀번호·액세스 키·토큰은 출력하거나 저장하지 않았다. RDS 메타데이터와 검증계 연결 설정을 조회한 결과이며 SQL 로그인 및 DB 내부 테이블 검사는 수행하지 않았다.

근거: [RDS](rds.json), [검증계 연결 설정 — 비밀값 제외](db_config_staging_redacted.json), [운영계 Secret 조회](db_config_production_redacted.json), [클러스터](ecs_cluster_details.json), [서비스](staging_service.json), [S3](s3_buckets.json).

## 4. 초기 배포 이후 AWS 비용

**Cost Explorer 직접 조회. 계정 전체, 전 리전·전 서비스, USD, UnblendedCost 기준.** 2025-09는 0원인 배포 전 기준월이며 최초 비용 발생 월은 2025-10이다. 최초 성공 배포의 정확한 일시는 별도 확인하지 않았다.

| 월 | 금액 (USD) | AWS 데이터 상태 |
|---|---:|---|
| 2025-09 | 0.00 | Estimated=false |
| 2025-10 | 302.89 | Estimated=false |
| 2025-11 | 1,146.44 | Estimated=false |
| 2025-12 | 1,433.78 | Estimated=false |
| 2026-01 | 1,192.30 | Estimated=false |
| 2026-02 | 1,063.44 | Estimated=false |
| 2026-03 | 542.27 | Estimated=false |
| 2026-04 | 133.70 | Estimated=false |
| 2026-05 | 137.68 | Estimated=false |
| 2026-06 | 133.67 | Estimated=false |
| 2026-07 | 137.69 | Estimated=false |
| 2026-08 | 137.68 | Estimated=false |
| 2026-09 | 133.66 | Estimated=false |
| 2026-10 | 28.59 | 추정, 조회 시점 반영분 |

- **2025-10~2026-09, Estimated=false 기간 합계: $6,495.21**.
- **2026-10 현재 반영분: $28.59**, Estimated=true.
- **조회 시점까지 누적: $6,523.80**.
- 사용료 $6,168.7741166641 + 크레딧 -$238.1001834077 + 세금 $593.13 = $6,523.8039332564. 반올림 전 값을 보존했다.
- 세금·크레딧은 이미 포함되므로 별도 가산·차감하지 않는다.
- 월별 직접 총액과 서비스·청구 유형별 세부내역 합계를 대조해 모두 일치했다. 14개 월 구간, 상세 219행, 다음 페이지 없음 확인.
- 2025-10~2026-02 실조회 값은 기존 보고서와 센트 단위에서 일치한다.

### 조회 기간과 범위

요청 구간은 2025-09-01 inclusive ~ 2026-10-09 exclusive다. 실제 조회는 2026-10-08 00:14 KST로 요청 종료일보다 이르다. **10월은 조회 시점까지 AWS가 반영한 추정분이며, 10월 8일 또는 9일까지 완결된 비용이 아니다.** 지연 반영 및 후속 조정 가능성을 Estimated=true로 기록한다.

**계정 전체 비용**이므로 GLI Gateway, 과거 타 프로젝트 및 침해 사고 비용도 포함한다. GLI 플랫폼 단독 귀속액이 아니다. 계정 전체 비용 수집은 완료했고, 프로젝트별 원가 배분 및 카드·은행 결제액 대사는 수행하지 않았다.

### 서비스별 누적 — 동일 총액의 상세 내역

| 서비스 | 금액 (USD) |
|---|---:|
| Amazon Elastic Compute Cloud - Compute | 2,700.95 |
| Amazon Relational Database Service | 1,581.77 |
| Amazon Elastic Container Service | 883.86 |
| Tax | 593.13 |
| Amazon Virtual Private Cloud | 323.27 |
| Amazon Elastic Load Balancing | 284.78 |
| EC2 - Other | 126.31 |
| Amazon Route 53 | 18.66 |
| AWS Secrets Manager | 8.59 |
| Amazon EC2 Container Registry (ECR) | 1.67 |
| Amazon Simple Storage Service | 0.72 |
| AWS Cost Explorer | 0.10 |
| Amazon CloudFront | 0.00 |

월별 표와 서비스별 표를 서로 더하지 않는다. 원본 정밀도 금액 및 0원 서비스도 CSV/JSON에 보존했다.

### 비용 기록 파일

- [월별 CSV](monthly-account-costs.csv)
- [월별·서비스별·청구 유형별 CSV](monthly-service-record-costs.csv)
- [서비스별 누적 CSV](service-totals.csv)
- [월별 총액 AWS 원본 응답](cost_monthly_totals.json)
- [상세 AWS 원본 응답](cost_monthly_service_record.json)
- [검산 결과](cost-summary.json)

이번 기록은 실조회 스냅샷이다. **향후 자동 수집 예약은 설정하지 않았다.** 후속 조회에서도 계정·지표·원본·조회 시각·Estimated 여부를 보존하고 월 마감 후 당월 비용을 다시 조회해야 한다.

## 5. 앞선 보고서 정정

- 현재 `gli` 없음. 이번 인증 주체는 `gli-secure`.
- 검증계 실제 리소스와 운영계 잔존 RDS에서 계정 `917891822317` 직접 확인.
- 두 RDS 모두 `gli` / `glidbadmin` 직접 확인. 검증계 Secret도 일치.
- 과거 운영계 RDS Multi-AZ=true 기록과 달리 **현재 false**.
- 기존 운영계 ECS·ALB·CloudFront는 없고 RDS가 잔존한다.
- 비용 $5,138.85까지만 확보했던 상태에서 전체 기간 실조회로 **$6,523.80** 확인 (10월 추정분 포함).

이 보고서가 이전 Longrise의 `docs/audits/gli-aws-2026-10-07/README.md`보다 최신이다. 이번에는 GLI 저장소에 직접 기록했다. AWS 리소스 생성·변경·삭제 및 서비스 재시작은 수행하지 않았다.
