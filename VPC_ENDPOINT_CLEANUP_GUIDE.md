# VPC 엔드포인트 정리 가이드

**작성일**: 2026-04-01
**AWS 계정**: 917891822317 (GLI)
**목적**: VPC 비용 최적화 - 미사용 VPC 엔드포인트 삭제

---

## 📋 작업 개요

- **현재 VPC 비용**: $33/월 (추정)
- **예상 원인**: Interface VPC 엔드포인트 4-5개 ($7.30/월 × 4-5)
- **목표**: 미사용 엔드포인트 삭제로 $7-15/월 절감

---

## 🎯 VPC 엔드포인트 분류

### ✅ 반드시 유지 (삭제 금지)

| 엔드포인트 서비스명 | 용도 | 비용 | 비고 |
|-------------------|------|------|------|
| `com.amazonaws.ap-northeast-2.ecr.api` | ECR API (Docker 이미지 메타데이터) | $7.30/월 | **필수** - ECS 작동 불가 |
| `com.amazonaws.ap-northeast-2.ecr.dkr` | ECR DKR (Docker 이미지 다운로드) | $7.30/월 | **필수** - ECS 작동 불가 |
| `com.amazonaws.ap-northeast-2.logs` | CloudWatch Logs | $7.30/월 | **강력 권장** - 로그 전송 |

**소계**: $21.90/월 (필수 비용)

### 🟡 사용 여부 확인 필요

| 엔드포인트 서비스명 | 용도 | 비용 | 확인 방법 |
|-------------------|------|------|----------|
| `com.amazonaws.ap-northeast-2.secretsmanager` | Secrets Manager | $7.30/월 | ECS Task Definition에서 `secrets` 필드 확인 |
| `com.amazonaws.ap-northeast-2.ssm` | Systems Manager (Parameter Store) | $7.30/월 | Parameter Store 사용 여부 확인 |
| `com.amazonaws.ap-northeast-2.rds` | RDS (프라이빗 연결) | $7.30/월 | RDS 엔드포인트가 프라이빗 서브넷인지 확인 |

### ❌ 삭제 가능 (GLI 프로젝트에서 불필요)

| 엔드포인트 서비스명 | 용도 | 비용 | 삭제 가능 이유 |
|-------------------|------|------|---------------|
| `com.amazonaws.ap-northeast-2.ecs-agent` | ECS Agent (EC2 기반) | $7.30/월 | **Fargate 사용 시 불필요** |
| `com.amazonaws.ap-northeast-2.ecs-telemetry` | ECS Telemetry (EC2 기반) | $7.30/월 | **Fargate 사용 시 불필요** |
| `com.amazonaws.ap-northeast-2.sts` | STS (임시 자격증명) | $7.30/월 | 대부분 불필요 |
| `com.amazonaws.ap-northeast-2.elasticloadbalancing` | ELB API | $7.30/월 | ALB는 퍼블릭 서브넷에서 작동 |
| `com.amazonaws.ap-northeast-2.autoscaling` | Auto Scaling API | $7.30/월 | ECS Service Auto Scaling은 불필요 |
| `com.amazonaws.ap-northeast-2.execute-api` | API Gateway | $7.30/월 | GLI는 API Gateway 미사용 |
| `com.amazonaws.ap-northeast-2.lambda` | Lambda | $7.30/월 | GLI는 Lambda 미사용 |
| `com.amazonaws.ap-northeast-2.monitoring` | CloudWatch Monitoring | $7.30/월 | 메트릭은 퍼블릭 엔드포인트 사용 가능 |

---

## 🖥️ AWS 콘솔 작업 방법

### 1단계: VPC 엔드포인트 목록 확인

1. **AWS 콘솔 로그인** (관리자 계정)
   - https://console.aws.amazon.com/
   - 리전: **서울 (ap-northeast-2)** 확인

2. **VPC 서비스로 이동**
   - 상단 검색창에 "VPC" 입력
   - "VPC" 클릭

3. **엔드포인트 메뉴 선택**
   - 좌측 메뉴에서 "엔드포인트(Endpoints)" 클릭

