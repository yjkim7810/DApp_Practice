// SPDX-License-Identifier: MIT
pragma solidity ^0.8.28;

import "@openzeppelin/contracts/token/ERC20/IERC20.sol";
import "@openzeppelin/contracts/access/Ownable.sol";

interface IFestivalPayment {
    // ========== 축제 결제 ==========
    function pay(address token, uint256 amount) external;

    // ========== 학생회비 납부자 관리 (총학생회 전용) ==========
    function setUnionMember(address student, bool status) external;
    function isUnionMember(address student) external view returns (bool);

    // ========== 과주점(Merchant) 관리 (총학생회 전용) ==========
    function setMerchant(address newMerchant) external;
    function merchant() external view returns (address);

    // ========== 세금(기금) 및 할인율 관리 (총학생회 전용) ==========
    function unionTaxRate() external view returns (uint256); // 주점 매출에서 떼가는 총학생회 세금 (예: 3%)
    function memberDiscountRate() external view returns (uint256); // 학생회비 납부자 할인율 (예: 10%)
    function withdrawTaxes(address token) external; // 쌓인 세금 총학생회 지갑으로 인출

    // ========== Events ==========
    event Paid(address indexed payer, address indexed token, uint256 originalAmount, uint256 finalAmount, uint256 taxPaid, bool isMember);
    event UnionMemberUpdated(address indexed student, bool status);
    event TaxesWithdrawn(address indexed token, uint256 amount);
}

contract FestivalPayment is IFestivalPayment, Ownable {
    address public override merchant; // 과주점 지갑 주소
    
    // 비율 계산을 위한 분모 (10000 = 100%)
    uint256 public constant DENOMINATOR = 10000;
    
    uint256 public override unionTaxRate = 300; // 기본 세금 3% (300/10000)
    uint256 public override memberDiscountRate = 1000; // 기본 납부자 할인 10% (1000/10000)

    mapping(address => bool) public override isUnionMember;
    mapping(address => bool) public whitelistedTokens;

    // 생성자: 컨트랙트 배포 시 총학생회장(Owner)과 첫 과주점 지갑을 설정
    constructor(address _merchant) Ownable(msg.sender) {
        require(_merchant != address(0), "Invalid merchant address");
        merchant = _merchant;
    }

    // 결제 가능 토큰 등록 (K-USDC 등)
    function addWhitelistedToken(address token) external onlyOwner {
        whitelistedTokens[token] = true;
    }

    // 학생회비 납부자 명단 업데이트
    function setUnionMember(address student, bool status) external override onlyOwner {
        isUnionMember[student] = status;
        emit UnionMemberUpdated(student, status);
    }

    // 과주점 지갑 주소 변경
    function setMerchant(address newMerchant) external override onlyOwner {
        require(newMerchant != address(0), "Invalid address");
        merchant = newMerchant;
    }

    // 메인 결제 함수
    function pay(address token, uint256 amount) external override {
        require(whitelistedTokens[token], "Token not supported");
        require(amount > 0, "Amount must be greater than 0");

        uint256 finalAmount = amount;
        bool memberStatus = isUnionMember[msg.sender];

        // 1. 학생회비 납부자 확인 및 자동 할인 적용
        if (memberStatus) {
            uint256 discount = (amount * memberDiscountRate) / DENOMINATOR;
            finalAmount = amount - discount;
        }

        // 2. 총학생회 세금(기금) 계산
        uint256 tax = (finalAmount * unionTaxRate) / DENOMINATOR;
        uint256 merchantRevenue = finalAmount - tax;

        IERC20 payToken = IERC20(token);

        // 3. 결제자 지갑에서 세금은 컨트랙트(총학생회 몫)로 전송
        require(payToken.transferFrom(msg.sender, address(this), tax), "Tax transfer failed");
        
        // 4. 결제자 지갑에서 나머지 수익은 과주점 지갑으로 전송
        require(payToken.transferFrom(msg.sender, merchant, merchantRevenue), "Merchant transfer failed");

        emit Paid(msg.sender, token, amount, finalAmount, tax, memberStatus);
    }

    // 총학생회가 축제 후 쌓인 세금(기금)을 인출
    function withdrawTaxes(address token) external override onlyOwner {
        IERC20 payToken = IERC20(token);
        uint256 balance = payToken.balanceOf(address(this));
        require(balance > 0, "No taxes to withdraw");

        require(payToken.transfer(owner(), balance), "Withdraw failed");
        emit TaxesWithdrawn(token, balance);
    }
}