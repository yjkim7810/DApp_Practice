// SPDX-License-Identifier: MIT
pragma solidity ^0.8.28;

// 이더리움 표준 토큰(ERC-20) 기능을 다 만들어둔 라이브러리 가져오기
import "@openzeppelin/contracts/token/ERC20/ERC20.sol";

// 내 코인의 이름은 MyKUSDC
contract MyKUSDC is ERC20 {
    
    // 코인이 세상에 처음 태어날 때(배포될 때) 딱 한 번 실행되는 함수
    constructor() ERC20("Korea USDC", "KUSDC") {
        // 코인을 만든 사람(msg.sender = 본인 지갑)에게 10,000개를 찍어냅니다!
        // (블록체인은 소수점 18자리를 쓰기 때문에 뒤에 0을 18개 붙여주는 공식입니다)
        _mint(msg.sender, 10000 * 10 ** decimals());
    }
}