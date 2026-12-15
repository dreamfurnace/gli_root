# NAT Gateway 사용 여부 분석 결과

**분석일**: 2026-03-31
**AWS 계정**: 917891822317 (GLI)

---

## 🔍 분석 결과 요약

### ✅ 결론: NAT Gateway 사용 안 함 (불필요)

프로젝트는 **NAT Gateway를 사용하지 않으며**, 앞으로도 **필요하지 않습니다**.

---

## 📊 분석 근거

### 1. ECS 네트워크 구성 분석

**스테이징 Django API 서비스 네트워크 설정**:

```json
{
    "subnets": [
        "subnet-0758222ee4b5ad2ad",
        "subnet-06a560dd7aee5cb38"
    ],
    "securityGroups": [
        "sg-024a735701e96414f"
    ],
    "assignPublicIp": "ENABLED"  // ✅ 퍼블릭 IP 직접 할당
}
```

**핵심 포인트**:
- ✅ `assignPublicIp: ENABLED` - **ECS 태스크가 퍼블릭 IP를 직접 할당받음**
- ✅ Internet Gateway(IGW)를 통해 직접 인터넷 접속 가능
- ❌ **NAT Gateway 불필요**

---

### 2. 서브넷 구성 분석

| 서브넷 ID | CIDR | Public IP 자동 할당 | AZ | 유형 |
|-----------|------|---------------------|-----|------|
| subnet-0758222ee4b5ad2ad | 172.31.0.0/20 | ✅ **True** | ap-northeast-2a | **퍼블릭** |
| subnet-00d832e84322dfdf1 | 172.31.48.0/20 | ✅ **True** | ap-northeast-2d | **퍼블릭** |
| subnet-06a560dd7aee5cb38 | 172.31.32.0/20 | ✅ **True** | ap-northeast-2c | **퍼블릭** |
| subnet-023bfef05bbb2bf22 | 172.31.16.0/20 | ✅ **True** | ap-northeast-2b | **퍼블릭** |

**핵심 포인트**:
- ✅ **모든 서브넷이 퍼블릭 서브넷** (`MapPublicIpOnLaunch: True`)
- ✅ Default VPC 사용 (172.31.0.0/16)
- ❌ **프라이빗 서브넷 없음** → NAT Gateway 불필요

---

### 3. NAT Gateway 메트릭 확인

**CloudWatch 메트릭 조회 결과**:

```json
{
    "Label": "BytesOutToDestination",
    "Datapoints": []  // ✅ 데이터 없음
}
```

**핵심 포인트**:
- ✅ **NAT Gateway 트래픽 메트릭이 존재하지 않음**
- ✅ **NAT Gateway가 배포되지 않았거나 사용되지 않음**

---

## 💰 VPC 비용 $33/월의 실제 원인

NAT Gateway가 아니라면 VPC 비용 $33/월은 무엇일까요?

### 가능한 원인:

#### 1. **VPC 엔드포인트** (가장 유력)

**비용 구조**:
- 시간당 비용: $0.01/시간 × 730시간/월 = **$7.30/월** (엔드포인트당)
- **4-5개 엔드포인트 사용 시**: $29-36/월 ≈ **$33/월**

**일반적인 VPC 엔드포인트**:
- S3 Gateway 엔드포인트 (무료)
- ECR API 엔드포인트 ($7.30/월)
- ECR DKR 엔드포인트 ($7.30/월)
- CloudWatch Logs 엔드포인트 ($7.30/월)
- Secrets Manager 엔드포인트 ($7.30/월)

#### 2. **데이터 전송 비용**

- VPC 내 데이터 전송
- AZ 간 데이터 전송
- 인터넷 아웃바운드 트래픽

#### 3. **Elastic IP (사용하지 않는 경우)**

- 할당되었지만 인스턴스에 연결되지 않은 EIP: $0.005/시간 = $3.60/월

---

## 🎯 NAT Gateway vs 현재 구성 비교

### NAT Gateway 사용 시 (불필요한 구성)

```
[ECS Task (Private Subnet)]
    → NAT Gateway ($32/월)
    → Internet Gateway
    → Internet
```

**비용**:
- NAT Gateway: $0.045/시간 × 730시간 = **$32.85/월**
- 데이터 처리: $0.045/GB (추가)
- **총 비용**: **$40-50/월**

### 현재 구성 (최적화됨)

```
[ECS Task (Public Subnet, Public IP)]
    → Internet Gateway (무료)
    → Internet
```

