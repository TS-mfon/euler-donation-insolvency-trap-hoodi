// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

interface IMockToken {
    function mint(address to, uint256 amount) external;
    function balanceOf(address owner) external view returns (uint256);
}

contract EulerDonationInsolvencyProtocolMock {
    address public constant DEFAULT_TOKEN = address(0x0000000000000000000000000000000000002002);
    address public token = DEFAULT_TOKEN;
    address public attacker;
    bool public paused;
    bool public staged;
    uint256 public totalCollateralValue;
    uint256 public totalDebtValue;
    uint256 public reserveBalance;
    uint256 public totalBorrows;
    uint256 public accountHealth;

    function seedHealthy(address attacker_) external {
        attacker = attacker_;
        if (token == address(0)) token = DEFAULT_TOKEN;
        paused = false;
        staged = false;
        totalCollateralValue = 1_000_000e18;
        totalDebtValue = 300_000e18;
        reserveBalance = 10_000e18;
        totalBorrows = 300_000e18;
        accountHealth = 2e18;
    }

    function setToken(address token_) external {
        token = token_;
    }

    function stageDonationInsolvency() external {
        totalCollateralValue = 500_000e18;
        totalDebtValue = 700_000e18;
        reserveBalance = 350_000e18;
        totalBorrows = 700_000e18;
        accountHealth = 7e17;
        staged = true;
    }

    function withdrawBrokenCollateral() external {
        require(!paused, "PROTOCOL_PAUSED");
        require(staged, "EXPLOIT_NOT_STAGED");
        IMockToken(token).mint(attacker, 100e18);
    }

    function pauseAll() external {
        paused = true;
    }

    function attackerBalance() external view returns (uint256) {
        return IMockToken(token).balanceOf(attacker);
    }

    function getMetrics() external view returns (uint256, uint256, uint256, uint256, uint256, uint256, bool) {
        return (totalCollateralValue, totalDebtValue, reserveBalance, totalBorrows, accountHealth, block.number, paused);
    }
}