4. **현재 엔드포인트 목록 확인**
   - 서비스 이름 컬럼에서 각 엔드포인트 확인
   - 상태(State) 컬럼: "Available" 확인
   - VPC ID 컬럼: Default VPC (vpc-xxx) 확인

---

### 2단계: 각 엔드포인트 사용 여부 확인

#### A. ECR 엔드포인트 (삭제 금지)

**확인 항목**:
- `com.amazonaws.ap-northeast-2.ecr.api`
- `com.amazonaws.ap-northeast-2.ecr.dkr`

**판단**: ✅ **반드시 유지** (ECS가 Docker 이미지를 ECR에서 가져옴)

---

#### B. CloudWatch Logs 엔드포인트 (삭제 금지)

**확인 항목**:
- `com.amazonaws.ap-northeast-2.logs`

**판단**: ✅ **강력 권장 유지** (ECS 컨테이너 로그 전송)

---

#### C. Secrets Manager 엔드포인트 (확인 필요)

**확인 방법**:

1. **ECS → Task Definitions 확인**
   ```
   ECS 콘솔 → Task Definitions → gli-api-staging (최신 버전)
   → Container definitions → gli-api-staging 컨테이너
   → Environment → Secrets 섹션 확인
   ```

2. **Secrets 필드가 있는지 확인**
   - **있으면**: Secrets Manager 사용 중 → **엔드포인트 유지**
   - **없으면** (모든 값이 Environment variables): Secrets Manager 미사용 → **엔드포인트 삭제 가능**

**예시**:
```json
// Secrets Manager 사용 예시 (엔드포인트 유지)
"secrets": [
  {
    "name": "DB_PASSWORD",
    "valueFrom": "arn:aws:secretsmanager:ap-northeast-2:917891822317:secret:gli/db/staging"
  }
]

// Environment variables만 사용 (엔드포인트 삭제 가능)
"environment": [
  {
    "name": "DB_PASSWORD",
    "value": "hardcoded_password"
  }
]
```

---

#### D. ECS Agent/Telemetry 엔드포인트 (삭제 가능)

**확인 방법**:

1. **ECS → Clusters → gli-staging-cluster**
2. **"Launch type" 확인**
   - **FARGATE**: ECS Agent 엔드포인트 불필요 → **삭제 가능**
   - **EC2**: ECS Agent 엔드포인트 필요 → 유지

**GLI 프로젝트는 Fargate 사용** → ✅ **삭제 가능**

---

#### E. 기타 엔드포인트 (삭제 가능)

다음 서비스를 GLI 프로젝트에서 사용하지 않으면 **삭제 가능**:
- Lambda (`lambda`)
- API Gateway (`execute-api`)
- Step Functions (`states`)
- STS (`sts`)
- Auto Scaling (`autoscaling`)
- RDS API (`rds`) - RDS는 퍼블릭 엔드포인트 사용 가능
- Monitoring (`monitoring`) - CloudWatch 메트릭은 퍼블릭으로 전송 가능

---

### 3단계: VPC 엔드포인트 삭제

#### 콘솔 방법

1. **VPC → 엔드포인트**
2. **삭제할 엔드포인트 선택** (체크박스)
3. **작업(Actions) → 엔드포인트 삭제(Delete endpoints)**
4. **"delete" 입력 후 삭제 확인**

**주의사항**:
- 한 번에 하나씩 삭제 권장 (서비스 영향도 확인)
- 삭제 후 5-10분 기다린 후 스테이징 환경 동작 확인

---

#### CLI 방법 (관리자 권한 필요)

```bash
# 1. 엔드포인트 목록 확인
aws ec2 describe-vpc-endpoints \
  --region ap-northeast-2 \
  --query 'VpcEndpoints[*].[VpcEndpointId,ServiceName,State]' \
  --output table

# 2. 특정 엔드포인트 상세 정보
aws ec2 describe-vpc-endpoints \
  --region ap-northeast-2 \
  --vpc-endpoint-ids vpce-xxxxx

# 3. 엔드포인트 삭제
aws ec2 delete-vpc-endpoints \
  --region ap-northeast-2 \
  --vpc-endpoint-ids vpce-xxxxx

# 4. 삭제 확인
aws ec2 describe-vpc-endpoints \
  --region ap-northeast-2 \
  --vpc-endpoint-ids vpce-xxxxx
```

