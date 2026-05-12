# 🎪 대학 축제 주점 결제 DApp (Festival Payment System)

블록체인 스마트 컨트랙트를 활용한 투명하고 자동화된 대학 축제 주점 결제 시스템입니다. 

## 💡 프로젝트 소개
기존 축제 주점의 복잡한 현금/계좌이체 결제를 대체하고, 총학생회비 납부자 할인 및 주점 매출 세금(기금) 징수를 스마트 컨트랙트로 자동화하여 투명성을 확보한 Web3 DApp(탈중앙화 앱)입니다.

## ⚙️ 주요 기능
- **ERC-20 토큰 결제:** KUSDC(테스트용 스테이블코인)를 통한 간편 결제
- **자동 할인 시스템:** 총학생회비 납부자 지갑으로 결제 시 자동으로 10% 할인 적용
- **자동 세금 징수:** 결제 대금 중 3%를 총학생회 기금으로 자동 공제 후 주점 사장님 지갑으로 전송
- **화이트리스트 보안:** 총학생회에서 승인한 안전한 토큰(KUSDC 등)만 결제 가능

## 🛠 기술 스택
- **Smart Contract:** Solidity, OpenZeppelin, Remix IDE
- **Frontend:** HTML/CSS/JavaScript, Ethers.js (v6)
- **Blockchain Network:** GIWA Sepolia Testnet
- **Wallet:** MetaMask

## 📂 파일 구성
- `FestivalPayment.sol`: 결제, 할인, 세금 징수 로직이 포함된 메인 스마트 컨트랙트
- `MyKUSDC.sol`: 결제 테스트용 ERC-20 토큰 컨트랙트
- `index.html`: 메타마스크 연동 및 결제를 수행하는 프론트엔드 웹페이지

## 🚀 배포 정보 (GIWA Sepolia)
- **축제 결제 컨트랙트:** `0xa8116C9d266bDAe2632060F206E23bAF6454D319`
- **KUSDC 토큰 컨트랙트:** `0x4071f7debd1B77ff4bFE210f178E479eCE65d32C`