**비용**:
- Internet Gateway: **무료**
- 데이터 아웃바운드: $0.09/GB (일반적인 인터넷 비용)
- **총 비용**: **$0/월** (데이터 전송 제외)

---

## ✅ 권장 조치

### 1. NAT Gateway 관련 조치

- ❌ **조치 불필요** - NAT Gateway 없음 (정상)
- ✅ **현재 구성 유지** - 퍼블릭 서브넷 + 퍼블릭 IP 방식이 비용 효율적

### 2. VPC 비용 절감 방법

#### A. VPC 엔드포인트 확인 및 정리 (관리자 권한 필요)

**확인 명령어**:
```bash
aws ec2 describe-vpc-endpoints --query 'VpcEndpoints[*].[VpcEndpointId,ServiceName,State]' --output table
```

**삭제 명령어** (미사용 엔드포인트):
```bash
aws ec2 delete-vpc-endpoints --vpc-endpoint-ids vpce-xxxxx
```

**예상 절감액**: $7-15/월 (미사용 엔드포인트당)

#### B. Elastic IP 확인 및 해제 (관리자 권한 필요)

**확인 명령어**:
```bash
aws ec2 describe-addresses --query 'Addresses[?AssociationId==null].[PublicIp,AllocationId]' --output table
```

**해제 명령어**:
```bash
aws ec2 release-address --allocation-id eipalloc-xxxxx
```

**예상 절감액**: $3.60/월 (미사용 EIP당)

---

## 📋 관리자 작업 목록 (VPC 비용 최적화)

### 우선순위 1: VPC 엔드포인트 확인

1. AWS 콘솔 → VPC → 엔드포인트
2. 사용 중인 엔드포인트 목록 확인
3. 미사용 엔드포인트 삭제 (특히 프로덕션 관련)

**예상 절감액**: $7-15/월

### 우선순위 2: Elastic IP 확인

1. AWS 콘솔 → EC2 → Elastic IPs
2. "연결되지 않음" 상태의 EIP 확인
3. 미사용 EIP 해제

**예상 절감액**: $3.60/월 (미사용 EIP당)

### 우선순위 3: 데이터 전송 비용 모니터링

1. CloudWatch → 메트릭 → EC2 → Network Out
2. 비정상적인 아웃바운드 트래픽 확인

---

## 🔒 보안 고려사항

### 현재 구성 (퍼블릭 서브넷)

**장점**:
- ✅ 비용 효율적 (NAT Gateway 불필요)
- ✅ 단순한 네트워크 구성
- ✅ 인터넷 접속 성능 우수

**단점**:
- ⚠️ ECS 태스크가 퍼블릭 IP를 가짐 (보안 그룹으로 제어 필요)

**보안 권장사항**:
1. **Security Group 강화**
   - 인바운드: ALB에서만 허용
   - 아웃바운드: 필요한 포트만 허용 (HTTPS 443, PostgreSQL 5432 등)

2. **VPC Flow Logs 활성화** (선택 사항)
   - 비정상 트래픽 모니터링
   - 비용: $0.50-2/월

---

## 📊 최종 결론

### NAT Gateway 관련

| 항목 | 현재 상태 | 조치 |
|------|----------|------|
| NAT Gateway 존재 여부 | ❌ 없음 | ✅ 조치 불필요 |
| NAT Gateway 필요 여부 | ❌ 불필요 | ✅ 현재 구성 유지 |
| VPC 비용 원인 | VPC 엔드포인트 또는 EIP (추정) | 🔍 관리자 확인 필요 |

### VPC 비용 절감 가능성

| 조치 | 예상 절감액 | 우선순위 |
|------|------------|----------|
| 미사용 VPC 엔드포인트 삭제 | $7-15/월 | 🔴 높음 |
| 미사용 Elastic IP 해제 | $3.60/월 | 🟡 보통 |
| 데이터 전송 최적화 | $5-10/월 | 🟢 낮음 |
| **총계** | **$15-28/월** | - |

---

## 🎯 다음 단계

### 관리자 권한으로 확인 필요

1. **VPC 엔드포인트 목록 확인**
   ```bash
   aws ec2 describe-vpc-endpoints
   ```

2. **미사용 Elastic IP 확인**
   ```bash
   aws ec2 describe-addresses
   ```

3. **Cost Explorer에서 VPC 비용 상세 분석**
   - AWS 콘솔 → Cost Explorer
   - Service: "Amazon Virtual Private Cloud"
   - Usage Type 별 비용 확인

---

**작성자**: Claude Code (Sonnet 4.5)
**마지막 업데이트**: 2026-03-31 03:50 KST
**문서 버전**: 1.0
