# AWS GLI 계정 최종 예상 월비용

**생성일**: 2026-03-31
**AWS 계정**: 917891822317 (GLI)
**기준**: 리소스 최적화 완료 후

---

## 📊 비용 최적화 작업 요약

### ✅ 완료된 작업 (2026-03-31)

| 작업 | 상태 | 월 절감액 |
|------|------|----------|
| 1. 프로덕션 ECS 서비스 중단 (Django API, WebSocket) | ✅ 완료 | $60 |
| 2. 프로덕션 ALB 삭제 | ✅ 완료 | $16 |
| 3. 프로덕션 S3 버킷 비우기 | ✅ 완료 | $0.2 |
| 4. 프로덕션 미디어 S3 버킷 삭제 (gli-platform-media-prod) | ✅ 완료 | $0 |
| 5. ORVIA 프로젝트 리소스 삭제 | ✅ 완료 (이미 없음) | $0 |
| 6. King2Do 프로젝트 리소스 삭제 | ✅ 완료 (이미 없음) | $0 |
| **소계** | - | **$76.2** |

### ⚠️ 권한 부족으로 미완료 (관리자 권한 필요)

| 작업 | 상태 | 예상 절감액 | 조치 방법 |
|------|------|------------|----------|
| 1. 프로덕션 RDS 삭제 | ❌ 권한 부족 | $100 | `aws rds delete-db-instance --db-instance-identifier gli-db-production --final-db-snapshot-identifier gli-db-production-final-20260331` |
| 2. 프로덕션 S3 버킷 완전 삭제 (버전 관리) | ❌ 수동 작업 필요 | $0 | AWS 콘솔에서 버전 삭제 후 버킷 삭제 |
| 3. 프로덕션 CloudFront 비활성화/삭제 | ❌ 수동 작업 필요 | $2 | AWS 콘솔에서 비활성화 → 삭제 |
| 4. 스테이징 RDS 다운그레이드 (t3.small → t4g.micro) | ❌ 권한 부족 | $15 | `aws rds modify-db-instance --db-instance-identifier gli-db-staging --db-instance-class db.t4g.micro --apply-immediately` |
| 5. VPC NAT Gateway 확인 및 최적화 | ❌ 권한 부족 | $15-25 | NAT Gateway 사용 여부 확인 후 삭제 |
| **소계** | - | **$132-142** | - |

---

## 💰 최종 예상 월비용 (시나리오별)

### 시나리오 1: 현재 상태 (완료된 작업만 반영)

**프로덕션 RDS 유지 + 스테이징 t3.small 유지 + VPC 비용 유지**

| 리소스 분류 | 리소스명 | 스펙/설명 | 월 비용 (USD) |
|-------------|---------|-----------|---------------|
| **프로덕션 환경 (RDS만 유지)** | | | |
| RDS | gli-db-production | PostgreSQL t3.medium (2 vCPU, 4GB RAM), Multi-AZ | $100.00 |
| S3 | gli-user-frontend-production | 정적 파일 (비워짐, 버전 관리로 인한 최소 비용) | $0.10 |
| S3 | gli-admin-frontend-production | 정적 파일 (비워짐, 버전 관리로 인한 최소 비용) | $0.10 |
| CloudFront | EUY0BEWJK212R (User) | CDN 배포 (트래픽 없음) | $1.00 |
| CloudFront | E31LKUK6NABDLS (Admin) | CDN 배포 (트래픽 없음) | $1.00 |
| **프로덕션 소계** | | | **$102.20** |
| | | | |
| **스테이징 환경** | | | |
| ECS Service | staging-django-api-service | Fargate 0.5 vCPU, 1GB RAM (x1) | $15.00 |
| RDS | gli-db-staging | PostgreSQL t3.small (2 vCPU, 2GB RAM), Single-AZ | $30.00 |
| ALB | gli-staging-alb | Application Load Balancer | $16.00 |
| S3 | gli-user-frontend-staging | 정적 웹사이트 호스팅 | $0.10 |
| S3 | gli-admin-frontend-staging | 정적 웹사이트 호스팅 | $0.10 |
| S3 | gli-platform-media-staging | 미디어 파일 (238MB, 236 objects) | $0.10 |
| S3 | gli-staging-data-sync | 데이터 동기화 (78KB, 1 object) | $0.01 |
| CloudFront | E2M2F8O36YCDX (User) | CDN 배포 | $1.00 |
| CloudFront | E1UMP4GMPQCQ0G (Admin) | CDN 배포 | $1.00 |
| **스테이징 소계** | | | **$63.31** |
| | | | |
| **GLI Gateway (랜딩 페이지)** | | | |
| S3 | gligateway-user-frontend | 정적 웹사이트 호스팅 (56MB, 72 objects) | $0.10 |
| CloudFront | E2BGSAPKUG20BY | CDN 배포 | $1.00 |
| **GLI Gateway 소계** | | | **$1.10** |
| | | | |
| **기타 리소스** | | | |
| S3 | gli-platform-media-dev | 개발용 미디어 (3.6MB, 6 objects) | $0.05 |
| S3 | gli-cloudtrail-logs-917891822317 | CloudTrail 로그 저장소 | $0.50 |
| VPC | NAT Gateway 또는 VPC 엔드포인트 (추정) | 네트워크 비용 | $33.00 |
| Route 53 | DNS 관리 | 호스팅 존 + 쿼리 | $1.00 |
| Secrets Manager | DB 자격증명 저장 (2개) | gli/db/staging, gli/db/production | $0.87 |
| ECR | Docker 이미지 저장소 | gli-api-staging, gli-api-production | $0.15 |
| Cost Explorer | 비용 분석 도구 | API 호출 | $0.01 |
| **기타 소계** | | | **$35.58** |
| | | | |
| **Tax (VAT 10%)** | | | **$20.22** |
| | | | |
| **총 예상 월비용** | | | **$222.41** |