**예시 (ECS Agent 엔드포인트 삭제)**:
```bash
# VPC 엔드포인트 ID 확인
aws ec2 describe-vpc-endpoints \
  --region ap-northeast-2 \
  --filters "Name=service-name,Values=com.amazonaws.ap-northeast-2.ecs-agent" \
  --query 'VpcEndpoints[0].VpcEndpointId' \
  --output text

# 출력: vpce-0abc1234def567890

# 삭제
aws ec2 delete-vpc-endpoints \
  --region ap-northeast-2 \
  --vpc-endpoint-ids vpce-0abc1234def567890
```

---

## ⚠️ 주의사항

### 삭제 전 확인사항

1. **스테이징 환경 백업**
   - RDS 스냅샷 최신 여부 확인
   - 중요 데이터 백업

2. **서비스 영향도 테스트**
   - 엔드포인트 삭제 후 ECS 서비스 재시작
   - 로그 확인 (CloudWatch Logs)
   - API 호출 테스트

3. **롤백 계획**
   - 엔드포인트 삭제는 즉시 반영됨
   - 재생성 시 새로운 VPC Endpoint ID 생성됨
   - 보안 그룹 재연결 필요

### 삭제하면 안 되는 엔드포인트

**절대 삭제 금지**:
- `com.amazonaws.ap-northeast-2.ecr.api`
- `com.amazonaws.ap-northeast-2.ecr.dkr`

**삭제 시 영향**:
- ECS 태스크가 Docker 이미지를 ECR에서 가져올 수 없음
- 서비스 시작 실패: "CannotPullContainerError"

### 안전한 삭제 순서

1. **1단계**: 명확히 불필요한 것부터 (Lambda, API Gateway 등)
2. **2단계**: 사용 여부 불확실한 것 (STS, Monitoring 등)
3. **3단계**: 각 단계마다 스테이징 환경 동작 확인

---

## 📊 예상 비용 절감 효과

### 시나리오 1: 최소 최적화

**삭제 대상**:
- ECS Agent 엔드포인트: $7.30
- ECS Telemetry 엔드포인트: $7.30

**절감액**: **$14.60/월** ($175.20/년)

### 시나리오 2: 적극적 최적화

**삭제 대상**:
- ECS Agent/Telemetry: $14.60
- STS: $7.30
- Monitoring: $7.30

**절감액**: **$29.20/월** ($350.40/년)

### 시나리오 3: Secrets Manager 대체

**Secrets Manager 엔드포인트 제거 조건**:
- Secrets Manager에 저장된 비밀번호를 환경변수로 이동
- ECS Task Definition에서 `secrets` → `environment` 변경

**추가 절감액**: $7.30/월 ($87.60/년)

**총 절감액**: **$36.50/월** ($438/년)

---

## ✅ 작업 체크리스트

### 1단계: 현황 파악

- [ ] AWS 콘솔 로그인 (관리자 계정)
- [ ] VPC → 엔드포인트 메뉴 확인
- [ ] 현재 엔드포인트 목록 스크린샷 저장
- [ ] 각 엔드포인트 비용 계산 (개수 × $7.30)

### 2단계: 사용 여부 확인

- [ ] ECR API/DKR 엔드포인트 존재 확인 (유지)
- [ ] CloudWatch Logs 엔드포인트 존재 확인 (유지)
- [ ] Secrets Manager 사용 여부 확인 (ECS Task Definition)
- [ ] ECS Agent/Telemetry 엔드포인트 확인 (Fargate면 삭제 가능)
- [ ] 기타 미사용 서비스 엔드포인트 확인 (Lambda, API Gateway 등)

### 3단계: 삭제 실행