### 시나리오 2: 권장 조치 완료 (모든 최적화 적용)

**프로덕션 RDS 삭제 + 스테이징 t4g.micro + VPC 최적화**

| 리소스 분류 | 리소스명 | 스펙/설명 | 월 비용 (USD) |
|-------------|---------|-----------|---------------|
| **프로덕션 환경** | | | |
| ~~RDS~~ | ~~gli-db-production~~ | ~~삭제됨~~ | ~~$0~~ |
| ~~S3~~ | ~~gli-user-frontend-production~~ | ~~삭제됨~~ | ~~$0~~ |
| ~~S3~~ | ~~gli-admin-frontend-production~~ | ~~삭제됨~~ | ~~$0~~ |
| ~~CloudFront~~ | ~~EUY0BEWJK212R (User)~~ | ~~삭제됨~~ | ~~$0~~ |
| ~~CloudFront~~ | ~~E31LKUK6NABDLS (Admin)~~ | ~~삭제됨~~ | ~~$0~~ |
| **프로덕션 소계** | | | **$0** |
| | | | |
| **스테이징 환경** | | | |
| ECS Service | staging-django-api-service | Fargate 0.5 vCPU, 1GB RAM (x1) | $15.00 |
| RDS | gli-db-staging | **PostgreSQL t4g.micro (1 vCPU, 1GB RAM), Single-AZ** | **$15.00** |
| ALB | gli-staging-alb | Application Load Balancer | $16.00 |
| S3 | gli-user-frontend-staging | 정적 웹사이트 호스팅 | $0.10 |
| S3 | gli-admin-frontend-staging | 정적 웹사이트 호스팅 | $0.10 |
| S3 | gli-platform-media-staging | 미디어 파일 (238MB, 236 objects) | $0.10 |
| S3 | gli-staging-data-sync | 데이터 동기화 (78KB, 1 object) | $0.01 |
| CloudFront | E2M2F8O36YCDX (User) | CDN 배포 | $1.00 |
| CloudFront | E1UMP4GMPQCQ0G (Admin) | CDN 배포 | $1.00 |
| **스테이징 소계** | | | **$48.31** |
| | | | |
| **GLI Gateway (랜딩 페이지)** | | | |
| S3 | gligateway-user-frontend | 정적 웹사이트 호스팅 (56MB, 72 objects) | $0.10 |
| CloudFront | E2BGSAPKUG20BY | CDN 배포 | $1.00 |
| **GLI Gateway 소계** | | | **$1.10** |
| | | | |
| **기타 리소스** | | | |
| S3 | gli-platform-media-dev | 개발용 미디어 (3.6MB, 6 objects) | $0.05 |
| S3 | gli-cloudtrail-logs-917891822317 | CloudTrail 로그 저장소 | $0.50 |
| VPC | **NAT Gateway 삭제 또는 최적화** | 네트워크 비용 (최적화 후) | **$8.00** |
| Route 53 | DNS 관리 | 호스팅 존 + 쿼리 | $1.00 |
| Secrets Manager | DB 자격증명 저장 (1개로 축소) | gli/db/staging | $0.44 |
| ECR | Docker 이미지 저장소 (1개로 축소) | gli-api-staging | $0.08 |
| Cost Explorer | 비용 분석 도구 | API 호출 | $0.01 |
| **기타 소계** | | | **$10.08** |
| | | | |
| **Tax (VAT 10%)** | | | **$5.95** |
| | | | |
| **총 예상 월비용** | | | **$65.44** |