- [ ] 삭제 대상 엔드포인트 목록 작성
- [ ] RDS 스냅샷 최신 여부 확인
- [ ] 첫 번째 엔드포인트 삭제 (가장 명확한 것부터)
- [ ] 5분 대기 후 스테이징 환경 동작 확인
- [ ] 문제 없으면 다음 엔드포인트 삭제
- [ ] 모든 삭제 완료 후 최종 동작 테스트

### 4단계: 검증

- [ ] ECS 서비스 상태 확인 (Running)
- [ ] ALB 헬스 체크 확인 (Healthy)
- [ ] CloudWatch Logs 정상 수신 확인
- [ ] API 호출 테스트 (curl 또는 Postman)
- [ ] 비용 변화 모니터링 (2-3일 후 Cost Explorer)

---

## 🔧 트러블슈팅

### 문제 1: ECS 태스크 시작 실패

**증상**:
```
CannotPullContainerError: Error response from daemon:
Get https://917891822317.dkr.ecr.ap-northeast-2.amazonaws.com/v2/:
net/http: request canceled while waiting for connection
```

**원인**: ECR API 또는 ECR DKR 엔드포인트를 실수로 삭제

**해결**:
1. ECR API 엔드포인트 재생성
2. ECR DKR 엔드포인트 재생성
3. 보안 그룹 재연결

**재생성 CLI**:
```bash
# ECR API 엔드포인트 생성
aws ec2 create-vpc-endpoint \
  --vpc-id vpc-xxxxx \
  --service-name com.amazonaws.ap-northeast-2.ecr.api \
  --route-table-ids rtb-xxxxx \
  --subnet-ids subnet-xxxxx subnet-yyyyy \
  --security-group-ids sg-xxxxx

# ECR DKR 엔드포인트 생성
aws ec2 create-vpc-endpoint \
  --vpc-id vpc-xxxxx \
  --service-name com.amazonaws.ap-northeast-2.ecr.dkr \
  --route-table-ids rtb-xxxxx \
  --subnet-ids subnet-xxxxx subnet-yyyyy \
  --security-group-ids sg-xxxxx
```

---

### 문제 2: CloudWatch Logs 전송 실패

**증상**: CloudWatch Logs에 새 로그가 나타나지 않음

**원인**: CloudWatch Logs 엔드포인트 삭제

**해결**: CloudWatch Logs 엔드포인트 재생성

---

### 문제 3: RDS 연결 실패

**증상**:
```
psycopg2.OperationalError: could not connect to server: Connection timed out
```

**원인**: RDS 엔드포인트를 실수로 삭제했거나 보안 그룹 설정 문제

**해결**:
1. RDS 엔드포인트는 일반적으로 불필요 (RDS는 퍼블릭 엔드포인트 사용 가능)
2. 보안 그룹 인바운드 규칙 확인
3. RDS가 Private Subnet에 있으면 RDS 엔드포인트 재생성 고려

---

## 📞 지원

- **AWS Support**: https://console.aws.amazon.com/support
- **문의**: ahn+gli@dreamfurnace.im
- **긴급 연락처**: GLI Biz Team

---

## 📚 참고 자료

### VPC 엔드포인트 비용 계산

**Interface 엔드포인트** (유료):
- 시간당: $0.01/시간
- 월간: $0.01 × 730시간 = **$7.30/월**
- 데이터 전송: $0.01/GB (추가)

**Gateway 엔드포인트** (무료):
- S3: 무료
- DynamoDB: 무료

### AWS 공식 문서

- [VPC 엔드포인트 가격](https://aws.amazon.com/ko/privatelink/pricing/)
- [ECR과 VPC 엔드포인트](https://docs.aws.amazon.com/ko_kr/AmazonECR/latest/userguide/vpc-endpoints.html)
- [ECS와 VPC 엔드포인트](https://docs.aws.amazon.com/ko_kr/AmazonECS/latest/developerguide/vpc-endpoints.html)

---

**작성자**: Claude Code (Sonnet 4.5)
**마지막 업데이트**: 2026-04-01 04:15 KST
**문서 버전**: 1.0