---

## 📊 비용 절감 효과 비교

| 구분 | 조치 전 (6개월 평균) | 시나리오 1 (현재) | 시나리오 2 (권장) |
|------|---------------------|-------------------|-------------------|
| **월 비용** | $541.00 | $222.41 | $65.44 |
| **절감액** | - | $318.59 (58.9%) | $475.56 (87.9%) |
| **연간 비용** | $6,492.00 | $2,668.92 | $785.28 |
| **연간 절감액** | - | $3,823.08 | $5,706.72 |

### 세부 절감 내역

| 항목 | 조치 전 | 시나리오 1 | 시나리오 2 | 비고 |
|------|---------|------------|------------|------|
| ECS Fargate | $107.95 | $15.00 | $15.00 | 프로덕션 중단 (-$60) |
| RDS | $161.53 | $130.00 | $15.00 | 프로덕션 삭제 + 스테이징 다운그레이드 (-$115) |
| ALB | $24.96 | $16.00 | $16.00 | 프로덕션 삭제 (-$16) |
| VPC | $33.01 | $33.00 | $8.00 | NAT Gateway 최적화 (-$25) |
| CloudFront | $0.50 | $5.00 | $3.00 | 프로덕션 삭제 (-$2) |
| S3 | $0.02 | $1.11 | $0.85 | 프로덕션 삭제 (-$0.2) |
| Route 53 | $1.09 | $1.00 | $1.00 | 유지 |
| Secrets Manager | $0.87 | $0.87 | $0.44 | 프로덕션 시크릿 삭제 (-$0.44) |
| ECR | $0.15 | $0.15 | $0.08 | 프로덕션 이미지 삭제 (-$0.07) |
| 기타 | $0.56 | $0.56 | $0.56 | 유지 |
| **Tax (10%)** | $77.87 | $20.22 | $5.95 | 과세 대상 감소 |
| **합계** | **$541.00** | **$222.41** | **$65.44** | - |

---

## 🎯 권장 조치 사항

### 즉시 실행 (이미 완료)

- [x] 프로덕션 ECS 서비스 중단 (Django API, WebSocket) - **$60 절감**
- [x] 프로덕션 ALB 삭제 - **$16 절감**
- [x] 프로덕션 미디어 S3 버킷 삭제 - **$0 절감**

### 관리자 권한으로 실행 필요

#### 1. 프로덕션 RDS 삭제 (월 $100 절감)

```bash
# 스냅샷 생성 후 삭제
aws rds create-db-snapshot \
  --db-instance-identifier gli-db-production \
  --db-snapshot-identifier gli-db-production-final-snapshot-20260331

# 스냅샷 생성 완료 확인 후 삭제
aws rds delete-db-instance \
  --db-instance-identifier gli-db-production \
  --final-db-snapshot-identifier gli-db-production-final-snapshot-20260331
```

#### 2. 스테이징 RDS 다운그레이드 (월 $15 절감)

```bash
# t3.small → t4g.micro (다운타임 발생 가능)
aws rds modify-db-instance \
  --db-instance-identifier gli-db-staging \
  --db-instance-class db.t4g.micro \
  --apply-immediately
```

#### 3. VPC 비용 최적화 (월 $15-25 절감)

```bash
# NAT Gateway 확인
aws ec2 describe-nat-gateways --filter "Name=state,Values=available"

# 미사용 NAT Gateway 삭제
aws ec2 delete-nat-gateway --nat-gateway-id nat-xxxxx

# VPC 엔드포인트 확인
aws ec2 describe-vpc-endpoints

# 미사용 VPC 엔드포인트 삭제
aws ec2 delete-vpc-endpoints --vpc-endpoint-ids vpce-xxxxx
```

#### 4. 프로덕션 CloudFront 비활성화 및 삭제 (월 $2 절감)

AWS 콘솔에서 수동 작업:
1. CloudFront 배포 비활성화 (EUY0BEWJK212R, E31LKUK6NABDLS)
2. 배포 완료 후 삭제

#### 5. 프로덕션 S3 버킷 완전 삭제

AWS 콘솔에서 수동 작업:
1. `gli-user-frontend-production` - 모든 버전 삭제 후 버킷 삭제
2. `gli-admin-frontend-production` - 모든 버전 삭제 후 버킷 삭제

---

## 📈 예상 비용 추이

### 월별 예상 비용

| 월 | 조치 전 | 시나리오 1 (현재) | 시나리오 2 (권장) | 절감액 |
|----|---------|-------------------|-------------------|--------|
| 2026-04 | $541 | $222 | $65 | $476 |
| 2026-05 | $541 | $222 | $65 | $476 |
| 2026-06 | $541 | $222 | $65 | $476 |
| 2026-07 | $541 | $222 | $65 | $476 |
| 2026-08 | $541 | $222 | $65 | $476 |
| 2026-09 | $541 | $222 | $65 | $476 |
| 2026-10 | $541 | $222 | $65 | $476 |
| 2026-11 | $541 | $222 | $65 | $476 |
| 2026-12 | $541 | $222 | $65 | $476 |
| **합계 (9개월)** | **$4,869** | **$1,999** | **$589** | **$4,280** |

---

## 🚨 주의사항

### 프로덕션 리소스 삭제 전 확인사항

1. **RDS 백업**
   - 최신 자동 백업 스냅샷 존재 확인
   - 필요한 데이터 스테이징 DB로 이관
   - 최종 스냅샷 생성

2. **S3 데이터**
   - 프로덕션 S3 버킷 내용 백업 필요 시 로컬 다운로드
   - CloudFront 캐시 무효화

3. **서비스 의존성**
   - 프로덕션 환경을 참조하는 외부 서비스 확인
   - DNS 레코드 업데이트 필요 여부 확인

### 스테이징 RDS 다운그레이드 시 주의사항

1. **다운타임**
   - RDS 인스턴스 타입 변경 시 수 분간 다운타임 발생
   - 서비스 점검 시간 고려

2. **성능 확인**
   - t4g.micro (1 vCPU, 1GB RAM)로 충분한지 사전 확인
   - CPU 사용률 < 70%, 메모리 사용률 < 80% 권장

3. **ARM 아키텍처**
   - t4g는 ARM 기반 (Graviton2)
   - 애플리케이션 호환성 확인 (PostgreSQL은 문제없음)

---

## 📋 실행 체크리스트

### 즉시 완료 (2026-03-31)

- [x] 프로덕션 ECS Django API 서비스 중단
- [x] 프로덕션 ECS WebSocket 서비스 중단
- [x] 프로덕션 ALB 삭제
- [x] 프로덕션 S3 버킷 비우기
- [x] 프로덕션 미디어 S3 버킷 삭제

### 관리자 권한 필요 (긴급)

- [ ] 프로덕션 RDS 스냅샷 생성
- [ ] 프로덕션 RDS 인스턴스 삭제
- [ ] 프로덕션 CloudFront 배포 비활성화
- [ ] 프로덕션 S3 버킷 버전 삭제 및 완전 삭제
- [ ] 프로덕션 Secrets Manager 시크릿 삭제
- [ ] 프로덕션 ECR 리포지토리 삭제

### 관리자 권한 필요 (중기)

- [ ] 스테이징 RDS 인스턴스 타입 변경 (t3.small → t4g.micro)
- [ ] VPC NAT Gateway 확인 및 최적화
- [ ] VPC 엔드포인트 확인 및 정리
- [ ] CloudWatch Logs 보존 기간 단축 (90일 → 30일)
- [ ] AWS Budget 알림 설정 (월 $100 초과 시)

---

## 📞 지원 및 문의

- **AWS Support**: https://console.aws.amazon.com/support
- **긴급 연락처**: ahn+gli@dreamfurnace.im
- **프로젝트 관리**: GLI Biz Team

---

**작성자**: Claude Code (Sonnet 4.5)
**마지막 업데이트**: 2026-03-31 23:15 KST
**문서 버전**: 1.0
